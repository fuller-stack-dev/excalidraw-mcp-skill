# Excalidraw MCP Skill

A portable Codex skill for creating and managing Excalidraw diagrams through
two complementary integrations:

- Excalidraw MCP App for interactive canvases rendered in chat.
- Excalidraw+ MCP for persistent scenes, collections, and workspace operations.

The skill covers installation, live tool discovery, permissions, wireframes,
sequence diagrams, architecture maps, state machines, presentations, exports,
and bridging durable Plus scenes into an MCP App view.

## Install

After cloning this repository:

```bash
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
cp -R excalidraw "${CODEX_HOME:-$HOME/.codex}/skills/excalidraw"
```

Restart Codex so it discovers the skill and any newly configured MCP servers.

## Use

```text
Use $excalidraw to create an interactive sequence diagram and persist it to my
Excalidraw+ workspace.
```

The skill routes requests among:

- Inline MCP App rendering
- Persistent Excalidraw+ scene operations
- Combined inline and persistent workflows
- Platform-specific installation and permission diagnosis

## Verify

Validate the public MCP App endpoint:

```bash
./excalidraw/scripts/verify-excalidraw-mcp.sh
```

Set `EXCALIDRAW_API_KEY` to verify the tools authorized for an Excalidraw+
account:

```bash
export EXCALIDRAW_API_KEY="Bearer <API_KEY>"
./excalidraw/scripts/verify-excalidraw-mcp.sh
```

The verifier never prints the credential. It reports live tool availability,
permission-filtered Plus tools, and MCP App UI resource metadata.

## Sources

The skill links to the official Excalidraw+, Excalidraw MCP App, MCP Apps, and
Codex MCP documentation in `excalidraw/references/sources.md`.

## License

MIT
