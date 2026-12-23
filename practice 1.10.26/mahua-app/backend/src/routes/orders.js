// ============================================================
// STEP 3 & 4 — Orders + Delivery Tracking
// POST /api/orders           — Roti order karta hai customer
// GET  /api/orders           — Apne orders dekho
// GET  /api/orders/:id       — Order status
// PATCH /api/orders/:id/status — (internal) status update
// ============================================================
const router = require("express").Router();
const pool   = require("../models/migrate");

// Status flow as per diagram:
// placed → confirmed → preparing → out_for_delivery → delivered
const STATUS_FLOW = ["placed", "confirmed", "preparing", "out_for_delivery", "delivered"];

const STATUS_MESSAGES = {
  placed:            "🎉 Order place ho gaya! Abhi confirm hoga.",
  confirmed:         "✅ Restaurant ne confirm kar diya!",
  preparing:         "👨‍🍳 Mahua ki roti ban rahi hai... thoda sabr karo!",
  out_for_delivery:  "🛵 Delivery bhai raste mein hai! Thoda aur wait karo.",
  delivered:         "🍞 Order deliver ho gaya! Khao piyo maje karo 🥤",
};

// ── Place Order ───────────────────────────────────────────────
router.post("/", async (req, res) => {
  const { restaurant_id, items, delivery_address } = req.body;
  // items = [{ menu_item_id: 1, quantity: 2 }, ...]

  if (!items || !items.length)
    return res.status(400).json({ error: "Kuch toh order karo bhai! Items missing." });

  if (!delivery_address)
    return res.status(400).json({ error: "Address batao — kahaan pahunchana hai?" });

  const client = await pool.connect();
  try {
    await client.query("BEGIN");

    // Validate items and calculate total
    let total = 0;
    const validatedItems = [];

    for (const item of items) {
      const menuItem = await client.query(
        `SELECT m.id, m.name, m.price, m.is_available, m.restaurant_id
         FROM menu_items m WHERE m.id = $1`,
        [item.menu_item_id]
      );
      if (!menuItem.rows.length)
        throw new Error(`Menu item ${item.menu_item_id} nahi mila!`);

      const mi = menuItem.rows[0];
      if (!mi.is_available)
        throw new Error(`${mi.name} abhi available nahi hai!`);
      if (mi.restaurant_id !== Number(restaurant_id))
        throw new Error(`${mi.name} is restaurant ka nahi hai!`);

      total += mi.price * item.quantity;
      validatedItems.push({ ...mi, quantity: item.quantity });
    }

    // Create order
    const orderResult = await client.query(
      `INSERT INTO orders (user_id, restaurant_id, delivery_address, total_amount, status)
       VALUES ($1, $2, $3, $4, 'placed') RETURNING *`,
      [req.user.id, restaurant_id, delivery_address, total]
    );
    const order = orderResult.rows[0];

    // Insert order items
    for (const item of validatedItems) {
      await client.query(
        `INSERT INTO order_items (order_id, menu_item_id, quantity, price)
         VALUES ($1, $2, $3, $4)`,
        [order.id, item.id, item.quantity, item.price]
      );
    }

    await client.query("COMMIT");

    res.status(201).json({
      message:   STATUS_MESSAGES["placed"],
      order_id:  order.id,
      status:    order.status,
      total:     `₹${total.toFixed(2)}`,
      eta:       "30 minutes",
      items:     validatedItems.map(i => ({ name: i.name, qty: i.quantity, price: `₹${i.price}` })),
    });

    // Simulate status progression (in production use a queue/worker)
    simulateDelivery(order.id);

  } catch (err) {
    await client.query("ROLLBACK");
    res.status(400).json({ error: err.message });
  } finally {
    client.release();
  }
});

// ── Get My Orders ─────────────────────────────────────────────
router.get("/", async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT o.id, o.status, o.total_amount, o.delivery_address,
              o.placed_at, o.delivered_at, r.name AS restaurant_name
       FROM orders o
       JOIN restaurants r ON r.id = o.restaurant_id
       WHERE o.user_id = $1
       ORDER BY o.placed_at DESC
       LIMIT 20`,
      [req.user.id]
    );
    res.json({
      orders: result.rows.map(o => ({
        ...o,
        status_message: STATUS_MESSAGES[o.status] || o.status,
      }))
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── Track Single Order ────────────────────────────────────────
router.get("/:id", async (req, res) => {
  try {
    const order = await pool.query(
      `SELECT o.*, r.name AS restaurant_name
       FROM orders o JOIN restaurants r ON r.id = o.restaurant_id
       WHERE o.id = $1 AND o.user_id = $2`,
      [req.params.id, req.user.id]
    );

    if (!order.rows.length)
      return res.status(404).json({ error: "Order nahi mila! Apna hi order track karo 😄" });

    const items = await pool.query(
      `SELECT m.name, oi.quantity, oi.price
       FROM order_items oi JOIN menu_items m ON m.id = oi.menu_item_id
       WHERE oi.order_id = $1`,
      [req.params.id]
    );

    const o = order.rows[0];
    res.json({
      order: {
        ...o,
        status_message:  STATUS_MESSAGES[o.status] || o.status,
        progress_percent: ((STATUS_FLOW.indexOf(o.status) + 1) / STATUS_FLOW.length) * 100,
      },
      items: items.rows,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── Internal: Update Status ────────────────────────────────────
router.patch("/:id/status", async (req, res) => {
  const { status } = req.body;
  if (!STATUS_FLOW.includes(status))
    return res.status(400).json({ error: "Invalid status" });

  try {
    const delivered_at = status === "delivered" ? new Date() : null;
    await pool.query(
      `UPDATE orders SET status = $1, delivered_at = COALESCE($2, delivered_at)
       WHERE id = $3`,
      [status, delivered_at, req.params.id]
    );
    res.json({ message: STATUS_MESSAGES[status], status });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── Simulate delivery status progression ──────────────────────
// In production: use Azure Service Bus / a real worker
function simulateDelivery(orderId) {
  const delays = [5000, 10000, 20000, 35000]; // ms between status changes
  STATUS_FLOW.slice(1).forEach((status, i) => {
    setTimeout(async () => {
      try {
        const delivered_at = status === "delivered" ? new Date() : null;
        await pool.query(
          `UPDATE orders SET status = $1, delivered_at = COALESCE($2, delivered_at)
           WHERE id = $3`,
          [status, delivered_at, orderId]
        );
        console.log(`Order #${orderId} → ${status} — ${STATUS_MESSAGES[status]}`);
      } catch (e) {
        console.error(`Status update failed for order #${orderId}:`, e.message);
      }
    }, delays[i]);
  });
}

module.exports = router;

