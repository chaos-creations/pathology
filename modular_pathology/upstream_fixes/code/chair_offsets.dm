// Mobs sitting in a chair take the chair's pixel offset.

/// Moves the mob's sprite by the chair's offset, or back when it is no longer buckled to the chair.
/obj/structure/chair/proc/shift_buckled_mob(mob/living/sitter, buckled)
	var/sign = buckled ? 1 : -1
	if(buckled)
		LAZYSET(sitter_offsets, sitter, list(pixel_x, pixel_y))
	var/list/offsets = LAZYACCESS(sitter_offsets, sitter)
	if(!offsets)
		return
	sitter.set_base_pixel_x(sitter.base_pixel_x + offsets[1] * sign)
	sitter.set_base_pixel_y(sitter.base_pixel_y + offsets[2] * sign)
	if(!buckled)
		LAZYREMOVE(sitter_offsets, sitter)

/obj/structure/chair
	/// Offsets given to the buckled mobs: mob = list(x, y).
	var/list/sitter_offsets

/obj/structure/chair/buckle_mob(mob/living/M, force, check_loc)
	. = ..()
	if(.)
		shift_buckled_mob(M, TRUE)

/obj/structure/chair/unbuckle_mob(mob/living/buckled_mob, force)
	. = ..()
	if(.)
		shift_buckled_mob(buckled_mob, FALSE)
