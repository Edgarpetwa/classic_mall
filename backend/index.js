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

// List tenants with basic contract info
app.get('/api/tenants', (req, res) => {
  const sql = `
    SELECT
      t.id,
      t.name,
      t.unit,
      t.category,
      c.status,
      c.end_date AS contract_end
    FROM tenants t
    LEFT JOIN contracts c ON c.tenant_id = t.id
    ORDER BY t.name
  `;

  db.all(sql, [], (err, rows) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ error: 'Failed to fetch tenants' });
    }
    res.json(rows);
  });
});

// Tenant details, including contract and last few payments
app.get('/api/tenants/:id', (req, res) => {
  const tenantId = req.params.id;

  const tenantSql = `
    SELECT
      t.id,
      t.name,
      t.unit,
      t.category,
      t.phone,
      t.email,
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

app.listen(PORT, () => {
  console.log(`Classic Mall backend listening on http://localhost:${PORT}`);
});

