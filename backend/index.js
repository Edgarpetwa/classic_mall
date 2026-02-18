const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json());

// Simple health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', service: 'classic-mall-backend' });
});

// Login – checks hardcoded admin first, then the users table.
app.post('/api/login', (req, res) => {
  const { email, password } = req.body || {};

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  // Demo credentials: admin@classicmall.com / Admin@123
  if (email === 'admin@classicmall.com' && password === 'Admin@123') {
    return res.json({
      token: 'demo-token',
      user: { email, role: 'admin', name: 'Mall Administrator' },
    });
  }

  // Check users table
  db.get(
    'SELECT id, name, email, provider FROM users WHERE email = ? AND password = ?',
    [email, password],
    (err, row) => {
      if (err) {
        console.error(err);
        return res.status(500).json({ error: 'Server error' });
      }
      if (!row) {
        return res.status(401).json({ error: 'Invalid email or password' });
      }
      return res.json({
        token: `user-token-${row.id}`,
        user: { email: row.email, role: 'user', name: row.name },
      });
    },
  );
});

// Register a new account
app.post('/api/register', (req, res) => {
  const { name, email, password } = req.body || {};

  if (!name || !email || !password) {
    return res.status(400).json({ error: 'Name, email and password are required' });
  }

  if (password.length < 6) {
    return res.status(400).json({ error: 'Password must be at least 6 characters' });
  }

  db.run(
    'INSERT INTO users (name, email, password, provider) VALUES (?, ?, ?, ?)',
    [name, email, password, 'email'],
    function insertUserCb(err) {
      if (err) {
        if (err.message && err.message.includes('UNIQUE')) {
          return res.status(409).json({ error: 'An account with this email already exists' });
        }
        console.error(err);
        return res.status(500).json({ error: 'Failed to create account' });
      }
      return res.status(201).json({
        token: `user-token-${this.lastID}`,
        user: { email, role: 'user', name },
      });
    },
  );
});

// Forgot password (simulated – logs reset token to console)
app.post('/api/forgot-password', (req, res) => {
  const { email } = req.body || {};

  if (!email) {
    return res.status(400).json({ error: 'Email is required' });
  }

  // Check hardcoded admin
  if (email === 'admin@classicmall.com') {
    const token = Math.random().toString(36).substring(2, 10);
    console.log(`[RESET] Admin password reset token: ${token}`);
    return res.json({ message: 'Password reset link has been sent to your email' });
  }

  // Check users table
  db.get('SELECT id FROM users WHERE email = ?', [email], (err, row) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Server error' });
    }
    if (!row) {
      return res.status(404).json({ error: 'No account found with this email' });
    }
    const token = Math.random().toString(36).substring(2, 10);
    console.log(`[RESET] Password reset token for ${email}: ${token}`);
    return res.json({ message: 'Password reset link has been sent to your email' });
  });
});

// Social login (Google / Apple stub)
app.post('/api/social-login', (req, res) => {
  const { provider, displayName, email } = req.body || {};

  if (!provider || !email) {
    return res.status(400).json({ error: 'Provider and email are required' });
  }

  const name = displayName || email.split('@')[0];

  // Upsert: insert if not exists, otherwise select
  db.get('SELECT id, name, email FROM users WHERE email = ?', [email], (err, row) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Server error' });
    }

    if (row) {
      return res.json({
        token: `social-token-${row.id}`,
        user: { email: row.email, role: 'user', name: row.name },
      });
    }

    db.run(
      'INSERT INTO users (name, email, password, provider) VALUES (?, ?, NULL, ?)',
      [name, email, provider],
      function insertSocialCb(insertErr) {
        if (insertErr) {
          console.error(insertErr);
          return res.status(500).json({ error: 'Failed to create account' });
        }
        return res.status(201).json({
          token: `social-token-${this.lastID}`,
          user: { email, role: 'user', name },
        });
      },
    );
  });
});

// Dashboard summary stats
app.get('/api/dashboard/summary', (req, res) => {
  const countsSql = `
    SELECT
      COUNT(*) AS total_tenants,
      SUM(CASE WHEN c.status = 'active' THEN 1 ELSE 0 END) AS active_contracts,
      SUM(CASE WHEN c.status = 'overdue' THEN 1 ELSE 0 END) AS expired_contracts,
      SUM(CASE WHEN c.status = 'expiring' THEN 1 ELSE 0 END) AS expiring_contracts
    FROM tenants t
    LEFT JOIN contracts c ON c.tenant_id = t.id
  `;

  db.get(countsSql, [], (err, row) => {
    if (err) {
      console.error(err);
      return res
        .status(500)
        .json({ error: 'Failed to fetch dashboard summary' });
    }

    res.json({
      totalTenants: row.total_tenants || 0,
      activeContracts: row.active_contracts || 0,
      expiredContracts: row.expired_contracts || 0,
      expiringContracts: row.expiring_contracts || 0,
    });
  });
});

