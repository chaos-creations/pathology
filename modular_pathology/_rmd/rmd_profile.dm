// Map preview profile for the rmd map editor, based on its bundled BeeStation profile.
// rmd compiles it with __DEMIR_BAKE__ and runs the hooks per placed atom; BYOND skips the whole file.
// No subsystem runs in a bake, so the stand-ins below hold only the state the icon code reads.
#ifdef __DEMIR_BAKE__

#define DEMIR_GROUP_CABLES (1<<0)
#define DEMIR_GROUP_PIPES (1<<1)
#define DEMIR_GROUP_DISPOSALS (1<<2)
#define DEMIR_GROUP_LIGHTS (1<<3)
#define DEMIR_GROUP_POWER (1<<4)
#define DEMIR_GROUP_DOCKS (1<<5)
#define DEMIR_GROUP_UNDERFLOOR (DEMIR_GROUP_CABLES | DEMIR_GROUP_PIPES | DEMIR_GROUP_DISPOSALS)

#define DEMIR_NODE_BLOCKERS list(/turf/closed, /obj/effect/spawner/structure/window)

// Subsystem stand-ins

/datum/controller/subsystem/mapping/demir_preview/New()
	SSmapping = src

/datum/controller/subsystem/icon_smooth/demir_preview/New()
	SSicon_smooth = src

/datum/controller/subsystem/vis_overlays/demir_preview/New()
	SSvis_overlays = src
	vis_overlay_cache = list()

/datum/controller/subsystem/overlays/demir_preview/New()
	SSoverlays = src
	stats = list()

/datum/controller/subsystem/processing/dcs/demir_preview/New()
	SSdcs = src

// Signals do not run in a bake.
/datum/controller/subsystem/processing/dcs/demir_preview/GetElement(list/arguments, init_element = TRUE)
	return null

/datum/controller/subsystem/atoms/demir_preview/New()
	SSatoms = src
	initialized = INITIALIZATION_INSSATOMS

/datum/controller/subsystem/machines/demir_preview/New()
	SSmachines = src

/datum/controller/configuration/demir_preview/New()
	config = src

/datum/controller/configuration/demir_preview/Get(entry_type)
	var/datum/config_entry/entry = entry_type
	return initial(entry.default)

/datum/controller/global_vars/demir_preview/New()
	GLOB = src
	if(!SSmapping)
		SSmapping = new /datum/controller/subsystem/mapping/demir_preview
	if(!SSdcs)
		SSdcs = new /datum/controller/subsystem/processing/dcs/demir_preview
	if(!SSatoms)
		SSatoms = new /datum/controller/subsystem/atoms/demir_preview
	if(!config)
		config = new /datum/controller/configuration/demir_preview
	if(!SSoverlays)
		SSoverlays = new /datum/controller/subsystem/overlays/demir_preview
	if(!SSmachines)
		SSmachines = new /datum/controller/subsystem/machines/demir_preview
	if(!SSicon_smooth)
		SSicon_smooth = new /datum/controller/subsystem/icon_smooth/demir_preview
	if(!SSvis_overlays)
		SSvis_overlays = new /datum/controller/subsystem/vis_overlays/demir_preview
	bitflag_lists = list()
	gvars_datum_init_order = list()
	InitGlobalcardinals()
	InitGlobaldiagonals()
	InitGlobalalldirs()
	InitGlobalemissive_color()
	InitGlobalem_block_color()
	InitGlobalareas_by_type()
	InitGlobalcable_colors()
	InitGlobalmarker_beacon_colors()

// Profile

/datum/demir/shiptest
	default = TRUE
	var/smooth = TRUE
	var/lighting = TRUE
	var/movable_lights = TRUE
	var/power_all = TRUE
	/// Ship areas start with lightswitch = FALSE; players turn the lights on in game.
	var/lights_switched_on = TRUE
	var/show_cables = TRUE
	var/show_pipes = TRUE
	var/show_disposals = TRUE
	var/fade_underfloor = FALSE
	var/show_dock_areas = FALSE

