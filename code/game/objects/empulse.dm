/// Turfs an EMP from this turf can't affect, associated with TRUE. Null when there are none.
/turf/proc/get_emp_shielded_turfs(range, turf/projected_from) // PATHOLOGY ADDITION - malignant_tumor: EMP shielding
	return

/proc/empulse(turf/epicenter, heavy_range, light_range, log=0, turf/projected_from) // PATHOLOGY EDIT - malignant_tumor: EMP shielding (original: light_range, log=0))
	if(!epicenter)
		return

	if(!isturf(epicenter))
		epicenter = get_turf(epicenter.loc)

	if(log)
		message_admins("EMP with size ([heavy_range], [light_range]) in area [epicenter.loc.name] ")
		log_game("EMP with size ([heavy_range], [light_range]) in area [epicenter.loc.name] ")

	if(heavy_range > 1)
		new /obj/effect/temp_visual/emp/pulse(epicenter)

	if(heavy_range > light_range)
		light_range = heavy_range

	var/list/shielded = epicenter.get_emp_shielded_turfs(light_range, projected_from) // PATHOLOGY ADDITION - malignant_tumor: EMP shielding
	for(var/A in spiral_range(light_range, epicenter))
		var/atom/T = A
		if(shielded && shielded[get_turf(T)]) // PATHOLOGY ADDITION - malignant_tumor: EMP shielding
			continue
		var/distance = get_dist(epicenter, T)
		if(distance < 0)
			distance = 0
		if(distance < heavy_range)
			T.emp_act(EMP_HEAVY)
		else if(distance == heavy_range)
			if(prob(50))
				T.emp_act(EMP_HEAVY)
			else
				T.emp_act(EMP_LIGHT)
		else if(distance <= light_range)
			T.emp_act(EMP_LIGHT)
	return 1
