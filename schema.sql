-- Attendly database schema for Cloudflare D1
-- Run this once against your D1 database before first deploy.

CREATE TABLE IF NOT EXISTS app_data (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  data TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
  token TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  expires_at INTEGER NOT NULL
);

-- Seed default data only if the table is empty.
-- Default admin login: admin / Admin123!
-- Default parent logins: maria.santos / Parent123!  and  jose.reyes / Family456!
-- Password hashes below are SHA-256 hex digests of those passwords.
INSERT INTO app_data (id, data)
SELECT 1, '{
  "sections": ["Rizal","Mabini","Bonifacio","Luna","Jacinto"],
  "users": [
    {"id":"u-admin","username":"admin","name":"School Administrator","role":"admin","passwordHash":"3eb3fe66b31e3b4d10fa70b5cad49c7112294af6ae4e476a1c405155d45aa121"},
    {"id":"u-santos","username":"maria.santos","name":"Maria Santos","role":"parent","studentId":"s-001","passwordHash":"39f6b9f8ae1628822e0f8885128c8c9e41c6cfc9757e0ed6742f3a95747366ef"},
    {"id":"u-reyes","username":"jose.reyes","name":"Jose Reyes","role":"parent","studentId":"s-002","passwordHash":"056cbaeb78bf160d734a0cf2629a97a9c43bc2b9348407d258a15bee462f1508"}
  ],
  "students": [
    {"id":"s-001","name":"Sofia Santos","grade":"Grade 5","section":"Rizal","parentName":"Maria Santos","parentUserId":"u-santos"},
    {"id":"s-002","name":"Gabriel Reyes","grade":"Grade 3","section":"Mabini","parentName":"Jose Reyes","parentUserId":"u-reyes"}
  ],
  "attendance": {"s-001": {}, "s-002": {}}
}'
WHERE NOT EXISTS (SELECT 1 FROM app_data WHERE id = 1);
