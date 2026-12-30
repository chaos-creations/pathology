// UPSTREAM FIX: the parent appends the species to every limb path, but tails have no such subtype.
/obj/machinery/limbgrower/create_buildpath()
	if(ispath(being_built.build_path, /obj/item/bodypart/tail))
		return being_built.build_path
	return ..()