/datum/demir/shiptest/New()
	..()
	if(!GLOB)
		GLOB = new /datum/controller/global_vars/demir_preview

	demir_define_group(DEMIR_GROUP_CABLES, /obj/structure/cable)
	demir_define_group(DEMIR_GROUP_CABLES, /obj/machinery/power/terminal)
	demir_define_group(DEMIR_GROUP_PIPES, /obj/machinery/atmospherics/pipe)
	demir_define_group(DEMIR_GROUP_PIPES, /obj/machinery/duct)
	demir_define_group(DEMIR_GROUP_DISPOSALS, /obj/structure/disposalpipe)
	demir_define_group(DEMIR_GROUP_DISPOSALS, /obj/structure/disposalconstruct)
	demir_define_group(DEMIR_GROUP_LIGHTS, /obj/machinery/light)
	demir_define_group(DEMIR_GROUP_POWER, /obj/machinery)
	demir_define_group(DEMIR_GROUP_DOCKS, /obj/docking_port)

	// Routes avoid closed turfs. Pipes connect only on the same layer and color. Cables keep their
	// directions in icon_state ("1-2"), and routes only write dir, so they have no node group.
	demir_node_group(/obj/machinery/atmospherics/pipe, DEMIR_NODE_BLOCKERS, /obj/machinery/atmospherics/pipe/simple, list("piping_layer", "pipe_color"))
	demir_node_group(/obj/structure/disposalpipe, DEMIR_NODE_BLOCKERS, /obj/structure/disposalpipe/segment)
	register_pipe_node_orientations()
	register_disposal_node_orientations()

	demir_rotatable(/obj/machinery/atmospherics, GLOB.cardinals)
	demir_rotatable(/obj/machinery/atmospherics/pipe/simple, GLOB.alldirs)

// Same openings as SetInitDirections() of each pipe type.
/datum/demir/shiptest/proc/register_pipe_node_orientations()
	for(var/type_path in typesof(/obj/machinery/atmospherics/pipe/simple))
		for(var/direction in GLOB.alldirs)
			var/openings = direction
			if(direction & (NORTH | SOUTH) && !(direction & (EAST | WEST)))
				openings = NORTH | SOUTH
			else if(direction & (EAST | WEST) && !(direction & (NORTH | SOUTH)))
				openings = EAST | WEST
			demir_node_orientation(type_path, direction, openings)
	for(var/type_path in typesof(/obj/machinery/atmospherics/pipe/manifold))
		for(var/direction in GLOB.cardinals)
			demir_node_orientation(type_path, direction, ALL_CARDINALS & ~direction)
	for(var/type_path in typesof(/obj/machinery/atmospherics/pipe/manifold4w))
		for(var/direction in GLOB.cardinals)
			demir_node_orientation(type_path, direction, ALL_CARDINALS)

// Same dpdir as /obj/structure/disposalpipe/Initialize(). Bent pipes are diagonal and use dir alone.
/datum/demir/shiptest/proc/register_disposal_node_orientations()
	for(var/obj/structure/disposalpipe/pipe_type as anything in typesof(/obj/structure/disposalpipe))
		var/type_dirs = initial(pipe_type.initialize_dirs)
		for(var/direction in GLOB.alldirs)
			var/init_dirs = ISDIAGONALDIR(direction) ? NONE : type_dirs
			var/openings = 0
			if(init_dirs != DISP_DIR_NONE)
				openings = direction
				if(init_dirs & DISP_DIR_LEFT)
					openings |= turn(direction, 90)
				if(init_dirs & DISP_DIR_RIGHT)
					openings |= turn(direction, -90)
				if(init_dirs & DISP_DIR_FLIP)
					openings |= turn(direction, 180)
			demir_node_orientation(pipe_type, direction, openings)

