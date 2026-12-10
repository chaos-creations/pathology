/datum/controller/subsystem/points_of_interest/make_point_of_interest(atom/new_poi)
	if(points_of_interest_by_target_ref[REF(new_poi)])
		return
	return ..()
