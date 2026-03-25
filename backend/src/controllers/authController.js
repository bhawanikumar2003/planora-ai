import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';

import { env } from '../config/env.js';
import { User } from '../models/User.js';
import { uniqueCode } from '../utils/codes.js';
import { signAccessToken, signRefreshToken } from '../utils/tokens.js';

function tokenResponse(user) {
  return {
    user: {
      id: user.id,
      role: user.role,
      name: user.name,
      email: user.email,
      phone: user.phone,
      state: user.state,
      district: user.district,
      uniqueCode: user.uniqueCode,
      profileImage: user.profileImage || ''
    },
    accessToken: signAccessToken({ sub: user.id, role: user.role, email: user.email }),
    refreshToken: signRefreshToken({ sub: user.id, role: user.role })
  };
}

export async function signup(req, res, next) {
  try {
    const { role, name, email, phone, password, state, district } = req.validatedBody;
    const existing = await User.findOne({ email: email.toLowerCase(), role });
    if (existing) {
      return res.status(409).json({ message: 'User already exists' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const user = await User.create({
      role,
      name,
      email,
      phone,
      passwordHash,
      state,
      district,
      uniqueCode: uniqueCode(role === 'organizer' ? 'ORGUSR' : 'USR')
    });

    return res.status(201).json(tokenResponse(user));
  } catch (error) {
    return next(error);
  }
}

export async function login(req, res, next) {
  try {
    const { role, email, password } = req.validatedBody;
    const user = await User.findOne({ email: email.toLowerCase(), role });
    if (!user || !user.passwordHash || user.isBlocked) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    const isMatch = await bcrypt.compare(password, user.passwordHash);
    if (!isMatch) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    return res.json(tokenResponse(user));
  } catch (error) {
    return next(error);
  }
}

export async function ownerLogin(req, res) {
  const { passcode } = req.validatedBody;
  if (passcode !== env.ownerPasscode) {
    return res.status(401).json({ message: 'Invalid owner passcode' });
  }

  return res.json({
    user: {
      id: 'owner-root',
      role: 'owner',
      name: 'Platform Owner',
      email: 'owner@planora.app',
      phone: '9999999999',
      state: 'System',
      district: 'Control',
      uniqueCode: 'OWN-0001',
      profileImage: ''
    },
    accessToken: signAccessToken({ sub: 'owner-root', role: 'owner', email: 'owner@planora.app' }),
    refreshToken: signRefreshToken({ sub: 'owner-root', role: 'owner' })
  });
}

export function refreshToken(req, res) {
  const { refreshToken } = req.body || {};
  if (!refreshToken) {
    return res.status(400).json({ message: 'Missing refresh token' });
  }

  try {
    const payload = jwt.verify(refreshToken, env.refreshSecret);
    return res.json({
      accessToken: signAccessToken({ sub: payload.sub, role: payload.role, email: payload.email })
    });
  } catch {
    return res.status(401).json({ message: 'Invalid refresh token' });
  }
}
