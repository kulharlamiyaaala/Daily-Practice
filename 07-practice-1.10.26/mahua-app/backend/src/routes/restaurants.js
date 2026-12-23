// ============================================================
// STEP 2 — Restaurant Search
// GET /api/restaurants/search?q=roti&category=Juice
// GET /api/restaurants/:id/menu
// ============================================================
const router = require("express").Router();
const pool   = require("../models/migrate");

// Delivery hours check: 7 AM – 12 AM (midnight)
function isDeliveryOpen() {
  const now = new Date();
  const hour = now.getHours();
  return hour >= 7 || hour === 0; // 7:00 to 23:59, and midnight (0)
}

// ── Search Restaurants ────────────────────────────────────────
router.get("/search", async (req, res) => {
  if (!isDeliveryOpen()) {
    return res.status(503).json({
      error: "Abhi delivery band hai bhai! 😴",
      message: "Mahua 7 bje se 12 bje tak deliver karta hai. Kal aana!",
      opens_at: "07:00 AM"
    });
  }

  const { q = "", category = "" } = req.query;

  try {
    const result = await pool.query(
      `SELECT r.id, r.name, r.category, r.address, r.rating,
              COUNT(m.id) AS menu_count
       FROM restaurants r
       LEFT JOIN menu_items m ON m.restaurant_id = r.id AND m.is_available = true
       WHERE r.is_active = true
         AND ($1 = '' OR r.name ILIKE $2 OR r.category ILIKE $2)
         AND ($3 = '' OR r.category ILIKE $4)
       GROUP BY r.id
       ORDER BY r.rating DESC`,
      [q, `%${q}%`, category, `%${category}%`]
    );

    res.json({
      message: result.rows.length
        ? `${result.rows.length} restaurant mile! 🍽️`
        : "Koi restaurant nahi mila. 'Mahua' try karo!",
      delivery_hours: "7:00 AM – 12:00 AM",
      restaurants: result.rows,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── Get Restaurant Menu ───────────────────────────────────────
router.get("/:id/menu", async (req, res) => {
  try {
    const rest = await pool.query(
      "SELECT id, name, category, address, rating FROM restaurants WHERE id = $1",
      [req.params.id]
    );
    if (!rest.rows.length)
      return res.status(404).json({ error: "Restaurant nahi mila!" });

    const menu = await pool.query(
      `SELECT id, name, description, price, category, is_available
       FROM menu_items WHERE restaurant_id = $1 ORDER BY category, price`,
      [req.params.id]
    );

    res.json({
      restaurant: rest.rows[0],
      menu:       menu.rows,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;

