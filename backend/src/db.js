import mysql from 'mysql2/promise';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

export const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'hospital',
  password: process.env.DB_PASSWORD || 'hospital123',
  database: process.env.DB_NAME || 'hospital_db',
  waitForConnections: true,
  connectionLimit: 10,
  dateStrings: true,
});

export async function ensureSchema() {
  const [rows] = await pool.query(
    `SELECT COUNT(*) AS c FROM information_schema.tables WHERE table_schema = ?`,
    [process.env.DB_NAME || 'hospital_db']
  );
  if (rows[0].c > 0) return;

  const dir = path.join(__dirname, '..', 'schema');
  for (const file of ['01_core_tables.sql', '02_extended_tables.sql', '03_seed_data.sql']) {
    const sql = fs.readFileSync(path.join(dir, file), 'utf8');
    for (const stmt of sql.split(/;\s*\n/)) {
      const cleaned = stmt
        .split('\n')
        .filter((line) => !line.trim().startsWith('--'))
        .join('\n')
        .trim();
      if (cleaned) await pool.query(cleaned);
    }
  }
  console.log('[db] schema created and seeded');
}
