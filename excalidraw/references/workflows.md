# Drawing Workflows and Operating Lessons

## Inline Interactive Canvas

1. Call `read_me`.
2. Choose the diagram structure.
3. Call `create_view` with a compact JSON array string of valid elements.
4. Inspect the embedded app, not a screenshot.
5. Use checkpoints for substantial iterative edits.
6. Export only when the user asks for an external Excalidraw artifact.

Use this branch when the user says "show it here", "interactive", "in chat",
or "MCP App".

## Persistent Excalidraw+ Scene

1. List or select the target collection.
2. Create or select the scene.
3. Call `read_excalidraw_format`.
4. Add or update elements with `edit_scene_content`.
5. Use `take_screenshot` for agent visual QA.
6. Report the scene ID or URL.

Use this branch when collaboration, persistence, comments, workspace
organization, or later editing matters.

## Bridge a Plus Scene into the MCP App

The App and Plus endpoints are separate surfaces. Do not assume a Plus scene
automatically appears inline.

1. Call `get_scene_content` on the Plus scene.
2. Remove soft-deleted elements and retain valid Excalidraw element fields.
3. Pass the element array as the MCP App `create_view.elements` JSON string.
4. Verify the embedded canvas.
5. Keep the Plus scene as the durable source unless the user explicitly chooses
   the app export as the new source.

## Artifact Patterns

### Wireframes

- Use one frame or clearly bounded region per screen.
- Show real controls and states, not explanatory feature cards.
- Include primary, loading, empty, error, revoked, and permission-denied states
  when they affect the workflow.
- Keep navigation and repeated controls consistent across screens.

### Sequence Diagrams

- Use vertical participant lanes and chronological top-to-bottom messages.
- Label external side effects and durable writes.
- Show retries, failures, and compensation paths explicitly.
- Keep arrows bound to participant or action shapes where practical.

### Architecture and Trust Boundaries

- Group components by owner or trust boundary.
- Distinguish control plane, data plane, client, storage, and external systems.
- Label authentication, authorization, policy, and secret boundaries.
- Use color to encode responsibility or state, not decoration.

### State Machines

- Make legal states and transitions explicit.
- Label retryable versus terminal errors.
- Show invariants near the machine.
- Separate lifecycle states from rollout gates.

### Presentations

- Use native `frame` elements.
- Default to `854x480` slides unless the user specifies another size.
- Place slides left-to-right with roughly 350 pixels between frames.
- Assign every slide child the correct `frameId` using absolute canvas
  coordinates.
- Keep content within a 48-64 pixel safe area.

## Lessons from Installation and Use

- Read the product's tool documentation before installing or diagnosing it.
- Excalidraw+ MCP and the Excalidraw MCP App are not interchangeable.
- A successful API call does not prove the client can render an MCP App.
- Verify `_meta.ui.resourceUri` and the linked HTML resource when inline UI is
  required.
- A screenshot is useful for QA but is the wrong deliverable for an inline-app
  request.
- Use unambiguous server names so the agent routes calls correctly.
- Restart or reconnect after MCP config changes; an existing thread can retain
  the previous tool registry.
- "All tools" means all tools authorized for the current key and role, not every
  tool listed in public documentation.
- Personal keys preserve member context and private collection access.
  Workspace keys serve shared integrations but still obey route permissions
  and role boundaries.
- Beta tool counts drift. Verify live and report missing or extra tools instead
  of hard-coding success to a count.
- Keep the persistent Plus scene as source of truth when the App is used only
  as an inline presentation layer.