/datum/demir/shiptest/ui(atom/target)
	if(!imgui_begin("shiptest"))
		imgui_end()
		return

	imgui_separator("Baking")
	var/smoothed = imgui_checkbox("Smooth walls", src.smooth)
	if(smoothed != src.smooth)
		src.smooth = smoothed
		demir_rebake(DEMIR_BAKE_APPEARANCE)

	var/lit = imgui_checkbox("Lighting", src.lighting)
	if(lit != src.lighting)
		src.lighting = lit
		demir_rebake(DEMIR_BAKE_LIGHT)
		demir_rebake(DEMIR_BAKE_APPEARANCE, DEMIR_GROUP_LIGHTS)

	var/movable = imgui_checkbox("Movable lights", src.movable_lights)
	if(movable != src.movable_lights)
		src.movable_lights = movable
		demir_rebake(DEMIR_BAKE_APPEARANCE)

	imgui_separator("Under-floor")
	var/cables = imgui_checkbox("Cables", src.show_cables)
	if(cables != src.show_cables)
		src.show_cables = cables
		demir_rebake(DEMIR_BAKE_APPEARANCE, DEMIR_GROUP_CABLES)

	var/pipes = imgui_checkbox("Pipes", src.show_pipes)
	if(pipes != src.show_pipes)
		src.show_pipes = pipes
		demir_rebake(DEMIR_BAKE_APPEARANCE, DEMIR_GROUP_PIPES)

	var/disposals = imgui_checkbox("Disposals", src.show_disposals)
	if(disposals != src.show_disposals)
		src.show_disposals = disposals
		demir_rebake(DEMIR_BAKE_APPEARANCE, DEMIR_GROUP_DISPOSALS)

	var/fade = imgui_checkbox("Semitransparent", src.fade_underfloor)
	if(fade != src.fade_underfloor)
		src.fade_underfloor = fade
		demir_rebake(DEMIR_BAKE_APPEARANCE, DEMIR_GROUP_UNDERFLOOR)

	imgui_separator("Power")
	var/powered_all = imgui_checkbox("All areas powered", src.power_all)
	if(powered_all != src.power_all)
		src.power_all = powered_all
		demir_rebake(DEMIR_BAKE_LIGHT, DEMIR_GROUP_POWER)
		demir_rebake(DEMIR_BAKE_APPEARANCE, DEMIR_GROUP_POWER)

	var/switched_on = imgui_checkbox("Lights switched on", src.lights_switched_on)
	if(switched_on != src.lights_switched_on)
		src.lights_switched_on = switched_on
		demir_rebake(DEMIR_BAKE_LIGHT, DEMIR_GROUP_LIGHTS)
		demir_rebake(DEMIR_BAKE_APPEARANCE, DEMIR_GROUP_LIGHTS)

	imgui_separator("Shuttles")
	var/docks = imgui_checkbox("Show all docking port areas", src.show_dock_areas)
	if(docks != src.show_dock_areas)
		src.show_dock_areas = docks
		demir_rebake(DEMIR_BAKE_HIGHLIGHT, DEMIR_GROUP_DOCKS)

	imgui_end()

/datum/demir/shiptest/prepare(atom/target)
	target.demir_prepare_state()

/datum/demir/shiptest/bake(atom/target)
	target.demir_bake_appearance()
	target.demir_finish_appearance()
	target.demir_tag_emissive()

/datum/demir/shiptest/light(atom/target)
	target.demir_apply_light()

/datum/demir/shiptest/connections(atom/target)
	return target.demir_connections()

/datum/demir/shiptest/highlights(atom/target)
	return target.demir_highlights()

// prepare(): the parts of Initialize() the icon code depends on

/atom/proc/demir_prepare_state()
	demir_prepare_smoothing()

// Same as the smoothing part of /atom/Initialize().
/atom/proc/demir_prepare_smoothing()
	if(length(smoothing_groups))
		SET_BITFLAG_LIST(smoothing_groups)
	if(length(canSmoothWith))
		if(canSmoothWith[length(canSmoothWith)] > MAX_S_TURF)
			smoothing_flags |= SMOOTH_OBJ
		SET_BITFLAG_LIST(canSmoothWith)
	if(length(no_connector_typecache))
		no_connector_typecache = SSicon_smooth.get_no_connector_typecache(type, no_connector_typecache, connector_strict_typing)
	if(uses_integrity && isnull(atom_integrity))
		atom_integrity = max_integrity

// The bake skips New(), where areas set up their power bookkeeping.
/area/demir_prepare_state()
	New()
	return ..()

// Same as /obj/machinery/atmospherics/New(), minus the pipenet processing.
/obj/machinery/atmospherics/demir_prepare_state()
	..()
	if(pipe_flags & PIPING_CARDINAL_AUTONORMALIZE)
		normalize_cardinal_directions()
	nodes = new /list(device_type)
	SetInitDirections()

// Created in New(), and update_overlays() has no null check for it.
/obj/machinery/atmospherics/pipe/manifold4w/demir_prepare_state()
	..()
	center = mutable_appearance(icon, "manifold4w_center")

// Same as the area colours in the fixture's Initialize(). The roundstart breakage roll is left out.
/obj/machinery/light/demir_prepare_state()
	..()
	var/area/local_area = get_area(src)
	if(!local_area || bulb_colour != initial(bulb_colour))
		return
	if(istype(src, /obj/machinery/light/small))
		bulb_colour = local_area.lighting_colour_bulb
	else
		bulb_colour = local_area.lighting_colour_tube

