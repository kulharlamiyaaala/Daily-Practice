// ============================================================
// Mahua.com — Backend Server
// Roti, Juice, delivered 7-12 bje tak 🍞🥤
// ============================================================
require("dotenv").config();
const express = require("express");
const cors    = require("cors");

const authRoutes       = require("./routes/auth");       // Step 1: User Management
const restaurantRoutes = require("./routes/restaurants"); // Step 2: Restaurant Search
const orderRoutes      = require("./routes/orders");      // Step 3 & 4: Order + Delivery
const { authMiddleware } = require("./middleware/auth");

const app  = express();
const PORT = process.env.PORT || 8080;

// ── Middleware ───────────────────────────────────────────────
app.use(cors({ origin: process.env.FRONTEND_URL || "*" }));
app.use(express.json());

// ── Health check (used by Azure LB probe) ───────────────────
app.get("/health", (req, res) => {
  res.json({ status: "ok", service: "mahua-backend", time: new Date() });
});

// ── Routes ───────────────────────────────────────────────────
app.use("/api/auth",        authRoutes);                  // POST /register, /login
app.use("/api/restaurants", authMiddleware, restaurantRoutes); // GET /search
app.use("/api/orders",      authMiddleware, orderRoutes);  // POST /, GET /:id

// ── 404 handler ──────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ error: "Route not found — try /api/auth, /api/restaurants, /api/orders" });
});

// ── Global error handler ─────────────────────────────────────
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: "Internal server error", message: err.message });
});

app.listen(PORT, () => {
  console.log(`🍞 Mahua backend running on port ${PORT}`);
  console.log(`🕐 Delivery hours: 7:00 AM - 12:00 AM`);
});

module.exports = app;

