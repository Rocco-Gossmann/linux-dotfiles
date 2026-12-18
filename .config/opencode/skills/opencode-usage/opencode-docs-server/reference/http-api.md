# OpenCode V2 HTTP Server Reference

Full detail for the `opencode serve` headless server: usage, authentication,
raw HTTP conventions, endpoint map, events, and spec locations. This file is
part of the **opencode-docs-server** skill; keep version notes in sync with it.

> Verified against OpenCode **v2.5.1**. Endpoints and flags may change between
> releases; when in doubt, check the live spec on the running server (see
> "Spec & docs" below) instead of trusting this file alone.

---

## Usage

```bash
opencode serve [flags]
```

| Flag        | Description                            | Default                  |
| ----------  | -------------------------------------- | ------------------------ |
| `--port`    | Port to listen on                       | random (service: fixed)  |
| `--hostname`| Hostname to listen on                   | `127.0.0.1`              |
| `--cors`    | Additional allowed CORS origin          | none; repeat the flag for multiple origins |
| `--service` | Register with / run as the background service instead of a standalone server | off |
| `--stdio`   | Communicate over stdio (no listener output) | off                |

`--service` and `--stdio` cannot be combined. There is no mDNS discovery flag
anymore (`--mdns`/`--mdns-domain` were V1-only).

---

## How it works

When you run the TUI it starts a client plus a server; clients talk to that
server over HTTP. The shared **background service** owns sessions, config,
plugins, permissions, and tool execution - it starts automatically, so plain
`opencode serve` is mainly for standalone/headless use or remote clients.

- Config changes do **not** need a restart (files are watched).
- To talk to the *running* instance from scripts, prefer the `opencode api`
  CLI - it handles service discovery and authentication for you:

```bash
opencode api get /api/info
opencode api post /api/session '{"title":"demo"}'
```

The built-in **OpenCode** skill documents the `opencode api` CLI, plugins, SDKs,
and troubleshooting in depth - this file focuses on raw HTTP access and the
endpoint map.

---

## Authentication

- Set a server password with `OPENCODE_PASSWORD` (fallback:
  `OPENCODE_SERVER_PASSWORD`). Both env vars are removed from the environment
  before spawning children.
- In `--service` mode a random 32-byte password is generated automatically and
  stored in the service registration; manage with `opencode service status`,
  `opencode service restart`, and `opencode service set port <port>`.
- For remote/browser clients that must not hold the server password, use
  pairing: `POST /api/pair` creates a one-time code, redeemed via
  `GET /auth/connect/{code}`.
- Unauthenticated requests fail with HTTP 401 (`UnauthorizedErrorEncoded`).

---

## Raw HTTP conventions

- **All routes live under `/api/*`** (plus the pairing redeem route). V1-style
  flat paths like `/config`, `/session/:id/message`, or `/global/health` no
  longer exist.
- Successful responses wrap payloads: `{ "data": ... }`; location-scoped
  routes also echo a `location` reference. List endpoints are cursor-paginated
  where noted (`cursor` field).
- Many routes take a `location` query parameter to scope the operation to a
  project directory; omit it for instance-level routes.
- JSON bodies use `Content-Type: application/json`.

---

## Endpoint reference

Summaries below are extracted from the live OpenAPI spec of v2.5.1 (171 paths,
217 operations). Routes under `/api/experimental/*` are marked *experimental*
and may change or disappear without notice.

### Server & events

| Method | Path                | Description                      |
| ------ | ------------------- | -------------------------------- |
| `GET`  | `/api/info`         | Get server info (version, pid, urls) |
| `GET`  | `/api/event`        | Subscribe to global events (SSE stream) |
| `POST` | `/api/pair`         | Create pairing code for remote clients |
| `GET`  | `/auth/connect/{code}` | Redeem pairing code           |

### Location & config

