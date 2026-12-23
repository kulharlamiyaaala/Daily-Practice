// ============================================================
// STEP 1 — User Management
// POST /api/auth/register  — account create karta hai customer
// POST /api/auth/login     — login
// GET  /api/auth/me        — profile
// ============================================================
const router   = require("express").Router();
const bcrypt   = require("bcryptjs");
const jwt      = require("jsonwebtoken");
const { body, validationResult } = require("express-validator");
const pool     = require("../models/migrate");
const { authMiddleware } = require("../middleware/auth");

const JWT_SECRET = process.env.JWT_SECRET || "mahua-secret-key-change-in-prod";

// ── Register ─────────────────────────────────────────────────
router.post("/register",
  [
    body("name").trim().notEmpty().withMessage("Naam batao bhai"),
    body("email").isEmail().withMessage("Sahi email dalo"),
    body("password").isLength({ min: 6 }).withMessage("Password kam se kam 6 characters ka ho"),
    body("phone").optional().isMobilePhone(),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty())
      return res.status(400).json({ errors: errors.array() });

    const { name, email, password, phone, address } = req.body;

    try {
      const exists = await pool.query("SELECT id FROM users WHERE email = $1", [email]);
      if (exists.rows.length > 0)
        return res.status(409).json({ error: "Email already registered! Login karo." });

      const hash = await bcrypt.hash(password, 10);
      const result = await pool.query(
        `INSERT INTO users (name, email, password_hash, phone, address)
         VALUES ($1, $2, $3, $4, $5) RETURNING id, name, email`,
        [name, email, hash, phone, address]
      );

      const user  = result.rows[0];
      const token = jwt.sign({ id: user.id, email: user.email }, JWT_SECRET, { expiresIn: "7d" });

      res.status(201).json({
        message: `Welcome to Mahua, ${user.name}! 🎉 Roti order karne ke liye taiyaar ho?`,
        token,
        user,
      });
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  }
);

// ── Login ─────────────────────────────────────────────────────
router.post("/login",
  [
    body("email").isEmail(),
    body("password").notEmpty(),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty())
      return res.status(400).json({ errors: errors.array() });

    const { email, password } = req.body;
    try {
      const result = await pool.query("SELECT * FROM users WHERE email = $1", [email]);
      const user   = result.rows[0];

      if (!user || !(await bcrypt.compare(password, user.password_hash)))
        return res.status(401).json({ error: "Email ya password galat hai!" });

      const token = jwt.sign({ id: user.id, email: user.email }, JWT_SECRET, { expiresIn: "7d" });
      res.json({
        message: `Wapas aaye ${user.name}! Aaj kya mangwana hai? 🍞`,
        token,
        user: { id: user.id, name: user.name, email: user.email },
      });
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  }
);

// ── Profile ───────────────────────────────────────────────────
router.get("/me", authMiddleware, async (req, res) => {
  const result = await pool.query(
    "SELECT id, name, email, phone, address, created_at FROM users WHERE id = $1",
    [req.user.id]
  );
  res.json(result.rows[0]);
});

module.exports = router;

