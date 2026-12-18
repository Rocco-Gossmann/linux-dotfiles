---
name: opencode-docs-tools
description: Reference for built-in OpenCode V2 tools - shell, read/edit/write/glob/grep/patch, webfetch/websearch, question/skill, subagent and Code Mode execute - plus the permissions configuration model. Use for tool behavior, permissions rules, or capability questions.
---

Tools allow the LLM to perform actions in your codebase; MCP servers extend the
catalog further and access is controlled through permission rules.

**Full details live in [`reference/tools-and-permissions.md`](reference/tools-and-permissions.md)** — read
it when you need exact parameters, behavior notes, or the permissions rule
syntax / action-resource table. Verified against OpenCode **v2.5.1**; the
canonical catalog is <https://opencode.ai/docs/tools/>.

Tool catalog at a glance (names only — see the reference for behavior):

- **Files:** `read`, `glob`, `grep`, `edit`, `write`, `patch` (GPT-family models only)
- **Commands:** `shell` (renamed from V1's `bash`)
- **Web:** `webfetch`, `websearch` (provider-based: exa/firecrawl/parallel/tavily/tinyfish + claude-agent)
- **Images:** `generate_image` *(experimental)*
- **Interaction:** `question`, `skill`
- **Automation:** `subagent`, `execute` (Code Mode — sandboxed JS runtime combining tool calls; includes `opencode.session`, worktree, and browser namespaces)

Key permissions fact: V2 uses an **ordered array** of `{action, resource, effect}`
rules (last match wins) replacing the V1 object map; agent-specific rules live
under `agents.<id>.permissions`. Full syntax in the reference.