| Method   | Path                     | Description                    |
| -------- | ------------------------ | ------------------------------ |
| `GET`    | `/api/location`          | Get current location           |
| `POST`   | `/api/location/reload`   | Reload configuration           |
| `GET`    | `/api/config`            | Get configuration              |
| `PATCH`  | `/api/experimental/config` | *Experimental:* update global configuration |
| `GET`    | `/api/config/shell`      | List available shells          |

### Sessions

| Method   | Path                                        | Description                          |
| -------- | ------------------------------------------- | ------------------------------------ |
| `GET`    | `/api/session`                              | List sessions (cursor-paginated)     |
| `POST`   | `/api/session`                              | Create session - body: `{id?, parentID?, title?, agent?, model?, location?, metadata?, permissions?}`; reusing an existing `id` returns it unchanged |
| `GET`    | `/api/session/active`                       | List active sessions                 |
| `GET`    | `/api/session/{sessionID}`                  | Get session                          |
| `PATCH`  | `/api/session/{sessionID}`                  | Update session                       |
| `DELETE` | `/api/session/{sessionID}`                  | Delete session                       |
| `POST`   | `/api/session/{sessionID}/fork`             | Fork session                         |
| `POST`   | `/api/session/{sessionID}/agent`            | Switch session agent                 |
| `POST`   | `/api/session/{sessionID}/model`            | Switch session model                 |
| `POST`   | `/api/session/{sessionID}/move`             | Move session to a directory          |
| `POST`   | `/api/session/{sessionID}/prompt`           | Enqueue message - body: `{text (required), id?, files?, agents?, skills?, metadata?, delivery?, resume?}`; returns an inbox item (non-blocking) |
| `GET`    | `/api/session/{sessionID}/message`          | List messages (cursor-paginated)     |
| `GET`    | `/api/session/{sessionID}/message/{messageID}` | Get single message               |
| `POST`   | `/api/session/{sessionID}/command`          | Run slash command                    |
| `POST`   | `/api/session/{sessionID}/shell`            | Run shell command in session         |
| `POST`   | `/api/session/{sessionID}/synthetic`        | Add synthetic message                |
| `POST`   | `/api/session/{sessionID}/interrupt`        | Interrupt execution                  |
| `POST`   | `/api/session/{sessionID}/compact`          | Compact session context              |
| `GET`    | `/api/session/{sessionID}/diff`             | Diff session turns                   |
| `GET`    | `/api/session/{sessionID}/context`          | Get session context                  |
| `POST`   | `/api/session/{sessionID}/view`             | Mark session viewed                  |
| `GET`/`POST` | `/api/session/{sessionID}/form`         | List / create session forms          |
| `GET`/`DELETE` | `/api/session/{sessionID}/form/{formID}` | Get / cancel form               |
| `POST`   | `/api/session/{sessionID}/form/{formID}/reply` | Reply to form                   |
| `GET`    | `/api/session/{sessionID}/inbox`            | List inbox items (steer/queue)       |

Reverts (three-step): `POST .../revert/stage`, `DELETE .../revert`,
`POST .../revert/commit`.

Permissions: `GET/POST /api/session/{sessionID}/permission`,
`GET .../permission/{requestID}`, `POST .../permission/{requestID}/reply`
(reply body uses `once` / `always` / `reject`).

*Experimental:* session import/export (`/api/experimental/session/import|export`),
stats, context usage/raw, log, skill activation, wait (blocking completion),
terminal control.

### Shell

| Method   | Path               | Description                          |
| -------- | ------------------ | ------------------------------------ |
| `GET`    | `/api/shell`       | List running shell commands          |
| `POST`   | `/api/shell`       | Run shell command - body: `{command (required), cwd?, timeout?, metadata?}` |
| `GET`    | `/api/shell/{id}`  | Get shell command state              |
| `DELETE` | `/api/shell/{id}`  | Remove shell command                 |
| `GET`    | `/api/shell/{id}/output` | Read shell output               |

### VCS & worktrees

