import booksData from '../data/books.json' with { type: 'json' };
import loansData from '../data/loans.json' with { type: 'json' };
import notificationsData from '../data/notifications.json' with { type: 'json' };

const DEFAULT_KOHA_OPAC_BASE_URL = 'http://127.0.0.1:8080';

// Prototype/fallback adapter: the MVP uses Koha OPAC HTML pages for public
// catalog search when REST biblios are unavailable or not authorized yet.

function isMockMode() {
  return String(process.env.USE_MOCK_DATA ?? 'true').toLowerCase() === 'true';
}

function isPlaceholder(value) {
  const v = String(value ?? '').trim();
  if (!v) return true;
  return v.toLowerCase() === 'change_me';
}

function kohaConfigured() {
  if (isMockMode()) return false;
  return !isPlaceholder(getKohaOpacBaseUrl());
}

function getKohaOpacBaseUrl() {
  return String(process.env.KOHA_OPAC_BASE_URL ?? DEFAULT_KOHA_OPAC_BASE_URL).replace(/\/+$/, '');
}

function getKohaHeaders() {
  const hostHeader = String(process.env.KOHA_OPAC_HOST_HEADER ?? '').trim();
  const headers = {
    Accept: 'text/html,application/xhtml+xml'
  };

  if (hostHeader) {
    headers.Host = hostHeader;
  }

  return headers;
}

function getBooksIndex() {
  return Array.isArray(booksData) ? booksData : [];
}

function getBookByIdSync(id) {
  const books = getBooksIndex();
  return books.find((b) => String(b.id) === String(id)) ?? null;
}

function buildKohaUrl(path) {
  return new URL(path, `${getKohaOpacBaseUrl()}/`);
}

