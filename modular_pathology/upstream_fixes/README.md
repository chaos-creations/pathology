# upstream_fixes

Temporary fixes for tgstation bugs. Each one is dropped once tgstation fixes the bug, and we take their version.

## Adding a fix

- If it can be an override (proc, var, signal), put it in `code/<topic>.dm` here and include it in `_upstream_fixes.dme`.
- If it can't (a `#define`, a global proc, TypeScript, `skin.dmf`), edit the upstream file in place and mark it:
  `// PATHOLOGY EDIT - UPSTREAM FIX: <what>, <tg issue/PR link if any>`
- Add a line to the list below either way.
- Ideally open a PR or issue on tgstation too, so the fix lands upstream and we can drop ours.

## On an upstream merge

Search for `UPSTREAM FIX`. For each entry, check whether upstream fixed it; if so, remove our fix
(take upstream's side of the conflict, delete the file here) and the line below.

## Current fixes

| Where | Bug | Upstream status |
| --- | --- | --- |
| `code/__DEFINES/skin.dm` `SKIN_INFOWINDOW` | "Toggle Stat Panel" does nothing: define says `"info"`, skin.dmf window is `"infowindow"` (broken in tg #96071) | not reported yet |
