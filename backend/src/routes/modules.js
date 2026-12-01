import { Router } from 'express';
import { pool } from '../db.js';
import { authRequired } from '../middleware/auth.js';
import crudRouter from './crud.js';

const router = Router();

// Public endpoints (no login): public site contact form + approved reviews
const publicRouter = Router();

publicRouter.post('/inquiries', async (req, res) => {
  try {
    const { name, email, phone, category, subject, message } = req.body || {};
    if (!name || !email || !subject || !message) {
      return res.status(400).json({ error: 'Name, email, subject and message are required' });
    }
    await pool.query(
      `INSERT INTO inquiries (name, email, phone, category, subject, message) VALUES (?, ?, ?, ?, ?, ?)`,
      [name, email, phone || null, category || 'General', subject, message]
    );
    res.status(201).json({ ok: true });
  } catch (err) {
    console.error('public inquiry error:', err.message);
    res.status(500).json({ error: 'Failed to submit inquiry' });
  }
});

publicRouter.get('/reviews', async (_req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT * FROM reviews WHERE is_approved = 1 ORDER BY created_at DESC'
    );
    res.json(rows);
  } catch (err) {
    console.error('public reviews error:', err.message);
    res.status(500).json({ error: 'Failed to load reviews' });
  }
});

publicRouter.post('/reviews', async (req, res) => {
  try {
    const { patientName, rating, reviewText, department } = req.body || {};
    if (!patientName || !reviewText || !rating) {
      return res.status(400).json({ error: 'Name, rating and review are required' });
    }
    const stars = Number(rating);
    if (!Number.isInteger(stars) || stars < 1 || stars > 5) {
      return res.status(400).json({ error: 'Rating must be between 1 and 5' });
    }
    await pool.query(
      `INSERT INTO reviews (patient_name, rating, review_text, department) VALUES (?, ?, ?, ?)`,
      [patientName, stars, reviewText, department || null]
    );
    res.status(201).json({ ok: true });
  } catch (err) {
    console.error('public review error:', err.message);
    res.status(500).json({ error: 'Failed to submit review' });
  }
});

router.use('/public', publicRouter);

// Module tables (auth required)
const modules = [
  'departments', 'staff', 'wards', 'patients', 'beds', 'appointments',
  'admissions', 'vitals', 'nursing_notes', 'prescriptions', 'prescription_items',
  'medicines', 'medicine_stocks', 'lab_tests', 'lab_orders', 'bills',
  'ot_schedules', 'ambulances', 'inventory_items', 'purchase_orders',
  'hr_employees', 'hr_payroll', 'hr_attendance', 'hr_leaves', 'visitors',
];
for (const t of modules) router.use(`/${t}`, crudRouter(t));

// Staff can also moderate reviews (list all incl. unapproved, approve/delete)
router.use('/reviews', authRequired, ((req, res, next) => {
  if (req.method === 'GET') return listReviews(req, res);
  if (req.method === 'PUT') return updateReview(req, res);
  if (req.method === 'DELETE') return deleteReview(req, res);
  next();
}));

async function listReviews(_req, res) {
  const [rows] = await pool.query('SELECT * FROM reviews ORDER BY created_at DESC');
  res.json(rows);
}
async function updateReview(req, res) {
  await pool.query('UPDATE reviews SET is_approved = ? WHERE id = ?', [req.body?.is_approved ? 1 : 0, req.params.id]);
  res.json({ ok: true });
}
async function deleteReview(req, res) {
  await pool.query('DELETE FROM reviews WHERE id = ?', [req.params.id]);
  res.json({ ok: true });
}

// Authenticated users list all inquiries (admin/inquiries page)
router.get('/inquiries', authRequired, async (_req, res) => {
  const [rows] = await pool.query('SELECT * FROM inquiries ORDER BY created_at DESC');
  res.json(rows);
});
router.put('/inquiries/:id', authRequired, async (req, res) => {
  await pool.query('UPDATE inquiries SET status = ? WHERE id = ?', [req.body?.status || 'Responded', req.params.id]);
  res.json({ ok: true });
});
router.delete('/inquiries/:id', authRequired, async (req, res) => {
  await pool.query('DELETE FROM inquiries WHERE id = ?', [req.params.id]);
  res.json({ ok: true });
});

export default router;
