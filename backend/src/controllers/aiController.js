import { GoogleGenerativeAI } from '@google/generative-ai';

import { env } from '../config/env.js';

const genAI = env.geminiApiKey
  ? new GoogleGenerativeAI(env.geminiApiKey)
  : null;

function buildPrompt(messages = []) {
  const history = messages
    .map((item) => `${item.role === 'assistant' ? 'AI' : 'User'}: ${item.content}`)
    .join('\n');

  return [
    'You are Planora AI, a warm human-like assistant.',
    'Reply naturally in Hinglish unless the user asks otherwise.',
    'Do not repeat the same generic line again and again.',
    'Use the whole conversation context, not just the last line.',
    'If the user is stressed, comfort them first and then help.',
    'If the user is chatting casually, reply casually.',
    'If the user asks for study, event planning, calculations, or general help, answer directly and clearly.',
    'Conversation:',
    history,
    'Now answer the latest user message naturally.',
  ].join('\n\n');
}

export async function chat(req, res) {
  try {
    if (!genAI) {
      return res.status(503).json({
        message: 'GEMINI_API_KEY missing hai. Backend .env me Gemini key set karo.',
      });
    }

    const { messages = [] } = req.body;
    const lastMessage = messages[messages.length - 1]?.content?.trim() || '';

    if (!lastMessage) {
      return res.status(400).json({
        message: 'Message empty hai.',
      });
    }

    const model = genAI.getGenerativeModel({
      model: env.geminiModel,
    });

    const prompt = buildPrompt(messages);
    const result = await model.generateContent(prompt);
    const response = await result.response;
    const text = response.text().trim();

    return res.json({
      message: text.isEmpty
          ? 'Main yahi hoon. Thoda aur clearly batao, main better help kar dungi.'
          : text,
    });
  } catch (error) {
    console.error('AI ERROR', error);
    return res.status(500).json({
      message: error.message || 'Gemini request fail hui.',
    });
  }
}
