import cors from 'cors';
import express from 'express';

import { env } from './config/env.js';
import router from './routes/index.js';

export function createApp() {
  const app = express();

  // 🔥 CORS fix (development ke liye open)
  app.use(
    cors({
      origin: '*',
      credentials: true,
    })
  );

  // 🧾 Body parsers
  app.use(express.json({ limit: '5mb' }));
  app.use(express.urlencoded({ extended: true }));

  // 📡 Routes
  app.use('/api', router);

  // ❌ 404 handler
  app.use((req, res) => {
    res.status(404).json({ message: 'Route not found' });
  });

  // 💥 Error handler
  app.use((error, req, res, next) => {
    console.error(error);
    res.status(500).json({
      message: error.message || 'Internal server error',
    });
  });

  return app;
}