/obj/machinery/light_switch/demir_prepare_state()
	..()
	if(istext(area))
		area = text2path(area)
	if(ispath(area))
		area = GLOB.areas_by_type[area]
	if(!area)
		area = get_area(src)

/obj/item/flashlight/demir_prepare_state()
	..()
	if(icon_state == "[initial(icon_state)]-on")
		on = TRUE
	if(on)
		icon_state = "[initial(icon_state)]-on"
		light_on = TRUE

// Same light color as in update_appearance(). An unset or unknown color is random in game and keeps the default look.
/obj/structure/marker_beacon/demir_prepare_state()
	..()
	var/list/beacon_colors = GLOB.marker_beacon_colors
	if(picked_color && beacon_colors[picked_color])
		light_color = beacon_colors[picked_color]

// Cables read d1 and d2 from the mapped icon_state in Initialize().
/obj/structure/cable/demir_prepare_state()
	..()
	var/dash = findtext(icon_state, "-")
	d1 = text2num(copytext(icon_state, 1, dash))
	d2 = text2num(copytext(icon_state, dash + 1))
	var/list/cable_colors = GLOB.cable_colors
	if(cable_colors[cable_color])
		cable_color = cable_colors[cable_color]

// bake(): appearance

/atom/proc/demir_bake_smoothing()
	var/datum/demir/shiptest/profile = demir_profile()
	if(!profile.smooth || !(smoothing_flags & (SMOOTH_CORNERS | SMOOTH_BITMASK)))
		return
	smooth_icon()

/atom/proc/demir_bake_appearance()
	demir_bake_smoothing()

/obj/structure/cable/demir_bake_appearance()
	update_appearance()
	return ..()

/obj/structure/marker_beacon/demir_bake_appearance()
	var/list/beacon_colors = GLOB.marker_beacon_colors
	if(picked_color && beacon_colors[picked_color])
		update_icon_state()
	return ..()

// Plated catwalks turn smoothing off and add the tile frame in update_appearance().
/obj/structure/catwalk/demir_bake_appearance()
	update_appearance()
	return ..()

// These turfs swap to a larger smoothed icon and center it in Initialize().
// Some already have the offset in the map view (MAP_SWITCH). A baked pixel_x replaces that value, a transform would add to it.
/turf/proc/demir_bake_smooth_icon(new_icon, offset)
	var/datum/demir/shiptest/profile = demir_profile()
	if(!new_icon || !(smoothing_flags & (SMOOTH_CORNERS | SMOOTH_BITMASK)))
		return
	// With smoothing off, only turfs mapped with the large icon need centering.
	if(!profile.smooth && icon != new_icon)
		return
	icon = new_icon
	pixel_x = offset
	pixel_y = offset

/turf/open/floor/plating/asteroid/demir_bake_appearance()
	demir_bake_smooth_icon(smooth_icon, -19)
	return ..()

// The game picks one of smooth_icons at random.
/turf/open/floor/plating/asteroid/snow/demir_bake_appearance()
	demir_bake_smooth_icon(smooth_icons[1], -19)
	return ..()

/turf/open/floor/grass/ship/demir_bake_appearance()
	demir_bake_smooth_icon(smooth_icon, -19)
	return ..()

/turf/open/floor/plating/ashplanet/demir_bake_appearance()
	demir_bake_smooth_icon(smooth_icon, -4)
	return ..()

/obj/structure/closet/demir_bake_appearance()
	update_appearance(UPDATE_ICON)
	return ..()

// atmosinit() finds the nodes and redraws the device. It does not build pipe networks.
/obj/machinery/atmospherics/demir_bake_appearance()
	atmosinit()
	return ..()

/obj/machinery/light/demir_bake_appearance()
	var/datum/demir/shiptest/profile = demir_profile()
	if(profile.lighting)
		update_appearance(UPDATE_ICON)
	return ..()

// These redraws read subsystem or reagent state that the bake does not set up.
/obj/machinery/demir_bake_appearance()
	var/static/list/skipped_types = list(
		/obj/machinery/atmospherics,
		/obj/machinery/power/solar,
		/obj/machinery/power/smes,
		/obj/machinery/newscaster,
		/obj/machinery/portable_atmospherics/canister,
		/obj/machinery/chem_master,
		/obj/machinery/computer/station_alert,
		/obj/machinery/status_display,
		/obj/machinery/jukebox,
		/obj/machinery/oven,
	)
	if(!is_type_in_list(src, skipped_types))
		update_appearance()
	return ..()

/obj/machinery
	var/demir_calculating_light = FALSE

