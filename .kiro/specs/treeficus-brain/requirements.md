# Requirements: Treeficus Brain

## Introduction
Treeficus Brain is a single-file, offline, local-first web app that works as the operating system for a freelance training, coaching, mentoring and academia business (www.treeficus.com). It covers leads, CRM, proposals, sessions, tasks, follow-ups, finance and a long-range roadmap. The owner does not want to host anything. All data stays on the owner's machine.

Offerings served: leadership training, soft-skill training, managerial programs, corporate-readiness programs for college students, coaching and mentoring.

## Non-functional constraints (apply to every requirement)
- NFR-1: One deliverable file per tool (`index.html` for the CRM, `network.html` for Network Radar), with inline CSS and JS, no build step, no CDN. The CRM uses the vendored `vendor/supabase.js` in cloud mode only.
- NFR-2: Works offline in current Chrome and Edge. Folder saving needs the File System Access API. Other browsers fall back to browser storage.
- NFR-3: No server, no account. Data never leaves the user's machine.
- NFR-4: User-entered text is always HTML-escaped when rendered.
- NFR-5: Light and dark themes.
- NFR-6: Currency symbol, organisation name, invoice prefix and monthly revenue target are user-configurable (defaults: ₹, Treeficus, TF-).

## Requirement 1: Lead management
**User story:** As a freelancer, I want to track prospects through a sales pipeline so that no opportunity is forgotten.
1. Lead fields: contact name (required), organisation, type (Corporate, College, Institution, Individual), source, email, phone, program interest, expected value, stage, next follow-up date, notes.
2. Sources: LinkedIn, Referral, Website, Cold outreach, Campus visit, Event, WhatsApp, Personal Connect, Other.
3. Stages: New, Contacted, Proposal Sent, Negotiation, Won, Lost.
4. Kanban board with drag-and-drop between stages, showing per-stage count and value; plus a filterable list view.
5. Each card shows a lead-type icon (🏢 Corporate, 🎓 College, 🏛️ Institution, 👤 Individual), next follow-up (red if overdue) and open-task count.
6. A lead-type filter applies to both board and list.
7. Per-lead activity log (Call, Email, WhatsApp, Meeting, Note). Stage changes are logged automatically.
8. "Convert to client" copies details and activity log to a new client and links tasks. Marking a lead Won offers conversion.

## Requirement 2: Client CRM
1. Client fields: name (required), type, contact person, designation, email, phone, city, industry, status (Prospect, Active, Past), next follow-up, tags, notes.
2. Per-client activity log.
3. List shows open-task count, with overdue highlighted.

## Requirement 3: Programs catalog
1. Fields: name, category (Leadership, Soft Skills, Managerial, Corporate Readiness, Coaching, Mentoring, Academic, Other), duration, mode, audience, standard price, outline.

## Requirement 4: Proposal builder
1. Create from scratch or from a lead ("Create proposal"), pre-filling client, program, addressee and title.
2. Selecting a program auto-fills duration, mode, audience, agenda and a fee line when those are empty.
3. Sections: introduction, objectives, program-at-a-glance, agenda, methodology, expected outcomes, investment table, terms.
4. Investment lines use `Description | Qty | Rate`, with configurable GST/tax % (default 18) and computed subtotal, tax and total.
5. Status: Draft, Sent, Accepted, Declined. Saving as Sent moves a New or Contacted lead to Proposal Sent and logs it.
6. Preview opens a branded, printable document (browser "Save as PDF"). The header uses organisation name, website, email, phone and signatory from Settings.
7. Duplicate a proposal. "Create session" pre-fills a session from a proposal.

## Requirement 5: Sessions (delivery)
1. Fields: title, client, program, date, start and end time, mode, venue or link, participants, fee, status (Planned, Confirmed, Delivered, Cancelled), feedback score (1-5), prep checklist, feedback notes.
2. List header shows delivered count and average feedback score.
3. "Create invoice" pre-fills an invoice from a session.

