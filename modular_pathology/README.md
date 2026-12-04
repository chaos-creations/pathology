# modular_pathology

Pathology-specific code, kept apart from upstream (tgstation) to make upstream merges easy.

## Layout

Modpack system adapted from SS220 BandaStation (`modular_bandastation/`).

```
modular_pathology/
  modular_pathology.dme        includes _modpack.dm, _modpacks.dm and every modpack; itself included at the end of tgstation.dme
  _modpack.dm                  /datum/modpack: name, desc, author, pre_initialize/initialize/post_initialize hooks
  _modpacks.dm                 SSmodpacks (inits every /datum/modpack subtype) and the "Modpacks List" OOC verb
  create_modpack.bat           makes a new modpack from example/ and includes it
  example/                     template, not compiled
  <modpack>/
    _<modpack>.dm              /datum/modpack/<modpack> with name/desc/author
    _<modpack>.dme             includes _<modpack>.dm and the modpack's files
    code/*.dm
```

New modpack: run `create_modpack.bat`, then fill in `desc` in `_<modpack>.dm`.
A new `.dm` file compiles only once it is included in its modpack's `.dme`.
Do not add these files to `tgstation.dme` directly: CI (ticked file enforcement) forbids it.

## Rules

- Prefer a module: new types, proc overrides (`/datum/x/proc_name()` with `..()`), extra list entries in `PreInit`/`Initialize`.
- Edit upstream files only when a module cannot do it (`#define`s, global procs, TypeScript). Mark every such edit so it is easy to spot when merging upstream:
  - one line: `// PATHOLOGY EDIT - <reason>` (or `PATHOLOGY ADDITION`/`PATHOLOGY REMOVAL`)
  - several lines: `// PATHOLOGY EDIT START - <reason>` ... `// PATHOLOGY EDIT END`
- Fixes for tgstation bugs go to the `upstream_fixes` modpack and are marked `UPSTREAM FIX`; see its README.

## Modpacks

- `upstream_fixes`: temporary fixes for tgstation bugs, list in `upstream_fixes/README.md`.

- `cyrillic_fixes`: russian layout aliases for saymode keys (`:и` binary, `:п` changeling, ...).
  Related upstream edits (search for `PATHOLOGY EDIT - Cyrillic`): `STRIP_HTML_*` cut by characters,
  `reject_bad_text` allows cyrillic, `capitalize`/`full_capitalize` handle cyrillic, tgui-say recognises russian radio prefixes,
  keybinding capture uses the physical key for letters.
- `cyrillic_fixes/fonts`: Cyrillic versions of the map fonts (attribution in `interface/fonts/license.txt`).
  Upstream edits: `font_family` in `interface/fonts/*.dm`, font assets in `code/modules/asset_cache/assets/tgui.dm`,
  `MAPTEXT_PIXELLARI`, and `.context`/`.big` in `interface/skin.dmf` now use `'Pix Cyrillic'`
  (the `.dmf` style string can't hold a marker comment, so it's listed here).
