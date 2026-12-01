import { Router } from 'express';
import { pool } from '../db.js';
import { authRequired } from '../middleware/auth.js';

// Generic CRUD router factory for a table.
// Supports: GET list (with simple filters), GET one, POST, PUT, DELETE.
export function crudRouter(table, { orderBy = 'created_at DESC', idColumn = 'id' } = {}) {
  const router = Router();
  router.use(authRequired);

  router.get('/', async (req, res) => {
    try {
      const filters = Object.entries(req.query).filter(([, v]) => v !== undefined && v !== '');
      let sql = `SELECT * FROM \`${table}\``;
      const params = [];
      if (filters.length) {
        sql += ' WHERE ' + filters.map(([k]) => `\`${k}\` = ?`).join(' AND ');
        params.push(...filters.map(([, v]) => v));
      }
      sql += ` ORDER BY ${orderBy}`;
      const [rows] = await pool.query(sql, params);
      res.json(rows);
    } catch (err) {
      console.error(`GET ${table} error:`, err.message);
      res.status(500).json({ error: 'Failed to load data' });
    }
  });

  router.get('/:id', async (req, res) => {
    try {
      const [rows] = await pool.query(`SELECT * FROM \`${table}\` WHERE \`${idColumn}\` = ?`, [req.params.id]);
      if (!rows.length) return res.status(404).json({ error: 'Not found' });
      res.json(rows[0]);
    } catch (err) {
      console.error(`GET ${table} one error:`, err.message);
      res.status(500).json({ error: 'Failed to load data' });
    }
  });

  router.post('/', async (req, res) => {
    try {
      const entries = Object.entries(req.body).filter(([, v]) => v !== undefined);
      if (!entries.length) return res.status(400).json({ error: 'Empty payload' });
      const cols = entries.map(([k]) => `\`${k}\``).join(', ');
      const marks = entries.map(() => '?').join(', ');
      const [result] = await pool.query(
        `INSERT INTO \`${table}\` (${cols}) VALUES (${marks})`,
        entries.map(([, v]) => v)
      );
      const [rows] = await pool.query(`SELECT * FROM \`${table}\` WHERE \`${idColumn}\` = ?`, [result.insertId]);
      res.status(201).json(rows[0]);
    } catch (err) {
      console.error(`POST ${table} error:`, err.message);
      res.status(500).json({ error: 'Failed to save record' });
    }
  });

  router.put('/:id', async (req, res) => {
    try {
      const entries = Object.entries(req.body).filter(([k, v]) => v !== undefined && k !== idColumn);
      if (!entries.length) return res.status(400).json({ error: 'Empty payload' });
      const sets = entries.map(([k]) => `\`${k}\` = ?`).join(', ');
      await pool.query(
        `UPDATE \`${table}\` SET ${sets} WHERE \`${idColumn}\` = ?`,
        [...entries.map(([, v]) => v), req.params.id]
      );
      const [rows] = await pool.query(`SELECT * FROM \`${table}\` WHERE \`${idColumn}\` = ?`, [req.params.id]);
      res.json(rows[0]);
    } catch (err) {
      console.error(`PUT ${table} error:`, err.message);
      res.status(500).json({ error: 'Failed to update record' });
    }
  });

  router.delete('/:id', async (req, res) => {
    try {
      await pool.query(`DELETE FROM \`${table}\` WHERE \`${idColumn}\` = ?`, [req.params.id]);
      res.json({ ok: true });
    } catch (err) {
      console.error(`DELETE ${table} error:`, err.message);
      res.status(500).json({ error: 'Failed to delete record' });
    }
  });

  return router;
}

export default crudRouter;
