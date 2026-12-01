import { Router } from 'express';
import bcrypt from 'bcryptjs';
import { pool } from '../db.js';
import { authRequired, adminRequired, signToken, findProfileByEmail } from '../middleware/auth.js';

const router = Router();

router.post('/login', async (req, res) => {
  try {
    const email = String(req.body?.email || '').trim().toLowerCase();
    const password = String(req.body?.password || '');
    if (!email || !password) return res.status(400).json({ error: 'Email and password are required' });

    const profile = await findProfileByEmail(email);
    if (!profile) return res.status(401).json({ error: 'Invalid email or password' });

    const ok = await bcrypt.compare(password, profile.password_hash);
    if (!ok) return res.status(401).json({ error: 'Invalid email or password' });

    if (String(profile.status).trim().toLowerCase() !== 'active') {
      return res.status(403).json({ error: 'Your account is inactive. Please contact an administrator.' });
    }

    const { password_hash, ...user } = profile;
    res.json({ token: signToken(user), user });
  } catch (err) {
    console.error('login error:', err);
    res.status(500).json({ error: 'Unable to sign in. Please try again.' });
  }
});

router.post('/register', async (req, res) => {
  try {
    const email = String(req.body?.email || '').trim().toLowerCase();
    const password = String(req.body?.password || '');
    const fullName = String(req.body?.fullName || '').trim();
    const phone = req.body?.phone ? String(req.body.phone).trim() : null;

    if (!email || !password || !fullName) {
      return res.status(400).json({ error: 'Name, email and password are required' });
    }
    if (password.length < 6) {
      return res.status(400).json({ error: 'Password must be at least 6 characters' });
    }

    const existing = await findProfileByEmail(email);
    if (existing) return res.status(409).json({ error: 'An account with this email already exists' });

    const passwordHash = await bcrypt.hash(password, 10);
    const [result] = await pool.query(
      `INSERT INTO user_profiles (email, password_hash, full_name, role, phone, status)
       VALUES (?, ?, ?, 'patient', ?, 'Active')`,
      [email, passwordHash, fullName, phone]
    );

    const [rows] = await pool.query(
      `SELECT id, email, full_name, role, department, phone, status
       FROM user_profiles WHERE id = ?`,
      [result.insertId]
    );
    const user = rows[0];
    res.status(201).json({ token: signToken(user), user });
  } catch (err) {
    console.error('register error:', err);
    res.status(500).json({ error: 'Unable to create account. Please try again.' });
  }
});

router.get('/me', authRequired, async (req, res) => {
  const user = await findProfileByEmail(req.user.email);
  if (!user) return res.status(404).json({ error: 'Profile not found' });
  if (String(user.status).trim().toLowerCase() !== 'active') {
    return res.status(403).json({ error: 'Your account is inactive.' });
  }
  const { password_hash, ...profile } = user;
  res.json(profile);
});

// Admin: manage staff accounts
router.get('/users', authRequired, adminRequired, async (_req, res) => {
  const [rows] = await pool.query(
    `SELECT id, email, full_name, role, department, phone, status, created_at
     FROM user_profiles ORDER BY created_at DESC`
  );
  res.json(rows);
});

router.post('/users', authRequired, adminRequired, async (req, res) => {
  try {
    const email = String(req.body?.email || '').trim().toLowerCase();
    const password = String(req.body?.password || '');
    const fullName = String(req.body?.fullName || '').trim();
    const role = String(req.body?.role || 'receptionist');
    const department = req.body?.department || null;
    const phone = req.body?.phone || null;

    if (!email || !password || !fullName) {
      return res.status(400).json({ error: 'Name, email and password are required' });
    }
    const existing = await findProfileByEmail(email);
    if (existing) return res.status(409).json({ error: 'An account with this email already exists' });

    const passwordHash = await bcrypt.hash(password, 10);
    await pool.query(
      `INSERT INTO user_profiles (email, password_hash, full_name, role, department, phone, status)
       VALUES (?, ?, ?, ?, ?, ?, 'Active')`,
      [email, passwordHash, fullName, role, department, phone]
    );
    res.status(201).json({ ok: true });
  } catch (err) {
    console.error('create user error:', err);
    res.status(500).json({ error: 'Unable to create user' });
  }
});

router.put('/users/:id', authRequired, adminRequired, async (req, res) => {
  try {
    const { role, department, phone, status, password } = req.body;
    const sets = [];
    const params = [];
    if (role) { sets.push('role = ?'); params.push(role); }
    if (department !== undefined) { sets.push('department = ?'); params.push(department); }
    if (phone !== undefined) { sets.push('phone = ?'); params.push(phone); }
    if (status) { sets.push('status = ?'); params.push(status); }
    if (password) {
      sets.push('password_hash = ?');
      params.push(await bcrypt.hash(String(password), 10));
    }
    if (!sets.length) return res.json({ ok: true });
    params.push(req.params.id);
    await pool.query(`UPDATE user_profiles SET ${sets.join(', ')} WHERE id = ?`, params);
    res.json({ ok: true });
  } catch (err) {
    console.error('update user error:', err);
    res.status(500).json({ error: 'Unable to update user' });
  }
});

router.delete('/users/:id', authRequired, adminRequired, async (req, res) => {
  try {
    if (req.params.id === req.user.sub) {
      return res.status(400).json({ error: 'You cannot delete your own account' });
    }
    await pool.query('DELETE FROM user_profiles WHERE id = ?', [req.params.id]);
    res.json({ ok: true });
  } catch (err) {
    console.error('delete user error:', err);
    res.status(500).json({ error: 'Unable to delete user' });
  }
});

export default router;
