import jwt from 'jsonwebtoken';

import { env } from '../config/env.js';

export function signAccessToken(payload) {
  return jwt.sign(payload, env.accessSecret, { expiresIn: env.accessExpires });
}

export function signRefreshToken(payload) {
  return jwt.sign(payload, env.refreshSecret, { expiresIn: env.refreshExpires });
}
