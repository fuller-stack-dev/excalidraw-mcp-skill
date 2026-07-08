# Tool Inventory and Permissions

The integrations are beta surfaces. Treat this inventory as a comparison
target, not a substitute for `tools/list`.

## Excalidraw MCP App

Current live tools:

| Tool | Purpose |
| --- | --- |
| `read_me` | Return the element format and app-specific drawing guidance |
| `create_view` | Render an inline interactive Excalidraw canvas |
| `export_to_excalidraw` | Export the current app canvas to Excalidraw |
| `save_checkpoint` | Save an iterative editing checkpoint |
| `read_checkpoint` | Restore or inspect a checkpoint |

`create_view` must advertise:

```json
{
  "_meta": {
    "ui": {
      "resourceUri": "ui://excalidraw/mcp-app.html"
    }
  }
}
```

The linked resource must resolve with MIME type
`text/html;profile=mcp-app`.

## Excalidraw+ MCP

### Scenes

- `list_scenes`
- `create_scene`
- `get_scene`
- `update_scene`
- `delete_scene`
- `search_scene_content`
- `get_scene_content`
- `read_excalidraw_format`
- `edit_scene_content`

The live endpoint may also expose `take_screenshot` for visual verification.

### Collections

- `list_collections`
- `create_collection`
- `get_collection`
- `update_collection`
- `delete_collection`
- `list_collection_scenes`
- `create_collection_scene`

### Workspace

- `get_workspace`
- `update_workspace`

### Users

- `list_workspace_users`
- `get_workspace_user`
- `update_workspace_user`
- `remove_workspace_user`

### Invites

- `list_invites`
- `create_invite`
- `get_invite`
- `update_invite`
- `delete_invite`

### Logs

- `list_logs`

## Permission Diagnosis

If tools are missing:

1. Confirm the client reconnected after configuration changes.
2. Inspect `tools/list`; do not infer availability from documentation.
3. Check the key has the required route and method permission.
4. Check whether the key is personal or workspace-scoped.
5. Check the acting member's workspace role.
6. Confirm Codex has no `enabled_tools` or `disabled_tools` filter.

Read-only keys expose read-only tools. Full keys expose create, update, and
delete tools only where the key and acting role are authorized.

Personal keys are normally the right choice for a coding agent acting as one
member. Workspace keys are better for shared or administrative integrations,
but do not provide access to a member's private collection.

## Read and Write Selection

- Use `search_scene_content` for targeted shape or text discovery.
- Use `get_scene_content` only for full exports, bridging to the MCP App, or
  edits that require persisted element IDs.
- Call `read_excalidraw_format` before the first Plus content write.
- Use `edit_scene_content` for add, update, and delete operations.
- New elements omit `id`; use `tempId` only for same-request references.
- Updates and deletes use real persisted IDs.
- Shape-owned text uses `label`.
- Shape-to-shape arrows include explicit start and end bindings.
