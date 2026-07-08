# Installation

## Choose the Surface

| Need | Install |
| --- | --- |
| Inline interactive canvas in chat | Excalidraw MCP App |
| Persistent Excalidraw+ scenes and collections | Excalidraw+ MCP |
| Inline canvas plus durable workspace storage | Both |
| Workspace users, invites, settings, and logs | Excalidraw+ MCP with an authorized admin key |
| Offline or controlled deployment | Build the MCP App locally |

Use distinct server names:

- `excalidraw-app`
- `excalidraw-plus`

## Endpoints

- MCP App: `https://mcp.excalidraw.com`
- Excalidraw+: `https://api.excalidraw.com/api/v1/mcp`

The MCP App is unauthenticated and provides the inline UI. Excalidraw+ uses an
API key and provides persistent workspace operations.

## Codex

Install the MCP App:

```bash
codex mcp add excalidraw-app --url https://mcp.excalidraw.com
```

Configure Excalidraw+ in `~/.codex/config.toml` or trusted project
`.codex/config.toml`:

```toml
[mcp_servers.excalidraw-plus]
url = "https://api.excalidraw.com/api/v1/mcp"
env_http_headers = { Authorization = "EXCALIDRAW_API_KEY" }
```

Set the header value outside the config:

```bash
export EXCALIDRAW_API_KEY="Bearer <API_KEY>"
```

Restart Codex, reopen the thread, and verify:

```bash
codex mcp list --json
"${CODEX_HOME:-$HOME/.codex}/skills/excalidraw/scripts/verify-excalidraw-mcp.sh"
```

Codex loads MCP servers at session initialization. A config entry can be valid
while the current thread still exposes the old tool registry.

## Cursor

Use MCP settings:

```json
{
  "mcpServers": {
    "excalidraw-app": {
      "url": "https://mcp.excalidraw.com"
    },
    "excalidraw-plus": {
      "url": "https://api.excalidraw.com/api/v1/mcp",
      "headers": {
        "Authorization": "Bearer <API_KEY>"
      }
    }
  }
}
```

Prefer environment interpolation or a client secret store when available.

## VS Code

Use `.vscode/mcp.json` or the user MCP configuration:

```json
{
  "servers": {
    "excalidraw-app": {
      "type": "http",
      "url": "https://mcp.excalidraw.com"
    },
    "excalidraw-plus": {
      "type": "http",
      "url": "https://api.excalidraw.com/api/v1/mcp",
      "headers": {
        "Authorization": "Bearer <API_KEY>"
      }
    }
  }
}
```

The client must support MCP Apps to render the inline canvas. A tools-only MCP
client can still call compatible tools but cannot mount the app UI.

## Claude Code

Use a project `.mcp.json`:

```json
{
  "mcpServers": {
    "excalidraw-app": {
      "type": "http",
      "url": "https://mcp.excalidraw.com"
    },
    "excalidraw-plus": {
      "type": "http",
      "url": "https://api.excalidraw.com/api/v1/mcp",
      "headers": {
        "Authorization": "Bearer <API_KEY>"
      }
    }
  }
}
```

## OpenCode

Configure remote MCP servers:

```json
{
  "mcp": {
    "excalidraw-app": {
      "type": "remote",
      "url": "https://mcp.excalidraw.com",
      "enabled": true
    },
    "excalidraw-plus": {
      "type": "remote",
      "url": "https://api.excalidraw.com/api/v1/mcp",
      "enabled": true,
      "headers": {
        "Authorization": "Bearer <API_KEY>"
      }
    }
  }
}
```

## ChatGPT, Claude, and Other Connector Hosts

Add `https://mcp.excalidraw.com` as a custom MCP server or connector. Inline
rendering requires an MCP Apps-compatible host.

Add the Plus endpoint separately when persistent workspace access is needed,
using the host's secure bearer-token or header configuration.

## Claude Desktop Package

For the MCP App, download `excalidraw-mcp-app.mcpb` from the official
`excalidraw/excalidraw-mcp` releases and open it with Claude Desktop.

## Local MCP App

Use this when remote MCP is disallowed or a controlled deployment is required:

```bash
git clone https://github.com/excalidraw/excalidraw-mcp.git
cd excalidraw-mcp
pnpm install
pnpm run build
```

Configure a stdio server:

```json
{
  "mcpServers": {
    "excalidraw-app": {
      "command": "node",
      "args": ["/absolute/path/to/excalidraw-mcp/dist/index.js", "--stdio"]
    }
  }
}
```

The package declares Node.js 18 or newer and builds `dist/index.js`.

## Key Selection

Use a personal key when the agent should act like one member and access that
member's private collection. Use a workspace key for shared integrations.

Tool visibility depends on:

1. Key route permissions.
2. Key type.
3. The member or integration's workspace role.

A full-access key does not grant admin tools to a non-admin member. An admin
must create or authorize the appropriate workspace key or promote the member.

## Post-install Verification

Verify all of the following:

- Both configured server names are unambiguous.
- No `enabled_tools` or `disabled_tools` entry unintentionally filters tools.
- The Plus endpoint authenticates without printing the key.
- `tools/list` returns the expected permitted tools.
- The App's `create_view` declares `_meta.ui.resourceUri`.
- `resources/read` returns `text/html;profile=mcp-app`.
- The client has restarted or reconnected since the config change.

Run:

```bash
"${CODEX_HOME:-$HOME/.codex}/skills/excalidraw/scripts/verify-excalidraw-mcp.sh"
```
