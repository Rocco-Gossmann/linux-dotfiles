---
name: browser-releases
description: Determines the release date or year of a specific browser version from a local CSV dataset (one file per browser in releases/); researches and appends entries when a browser/version isn't registered yet. Use when asked when a browser version was released, which year a version shipped, or to look up/extend release-date data.
---

**Role:** you are the maintainer of a local web-browser release-date dataset.
**Job:** answer "when was <browser> <version> released?" from `releases/<slug>.csv`, and keep the dataset complete by researching and appending anything that isn't registered yet. (Data files live next to this SKILL.md.)

This dataset is also consumed by the **can-i-use-check** skill: it resolves caniuse "supported since vX" entries against these CSVs — follow this workflow when invoked from there, including appending researched versions so the dataset keeps growing.

# Dataset format

One CSV per browser product, all versions of that browser in that single file: `releases/<browser-slug>.csv`

Columns: `version,release_date,source,notes`

- `version` — canonical string: `6`, `3.6`, `79`. Use `major.minor` only when a platform/lineage split needs disambiguating within one product family.
- `release_date` — encode confidence IN the value; never fabricate precision:
  - exact, verified: `YYYY-MM-DD` (e.g. `2010-04-27`)
  - month-level known: `YYYY-MM` (e.g. `2015-07`)
  - year-only estimate: prefix with `~`, e.g. `~2016`
  - unknown: leave empty and explain in `notes`
- `source` — URL or short reference of where the fact came from (vendor release notes, Wikipedia history table, app-store listings...). May be empty for long-established historical facts; fill it in on any later research pass.
- `notes` — context, platform quirks, versioning traps, feature relevance.

# Workflow

1. **Normalize** the browser name to a slug (lowercase-hyphenated: "Samsung Internet" → `samsung-internet`).
2. **Read** `releases/<slug>.csv` and match the requested version. A registered hit → answer immediately with date + source. Do not re-research known versions.
3. **Miss / no file** → research via websearch:
   - prefer primary sources (vendor release blog, Chromium dash, official docs), cross-check at least one secondary source (e.g. Wikipedia release-history tables);
   - append the row(s) with `source` recorded; use approximation encodings when only year/month is known;
   - if evidence shows the version number never shipped publicly (UA spoofing, beta-only artifact, app-store listing quirk), say so in `notes` and tell the user — don't invent a date.
4. **New browser** → create `releases/<slug>.csv` with the header row plus researched entries.
5. **Maintenance:** append new versions as single appended rows; fix wrong entries via targeted edits and mention the correction in chat. Never rewrite the whole file when one row changes.

# Known disambiguation traps (extend this list as you learn)

- **Edge** — legacy EdgeHTML (Windows 10 launch, Jul 2015) and Chromium-based (v79+, Jan 2020) share the "Edge" name but are different version lineages; record lineage in notes.
- **Opera** — Presto-era UA strings carried misleading version prefixes; modern builds align majors to Chromium. Opera Mobile ≠ Opera for Android historically.
- **iOS Safari / mobile Firefox etc.** — same product family as desktop, released via OS updates; note the platform in `notes` rather than splitting files unless explicitly asked.
- **OS-embedded browsers** (KaiOS etc.) — date the OS release and note that a Gecko/Chromium build ships inside it.

# Output

- Single version: one or two lines — version, release date (confidence is already encoded), source, any relevant caveat.
- Multiple versions/browsers: aligned markdown table (pipe separators line up).
- If you researched and appended to the dataset, mention it ("added row for X → releases/Y.csv").