// power_change() also redraws the machine. Skipped during the light pass, so the appearance bake
// exports the overlays instead of keeping them in the mapped appearance.
/obj/machinery/update_appearance(updates = ALL)
	if(demir_calculating_light)
		return
	return ..()

/proc/demir_area_powered(area/A, chan)
	var/datum/demir/shiptest/profile = demir_profile()
	if(profile.power_all)
		return TRUE
	return A && !A.requires_power

/area/powered(chan)
	return demir_area_powered(src, chan)

/obj/machinery/light/has_power()
	var/area/local_area = get_area(src)
	if(!local_area)
		return FALSE
	var/datum/demir/shiptest/profile = demir_profile()
	return (profile.lights_switched_on || local_area.lightswitch) && demir_area_powered(local_area, AREA_USAGE_LIGHT)

// The overlay cache is a static var read through a null reference, which a bake cannot do.
/proc/get_airlock_overlay(icon_state, icon_file)
	var/static/list/demir_airlock_overlays = list()
	var/iconkey = "[icon_state][icon_file]"
	if(!(. = demir_airlock_overlays[iconkey]))
		. = demir_airlock_overlays[iconkey] = mutable_appearance(icon_file, icon_state)

// The undertile element hides these on COMSIG_OBJ_HIDE when the turf is intact. Null means the
// element never applies to the type.
/atom/movable/proc/demir_underfloor_shown()
	return null

/obj/structure/cable/demir_underfloor_shown()
	var/datum/demir/shiptest/profile = demir_profile()
	return profile.show_cables

/obj/machinery/power/terminal/demir_underfloor_shown()
	var/datum/demir/shiptest/profile = demir_profile()
	return profile.show_cables

/obj/machinery/atmospherics/pipe/demir_underfloor_shown()
	var/datum/demir/shiptest/profile = demir_profile()
	return hide ? profile.show_pipes : null

/obj/machinery/duct/demir_underfloor_shown()
	var/datum/demir/shiptest/profile = demir_profile()
	return profile.show_pipes

/obj/structure/disposalpipe/demir_underfloor_shown()
	var/datum/demir/shiptest/profile = demir_profile()
	return profile.show_disposals

/obj/structure/disposalconstruct/demir_underfloor_shown()
	var/datum/demir/shiptest/profile = demir_profile()
	return profile.show_disposals

/atom/movable/proc/demir_apply_underfloor()
	var/shown = demir_underfloor_shown()
	if(isnull(shown))
		return
	var/turf/our_turf = loc
	if(!isturf(our_turf) || !our_turf.intact)
		return
	if(!shown)
		alpha = 0
		return
	var/datum/demir/shiptest/profile = demir_profile()
	if(profile.fade_underfloor)
		alpha = ALPHA_UNDERTILE

/atom/movable/proc/demir_add_overlay_light()
	var/datum/demir/shiptest/profile = demir_profile()
	if(!profile.movable_lights)
		return
	switch(light_system)
		if(MOVABLE_LIGHT)
			AddComponent(/datum/component/overlay_lighting)
		if(MOVABLE_LIGHT_DIRECTIONAL)
			AddComponent(/datum/component/overlay_lighting, is_directional = TRUE)

/atom/proc/demir_finish_appearance()
	return

/atom/movable/demir_finish_appearance()
	demir_add_overlay_light()
	demir_apply_underfloor()

// rmd computes static light itself from the demir_light_* vars, and draws no filters.
/atom/update_light()
	return

/atom/update_filters()
	return

// 1 for an emissive mask, -1 for an emissive blocker. The game draws both with a color matrix.
/proc/demir_emissive_role(color)
	if(!islist(color))
		return 0
	var/list/color_matrix = color
	if(color_matrix[17] || color_matrix[18])
		return 1
	if(color_matrix[16] && !color_matrix[19])
		return -1
	return 0

/image/proc/demir_tag_emissive()
	if(plane == EMISSIVE_PLANE)
		var/role = demir_emissive_role(color)
		if(role > 0)
			demir_emissive = TRUE
		else if(role < 0)
			demir_emissive_blocker = TRUE
	else if(plane == EMISSIVE_BLOCKER_PLANE)
		demir_emissive_blocker = TRUE
	else if(plane == O_LIGHTING_VISUAL_PLANE)
		demir_overlay_light = 1
	else if(plane == LIGHTING_PLANE)
		if(blend_mode == BLEND_ADD)
			demir_overlay_light = 1
		else if(blend_mode == BLEND_SUBTRACT)
			demir_overlay_light = -1
		else
			alpha = 0
	for(var/image/underlay in underlays)
		underlay.demir_tag_emissive()
	for(var/image/overlay in overlays)
		overlay.demir_tag_emissive()

