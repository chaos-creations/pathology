# modular_pathology

Pathology-specific code, kept apart from upstream (Shiptest) to make upstream merges easy.

## Layout

```
modular_pathology/
  modular_pathology.dme        includes _modpack.dm, _modpacks.dm and every modpack; itself included at the end of shiptest.dme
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
Do not add these files to the `BEGIN_INCLUDE`/`END_INCLUDE` block of `shiptest.dme`: the DME editor rewrites that block.

## Rules

- Prefer a module: new types, proc overrides (`/datum/x/proc_name()` with `..()`), extra list entries in `PreInit`/`Initialize`.
- Edit upstream files only when a module cannot do it (`#define`s, global procs, TypeScript, inline HTML/JS). Mark every such edit so it is easy to spot when merging upstream:
  - one line: `// PATHOLOGY EDIT - <modpack>: <reason> (original: <replaced code>)`
    (or `PATHOLOGY ADDITION`/`PATHOLOGY REMOVAL`, without `original:`)
  - several lines: `// PATHOLOGY EDIT START - <modpack>: <reason>` ... `// PATHOLOGY EDIT END`; put `(original: ...)`
    in the `START` line when the replaced code is short
  - `<modpack>` is the folder name of the modpack the edit belongs to. An edit outside every modpack (build wiring)
    names its topic instead.
  - `original:` holds the replaced code: the whole line, or only the changed part when that is unambiguous.
- Fixes for Shiptest bugs go to the `upstream_fixes` modpack and are marked `UPSTREAM FIX`; see its README.

## Private modpacks

`malignant_tumor/` is a git submodule of the private repo `chaos-creations/malignant-tumor`: a folder of private modpacks,
each with the same layout as a public one; `malignant_tumor/_malignant_tumor.dme` includes their `.dme` files.
`modular_pathology.dme` includes it only under `#ifdef PATHOLOGY_PRIVATE`; `tools/build/build.js` sets that define
(also for TGS builds) when `malignant_tumor/_malignant_tumor.dme` exists, so the build works without access to it.
SpacemanDMM-based tools (StrongDMM, rmd, the language server) define it themselves when that file exists, so they see its types.
Their `/datum/modpack` types have `hidden = TRUE` and are left out of the "Modpacks List" verb.
Upstream edits made for it are public: keep as much as possible inside the submodule.
Related upstream edits (search for `PATHOLOGY EDIT - malignant_tumor`): `tools/build/build.js` sets the define,
`/datum/map_template/outpost/New()` uses `mappath` when set, so an outpost map can live in the submodule,
and empty hook procs in the strip window (`human.dm`), the preferences (`preferences.dm`) and the dresser (`dresser.dm`) let a private modpack add options.
TGUI interfaces of a private modpack live in `malignant_tumor/<modpack>/tgui/interfaces/`: every `tools/build/build.js` run copies them to
`tgui/packages/tgui/interfaces/private/` (gitignored), and `tgui/packages/tgui/routes.tsx` looks interfaces up there too.
Edit the submodule copy: lint fixes and the dev server act on the copy, and the next build overwrites it.

## Modpacks

- `upstream_fixes`: temporary fixes for Shiptest bugs, list in `upstream_fixes/README.md`.

- `client_defaults`: the default scaling method is Point Sampling (saved preferences keep theirs), no lobby music for clients connected from the server's own machine.

- `cyrillic_fixes`: Russian layout aliases for radio and saymode keys (`:к` right hand, `:с` emergency, `:и` binary,
  `:п` changeling, ...), built from every Latin key when modpacks initialize, so new upstream keys get one too.
  Related upstream edits (search for `PATHOLOGY EDIT START - cyrillic_fixes` / `PATHOLOGY EDIT - cyrillic_fixes`):
  `get_message_mods` (mob and observer) reads radio keys by characters, `check_for_custom_say_emote` finds `*` by characters,
  `strip_html_simple` and `stripped_multiline_input` cut by characters,
  the keybinding capture window uses the physical key for letters, tgui-say recognises Cyrillic radio prefixes.
  `GLOB.sign_language_words` is replaced with a version that also matches Cyrillic letters (one-handed signing);
  compare it with `code/_globalvars/regexes.dm` after upstream merges.
  Speech effects work on Cyrillic text: `slur`, `stutter`, `muffle` and `unintelligize` are edited in place, the lizard, fly and snail tongues
  and tongueless speech are overridden in `code/speech_effects.dm` (the snail one replaces the upstream proc).
  `is_uppercase` knows lowercase Cyrillic, so Russian speech in an unknown language is not shown in capitals.
  The cp1251 mojibake aliases in `GLOB.department_radio_keys` (`"ê"`, ...) are upstream's and left alone.

## Upstream edits outside modpacks

- `interface/skin.dmf`: the `status_bar` label at the bottom left of the map and the `on-status` line of `mapwindow` that filled it
  are removed; the screentip at the top of the map shows the same names. Not marked in place, `.dmf` has no comments.
