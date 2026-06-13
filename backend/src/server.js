import express from 'express';
import dotenv from 'dotenv';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import {
  getBookById,
  getBooks,
  getHealth,
  getLoansForDemoUser,
  getNotificationsForDemoUser,
  reserveBook,
  searchBooks
} from './services/kohaService.js';

dotenv.config();

export const app = express();

const allowedOrigins = String(
  process.env.CORS_ALLOWED_ORIGINS ?? 'http://localhost:3000,http://127.0.0.1:3000'
)
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

function sendError(res, status, code, message) {
  return res.status(status).json({
    error: {
      code,
      message
    }
  });
}

app.disable('x-powered-by');
app.use(helmet());
app.use(
  cors({
    origin(origin, callback) {
      if (!origin || allowedOrigins.includes(origin)) {
        return callback(null, true);
      }
      return callback(new Error('CORS origin not allowed'));
    }
  })
);
app.use(
  rateLimit({
    windowMs: 60 * 1000,
    limit: Number(process.env.RATE_LIMIT_PER_MINUTE ?? 120),
    standardHeaders: true,
    legacyHeaders: false,
    message: {
      error: {
        code: 'RATE_LIMITED',
        message: 'Too many requests. Please try again later.'
      }
    }
  })
);
app.use(express.json({ limit: '100kb' }));

app.get('/api/health', (_req, res) => {
  getHealth()
    .then((payload) => res.json(payload))
    .catch(() => sendError(res, 500, 'INTERNAL_ERROR', 'Health check failed'));
});

app.get('/api/books', (req, res) => {
  const q = String(req.query.q ?? '').trim();
  const loader = q ? searchBooks(q) : getBooks();

  loader
    .then((books) => res.json(books))
    .catch(() => sendError(res, 500, 'BOOK_SEARCH_FAILED', 'Book search failed'));
});

app.get('/api/books/search', (req, res) => {
  const q = String(req.query.q ?? '');
  searchBooks(q)
    .then((books) => res.json(books))
    .catch(() => sendError(res, 500, 'BOOK_SEARCH_FAILED', 'Book search failed'));
});

app.get('/api/books/:id', (req, res) => {
  const id = String(req.params.id);
  getBookById(id)
    .then((book) => {
      if (!book) return sendError(res, 404, 'BOOK_NOT_FOUND', 'Book not found');
      return res.json(book);
    })
    .catch(() => sendError(res, 500, 'BOOK_DETAIL_FAILED', 'Book detail failed'));
});

app.get('/api/me/loans', (_req, res) => {
  getLoansForDemoUser()
    .then((loans) => res.json(loans))
    .catch(() =>
      sendError(
        res,
        501,
        'PROTOTYPE_ENDPOINT',
        'Loans are provided only by the prototype/mock service in this MVP.'
      )
    );
});

app.get('/api/me/notifications', (_req, res) => {
  getNotificationsForDemoUser()
    .then((items) => res.json(items))
    .catch(() =>
      sendError(
        res,
        501,
        'PROTOTYPE_ENDPOINT',
        'Notifications are provided only by the prototype/mock service in this MVP.'
      )
    );
});

app.post('/api/books/:id/reserve', (req, res) => {
  const id = String(req.params.id);
  reserveBook(id)
    .then((payload) => res.json(payload))
    .catch((err) => {
      if (err?.code === 'KOHA_NOT_IMPLEMENTED') {
        return sendError(
          res,
          501,
          'PROTOTYPE_ENDPOINT',
          'Reservation is display-only in this prototype and does not create a Koha hold.'
        );
      }
      return sendError(res, 500, 'RESERVATION_FAILED', 'Reservation failed');
    });
});

app.use((err, _req, res, _next) => {
  if (err?.type === 'entity.too.large') {
    return sendError(res, 413, 'PAYLOAD_TOO_LARGE', 'Request body is too large');
  }

  if (err?.message === 'CORS origin not allowed') {
    return sendError(res, 403, 'CORS_NOT_ALLOWED', 'CORS origin is not allowed');
  }

  return sendError(res, 500, 'INTERNAL_ERROR', 'Unexpected server error');
});

const port = Number(process.env.PORT ?? 3000);
export function startServer() {
  const server = app.listen(port, () => {
    console.log(`Koha mobile backend listening on port ${port}`);
  });

  server.on('error', (err) => {
    if (err?.code === 'EADDRINUSE') {
      console.error(`Port ${port} is already in use. Is the backend already running?`);
      process.exit(1);
    }
    console.error('Backend startup failed');
    process.exit(1);
  });

  return server;
}

if (process.env.NODE_ENV !== 'test') {
  startServer();
}