// List tenants with basic contract info and simple search/filter
app.get('/api/tenants', (req, res) => {
  const { search, status } = req.query;

  let sql = `
    SELECT
      t.id,
      t.name,
      t.unit,
      t.category,
      c.status,
      c.end_date AS contract_end
    FROM tenants t
    LEFT JOIN contracts c ON c.tenant_id = t.id
    WHERE 1 = 1
  `;
  const params = [];

  if (search) {
    sql += ' AND LOWER(t.name) LIKE ?';
    params.push(`%${search.toLowerCase()}%`);
  }

  if (status) {
    sql += ' AND c.status = ?';
    params.push(status);
  }

  sql += ' ORDER BY t.name';

  db.all(sql, params, (err, rows) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Failed to fetch tenants' });
    }
    res.json(rows);
  });
});

// Create tenant + contract
app.post('/api/tenants', (req, res) => {
  const {
    name,
    unit,
    category,
    phone,
    email,
    rentAmount,
    startDate,
    endDate,
  } = req.body || {};

  if (!name || !unit || !rentAmount || !startDate || !endDate) {
    return res.status(400).json({
      error:
        'name, unit, rentAmount, startDate and endDate are required to create a tenant',
    });
  }

  db.serialize(() => {
    db.run(
      `
      INSERT INTO tenants (name, unit, category, phone, email)
      VALUES (?, ?, ?, ?, ?)
    `,
      [name, unit, category || null, phone || null, email || null],
      function insertTenantCb(err) {
        if (err) {
          console.error(err);
          return res.status(500).json({ error: 'Failed to create tenant' });
        }

        const tenantId = this.lastID;

        db.run(
          `
          INSERT INTO contracts (tenant_id, rent_amount, start_date, end_date, status)
          VALUES (?, ?, ?, ?, 'active')
        `,
          [tenantId, rentAmount, startDate, endDate],
          (contractErr) => {
            if (contractErr) {
              console.error(contractErr);
              return res
                .status(500)
                .json({ error: 'Tenant created but contract failed' });
            }

            db.run(
              `
              INSERT INTO activity_log (type, description)
              VALUES (?, ?)
            `,
              [
                'tenant_created',
                `Created tenant ${name} (unit ${unit})`,
              ],
            );

            res.status(201).json({ id: tenantId });
          },
        );
      },
    );
  });
});

// Update tenant basic info
app.put('/api/tenants/:id', (req, res) => {
  const tenantId = req.params.id;
  const { name, unit, category, phone, email } = req.body || {};

  db.run(
    `
    UPDATE tenants
    SET name = COALESCE(?, name),
        unit = COALESCE(?, unit),
        category = COALESCE(?, category),
        phone = COALESCE(?, phone),
        email = COALESCE(?, email)
    WHERE id = ?
  `,
    [name, unit, category, phone, email, tenantId],
    function updateCb(err) {
      if (err) {
        console.error(err);
        return res.status(500).json({ error: 'Failed to update tenant' });
      }

      if (this.changes === 0) {
        return res.status(404).json({ error: 'Tenant not found' });
      }

      db.run(
        `
        INSERT INTO activity_log (type, description)
        VALUES (?, ?)
      `,
        [
          'tenant_updated',
          `Updated tenant ${tenantId}`,
        ],
      );

      res.json({ success: true });
    },
  );
});

// Delete tenant (and related contracts/payments)
app.delete('/api/tenants/:id', (req, res) => {
  const tenantId = req.params.id;

  db.serialize(() => {
    db.run('DELETE FROM payments WHERE tenant_id = ?', [tenantId]);
    db.run('DELETE FROM contracts WHERE tenant_id = ?', [tenantId]);
    db.run(
      'DELETE FROM tenants WHERE id = ?',
      [tenantId],
      function deleteCb(err) {
        if (err) {
          console.error(err);
          return res.status(500).json({ error: 'Failed to delete tenant' });
        }

        if (this.changes === 0) {
          return res.status(404).json({ error: 'Tenant not found' });
        }

        db.run(
          `
          INSERT INTO activity_log (type, description)
          VALUES (?, ?)
        `,
          [
            'tenant_deleted',
            `Deleted tenant ${tenantId}`,
          ],
        );

        res.json({ success: true });
      },
    );
  });
});

// Tenant details, including contract and last few payments
app.get('/api/tenants/:id/details', (req, res) => {
  const tenantId = req.params.id;

  const tenantSql = `
    SELECT
      t.id,
      t.name,
      t.unit,
      t.category,
      t.phone,
      t.email,
      c.id AS contract_id,
      c.rent_amount,
      c.start_date,
      c.end_date,
      c.status
    FROM tenants t
    LEFT JOIN contracts c ON c.tenant_id = t.id
    WHERE t.id = ?
  `;

  const paymentsSql = `
    SELECT amount, paid_on, description
    FROM payments
    WHERE tenant_id = ?
    ORDER BY paid_on DESC
    LIMIT 5
  `;

  db.get(tenantSql, [tenantId], (err, tenantRow) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Failed to fetch tenant' });
    }
    if (!tenantRow) {
      return res.status(404).json({ error: 'Tenant not found' });
    }

    db.all(paymentsSql, [tenantId], (paymentsErr, paymentRows) => {
      if (paymentsErr) {
        console.error(paymentsErr);
        return res.status(500).json({ error: 'Failed to fetch payments' });
      }
      res.json({ tenant: tenantRow, payments: paymentRows });
    });
  });
});

