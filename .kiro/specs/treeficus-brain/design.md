# Design: Treeficus Brain

## 1. Overview
A vanilla HTML/CSS/JS single-page app in one file (`index.html`, about 700 lines). No framework, no dependencies. Rendering is string-template based: `render()` reads the URL hash, calls a view function that returns an HTML string, and assigns it to `#view`. Modals are HTML strings placed in `#modal`. Handlers are inline `onclick` attributes calling global functions.

```
index.html
├─ <style>   theme variables (light/dark), layout, kanban, calendar, roadmap grid
├─ <aside>   sidebar nav + data-folder status badge
├─ <main>    top bar (title, global search, quick add) + #view
├─ #modal    all dialogs
└─ <script>
   ├─ Data & helpers        db, save(), uid, dates, esc, money
   ├─ Schema (ENT)          declarative entity definitions
   ├─ Generic CRUD          listView, edit, saveRec, del, activity log
   ├─ Actions               convertLead, sessionInvoice, toggleTask, quickAdd
   ├─ Follow-ups            followItems, followRow, doFollow
   ├─ Views                 dashboard, followups, leads, sessions, calendar, finance, settings, search
   ├─ Roadmap               rm* functions
   ├─ Data folder           fs* functions, schemaDoc
   ├─ Task links            LINK map, taskListHtml, addTaskFor
   ├─ Proposals             propTotals, proposalFill, proposalDoc
   └─ Boot                  hashchange, keyboard, render(), fsInit()
```

## 2. Navigation
Hash routes: `dashboard, followups, leads, clients, proposals, sessions, calendar, roadmap, tasks, programs, finance, notes, faq, settings, search/<q>`. The sidebar is built from the `NAV` array. The follow-ups item shows the due count.

## 3. Data model
`db` is one object. Every record has `id` (string from `uid()`) and `created`. Foreign keys store the other record's `id`.

```mermaid
erDiagram
  CLIENT ||--o{ SESSION : hosts
  CLIENT ||--o{ INVOICE : billed
  CLIENT ||--o{ PROPOSAL : receives
  LEAD   }o--o| CLIENT : "converts to (clientId)"
  LEAD   }o--o| PROGRAM : "interest"
  LEAD   ||--o{ PROPOSAL : "lead"
  PROGRAM ||--o{ SESSION : delivered_as
  PROGRAM ||--o{ PROPOSAL : based_on
  SESSION ||--o{ INVOICE : "session"
  TASK }o--o| LEAD : lead
  TASK }o--o| CLIENT : client
  TASK }o--o| PROPOSAL : proposal
  TASK }o--o| SESSION : session
  ACTIVITY }o--|| LEAD : "ref = leads<id>"
  ACTIVITY }o--|| CLIENT : "ref = clients<id>"
  ROADMAP_GROUP ||--o{ ROADMAP_ITEM : contains
```

| Collection | Key fields |
|---|---|
| leads | name, org, type, source, email, phone, interest→programs, value, stage, nextFollowUp, notes, clientId→clients |
| clients | name, type, contact, role, email, phone, city, industry, status, nextFollowUp, tags, notes |
| programs | name, category, duration, mode, audience, price, outline |
| sessions | title, client→, program→, date, start, end, mode, venue, pax, fee, status, score, prep, feedback |
| proposals | title, client→, lead→, to, program→, date, validUntil, status, duration, mode, pax, venue, audience, intro, objectives, agenda, method, outcomes, pricing (text lines), tax, terms, notes |
| tasks | title, due, priority, category (labelled "Departments" in the UI), status, repeat, doneOn, lead→, client→, proposal→, session→, notes |
| invoices | number, client→, session→, amount, issued, due, status, paidDate, notes |
| expenses | date, desc, category, amount |
| notes | title, tag, date, body |
| faqs | question, answer, topic, order. Seeded once by `faqSeed()` when `settings.faqSeeded` is false. |
| activities | ref (`leads<id>` or `clients<id>`), date (ISO), type, text |
| roadmap | `{start:'YYYY-MM', months:n, groups:[{id,name,color,collapsed,items:[...]}]}` |
| settings | org, currency, invPrefix, theme, target, lastBackup, website, email, phone, signatory |

Roadmap item: `{id,name,mode:'count'|'span',unit,plan:{'YYYY-MM':n},actual:{'YYYY-MM':n},start,end,progress,status,notes}`.

Derived values (never stored): invoice "Overdue", proposal totals, lead and client open-task counts, item completion, "behind plan".

## 4. Schema-driven CRUD
`ENT` describes each entity: `title, one, sort, status, log, label, cols, fields[], actions[]`. A field is `{k, l, t, o, req, full, oc}` where `t` is `text|email|tel|number|date|time|textarea|select|ref`, `o` is the options array or referenced collection, and `oc` is an optional onchange hook.
- `listView(ent)` renders filter bar + table. `edit()` renders the form. `saveRec()` validates, saves, runs side effects (task repeat, lead→client prompt, proposal→lead stage).
- Adding a new simple entity means adding an `ENT` entry, a NAV row and a view mapping.
- Action buttons in the edit modal come from `ENT[x].actions`.

