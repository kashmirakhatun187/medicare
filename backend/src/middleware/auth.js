import jwt from 'jsonwebtoken';
import { pool } from '../db.js';

const JWT_SECRET = process.env.JWT_SECRET || 'hospital-dev-secret-change-in-production';

export function signToken(user) {
  return jwt.sign(
    { sub: user.id, email: user.email, role: user.role },
    JWT_SECRET,
    { expiresIn: '7d' }
  );
}

export function authRequired(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Authentication required' });

  try {
    const payload = jwt.verify(token, JWT_SECRET);
    req.user = payload;
    next();
  } catch {
    return res.status(401).json({ error: 'Session expired. Please sign in again.' });
  }
}

export function adminRequired(req, res, next) {
  if (req.user?.role !== 'admin') {
    return res.status(403).json({ error: 'Admin access required' });
  }
  next();
}

export async function findProfileById(id) {
  const [rows] = await pool.query(
    `SELECT id, email, full_name, role, department, phone, status
     FROM user_profiles WHERE id = ?`,
    [id]
  );
  return rows[0] || null;
}

export async function findProfileByEmail(email) {
  const [rows] = await pool.query(
    `SELECT id, email, password_hash, full_name, role, department, phone, status
     FROM user_profiles WHERE email = ?`,
    [email]
  );
  return rows[0] || null;
}
