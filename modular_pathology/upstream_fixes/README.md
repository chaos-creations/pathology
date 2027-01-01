# upstream_fixes

Temporary fixes for Shiptest bugs. Each one is dropped once Shiptest fixes the bug, and we take their version.

## Adding a fix

- If it can be an addition around upstream code (wrapper override calling `..()`, var override, new type), put it in
  `code/<topic>.dm` here and include it in `_upstream_fixes.dme`.
- If it changes lines inside an upstream proc, edit the upstream file in place and mark it, instead of copying the proc here:
  `// PATHOLOGY EDIT - UPSTREAM FIX: <what> (original: <replaced code>)`
  (redefining a proc on the same type makes `..()` call the upstream version, so a copied proc can't skip it).
- Add a line to the list below either way.
- Ideally open a PR or issue on Shiptest too, so the fix lands upstream and we can drop ours.

## On an upstream merge

Search for `UPSTREAM FIX`. For each entry, check whether upstream fixed it; if so, remove our fix
(take upstream's side of the conflict, delete the file here) and the line below.

## Current fixes

Found while reviewing CeladonSS13/Shiptest (a Shiptest fork); checked against our code, reworked where theirs was wrong.

| Where | Bug |
| --- | --- |
| `code/points_of_interest.dm` | `make_point_of_interest()` on an existing POI added it again: duplicates in the Orbit menu |
| `code/chair_offsets.dm` | Mobs buckled to a pixel-shifted chair stayed in the middle of the tile |
| `code/chameleon_mutation.dm` | Losing the chameleon mutation kept its unarmed attack signal |
| `code/limbgrower_tails.dm` | The limb grower took the reagents for a tail and printed nothing |
| `code/ship_lattices.dm` | Lattices and catwalks on the outside of a ship were deleted when it landed on a floor (planet, hangar) |
| `code/vis_overlays.dm` | Screens and other `SSvis_overlays` overlays of things seen through openspace were drawn over the upper level |
| `code/modules/mob/living/silicon/ai/ai.dm` `wipe_core` | `tgui_alert()` without the user never showed; `New(loc)` re-ran the AI's own `New()` instead of making a core |
| `code/modules/mob/living/carbon/life.dm` `set_heartattack` | A heart attack could not be stopped once `can_heartattack()` turned false (synthetic heart) |
| `code/modules/language/codespeak.dm` | `grant_language()` got `TRUE` as `language_flags`: codespeak was granted as speech only |
| `code/modules/mob/living/carbon/human/human.dm` strip menu | Pockets/ID/belt check of the chest was inverted against the species equip checks |
| `code/game/objects/items/stacks/sheets/glass.dm` shard `welder_act` | The new sheet merges into a stack on the turf at `Initialize` and is deleted; merging it again runtimed |
| `code/game/objects/structures/dresser.dm` | A cancelled wrench/crowbar use returned 0, so the tool went on to hit the dresser |
| `code/modules/projectiles/projectile/beams.dm` emitter `on_hit` | Emitter beams powering a field generator set its floor on fire |
| `code/modules/mob/living/simple_animal/bot/medbot.dm` | `get_path_to()` returns null when there is no path; `path.len` runtimed |
| `code/game/objects/effects/anomalies/anomalies_static.dm` | Null victim when the spawner made no mob |
| `code/game/machinery/hologram.dm` `hang_up` | The holopad UI did not update after hanging up |
| `code/modules/overmap/objects/dynamic_datum.dm` `Destroy` | Deleting empty space in a system with outpost missions runtimed on the null `planet`, leaving its map zone reserved |
| `outpost.dm` `check_for_planet_type`, `code/controllers/subsystem/missions.dm` `get_valid_mission`, `code/modules/missions/outpost/drill_mission.dm` `New` | Runtimed on the null `planet` of empty space while picking outpost missions |
| `code/__HELPERS/_lists.dm` `previous_list_item` | An item missing from the list gave index -1 and runtimed: the `<` buttons in the preferences did nothing |
| `code/modules/mod/modules/_module.dm` `on_special_click` | MODsuit modules with a `do_after` (clamp, teleporter, power kick) slept in the click signal handler |
| `dompurify` in `tgui/packages/tgui/package.json`, `tgui/packages/tgui-panel/package.json`, `tgui/yarn.lock` | 3.x (Shiptest #7300) calls `createNodeIterator()` with 3 arguments and throws on the IE engine of BYOND 515: the chat crashed on start when it had saved messages. Kept on 2.x; drop once we are on 516 or Shiptest goes back to 2.x |
| `code/__DEFINES/traits/traits.dm` `HAS_TRAIT_FROM_ONLY` | Counted all traits of the target instead of the sources of the trait: `REMOVE_KEEP_TOGETHER` cleared or kept the flag wrongly |
| `code/modules/asset_cache/asset_list_items.dm` chat spritesheet `register` | The sheet was registered again for every language: a language with its own icon file runtimed on the changed hash |
| `code/modules/mob/living/carbon/human/update_icons.dm` `update_inv_head`, `update_inv_wear_mask` | Items that inherit `SNOUTED_VARIATION` without having a `_snouted` state (SWAT, atmos, welding gas masks...) were invisible on snouted heads |
| `code/modules/mob/transform_procs.dm` `finish_monkeyize`, `finish_humanize` | Implants were lost: they were put into the new mob from the list `removed()` had already emptied |
| `code/modules/mob/transform_procs.dm` `finish_monkeyize`, `finish_humanize` | Runtimed when the old mob missed a limb the new one doesn't have (tail) |
| `code/modules/surgery/bodyparts/parts.dm` `l_arm/set_owner`, `r_arm/set_owner` | A local `owner = null` hid the limb's owner: `TRAIT_PARALYSIS_L_ARM` and `TRAIT_PARALYSIS_R_ARM` (brain traumas) didn't disable arms |
| `code/modules/surgery/bodyparts/dismemberment.dm` `drop_limb` | A dropped limb kept listening to its former owner: runtimed when they were paralysed, or when it was attached back |
| `code/modules/surgery/bodyparts/dismemberment.dm` `attach_limb` | A limb attached to an owner with that limb paralysed was subtracted from `usable_hands`/`usable_legs` without being counted first; a limb dropped while paralysed stayed disabled on a healthy owner |
| `code/datums/ai/basic_mobs/basic_sensors/track_target.dm` `sense` | `forget_target()` cleared the adjacency time just set for a new target: NPCs shoved someone already next to them at once, without the 1 second delay |
| `code/modules/mob/living/carbon/carbon.dm` `throw_impact` | Runtimed on the null `throwingdatum` when a carbon fell to a lower level, so landing on someone hurt nobody |