## 5. Key behaviours
- **Follow-ups:** `followItems()` merges lead and client `nextFollowUp`, open task `due`, and Sent-invoice `due`, sorted by date. `dueCount()` ≤ today drives the sidebar badge and notification.
- **Task repeat:** `spawnRepeat()` clones a completed task with the next date.
- **Task linking:** `LINK={leads:'lead',clients:'client',proposals:'proposal',sessions:'session'}`. `keepParent()` saves the parent form before opening a task. `window.retTo` returns to the parent after the task is saved.
- **Proposal document:** `proposalDoc()` builds a full HTML page, opened in a new window with a Print button (user saves as PDF).
- **Roadmap:** month keys are `YYYY-MM` strings, compared lexicographically. `rmEnsure()` extends the window when dates fall outside. The grid is a sticky-header, sticky-first-column table. Timeline bars use per-cell `.seg` blocks with fill width computed from progress. The focus panel is rendered above the grid and re-rendered on every change. The scroll position is preserved across renders.

Help & FAQ: `faq()` renders FAQs as `<details>` accordions grouped by topic, using the generic `ENT.faqs` entity for add and edit. `faqs` is listed in `COLL`, so it is saved to `faqs.json`, included in `_schema.json`, and found by global search.

## 6. Persistence design
```
 UI edit ──► save()
              ├─ localStorage 'treeficus_brain_v1' (+ '_ts' timestamp)   [cache, always]
              └─ fsQueue() ─500ms─► fsFlush()
                                     ├─ write only changed <collection>.json
                                     ├─ write _schema.json
                                     └─ write meta.json {savedAt}
```
Folder layout:
```
<picked folder>/data/
  leads.json clients.json programs.json sessions.json proposals.json
  tasks.json invoices.json expenses.json notes.json faqs.json activities.json
  roadmap.json settings.json _schema.json meta.json
```
Collection file shape: `{ "collection": "leads", "count": 2, "records": [ ... ] }`. `roadmap.json` and `settings.json` use `{ "collection": "...", "data": {...} }`.

Startup (`fsInit`): read the directory handle from IndexedDB (`treeficus-brain` / `kv` / `dir`). If permission is granted, run `fsActivate()`. Otherwise show "Reconnect".
`fsActivate`: if `meta.savedAt >= local _ts`, load from files (copying the current local data to `_prev`). Otherwise write local data to the folder. A parse failure sets `ready=false`, so nothing is overwritten.
`fsCheck` runs when the tab becomes visible and reloads if the folder is newer (skipped while a modal is open).

## 6a. Cloud architecture (planned, database part written)

```
 Phone / PC browser ──► https://brain.treeficus.com  (Cloudflare Pages, static index.html + PWA files)
        │
        └─ supabase-js (public URL + anon key) ──► Supabase (Mumbai)
                                                    ├─ Auth: Google sign-in
                                                    ├─ Postgres: 15 tables, RLS
                                                    └─ Storage: private bucket (attachments phase)
```

**Mode switch:** `CLOUD` is true when the page is served over http(s) and `vendor/supabase.js` loaded. Opened from disk (`file://`) the app stays in local mode (localStorage plus optional data folder), so the old behaviour still works. In cloud mode `save()` only queues a cloud sync, and local storage is not used.

**Sync layer (built, `index.html` section "CLOUD SYNC"):** the app loads all 15 tables after sign-in (paged 1000 rows at a time) and builds the in-memory `db`. `save()` waits 600 ms, then diffs the rows built from `db` against a snapshot of what the server holds and pushes only changes. Upserts run in dependency order and deletes in reverse order. `CSPEC` maps each app field to its column and type, `buildAll()` and `cloudFetch()` convert in each direction, and tab focus triggers a refresh unless a save is pending or a dialog is open. Sign-in uses Supabase OAuth with PKCE. After sign-in the app calls the `is_allowed_user()` function and shows an "not authorised" screen if the account is not on the list. The original description follows.

**Sync layer (design):** a storage adapter keeps the in-memory `db` and replaces the localStorage and folder writes in `save()` with a diff against the last synced snapshot, then upserts changed rows and deletes removed rows, in dependency order (programs, clients, leads, proposals, sessions, invoices, tasks, then the rest). Before writing, any reference to a record that no longer exists is set to null. Values are coerced by column type (empty string to NULL for date and numeric columns, NULL back to an empty string on read).

**Field to column mapping:** snake_case of the app field with these exceptions: `proposals.to` is `addressed_to`, `expenses.desc` is `description`, `sessions.start/end` are `start_time/end_time`, `faqs.order` is `sort_order`, `activities.date` is `occurred_at`, `activities.text` is `content`, and `activities.ref` splits into `ref_type` and `ref_id`. Reference fields get an `_id` suffix (`leads.interest` becomes `interest_id`, `leads.clientId` becomes `client_id`).

