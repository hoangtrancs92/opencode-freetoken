import { DatabaseSync } from 'node:sqlite';
import path from 'node:path';

const dbPath = path.resolve(import.meta.dirname, '../.tools/data/nova.db');
const db = new DatabaseSync(dbPath, { readOnly: true });
try {
  if (process.argv.includes('--ready')) {
    const state = db.prepare("SELECT value FROM settings WHERE key = 'keyless_defaults'").get();
    const keys = db.prepare('SELECT COUNT(*) AS count FROM api_keys WHERE enabled = 1').get();
    if (state?.value === 'pending' && keys.count === 0) process.exitCode = 2;
  } else {
    const row = db.prepare("SELECT value FROM settings WHERE key = 'unified_api_key'").get();
    if (!row?.value) throw new Error('Local API key not initialized.');
    process.stdout.write(row.value);
  }
} finally { db.close(); }
