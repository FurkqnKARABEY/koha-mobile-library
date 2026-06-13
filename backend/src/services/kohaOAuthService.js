let cachedToken = null;

function requiredEnv(name) {
  const value = String(process.env[name] ?? '').trim();
  if (!value || value.toLowerCase() === 'change_me') {
    throw new Error(`${name} is not configured`);
  }
  return value;
}

function tokenStillValid() {
  if (!cachedToken) return false;
  return Date.now() < cachedToken.expiresAt - 30_000;
}

export function clearCachedKohaTokenForTests() {
  cachedToken = null;
}

export async function getKohaAccessToken() {
  if (tokenStillValid()) {
    return cachedToken.accessToken;
  }

  const baseUrl = requiredEnv('KOHA_BASE_URL').replace(/\/+$/, '');
  const clientId = requiredEnv('KOHA_CLIENT_ID');
  const clientSecret = requiredEnv('KOHA_CLIENT_SECRET');
  const tokenUrl = process.env.KOHA_TOKEN_URL ?? `${baseUrl}/oauth/token`;

  const response = await fetch(tokenUrl, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
      Accept: 'application/json'
    },
    body: new URLSearchParams({
      grant_type: 'client_credentials',
      client_id: clientId,
      client_secret: clientSecret
    })
  });

  if (!response.ok) {
    throw new Error('Koha OAuth token request failed');
  }

  const payload = await response.json();
  const accessToken = String(payload.access_token ?? '');
  const expiresIn = Number(payload.expires_in ?? 3600);

  if (!accessToken) {
    throw new Error('Koha OAuth token response was invalid');
  }

  cachedToken = {
    accessToken,
    expiresAt: Date.now() + expiresIn * 1000
  };

  return accessToken;
}