## Requirement 6: Tasks and task linking
1. Task fields: title, due, priority, department, status (Todo, Doing, Done), repeat (None, Daily, Weekly, Monthly), notes. Departments: Sales, Delivery prep, Content, Admin, Finance, Marketing, Technology, Learning, Personal. The data key remains `category`, and the UI label is "Departments".
2. Completing a repeating task creates the next occurrence.
3. A task can link to a lead, client, proposal and session.
4. Tasks list has a "Linked to" column with clickable chips. Search matches linked names.
5. Lead, client, proposal and session editors show a "Linked tasks" box: add (pre-linked, due in 2 days), tick off, open. Saving returns to the parent. Parent edits are kept before opening the task.
6. Lists and the board show open-task counts, red when overdue.
7. Converting a lead to a client also links its tasks to the new client.

## Requirement 7: Follow-ups and reminders
1. One view groups items as Overdue, Today, Next 7 days, Later. It draws from lead and client follow-up dates, task due dates and unpaid invoice due dates.
2. "Log & reschedule" records the interaction and sets the next follow-up date, or clears it.
3. A badge on the sidebar shows the count of due and overdue items. Optional browser notification for due items.

## Requirement 8: Calendar
1. Month grid showing sessions, task due dates, follow-ups and invoice due dates, colour-coded.
   - Completed tasks stay visible on their due date with a ✅ marker, a muted colour and strikethrough.
   - Tasks that are not done and whose due date has passed show a ⚠️ marker and a red highlight.
   - The legend lists Done and Overdue task.
2. Clicking an event opens it. Clicking a day number adds a task for that day.

## Requirement 9: Finance
1. Invoices: number (auto, prefix + sequence), client, session, amount, issued, due, status (Draft, Sent, Paid, Cancelled), paid date. Sent invoices past due display as Overdue.
2. Expenses: date, description, category, amount.
3. KPIs for this month: income (by paid date), expenses, net, overdue total. Six-month income vs expense chart.

## Requirement 10: Roadmap (targets, plans, actuals)
Source: `Book12.xlsx` "Plan" sheet, a month grid from Nov 2026 to Dec 2028 with groups Books, Apps, Amazon, Lectures, Freelancing, Coaching & Training, Agents. "Out reach" under Lectures and under Coaching & Training has targets 2, 4, 6, 8, 10 for Jan to May 2027.
1. The app is seeded with that plan on first open. A reset restores it.
2. Two item types: **Numeric** (plan and actual per month, with a unit) and **Timeline** (start month, end month, % complete).
3. Timeline view: sticky item column, year and month headers, current month highlighted, collapsible groups, totals row for numeric items. Numeric cells are colour-coded: met, missed, current, upcoming. Timeline bars fill by progress.
4. Click a month cell to edit plan and actual (numeric) or set start, end or clear (timeline).
5. Board view by status (Not started, In progress, Done, On hold) with drag-and-drop.
6. Group summary rings, group filter, extend by 6 months, jump to today.
7. Focus panel for a chosen month: numeric items with − and + buttons for actuals, timeline items with progress sliders, and a "Needs attention" list (behind plan or past end date).
8. Full CRUD for groups (name, colour, reorder, delete) and items (including a "Fill plan" ramp helper and a "+ Task" shortcut). CSV export.

## Requirement 11: Notes and ideas
1. Notes with title, tag (Idea, Meeting, Learning, Content, Reflection, Other), date, body.

## Requirement 12: Dashboard and search
1. KPIs: open leads, pipeline value, revenue this month with progress against target, outstanding payments, win rate.
2. Panels: due today and overdue, sessions in the next 14 days, pipeline by stage, recent activity.
3. Warning if the last backup is more than 7 days old.
4. Global search (press `/`, Enter) across leads, clients, sessions, proposals, tasks, programs, notes, invoices. A Quick-add menu creates any record.