/atom/proc/demir_tag_emissive()
	if(plane == EMISSIVE_PLANE)
		var/role = demir_emissive_role(color)
		if(role > 0)
			demir_emissive = TRUE
		else if(role < 0)
			demir_emissive_blocker = TRUE
	for(var/image/underlay in underlays)
		underlay.demir_tag_emissive()
	for(var/image/overlay in overlays)
		overlay.demir_tag_emissive()

// light(): static light sources

/atom/proc/demir_apply_light()
	if(light_system != STATIC_LIGHT || !light_on || !light_range || !light_power)
		return
	demir_light_range = max(light_range, MINIMUM_USEFUL_LIGHT_RANGE)
	demir_light_power = light_power
	demir_light_color = light_color

// A border object blocks only one side, and rmd only checks whether the whole tile is blocked.
/atom/movable/demir_apply_light()
	if(opacity && (flags_1 & ON_BORDER_1))
		demir_blocks_light = 0
	return ..()

/obj/machinery/demir_apply_light()
	demir_calculating_light = TRUE
	demir_power_change()
	demir_calculating_light = FALSE
	return ..()

/obj/machinery/proc/demir_power_change()
	if(powered(power_channel))
		machine_stat &= ~NOPOWER
	else
		machine_stat |= NOPOWER

// Same as update() for a working fixture, without the burn-out roll and the static power draw.
/obj/machinery/light/demir_power_change()
	var/datum/demir/shiptest/profile = demir_profile()
	on = profile.lighting && status == LIGHT_OK && has_power()
	if(!on)
		set_light(0)
		return
	set_light(brightness, bulb_power, color || bulb_colour)

/turf/open/openspace
	demir_z_transparent = 1

/turf/open/floor/glass
	demir_z_transparent = 1

/area/demir_apply_light()
	var/datum/demir/shiptest/profile = demir_profile()
	demir_fullbright = !profile.lighting || !static_lighting
	demir_ambient_color = base_lighting_color
	demir_ambient_power = base_lighting_alpha / 255

// connections(): buttons and the doors they control

/proc/demir_connection(kind, value, roles)
	var/list/connections = list()
	if(isnum(value))
		connections["[kind]:number:[value]"] = roles
	else if(istext(value))
		connections["[kind]:text:[value]"] = roles
	return connections

/atom/proc/demir_connections()
	return list()

/obj/machinery/button/demir_connections()
	var/kind = ispath(device_type, /obj/item/assembly/control/airlock) ? "airlock" : "poddoor"
	return demir_connection(kind, id, DEMIR_CONNECTION_SOURCE)

/obj/machinery/door/poddoor/demir_connections()
	return demir_connection("poddoor", id, DEMIR_CONNECTION_TARGET)

/obj/machinery/door/airlock/demir_connections()
	return demir_connection("airlock", id_tag, DEMIR_CONNECTION_TARGET)

// highlights(): docking port bounds

/atom/proc/demir_highlights()
	return null

/obj/docking_port/demir_highlights()
	if(width < 1 || height < 1)
		return null
	var/datum/demir/shiptest/profile = demir_profile()
	var/when = DEMIR_HIGHLIGHT_SELECTED | DEMIR_HIGHLIGHT_HOVERED
	if(profile.show_dock_areas)
		when |= DEMIR_HIGHLIGHT_ALWAYS
	// Two opposite corners in no particular order.
	var/list/corners = return_coords(0, 0)
	return list(list(
		"x" = min(corners[1], corners[3]),
		"y" = min(corners[2], corners[4]),
		"width" = abs(corners[3] - corners[1]) + 1,
		"height" = abs(corners[4] - corners[2]) + 1,
		"color" = "#ff8000",
		"when" = when,
		"label" = name || "docking port",
	))

#undef DEMIR_GROUP_CABLES
#undef DEMIR_GROUP_PIPES
#undef DEMIR_GROUP_DISPOSALS
#undef DEMIR_GROUP_LIGHTS
#undef DEMIR_GROUP_POWER
#undef DEMIR_GROUP_DOCKS
#undef DEMIR_GROUP_UNDERFLOOR
#undef DEMIR_NODE_BLOCKERS

#endif
