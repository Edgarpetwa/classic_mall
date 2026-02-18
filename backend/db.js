const path = require('path');
const sqlite3 = require('sqlite3').verbose();

// Database file will be created in the backend folder
const dbPath = path.join(__dirname, 'classic_mall.db');

const db = new sqlite3.Database(dbPath);

// Initialize schema and some demo data
db.serialize(() => {
  db.run(`
    CREATE TABLE IF NOT EXISTS tenants (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      unit TEXT NOT NULL,
      category TEXT,
      phone TEXT,
      email TEXT
    )
  `);

  db.run(`
    CREATE TABLE IF NOT EXISTS contracts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tenant_id INTEGER NOT NULL,
      rent_amount INTEGER NOT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      status TEXT NOT NULL,
      FOREIGN KEY (tenant_id) REFERENCES tenants(id)
    )
  `);

  db.run(`
    CREATE TABLE IF NOT EXISTS payments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tenant_id INTEGER NOT NULL,
      amount INTEGER NOT NULL,
      paid_on TEXT NOT NULL,
      description TEXT,
      FOREIGN KEY (tenant_id) REFERENCES tenants(id)
    )
  `);

  db.run(`
    CREATE TABLE IF NOT EXISTS activity_log (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      type TEXT NOT NULL,
      description TEXT NOT NULL,
      created_at TEXT NOT NULL DEFAULT (datetime('now'))
    )
  `);

  db.run(`
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password TEXT,
      provider TEXT NOT NULL DEFAULT 'email',
      created_at TEXT NOT NULL DEFAULT (datetime('now'))
    )
  `);

  // Seed some demo tenants if table is empty
  db.get('SELECT COUNT(*) AS count FROM tenants', (err, row) => {
    if (err) {
      console.error('Failed to count tenants', err);
      return;
    }

    if (row.count === 0) {
      const insertTenant = db.prepare(`
        INSERT INTO tenants (name, unit, category, phone, email)
        VALUES (?, ?, ?, ?, ?)
      `);

      const demoTenants = [
        ['Classic Couture', 'B-203', 'Fashion', '+2348000000001', 'classic.couture@classicmall.com'],
        ['Gadget World', 'C-110', 'Electronics', '+2348000000002', 'gadget.world@classicmall.com'],
        ['Food Corner', 'A-015', 'Food Court', '+2348000000003', 'food.corner@classicmall.com']
      ];

      demoTenants.forEach((t) => insertTenant.run(t));
      insertTenant.finalize();

      db.run(`
        INSERT INTO contracts (tenant_id, rent_amount, start_date, end_date, status)
        VALUES
          (1, 1200000, '2023-09-01', '2024-08-31', 'expiring'),
          (2, 900000, '2023-01-01', '2024-12-31', 'active'),
          (3, 1500000, '2022-01-01', '2023-12-31', 'overdue')
      `);

      db.run(`
        INSERT INTO payments (tenant_id, amount, paid_on, description)
        VALUES
          (1, 1200000, '2024-07-01', 'Rent for July 2024'),
          (1, 1200000, '2024-06-01', 'Rent for June 2024'),
          (2, 900000, '2024-07-05', 'Rent for Q3 2024')
      `);
    }
  });
});

module.exports = db;

