SUBSYSTEM_DEF(modpacks)
	name = "Modpacks"
	init_order = INIT_ORDER_TEXT + 1
	flags = SS_NO_FIRE
	/// name -> /datum/modpack
	var/list/loaded_modpacks = list()

/datum/controller/subsystem/modpacks/Initialize(timeofday)
	var/list/datum/modpack/all_modpacks = list()
	for(var/modpack_type in subtypesof(/datum/modpack))
		var/datum/modpack/package = new modpack_type
		var/fail_msg = package.pre_initialize()
		if(fail_msg)
			CRASH("Modpack [modpack_type] failed to pre-initialize: [fail_msg]")
		if(loaded_modpacks[package.name])
			CRASH("Duplicate modpack name [package.name] ([modpack_type]).")
		loaded_modpacks[package.name] = package
		all_modpacks += package

	// Two more stages, so a modpack can react to the presence of other modpacks.
	for(var/datum/modpack/package as anything in all_modpacks)
		var/fail_msg = package.initialize()
		if(fail_msg)
			CRASH("Modpack [package.name] failed to initialize: [fail_msg]")
	for(var/datum/modpack/package as anything in all_modpacks)
		var/fail_msg = package.post_initialize()
		if(fail_msg)
			CRASH("Modpack [package.name] failed to post-initialize: [fail_msg]")

	return ..()

/client/verb/modpacks_list()
	set name = "Modpacks List"
	set category = "OOC"

	if(!mob || !SSmodpacks.initialized)
		return

	if(!length(SSmodpacks.loaded_modpacks))
		to_chat(src, span_notice("This server has no modpacks."))
		return

	var/list/content = list("<center><b><font size=3>Modpacks</font></b></center><hr>")
	for(var/modpack_name in SSmodpacks.loaded_modpacks)
		var/datum/modpack/package = SSmodpacks.loaded_modpacks[modpack_name]
		if(package.hidden)
			continue
		content += "<div class='statusDisplay'><center><b>[html_encode(package.name)]</b></center>"
		if(package.desc)
			content += "<br>Description: [html_encode(package.desc)]"
		if(package.author)
			content += "<br><i>Author: [html_encode(package.author)]</i>"
		content += "</div><br>"

	var/datum/browser/popup = new(mob, "modpacks_list", "Modpacks", 480, 580)
	popup.set_content(content.Join())
	popup.open()
