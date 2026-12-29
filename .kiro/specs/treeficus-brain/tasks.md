# Implementation Plan: Treeficus Brain

Status: all items below are implemented in `index.html`. Use this list as a map when extending the app, and as a checklist when rebuilding it.

- [x] 1. Core shell
  - [x] 1.1 Single-file layout, sidebar, hash router, light/dark theme, toast, modal host
  - [x] 1.2 `db` + localStorage `save()`, helpers (`uid`, date utils, `esc`, `money`)
- [x] 2. Schema-driven CRUD (`ENT`, `listView`, `edit`, `saveRec`, `del`, activity log)
- [x] 3. Leads: board, list, drag-drop, type icons, type filter, sources incl. "Personal Connect", convert to client
- [x] 4. Clients, Programs, Notes lists
- [x] 5. Sessions (+ create invoice), Invoices and Expenses, Finance KPIs and chart
- [x] 6. Tasks: repeat, linking to lead, client, proposal and session, linked-task box in editors, open-task counts
- [x] 7. Follow-ups view, sidebar due badge, browser notification
- [x] 8. Calendar month view, including ✅ done and ⚠️ overdue task markers
- [x] 8a. Task "Category" relabelled "Departments", with a new "Technology" option
- [x] 9. Proposal builder: form, auto-fill from program or lead, totals, printable preview, duplicate, create session
- [x] 10. Roadmap: Excel seed, timeline grid, board, focus panel, cell editor, item and group editors, fill helper, CSV
- [x] 11. Dashboard, global search, quick add
- [x] 12. Data folder: one JSON per collection, `_schema.json`, `meta.json`, auto-save, reconnect, newer-wins sync, tab-focus check
- [x] 12a. Help & FAQ page with about 20 seeded FAQs, stored in its own `faqs.json`, editable, searchable
- [x] 13. Backup tools: export and import JSON, leads CSV, erase all
- [x] 14. Verification: syntax check, headless smoke tests

## Cloud migration (Requirement 15)
- [x] C1. Database schema and security rules: `supabase/migrations/0001_init.sql`, syntax-checked with a PostgreSQL parser
- [x] C2. Account setup guide: `docs/SETUP-CLOUD.md`
- [ ] C3. Owner action: create the Supabase project, run the migration, add the allowed email, set up Google sign-in
- [x] C4. Storage adapter in `index.html`: Supabase client (vendored `vendor/supabase.js` v2.121.0), Google sign-in screen, allow-list check, load at sign-in, diff-and-upsert save, tab-focus refresh, sync badge and settings card. Tested against an in-memory fake of Supabase (14 checks). Not yet tested against the live project with a real Google login.
- [x] C5a. "Import from data folder" in Settings: reads the per-collection JSON files, shows counts, downloads a safety backup, replaces the data and syncs. Tested with the real local data against the fake Supabase.
- [ ] C5b. Owner action: run the import once after signing in, then verify counts in the app and in the Supabase Table Editor
- [ ] C6. PWA: manifest, icons from the Treeficus logo, service worker, mobile layout fixes
- [x] C7a. GitHub Pages workflow written (`.github/workflows/pages.yml`) and setup steps in `docs/SETUP-CLOUD.md` section C
- [ ] C7b. Owner actions: make the repo public, enable Pages (Source: GitHub Actions), add the `brain` CNAME in Hostinger, set the custom domain and Enforce HTTPS, add the Supabase and Google redirect entries
- [ ] C8. Backup export schedule and keep-alive ping
- [ ] C9. Attachments: private storage bucket, `attachments` table, upload and download UI, save proposal PDF to record

## Network Radar (Requirement 16)
- [x] N1. `network.html`: CSV import (robust parser, header detection, column aliases), local persistence, Forget data
- [x] N2. Scoring model: four logistic fit scores, overall score, tiers, confidence, "why" list, Method tab
- [x] N3. Overview statistics, Lead finder with filters and contact drawer, Accounts, Network map, shortlist CSV export, demo data
- [x] N4. Two-way links: sidebar link in `index.html`, back link in `network.html`
- [x] N5. Deploy config: `pages.yml` and `wrangler.jsonc` copy `network.html`; `.gitignore` excludes LinkedIn exports
- [x] N6a. Excel (.xlsx) import added: built-in zip and XML reader, sheet auto-selection, Excel date serials. Tested on the pilot workbook (100 rows, 100 dates)`n- [x] N6. Verified in Node with a stubbed DOM: demo data, all five tabs render, CSV with preamble, names-only CSV
- [ ] N7. Owner action: export the full `Connections.csv` from LinkedIn, load it, and review the top 30 leads against your own judgement
- [ ] N8. Tune weights after N7 (mark contacts Won or Not relevant, then adjust `W`, or fit the weights from outcomes)
- [ ] N9. Add "Import leads CSV" to Brain so the shortlist export loads straight into Leads
- [ ] N10. Optional enrichment helpers: paste-in title and company list, role keywords for other languages

## Suggested next tasks
- [ ] 15. Participant list and attendance per session
- [ ] 16. Feedback form templates and score trends per program
- [ ] 17. Invoice print layout (reuse the `proposalDoc` approach)
- [ ] 18. Follow-up date on proposals
- [ ] 19. Roadmap items linked to tasks or programs, with a "this week" digest
- [ ] 20. Per-record "last touched" and stale-lead alerts
- [ ] 21. Optional conflict prompt when folder and browser data differ
