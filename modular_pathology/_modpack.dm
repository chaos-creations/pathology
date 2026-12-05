/// One modpack per folder in modular_pathology/. Subtypes are found and initialized by SSmodpacks.
/datum/modpack
	/// Unique name, shown in the "Modpacks List" verb.
	var/name
	/// Short description for the modpack list.
	var/desc
	/// Authors of the modpack.
	var/author
	/// Excluded from the "Modpacks List" verb.
	var/hidden = FALSE

/// Returns an error string to abort loading, or null on success.
/datum/modpack/proc/pre_initialize()
	if(!name)
		return "Modpack name is unset."

/// Runs after every modpack has pre-initialized.
/datum/modpack/proc/initialize()
	return

/// Runs after every modpack has initialized, for behavior that depends on other modpacks.
/datum/modpack/proc/post_initialize()
	return
