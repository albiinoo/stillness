import { initDatabase } from './db/database.js';
import { createApp } from './app.js';

const PORT = Number(process.env.PORT || 3000);
const DB_PATH = process.env.DB_PATH || undefined;

const db = initDatabase(DB_PATH);
const app = createApp(db);

app.listen(PORT, () => {
  console.log(`[stillness-backend] listening on http://localhost:${PORT}`);
});
