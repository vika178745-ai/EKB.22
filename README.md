# EKB.RP Forum — Netlify-only edition

This version uses only Netlify hosting, Netlify Functions, and Netlify Blobs. No Supabase, Firebase, VPS, or separate database is required. Persistent forum data and uploaded attachments are stored in Netlify Blobs.

## Features
- Nickname + password registration and login (bcrypt hashes; JWT session)
- First admin nickname configured via `ADMIN_NICK`
- Sections, topics, replies, search, topic status, pin/close and moderation
- Applications and admin review
- User list, profile edits, admin role management and audit log
- Attachments stored in Netlify Blobs; images/video/pdf/zip/txt up to 4 MB per file
- Netlify Function API at `/api/*`; public attachments at `/files/:id`

## Deploy (Netlify only)
1. Upload this project to GitHub or deploy the folder through Netlify's supported deploy flow.
2. In Netlify Site configuration → Environment variables set:
   - `JWT_SECRET`: generate a long random secret, e.g. `openssl rand -hex 32`
   - `ADMIN_NICK`: your chosen admin nickname (case-insensitive)
   - Optional `ENABLE_WEBHOOK_LOGS=false`; leave webhook URL blank unless a newly rotated webhook is intentionally configured.
3. Deploy/redeploy. Netlify Functions and Blobs are available automatically on a deployed site; Blobs persist server-side.
4. Open the site and register the exact `ADMIN_NICK` first. That first account is assigned admin role. Do not share that nickname or password.

## Local testing
Install Node.js 18+ then run:
```sh
npm install
npm run dev
```
Netlify CLI local mode may not provide production Netlify Blobs persistence unless local development context is configured. Test persistence after deploying to Netlify.

## Storage notes / limitations
- File size limit: 4 MB each. Files are uploaded to the API as base64 and stored in Netlify Blobs (kept below the serverless request payload limit).
- Blob data is persistent across deployments; it is not browser localStorage.
- This project stores entity records in individual blob keys and maintains index keys. Netlify Blobs is not a relational database: no SQL transactions or foreign-key constraints, and concurrent writes to indexes may conflict during high traffic. Suitable as an initial community forum / small-medium launch; if traffic grows substantially, migrate to a database service.
- Do not use the exposed webhook URL from the previous prompt; rotate it in Discord. Keep webhook logging disabled until a fresh URL is configured.
- JWT_SECRET must be kept secret. Do not put secrets in frontend files or commit them to GitHub.
- The first admin must register with the configured `ADMIN_NICK`; protect that account and use admin tools to assign moderator roles.