## Requirement 13: Data storage and portability
1. Working copy in browser localStorage (key `treeficus_brain_v1`, plus `_ts` timestamp and `_prev` safety copy).
2. Optional **data folder**: the user connects a folder once. The app creates `data/` containing one JSON file per collection: `leads, clients, programs, sessions, proposals, tasks, invoices, expenses, notes, faqs, activities, roadmap, settings`, plus `_schema.json` (fields and foreign keys) and `meta.json` (`savedAt`).
3. Changes are written about 500 ms after each edit, and only changed files are rewritten.
4. On connect, the newer of folder and browser data wins. When the tab regains focus, newer folder data is loaded (supports OneDrive sync across PCs).
5. The folder handle is remembered in IndexedDB. A "Reconnect" button handles the permission prompt.
6. If a data file cannot be parsed, writing is disabled and the error is shown, so good data is never overwritten.
7. Manual export and import of a single JSON backup, a leads CSV export, and erase-all (double confirm).
8. Sidebar badge shows sync state: browser-only, needs permission, saving, saved with time, error.

## Requirement 14: Help & FAQ
**User story:** As the owner, I want built-in answers to common "how does this work" questions so that I don't have to remember the model.
1. A "Help & FAQ" page in the sidebar lists questions grouped by topic (Getting started, Leads & Clients, Programs, Proposals & Sessions, Tasks & Follow-ups, Finance, Roadmap, Data & Backup) as expandable items.
2. Search filters by question and answer text and auto-expands matches. A topic filter is also available.
3. On first open the app seeds about 20 FAQs, including: Lead vs Client, Program vs Proposal vs Session, enquiry-to-invoice workflow, when to create a lead for an existing client, task linking, what Follow-ups shows, repeating tasks, calendar markers, invoice overdue rule, revenue date rule, roadmap numeric vs timeline items, logging roadmap progress, where data is stored, moving to another computer, reconnecting the folder, backup frequency, keyboard shortcuts.
4. FAQs are editable: add, edit and delete entries, choose topic and display order. Seeding happens only once (`settings.faqSeeded`), so deleted FAQs do not come back.
5. FAQs are stored as their own collection in `faqs.json`, included in global search, the data-folder sync and the exported backup.

