# Authentication and token storage (separated API and frontend)

Use this guide when implementing or reviewing browser SPA authentication against a separate backend API. Follow the target repository's existing auth conventions, cookie names, and route prefixes; do not assume a fixed cookie or storage key name across projects.

## Store access tokens in memory only

- **Keep the access token strictly in JavaScript memory.** Hold the short-lived access token in module state, an auth store, or React/Vue state — never in `localStorage`, `sessionStorage`, or JS-readable cookies. When migrating away from web-storage tokens, clear legacy storage keys rather than keeping a fallback read.
- **Send access tokens via the `Authorization: Bearer` header.** Attach the in-memory token in the HTTP client's request interceptor. Do not pass access tokens in URL query strings for regular API calls or file exports/downloads; allow query-string tokens only when required by transports that cannot attach custom headers (such as browser WebSocket handshakes) and restrict that allowance to those specific routes.
- **Store only a non-sensitive session hint if needed for reload.** If the frontend wants to skip a silent refresh call for anonymous visitors on page reload, store only a project-named boolean hint (never a token or credential) and clear it on logout or refresh failure.
- **Bind access tokens to token purpose and session state when revocation matters.** Include an explicit token-use claim (for example `token_use=access`) and reject non-access tokens (such as password-reset tokens) on API endpoints. When immediate revocation on logout, password change, or single-session enforcement is required, include a session ID claim (`sid`) and validate it against server-side session state.

## Store refresh tokens in an `HttpOnly` cookie and hash them in the database

- **Deliver refresh tokens only through an `HttpOnly` cookie.** Never return raw refresh tokens in JSON login or refresh responses for browser SPAs.
- **Use a project-specific cookie name.** Name the refresh cookie according to the target project's naming convention or configuration (for example, `<project>_refresh` or a configured auth cookie name) rather than hardcoding a single default name across unrelated repositories.
- **Apply restrictive cookie attributes:**
  - `HttpOnly`: always `true` so client-side scripts cannot read the token.
  - `Secure`: `true` over HTTPS, including behind a trusted TLS-terminating reverse proxy (`X-Forwarded-Proto: https`).
  - `Path`: scope to the auth route prefix (for example `/api/auth`) so the browser sends the refresh cookie only to refresh and logout endpoints, not on every API request.
  - Expiration: align with the project's remember-me policy (persistent expiry when remember-me is enabled, session cookie otherwise), while always enforcing the authoritative expiry timestamp on the server.
- **Store only a hash of the refresh token in the database.** Hash the raw refresh token (for example with SHA-256) before saving or looking it up so a database leak does not expose usable tokens.

## Rotate tokens atomically and coordinate concurrent refreshes

- **Rotate refresh tokens inside one database transaction.** On each refresh request, verify the account and session are still active, atomically revoke the presented token hash, and persist the replacement hashed token. On logout or password change, revoke the entire session and all active refresh tokens atomically and clear the refresh cookie.
- **Deduplicate in-tab refreshes and sync across tabs.** On the frontend, share one in-flight refresh promise (`single-flight`) so simultaneous `401` responses trigger only one refresh call and retry each failed request once with the new access token. Broadcast refreshed tokens and session-cleared events across tabs (for example via `BroadcastChannel` using a project-specific channel name).
- **Avoid logging out a tab that loses a concurrent rotation race.** When two tabs refresh at the same time, distinguish a token rotated moments earlier from an expired or revoked session (for example returning `401` with a distinct concurrent-rotation code without deleting the browser's newly written cookie), allowing the losing tab to adopt the winning tab's broadcast token or retry once with the updated cookie.
- **Never trigger refresh loops.** Exclude login, refresh, logout, and password-reset endpoints from automatic `401` refresh interception, never refresh on `403` authorization errors, and limit automatic retries to once per request.

## Align separated API and frontend origins, CORS, and `SameSite`

- **Require explicit CORS origins when credentials are enabled.** Send `withCredentials: true` (or `credentials: 'include'`) from the frontend HTTP client for auth/refresh calls. Configure backend CORS with `AllowCredentials` and an explicit allowlist loaded from environment configuration (such as `CORS_ALLOWED_ORIGINS`); reject wildcard origins (`*`) outside local development.
- **Prefer same-origin or same-site routing with `SameSite=Lax`.** Route frontend requests to the API under the same site (via dev server proxy locally and reverse proxy in production) so `SameSite=Lax` works reliably while defending against cross-site request forgery.
- **Handle true cross-site deployments explicitly.** If the frontend and API must run on different registrable sites without a shared reverse proxy, browsers will not send `SameSite=Lax` cookies on cross-site `POST` requests. Only in that topology, set `SameSite=None; Secure` over HTTPS and enforce `Origin` validation and CSRF defenses on cookie-authenticated auth endpoints.

## Verify changes

- **Inspect browser storage and payloads.** Confirm no access token or refresh token is stored in `localStorage`, `sessionStorage`, or `document.cookie`, and that login/refresh JSON payloads do not expose the raw refresh token.
- **Inspect cookie and CORS headers.** Check `Set-Cookie` on login, refresh, and logout for `HttpOnly`, `Secure` (under HTTPS), scoped `Path`, and `SameSite` matching the deployment topology, and verify CORS returns explicit origins with credentials enabled.
- **Test session lifecycle and concurrency.** Verify page reload restores the session with at most one refresh call, parallel `401` requests share a single refresh, concurrent multi-tab refresh preserves the session, and logout or password reset immediately rejects previously issued access and refresh tokens.
