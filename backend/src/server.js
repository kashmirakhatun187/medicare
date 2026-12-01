import express from 'express';
import cors from 'cors';
import authRoutes from './routes/auth.js';
import moduleRoutes from './routes/modules.js';
import { ensureSchema, pool } from './db.js';

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json({ limit: '2mb' }));

app.get('/api/health', async (_req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ status: 'ok', database: 'connected' });
  } catch {
    res.status(500).json({ status: 'ok', database: 'disconnected' });
  }
});

app.use('/api/auth', authRoutes);
app.use('/api', moduleRoutes);

app.use((err, _req, res, _next) => {
  console.error('unhandled error:', err.message);
  res.status(500).json({ error: 'Something went wrong. Please try again.' });
});

await ensureSchema();
app.listen(PORT, () => console.log(`API server running on http://localhost:${PORT}`));