| Method   | Path                | Description                  |
| -------- | ------------------- | ---------------------------- |
| `GET`    | `/api/vcs`          | VCS info                     |
| `POST`   | `/api/vcs/init`     | Initialize VCS repository    |
| `GET`    | `/api/vcs/status`   | VCS status                   |
| `GET`    | `/api/vcs/diff`     | VCS diff                     |
| `GET`    | `/api/vcs/branch`   | VCS branches                 |
| `GET`    | `/api/vcs/base`     | VCS review base              |
| `GET`    | `/api/worktree`     | List worktrees               |
| `POST`   | `/api/worktree`     | Create worktree              |
| `DELETE` | `/api/worktree`     | Remove worktree (set `force` to discard changes) |
| `POST`   | `/api/worktree/refresh` | Refresh worktrees         |

### Discovery: agents, commands, skills, models, projects, references

| Method  | Path                     | Description            |
| ------- | ------------------------ | ---------------------- |
| `GET`   | `/api/agent`             | List agents            |
| `GET`   | `/api/agent/{agentID}`   | Get agent              |
| `GET`   | `/api/command`           | List commands          |
| `GET`   | `/api/skill`             | List skills            |
| `GET`   | `/api/model`             | List models            |
| `GET`   | `/api/model/default`     | Get default model      |
| `GET`   | `/api/project`           | List projects          |
| `PATCH` | `/api/project/{projectID}` | Update project       |
| `GET`   | `/api/reference`         | List references        |

### MCP, web search, credentials, plugins

| Method  | Path                          | Description                      |
| ------- | ----------------------------- | -------------------------------- |
| `GET`   | `/api/mcp`                    | List MCP servers                 |
| `POST`  | `/api/websearch`              | Search the web - body: `{query (required), providerID?}` |
| `GET`   | `/api/websearch/provider`     | List web search providers        |
| `GET`   | `/api/credential`             | List credentials                 |
| `POST`  | `/api/credential`             | Create credential                |
| `PATCH`/`DELETE` | `/api/credential/{credentialID}` | Update / remove credential |
| `POST`  | `/api/credential/{credentialID}/activate` | Activate credential   |
| `GET`   | `/api/plugin`                 | List plugins                     |
| `GET`   | `/api/plugin/gui`             | Read plugin GUI manifest         |
| `POST`  | `/api/plugin/check` / `update` | Check / apply plugin updates    |

### Permissions & filesystem (location-scoped)

| Method | Path                  | Description              |
| ------ | --------------------- | ------------------------ |
| `GET`  | `/api/permission/request` | List pending permission requests |
| `GET`  | `/api/permission/saved`   | List saved permissions (PATCH/DELETE per `{id}`) |
| `GET`  | `/api/fs/find`        | Find files               |
| `GET`  | `/api/fs/list`         | List directory           |
| `GET`  | `/api/fs/read/*`       | Read file (path in URL)  |

*Experimental:* fs watch/unwatch and fs write.

---

## Events

`GET /api/event` is a server-sent-events stream. The first event is
`server.connected`, followed by bus events (`session.*`, `permission.asked`,
`message content updates`, `config.updated`, `mcp.status.changed`, etc.). Use
it instead of polling for completion; *experimental* per-session
`/api/experimental/session/{sessionID}/wait` blocks until the session goes idle.

---

## Spec & docs

- Swagger UI: `http://<hostname>:<port>/doc` (HTML page, works with the web UI)
- Raw JSON spec: `/openapi.json` (requires authentication over raw HTTP)
- Refresh from a running instance (handles discovery + auth):

```bash
opencode api get /openapi.json > openapi.json
```

Full published reference (with all schemas): <https://opencode.ai/docs/build/api> and
<https://opencode.ai/docs/openapi.json>.

---

## V1 → V2 differences

If you are migrating knowledge from V1 docs: routes were re-namespaced under
`/api/*`, request/response payloads gained `{data}` wrappers, sessions became
inbox-based (`prompt` enqueues and returns immediately), authentication moved
to server passwords/pairing codes, and `opencode serve` lost its mDNS flags.
The built-in **OpenCode** skill covers the official migration guide at
<https://opencode.ai/docs/migrate-v1>.
