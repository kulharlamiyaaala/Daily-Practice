// ============================================================
// DB Schema — Mahua.com
// Tables: users, restaurants, menu_items, orders, order_items
// ============================================================
const { Pool } = require("pg");

const pool = new Pool({
  host:     process.env.DB_HOST,
  port:     process.env.DB_PORT     || 5432,
  database: process.env.DB_NAME     || "appdb",
  user:     process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  ssl:      { rejectUnauthorized: false },
});

const createTables = async () => {
  await pool.query(`
    -- ── STEP 1: User Management ─────────────────────────────
    CREATE TABLE IF NOT EXISTS users (
      id            SERIAL PRIMARY KEY,
      name          VARCHAR(100) NOT NULL,
      email         VARCHAR(150) UNIQUE NOT NULL,
      password_hash VARCHAR(255) NOT NULL,
      phone         VARCHAR(15),
      address       TEXT,
      created_at    TIMESTAMP DEFAULT NOW()
    );

    -- ── STEP 2: Restaurants ──────────────────────────────────
    CREATE TABLE IF NOT EXISTS restaurants (
      id          SERIAL PRIMARY KEY,
      name        VARCHAR(150) NOT NULL,
      category    VARCHAR(100),         -- "Roti", "Juice", "Thali"
      address     TEXT,
      rating      DECIMAL(2,1) DEFAULT 4.0,
      open_from   TIME DEFAULT '07:00',
      open_until  TIME DEFAULT '00:00',
      is_active   BOOLEAN DEFAULT TRUE,
      created_at  TIMESTAMP DEFAULT NOW()
    );

    -- ── Menu Items ───────────────────────────────────────────
    CREATE TABLE IF NOT EXISTS menu_items (
      id            SERIAL PRIMARY KEY,
      restaurant_id INTEGER REFERENCES restaurants(id) ON DELETE CASCADE,
      name          VARCHAR(150) NOT NULL,
      description   TEXT,
      price         DECIMAL(8,2) NOT NULL,
      category      VARCHAR(50),
      is_available  BOOLEAN DEFAULT TRUE
    );

    -- ── STEP 3 & 4: Orders + Delivery ───────────────────────
    CREATE TABLE IF NOT EXISTS orders (
      id              SERIAL PRIMARY KEY,
      user_id         INTEGER REFERENCES users(id),
      restaurant_id   INTEGER REFERENCES restaurants(id),
      status          VARCHAR(30) DEFAULT 'placed',
      -- Status flow: placed → confirmed → preparing → out_for_delivery → delivered
      delivery_address TEXT NOT NULL,
      total_amount    DECIMAL(10,2),
      placed_at       TIMESTAMP DEFAULT NOW(),
      delivered_at    TIMESTAMP,
      estimated_eta   INTERVAL DEFAULT '30 minutes'
    );

    CREATE TABLE IF NOT EXISTS order_items (
      id           SERIAL PRIMARY KEY,
      order_id     INTEGER REFERENCES orders(id) ON DELETE CASCADE,
      menu_item_id INTEGER REFERENCES menu_items(id),
      quantity     INTEGER NOT NULL DEFAULT 1,
      price        DECIMAL(8,2) NOT NULL
    );
  `);

  // ── Seed Mahua's own restaurant 🍞🥤 ──────────────────────
  await pool.query(`
    INSERT INTO restaurants (name, category, address, rating)
    VALUES
      ('Mahua ki Rasoi',  'Roti & Thali', 'Main Bazaar, Mahua Nagar', 4.8),
      ('Mahua Juice Bar', 'Juice & Drinks', 'Station Road, Mahua Nagar', 4.7)
    ON CONFLICT DO NOTHING;

    INSERT INTO menu_items (restaurant_id, name, description, price, category)
    SELECT r.id, item.name, item.desc, item.price, item.cat
    FROM restaurants r, (VALUES
      ('Mahua ki Roti',    'Freshly made roti with ghee',        15.00, 'Roti'),
      ('Dal Makhani Thali','Full thali with dal, sabzi, roti',   80.00, 'Thali'),
      ('Aloo Paratha',     'Crispy aloo paratha with butter',    30.00, 'Paratha'),
      ('Paneer Paratha',   'Stuffed paneer paratha',             40.00, 'Paratha')
    ) AS item(name, desc, price, cat)
    WHERE r.name = 'Mahua ki Rasoi'
    ON CONFLICT DO NOTHING;

    INSERT INTO menu_items (restaurant_id, name, description, price, category)
    SELECT r.id, item.name, item.desc, item.price, item.cat
    FROM restaurants r, (VALUES
      ('Mahua ka Juice',   'Fresh sugarcane juice',              25.00, 'Juice'),
      ('Mango Lassi',      'Thick mango lassi',                  40.00, 'Lassi'),
      ('Nimbu Pani',       'Fresh lemon water with mint',        15.00, 'Drinks'),
      ('Chaach',           'Spiced buttermilk',                  20.00, 'Lassi')
    ) AS item(name, desc, price, cat)
    WHERE r.name = 'Mahua Juice Bar'
    ON CONFLICT DO NOTHING;
  `);

  console.log("✅ Tables created & Mahua's menu seeded!");
};

createTables().catch(console.error);
module.exports = pool;

