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
