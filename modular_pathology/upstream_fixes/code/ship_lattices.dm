/// Landing puts the ground under the lattices of a ship, and any floor removes the lattice on it. They stay where the ship has no floor of its own.
/turf/RemoveLattice()
	var/area/ship/ship_area = loc
	if(istype(ship_area) && ship_area.mobile_port && ship_area.get_missing_shuttles(src) > 0)
		return
	return ..()