**Roadmap mapping:** `db.roadmap.groups[]` is `roadmap_groups`, each group's `items[]` is `roadmap_items` (with `position`), and the `plan` and `actual` maps become `roadmap_entries` rows keyed by (item, month). `roadmap.start` and `roadmap.months` live in `settings`.

**Security model:** `owner_id` defaults to `auth.uid()`. The policy `owner_only` requires `owner_id = auth.uid()` and `is_allowed_user()`, a security-definer function that checks the JWT email against `allowed_users`. The anon key alone cannot read any data.

**Files:** `supabase/migrations/0001_init.sql` (schema), `docs/SETUP-CLOUD.md` (account setup steps).

## 6b. Network Radar (`network.html`)

Separate single file, no dependencies, no network calls. Published by the same Pages workflow (`cp index.html network.html public/`). Navigation: `index.html` sidebar has a plain link to `network.html`; `network.html` header has `href="index.html"` ("← Treeficus Brain").

```
network.html
├─ Parsing      parseCSV, importCSV, xlsx reader (unzip via DecompressionStream, xlsxRows, importXlsx), importRows (header detection, column aliases)
├─ State        S = {contacts (raw), over (edits by key)}, C = scored contacts, ST = UI state
├─ Scoring      W (weights), RX (keyword regexes), build() -> score(c)
├─ Stats        stats(): counts, year histogram, entropy, tiers, gems
├─ Views        overview, leads (+relist), accounts, mapView/drawMap, method
├─ Drawer       openC, saveC, star, MSG templates
└─ Export       exportLeads (CSV), loadDemo
```
Data flow: CSV text -> raw contacts -> `build()` merges user edits (`S.over[key]`) and counts connections per normalised company (`coKey`) -> `score()` fills `p{ld,coach,partner,acad}`, `score`, `tier`, `conf`, `level`, `func`, `orgType`, `why[]`.

Scoring (see Requirement 16.3): `z = b + sum(w*f)`, `p = 1/(1+exp(-z))`. Weights live in the `W` object and are shown on the Method tab, so changing one place changes both the maths and the documentation. Features come from regexes over the lower-cased Position and Company (`RX`). "Machine learning" is stripped before the L&D test. Partner-style words ("HR business partner") are stripped before the C-suite test. Overall = 0.7 x max(p) + 0.3 x (1 - prod(1 - p)).

Map: greedy spiral circle packing (`pack`) twice, once for dots inside a group and once for the group bubbles. Capped at 70 groups.

Storage: `localStorage['tf_network_v1'] = {contacts, over, file, at, demo}`. It is independent of the Brain database and is never synced to Supabase. Edits are keyed by profile URL (or name plus row for files without URLs).

Limits: English keyword matching; weights untrained; no link to Brain records yet (CSV export only); localStorage quota applies (about 5 MB, enough for tens of thousands of rows).

## 7. UI design
- **Look:** green brand (`--pri #2e7d4f`, `--pri2 #1f5c39`), cards with soft borders, rounded corners (8-14 px), system font. Dark theme via `body.dark` variable overrides.
- **Layout:** 220 px dark-green sidebar (hidden under 800 px), sticky top bar, content cards. Modals scroll, max 640 px (780 px for the roadmap item editor).
- **Status colours:** blue = new or planned, amber = in progress or warning, red = overdue or high, grey = closed or inactive, green = done or won.
- **Calendar task markers:** `calendar()` includes all tasks on their due date. Event tuples carry a fifth element (`tdone` or `tlate`) that adds a CSS class. Done is `✅` with a muted, struck-through bar. Late (not done and due before today) is `⚠️` with a red bar.
- **Interaction patterns:** click a row to edit. Drag cards on the boards. Click a calendar or roadmap cell to edit inline. Press `/` to search and Esc to close a modal.
- **Roadmap colours:** each group has its own colour (default palette in `rmSeed`). Numeric cells use ok (green), bad (red), mid (amber), future (blue).

## 8. Error handling and safety
- All user text goes through `esc()`.
- `localStorage` quota errors raise an alert pointing to folder or export.
- Destructive actions (delete, import, erase, reset roadmap, disconnect, reload from files) are confirmed.
- Folder write errors are shown in the badge, and `Reconnect` retries.

## 9. Testing approach used
- `node --check` on the extracted script for syntax.
- Headless smoke test with stubbed `document`, `localStorage`, `indexedDB` and an in-memory directory handle. It exercised roadmap rendering, board, lead filters, cell editing, group creation, folder connect, flush, and pick-up of external changes.
- Manual browser checks are still recommended for layout and drag-and-drop.

## 10. Known limitations
- Chrome and Edge only for folder saving. Chrome refuses top-level folders such as Downloads.
- Single user, last-writer-wins sync. No merge of concurrent edits from two PCs.
- Activities are keyed by a concatenated string `ref` instead of two columns.
- Roadmap is one nested JSON file.
