/datum/mutation/human/chameleon/on_losing(mob/living/carbon/human/owner)
	. = ..()
	if(owner)
		UnregisterSignal(owner, COMSIG_HUMAN_EARLY_UNARMED_ATTACK)