## Requirement 15: Anywhere access with cloud database (in progress)
**User story:** As the owner, I want to use the app from my phone and any computer at `brain.treeficus.com`, with my data in a private cloud database.
Decisions: Supabase (PostgreSQL, Google sign-in, storage) in the Mumbai region; Cloudflare Pages hosting from the GitHub repo `speedjar/TFBrain`; the app stays a single-file vanilla JS app; online use with a local cache (offline editing is not required, the phone has good network); a single user for the foreseeable future.
1. **Database:** one table per collection with real foreign keys (see `supabase/migrations/0001_init.sql`). Roadmap is normalised into groups, items and per-month entries. Settings is one row per owner.
2. **Security:** Row Level Security on every table. A row is visible only to its owner and only when the signed-in Google email is in `allowed_users`. Anonymous access is revoked. Public sign-ups are switched off after the first sign-in.
3. **Login:** Google sign-in only. The app shows a sign-in screen when there is no session.
4. **Sync:** the app keeps its in-memory `db` and writes changes to Supabase (debounced upserts and deletes), loads everything at sign-in, and refreshes when the tab regains focus. Dangling references are cleared before writing so foreign keys never fail.
5. **Migration:** a one-time import of the existing JSON data (data folder or Export JSON) into Supabase. The local-folder mode remains as a fallback and for backup.
6. **Phone:** installable PWA (manifest, icons from the Treeficus logo, service worker for the app shell) and mobile-friendly layouts and navigation.
7. **Hosting:** GitHub Pages deploys on each push to `main` through a GitHub Actions workflow that publishes only `index.html` and `vendor/`, served at `https://brain.treeficus.com`. The domain is registered at Spaceship and its DNS and main website are at Hostinger. A single `CNAME` record (`brain` pointing to `speedjar.github.io`) is added at Hostinger. The repo is public (code, specs and SQL only, no data). The page holds only the public Supabase URL and publishable key. Cloudflare and Netlify were considered and not chosen (Cloudflare custom domains need Cloudflare-managed DNS, Netlify's free plan has a monthly credit cap).
8. **Backups:** the free Supabase plan has no automatic backups, so the app keeps Export JSON, and a scheduled export plus a keep-alive ping are added.
9. **Attachments (later phase):** files on proposals, clients, sessions and leads in a private Supabase Storage bucket with an `attachments` table, upload, download and delete, and "save proposal PDF to record".
10. **Privacy:** client data is held by Supabase in the Mumbai region and is reachable only by the owner's account.

## Requirement 16: Network Radar (LinkedIn connections analysis)
**User story:** As the owner, I want to upload my LinkedIn connections export and see which people are likely leads for my four offerings, plus useful statistics about the network, so that I can decide whom to approach first.
Decisions: a separate single file `network.html` served next to `index.html` (same repo, same Pages deploy, `https://brain.treeficus.com/network.html`). Vanilla JS, no dependencies, no network calls. The CSV is processed only in the browser. Linked both ways with `index.html` (sidebar link "Network Radar", and a "Back to Treeficus Brain" link in the page header).
1. **Input:** the connections file as **.xlsx** (primary) or **.csv**. Columns: (First Name, Last Name, URL, Email Address, Company, Position, Connected On). The .xlsx reader is built in (no library): it supports shared and inline strings and Excel serial dates, and picks the sheet that has the connection columns. Old .xls is not supported. Also accepts Name/URL/Connected On only, semicolon or tab separators, a "Notes:" preamble before the header, UTF-8 BOM. Drag and drop or file picker. Duplicate profile URLs are dropped.
2. **Offerings scored:** (a) corporate training and leadership development, (b) executive coaching and mentoring, (c) training partnerships and freelance assignments, (d) academic lectures and institutional engagements.
3. **Scoring model:** per offering a logistic model `p = sigmoid(bias + sum(weight x feature))`, features in 0 to 1: role relevance, authority (C-suite 1.0, VP/Director/Head 0.8, Manager 0.5, Senior 0.3, other 0.18, student 0.02), organisation fit, account density `ln(n)/ln(8)`, warmth (connection age, half-life 2.5 years), reachability (email or URL), with penalties for students, peers (for the buyer offering) and academics (for corporate coaching). Overall score = 0.7 x best fit + 0.3 x noisy-OR of the four fits. Tiers: A >= 60, B >= 40, C >= 20, D below. A confidence value (title 0.55, company 0.25, email 0.10, URL 0.10) marks contacts that need enrichment.
4. **Explainability:** every contact shows its four fit values and a plain-language "why this score" list. The Method tab shows the formula and current weights and states that the weights are expert priors, not trained.
5. **Lead finder:** search; filters by offering, tier, function, status, minimum score, needs-enrichment and starred; sort by score, newest, oldest, name, company; contact drawer with inline edit of title, company, status and notes (re-scores immediately), star, LinkedIn link and a suggested opening message per offering with copy.
6. **Statistics:** KPIs (connections, tier A+B count, title coverage, added in last 12 months and change vs previous year, median connection age, contacts needing enrichment); connections per year; cumulative growth; seniority, function and organisation-type mix; top companies; common title words; company and function diversity (normalised Shannon entropy) and largest-company share; "dormant gems" (3+ years, score 40+) and "fresh and promising" (last 90 days, score 30+).
7. **Accounts:** companies with two or more connections, with an account score (noisy-OR of contact scores, each capped at 80%), best-fit contact and most senior contact. Selecting a company filters the Lead finder.
8. **Network map:** packed-bubble view grouped by company, function, seniority, organisation type or year connected; dots coloured by score; click a dot to open the contact.
9. **Persistence and privacy:** loaded contacts and the user's edits are kept in browser localStorage (`tf_network_v1`) only. "Forget data" removes them. The repo never contains contact data, and `.gitignore` excludes `Connections*.csv` and LinkedIn export zips.
10. **Export:** CSV of starred or shortlisted contacts (or the current filtered list) with columns matching the Brain lead fields (Name, Organisation, Type, Source = LinkedIn, Email, Interest, Stage = New, plus score, tier and notes) for manual entry into Leads.
11. **Demo mode:** a built-in set of fictional contacts so the app can be tried without uploading personal data.
12. **Known data limit:** the 100-person pilot sample had names, URLs and dates only. Without Company and Position the scores are priors and the app says so. The full export has those columns.

## Out of scope (ideas for later)
Participant lists and attendance, feedback form templates, automated email or WhatsApp sending, multi-user access, mobile app, invoice PDF layout, payment gateway integration.
