import { createApp } from './app.js';
import { connectDatabase } from './config/db.js';
import { env } from './config/env.js';

async function start() {
  await connectDatabase(env.mongoUri);
  const app = createApp();
  app.listen(env.port, () => {
    console.log(`Planora backend listening on http://localhost:${env.port}`);
  });
}

start().catch((error) => {
  console.error('Backend boot failed', error);
  process.exit(1);
});
