#!/usr/bin/env bash
set -euo pipefail

APP_URL="${EXCALIDRAW_APP_MCP_URL:-https://mcp.excalidraw.com}"
PLUS_URL="${EXCALIDRAW_PLUS_MCP_URL:-https://api.excalidraw.com/api/v1/mcp}"
UI_URI="ui://excalidraw/mcp-app.html"

for command in curl jq; do
  if ! command -v "$command" >/dev/null 2>&1; then
    printf 'missing required command: %s\n' "$command" >&2
    exit 1
  fi
done

extract_sse_data() {
  sed -n 's/^data: //p' | tail -n 1
}

call_app() {
  local payload="$1"
  curl -fsSL -X POST "$APP_URL" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    --data "$payload" |
    extract_sse_data
}

printf 'Excalidraw MCP App\n'
app_initialize="$(
  call_app '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{"extensions":{"io.modelcontextprotocol/ui":{}}},"clientInfo":{"name":"excalidraw-skill-verifier","version":"1"}}}'
)"
printf '%s\n' "$app_initialize" |
  jq -e '.result.capabilities.tools and .result.capabilities.resources' >/dev/null

app_tools="$(
  call_app '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}'
)"
printf '%s\n' "$app_tools" |
  jq -r '.result.tools[].name' |
  sed 's/^/  - /'

resource_uri="$(
  printf '%s\n' "$app_tools" |
    jq -r '.result.tools[] | select(.name == "create_view") | ._meta.ui.resourceUri'
)"
if [[ "$resource_uri" != "$UI_URI" ]]; then
  printf 'create_view did not advertise expected UI resource: %s\n' "$resource_uri" >&2
  exit 1
fi

app_resource="$(
  call_app '{"jsonrpc":"2.0","id":3,"method":"resources/read","params":{"uri":"ui://excalidraw/mcp-app.html"}}'
)"
mime_type="$(
  printf '%s\n' "$app_resource" |
    jq -r '.result.contents[0].mimeType'
)"
if [[ "$mime_type" != "text/html;profile=mcp-app" ]]; then
  printf 'unexpected MCP App MIME type: %s\n' "$mime_type" >&2
  exit 1
fi
printf '  UI resource: %s (%s)\n' "$resource_uri" "$mime_type"

printf '\nExcalidraw+ MCP\n'
if [[ -z "${EXCALIDRAW_API_KEY:-}" ]]; then
  printf '  skipped: EXCALIDRAW_API_KEY is not set\n'
  exit 0
fi

authorization="$EXCALIDRAW_API_KEY"
if [[ "$authorization" != Bearer\ * ]]; then
  authorization="Bearer $authorization"
fi

plus_tools="$(
  curl -fsSL -X POST "$PLUS_URL" \
    -H "Authorization: $authorization" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    --data '{"jsonrpc":"2.0","id":4,"method":"tools/list","params":{}}'
)"

printf '%s\n' "$plus_tools" |
  jq -e '.result.tools | type == "array"' >/dev/null
printf '%s\n' "$plus_tools" |
  jq -r '.result.tools[].name' |
  sed 's/^/  - /'

documented_tools='[
  "list_scenes",
  "create_scene",
  "get_scene",
  "update_scene",
  "delete_scene",
  "search_scene_content",
  "get_scene_content",
  "read_excalidraw_format",
  "edit_scene_content",
  "list_collections",
  "create_collection",
  "get_collection",
  "update_collection",
  "delete_collection",
  "list_collection_scenes",
  "create_collection_scene",
  "get_workspace",
  "update_workspace",
  "list_workspace_users",
  "get_workspace_user",
  "update_workspace_user",
  "remove_workspace_user",
  "list_invites",
  "create_invite",
  "get_invite",
  "update_invite",
  "delete_invite",
  "list_logs"
]'

available_tools="$(
  printf '%s\n' "$plus_tools" |
    jq '[.result.tools[].name]'
)"
missing_tools="$(
  jq -n \
    --argjson documented "$documented_tools" \
    --argjson available "$available_tools" \
    '$documented - $available'
)"
extra_tools="$(
  jq -n \
    --argjson documented "$documented_tools" \
    --argjson available "$available_tools" \
    '$available - $documented'
)"

if [[ "$(printf '%s\n' "$missing_tools" | jq 'length')" -gt 0 ]]; then
  printf '  documented but not authorized/exposed:\n'
  printf '%s\n' "$missing_tools" | jq -r '.[]' | sed 's/^/    - /'
fi

if [[ "$(printf '%s\n' "$extra_tools" | jq 'length')" -gt 0 ]]; then
  printf '  live additions not in the documented comparison set:\n'
  printf '%s\n' "$extra_tools" | jq -r '.[]' | sed 's/^/    - /'
fi

printf '\nVerification complete. Tool availability reflects the current key and workspace role.\n'
