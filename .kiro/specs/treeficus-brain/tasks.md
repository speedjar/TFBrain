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

## Suggested next tasks
- [ ] 15. Participant list and attendance per session
- [ ] 16. Feedback form templates and score trends per program
- [ ] 17. Invoice print layout (reuse the `proposalDoc` approach)
- [ ] 18. Follow-up date on proposals
- [ ] 19. Roadmap items linked to tasks or programs, with a "this week" digest
- [ ] 20. Per-record "last touched" and stale-lead alerts
- [ ] 21. Optional conflict prompt when folder and browser data differ
