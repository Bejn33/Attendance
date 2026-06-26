# Attendly — Cloudflare Pages + D1 deployment

This fixes the original bug: data used to live only in your browser's
localStorage, so a parent account created on one device/browser didn't exist
on another. Now everything is stored in a shared Cloudflare D1 database, with
a small server-side API (Cloudflare Pages Functions) handling logins —
so any parent can sign in from any device.

## Files in this folder
- `index.html` — the site (now talks to `/api/...` instead of localStorage)
- `_headers` — security headers (unchanged)
- `functions/api/` — the backend API, one plain file per route (login.js,
  logout.js, state.js, password.js, attendance.js, students.js, sections.js,
  plus a shared `_shared.js` helper file)
- `schema.sql` — sets up the database and seed accounts

## One-time setup

### 1. Create the D1 database
In the Cloudflare dashboard: **Workers & Pages → D1 → Create database**
(name it e.g. `attendly-db`).

### 2. Run the schema
Open the new database → **Console** tab → paste the entire contents of
`schema.sql` from this folder → **Execute**.

This creates the tables and seeds three accounts:
- Admin: `admin` / `Admin123!`
- Parent: `maria.santos` / `Parent123!`
- Parent: `jose.reyes` / `Family456!`

**Change the admin password immediately after your first login** (use the
"Change password" link in the sidebar).

### 3. Upload the site to Pages
- **Workers & Pages → Create → Pages → Upload assets**
- Upload this whole folder's contents (`index.html`, `_headers`, `schema.sql`,
  `README.md`, and the `functions` folder) all together at the top level —
  don't wrap them in an extra parent folder.
- Give the project a name and deploy.
- After uploading, on the deployment details page click the **Functions**
  tab and confirm it lists `/api/login`, `/api/state`, etc. If it still shows
  the generic intro card instead of a list of routes, the functions folder
  didn't get picked up — try the upload again.

### 4. Bind the database to your Pages project
- Go to your Pages project → **Settings → Functions → D1 database bindings**
- Add a binding:
  - Variable name: `DB`  (must be exactly this — the code expects `env.DB`)
  - D1 database: select `attendly-db`
- Save, then go to **Deployments** and re-deploy the latest deployment (or
  trigger a new upload) so the binding takes effect.

### 5. Test it
Visit your `*.pages.dev` URL and log in as a parent from your phone and from
a computer — both should now work immediately, with no need to log in as
admin first.

## How accounts get added going forward
Log in as admin → **Students & accounts** → **Add student & account**. The
new parent login is saved to the shared database immediately and works from
any device right away.

## Notes
- Sessions are stored in the `sessions` table and last 7 days (cookie
  `attendly_session`, HttpOnly + Secure).
- Passwords are stored as SHA-256 hashes, matching the original app's scheme.
  This is fine for a low-stakes school attendance tool, but if you want
  stronger security later, a salted hash (e.g. PBKDF2/bcrypt) would be the
  next upgrade — let me know if you'd like that added.
