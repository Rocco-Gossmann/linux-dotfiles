---
name: opencode-docs-server
description: How to interact with the OpenCode V2 server over HTTP - serve flags, authentication, and the /api/* endpoint reference. Use for headless server usage, scripting against the API, or remote/client integration questions.
---

The `opencode serve` command runs a headless HTTP server (the same API the TUI
uses as its client) exposing an OpenAPI 3.1 surface under the `/api/*` prefix.

**Full details live in [`reference/http-api.md`](reference/http-api.md)** — read
it when you need serve flags, authentication setup, raw-HTTP conventions, or any
endpoint's shape. Verified against OpenCode **v2.5.1**; if behavior looks off
after an upgrade, refresh from the running instance:

```bash
opencode api get /openapi.json > openapi.json   # handles service discovery + auth
```

Quick orientation (enough to start, not a substitute for the reference):

- Talk to a running instance with `opencode api <method> <path>` — it discovers
  the background service and authenticates for you; see the built-in **OpenCode**
  skill for CLI details. Plain `opencode serve` is for standalone/headless use.
- All routes live under `/api/*`; successful responses wrap payloads in
  `{ "data": ... }`. V1-style flat paths (`/config`, `/session/:id/message`) no
  longer exist.
- Auth uses a server password (`OPENCODE_PASSWORD`, fallback
  `OPENCODE_SERVER_PASSWORD`); service mode generates one automatically and
  remote clients pair via `POST /api/pair`. Unauthenticated requests get 401.
- Events stream over SSE at `GET /api/event`; the Swagger UI is served at `/doc`.

The built-in **OpenCode** skill (config discovery, plugins, SDKs, service
management, troubleshooting) remains the index; this skill is the offline
reference for HTTP-level access only.