// Contracts expiring soon (example: next 30 days or status = 'expiring')
app.get('/api/contracts/expiring', (req, res) => {
  const sql = `
    SELECT
      c.id,
      t.name AS tenant_name,
      t.unit,
      c.rent_amount,
      c.end_date,
      c.status
    FROM contracts c
    JOIN tenants t ON t.id = c.tenant_id
    WHERE c.status = 'expiring'
    ORDER BY c.end_date
  `;

  db.all(sql, [], (err, rows) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Failed to fetch contracts' });
    }
    res.json(rows);
  });
});

// Create a new contract for an existing tenant
app.post('/api/contracts', (req, res) => {
  const { tenantId, rentAmount, startDate, endDate } = req.body || {};

  if (!tenantId || !rentAmount || !startDate || !endDate) {
    return res.status(400).json({
      error:
        'tenantId, rentAmount, startDate and endDate are required to create a contract',
    });
  }

  db.run(
    `
    INSERT INTO contracts (tenant_id, rent_amount, start_date, end_date, status)
    VALUES (?, ?, ?, ?, 'active')
  `,
    [tenantId, rentAmount, startDate, endDate],
    function insertContractCb(err) {
      if (err) {
        console.error(err);
        return res.status(500).json({ error: 'Failed to create contract' });
      }

      res.status(201).json({ id: this.lastID });
    },
  );
});

// Update contract dates and status
app.put('/api/contracts/:id', (req, res) => {
  const contractId = req.params.id;
  const { rentAmount, startDate, endDate } = req.body || {};

  if (!endDate && !rentAmount && !startDate) {
    return res.status(400).json({
      error: 'Nothing to update',
    });
  }

  // Compute status based on endDate if provided
  let statusFragment = '';
  const params = [];

  if (rentAmount != null) {
    statusFragment += 'rent_amount = ?, ';
    params.push(rentAmount);
  }
  if (startDate != null) {
    statusFragment += 'start_date = ?, ';
    params.push(startDate);
  }
  if (endDate != null) {
    // Determine status: overdue, expiring (within 30 days), or active
    const today = new Date();
    const end = new Date(endDate);
    let status = 'active';
    const diffMs = end.getTime() - today.getTime();
    const diffDays = diffMs / (1000 * 60 * 60 * 24);
    if (diffDays < 0) {
      status = 'overdue';
    } else if (diffDays <= 30) {
      status = 'expiring';
    }
    statusFragment += 'end_date = ?, status = ?, ';
    params.push(endDate, status);
  }

  // Remove trailing comma
  statusFragment = statusFragment.replace(/, $/, '');

  const sql = `
    UPDATE contracts
    SET ${statusFragment}
    WHERE id = ?
  `;
  params.push(contractId);

  db.run(sql, params, function updateCb(err) {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Failed to update contract' });
    }

    if (this.changes === 0) {
      return res.status(404).json({ error: 'Contract not found' });
    }

    db.run(
      `
      INSERT INTO activity_log (type, description)
      VALUES (?, ?)
    `,
      [
        'contract_updated',
        `Updated contract ${contractId}`,
      ],
    );

    res.json({ success: true });
  });
});

// Very simple notification list based on contract status
app.get('/api/notifications', (req, res) => {
  const sql = `
    SELECT
      t.name AS tenant_name,
      t.unit,
      c.status,
      c.end_date
    FROM contracts c
    JOIN tenants t ON t.id = c.tenant_id
  `;

  db.all(sql, [], (err, rows) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Failed to fetch notifications' });
    }

    const notifications = rows.map((row) => {
      let type = 'info';
      let title = 'Tenant update';

      if (row.status === 'overdue') {
        type = 'critical';
        title = 'Contract overdue';
      } else if (row.status === 'expiring') {
        type = 'warning';
        title = 'Contract expiring soon';
      }

      return {
        type,
        title,
        tenantName: row.tenant_name,
        unit: row.unit,
        contractEnd: row.end_date,
      };
    });

    res.json(notifications);
  });
});

// Recent activity for dashboard
app.get('/api/activity/recent', (req, res) => {
  const sql = `
    SELECT id, type, description, created_at
    FROM activity_log
    ORDER BY datetime(created_at) DESC
    LIMIT 10
  `;

  db.all(sql, [], (err, rows) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Failed to fetch activity' });
    }

    res.json(rows);
  });
});

app.listen(PORT, () => {
  console.log(`Classic Mall backend listening on http://localhost:${PORT}`);
});

