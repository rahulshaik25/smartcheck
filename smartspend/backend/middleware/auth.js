const admin = require('firebase-admin');
const dotenv = require('dotenv');

dotenv.config();

if (process.env.FIREBASE_PROJECT_ID && !admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert({
      projectId: process.env.FIREBASE_PROJECT_ID,
      clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
      privateKey: (process.env.FIREBASE_PRIVATE_KEY || '').replace(/\\n/g, '\n'),
    }),
  });
}

async function requireAuth(req, res, next) {
  try {
    const authHeader = req.headers.authorization || '';
    const userIdHeader = req.headers['x-user-id'];

    if (authHeader.startsWith('Bearer ')) {
      const token = authHeader.split(' ')[1];

      if (!admin.apps.length) {
        return res.status(401).json({ success: false, message: 'Firebase is not configured for this environment.' });
      }

      const decodedToken = await admin.auth().verifyIdToken(token);
      req.user = { uid: decodedToken.uid, email: decodedToken.email || null };
      return next();
    }

    if (userIdHeader) {
      req.user = { uid: String(userIdHeader), email: 'local-dev@example.com' };
      return next();
    }

    return res.status(401).json({ success: false, message: 'Unauthenticated' });
  } catch (error) {
    return res.status(401).json({ success: false, message: 'Invalid or expired token' });
  }
}

module.exports = { requireAuth };
