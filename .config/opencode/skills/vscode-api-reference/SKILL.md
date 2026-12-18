---
name: vscode-api-reference
description: VS Code extension API reference - namespaces, classes and events (authentication, commands, debug, env, extensions, languages, lm, notebooks, scm, tasks, tests, window, workspace). Use when writing VS Code extensions or answering questions about the extension API surface.
---

Offline dump of the Visual Studio Code extension API as exposed to extension
authors: namespaces, classes, interfaces, events and their signatures, compiled
from [vscode.d.ts](https://github.com/microsoft/vscode/blob/main/src/vscode-dts/vscode.d.ts).

**Full details live in [`reference/vscode-api.md`](reference/vscode-api.md)** — read
it when you need exact signatures, parameter tables or class/member docs. The
file is ~20k lines, so locate first (grep for `^## <namespace>` or the member
name) instead of reading it whole; the map below does that triage:

| Section | Covers |
| --- | --- |
| `authentication` | Providers, sessions, accounts (`getAccounts`, `getSession`, provider registration) |
| `chat` | Chat participants and request handlers |
| `commands` | Registering/executing commands, palette & keybinding integration |
| `comments` | Comment controllers |
| `debug` | Breakpoints, debug sessions, adapter trackers/descriptor factories, config providers |
| `env` | App/environment info, clipboard, telemetry logging, `openExternal` / `asExternalUri` |
| `extensions` | Installed extensions, dependencies, exposing API surfaces |
| `l10n` | Localization bundles and templated `l10n.t` strings |
| `languages` | Language features: hover, completion, diagnostics, code actions/lens, formatting, document matching... |
| `lm` | Language-model providers for extensions |
| `notebooks` | Notebook editors, kernels, renderers |
| `scm` | Source-control providers (repositories, input boxes) |
| `tasks` | Task definitions and task providers |
| `tests` | Test explorer API |
| `window` | Editors/text documents, decorations, UI (dialogs, status bar, panels), themes |
| `workspace` | Files/folders, configuration, file-system watching, workspace edits |
| `API Patterns` | Event naming (`onWill/onDid`), disposal conventions, strict-null notes (end of file) |

# Notes

- This dump covers only the **programmatic** API surface (vscode.d.ts). It does
  not include `package.json` contribution points — say so when a question is
  really about manifests.
- When you answer from this reference, prefer quoting the exact signature or
  member list from the reference file rather than paraphrasing from memory.