function decodeHtml(value) {
  return String(value ?? '')
    .replace(/&nbsp;/gi, ' ')
    .replace(/&amp;/gi, '&')
    .replace(/&quot;/gi, '"')
    .replace(/&#39;/gi, "'")
    .replace(/&apos;/gi, "'")
    .replace(/&lt;/gi, '<')
    .replace(/&gt;/gi, '>')
    .replace(/&#(\d+);/g, (_match, code) => String.fromCharCode(Number(code)))
    .replace(/&#x([0-9a-f]+);/gi, (_match, code) => String.fromCharCode(parseInt(code, 16)));
}

function cleanText(value) {
  return decodeHtml(value)
    .replace(/<script[\s\S]*?<\/script>/gi, ' ')
    .replace(/<style[\s\S]*?<\/style>/gi, ' ')
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

function firstMatch(html, patterns) {
  for (const pattern of patterns) {
    const match = html.match(pattern);
    if (match?.[1]) {
      const text = cleanText(match[1]);
      if (text) return text;
    }
  }

  return '';
}

function extractBiblionumber(value) {
  const match = String(value ?? '').match(/biblionumber=(\d+)/i);
  return match?.[1] ?? null;
}

function getDetailUrl(id) {
  return `${getKohaOpacBaseUrl()}/cgi-bin/koha/opac-detail.pl?biblionumber=${encodeURIComponent(id)}`;
}

function safeKohaRecord(id, overrides = {}) {
  const biblionumber = String(id);
  return {
    id: biblionumber,
    biblionumber,
    title: 'Koha catalog record',
    author: '',
    isbn: '',
    detailUrl: getDetailUrl(biblionumber),
    availabilityStatus: 'Unknown',
    status: 'Unknown',
    ...overrides
  };
}

async function fetchKohaPage(url, options = {}) {
  const response = await fetch(url, {
    redirect: options.redirect ?? 'follow',
    headers: getKohaHeaders()
  });

  return response;
}

function parseDetailPage(html, id) {
  const title =
    firstMatch(html, [
      /<h1[^>]*class=["'][^"']*(?<![\w-])title(?![\w-])[^"']*["'][^>]*>([\s\S]*?)<\/h1>/i,
      /<span[^>]*class=["'][^"']*biblio-title[^"']*["'][^>]*>([\s\S]*?)<\/span>/i,
      /<title[^>]*>([\s\S]*?)<\/title>/i
    ])
      .replace(/^Details for\s+/i, '')
      .replace(/\s*\/\s*Koha online catalog\s*$/i, '')
      .replace(/\s*›\s*Koha online catalog\s*$/i, '')
      .replace(/\s*\|\s*Koha online catalog\s*$/i, '')
      .trim() || 'Koha catalog record';

  const author = firstMatch(html, [
    /property=["']author["'][^>]*>[\s\S]*?property=["']name["'][^>]*>([\s\S]*?)<\/span>/i,
    /<a[^>]*href=["'][^"']*au:[^"']*["'][^>]*>([\s\S]*?)<\/a>/i,
    /rft\.au=([^"&]+)/i
  ]);

  const isbn = firstMatch(html, [
    /property=["']isbn["'][^>]*>([\s\S]*?)<\/span>/i,
    /<span[^>]*class=["'][^"']*isbn[^"']*["'][^>]*>([\s\S]*?)<\/span>/i,
    /ISBN:\s*<\/span>\s*([^<]+)/i,
    /rft\.isbn=([^"&]+)/i,
    /ISBN[^0-9X]*(97[89][0-9X\-\s]{10,})/i
  ]).replace(/^ISBN:\s*/i, '');

  const availability =
    firstMatch(html, [
      /<span[^>]*class=["'][^"']*item-status[^"']*["'][^>]*>([\s\S]*?)<\/span>/i,
      /<span[^>]*class=["'][^"']*available[^"']*["'][^>]*>([\s\S]*?)<\/span>/i,
      /<span[^>]*class=["'][^"']*notforloan[^"']*["'][^>]*>([\s\S]*?)<\/span>/i,
      /<td[^>]*class=["'][^"']*status[^"']*["'][^>]*>([\s\S]*?)<\/td>/i,
      /<div[^>]*id=["']availability_facet["'][^>]*>([\s\S]*?)<\/div>/i
    ]) || 'Unknown';

  return safeKohaRecord(id, {
    title,
    author,
    isbn,
    availabilityStatus: availability,
    status: availability
  });
}

function extractDetailIdsFromSearch(html) {
  const ids = new Set();
  const detailLinkPattern = /opac-detail\.pl\?biblionumber=(\d+)/gi;
  let match = detailLinkPattern.exec(html);

  while (match) {
    ids.add(match[1]);
    match = detailLinkPattern.exec(html);
  }

  return [...ids];
}

async function fetchKohaBookById(id) {
  const biblionumber = String(id ?? '').trim();
  if (!biblionumber) return null;

  const detailUrl = buildKohaUrl(`/cgi-bin/koha/opac-detail.pl?biblionumber=${encodeURIComponent(biblionumber)}`);
  const response = await fetchKohaPage(detailUrl);

  if (!response.ok) {
    return safeKohaRecord(biblionumber);
  }

  const html = await response.text();
  try {
    return parseDetailPage(html, biblionumber);
  } catch (_err) {
    return safeKohaRecord(biblionumber);
  }
}

async function searchKohaOpac(query) {
  const q = String(query ?? '').trim();
  if (!q) return [];

  const searchUrl = buildKohaUrl('/cgi-bin/koha/opac-search.pl');
  searchUrl.searchParams.set('q', q);

  const response = await fetchKohaPage(searchUrl, { redirect: 'manual' });
  const location = response.headers.get('location');
  const redirectedId = extractBiblionumber(location);

  if (redirectedId) {
    return [await fetchKohaBookById(redirectedId)];
  }

  const html = await response.text();
  const ids = extractDetailIdsFromSearch(html);

  if (!ids.length) {
    const finalId = extractBiblionumber(response.url);
    return finalId ? [await fetchKohaBookById(finalId)] : [];
  }

  const records = await Promise.all(ids.slice(0, 10).map((id) => fetchKohaBookById(id)));
  return records.filter(Boolean);
}

export async function getHealth() {
  const mode = isMockMode() ? 'mock' : 'koha';

  if (isMockMode()) {
    return {
      status: 'ok',
      service: 'koha-mobile-backend',
      mode,
      kohaConfigured: false
    };
  }

  return {
    status: 'ok',
    service: 'koha-mobile-backend',
    mode,
    kohaConfigured: kohaConfigured()
  };
}

export async function getBooks() {
  if (isMockMode()) return getBooksIndex();

  return [];
}

export async function searchBooks(query) {
  const q = String(query ?? '').trim().toLowerCase();

  if (isMockMode()) {
    if (!q) return getBooksIndex();
    return getBooksIndex().filter((b) => {
      return (
        String(b.title).toLowerCase().includes(q) ||
        String(b.author).toLowerCase().includes(q) ||
        String(b.isbn).toLowerCase().includes(q)
      );
    });
  }

  return searchKohaOpac(query);
}

export async function getBookById(id) {
  if (isMockMode()) {
    const book = getBookByIdSync(id);
    if (!book) return null;
    return book;
  }

  return fetchKohaBookById(id);
}

export async function getLoansForDemoUser() {
  if (isMockMode()) {
    const loans = Array.isArray(loansData) ? loansData : [];
    return loans.map((loan) => {
      const book = getBookByIdSync(loan.bookId);
      return {
        id: loan.id,
        book,
        borrowedAt: loan.borrowedAt,
        dueAt: loan.dueAt
      };
    });
  }

  // TODO(koha): map patron loans/checkouts from Koha REST API.
  // - authenticate as a patron (or via backend auth context)
  // - fetch current checkouts
  throw new Error('Koha mode not implemented: getLoansForDemoUser()');
}

export async function getNotificationsForDemoUser() {
  if (isMockMode()) {
    return Array.isArray(notificationsData) ? notificationsData : [];
  }

  // TODO(koha): map Koha notices/holds/overdue reminders to our notifications.
  throw new Error('Koha mode not implemented: getNotificationsForDemoUser()');
}

export async function reserveBook(bookId) {
  if (isMockMode()) {
    return {
      success: true,
      message:
        'Reservation request accepted in mock mode. Real reservation will be handled by Koha API later.',
      bookId: String(bookId)
    };
  }

  // TODO(koha): implement reservation/hold placement.
  // - identify patron
  // - map our bookId to Koha biblio/item identifiers
  // - call Koha holds endpoint
  const err = new Error('Koha reservation mapping pending');
  err.code = 'KOHA_NOT_IMPLEMENTED';
  throw err;
}
