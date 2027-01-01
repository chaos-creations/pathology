/// The overlay follows its owner's plane when a turf above shows the owner.
/datum/controller/subsystem/vis_overlays/_create_new_vis_overlay(icon, iconstate, layer, plane, dir, alpha, add_appearance_flags)
	var/obj/effect/overlay/vis/overlay = ..()
	if(plane == GAME_PLANE || plane == FLOOR_PLANE)
		overlay.vis_flags |= VIS_INHERIT_PLANE
	return overlay
