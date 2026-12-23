// JWT auth middleware
const jwt = require("jsonwebtoken");
const JWT_SECRET = process.env.JWT_SECRET || "mahua-secret-key-change-in-prod";

function authMiddleware(req, res, next) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith("Bearer "))
    return res.status(401).json({ error: "Token nahi hai! Pehle login karo." });

  try {
    const token = header.split(" ")[1];
    req.user = jwt.verify(token, JWT_SECRET);
    next();
  } catch {
    res.status(401).json({ error: "Token invalid ya expire ho gaya! Dobara login karo." });
  }
}

module.exports = { authMiddleware };

