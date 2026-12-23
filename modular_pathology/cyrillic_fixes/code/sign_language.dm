// Upstream's regex (code/_globalvars/regexes.dm) with Cyrillic letters: its \l matches only Latin ones.
/datum/modpack/cyrillic_fixes/initialize()
	. = ..()
	GLOB.sign_language_words = regex(@"(?<=[A-Za-zА-Яа-яЁё])[A-Za-zА-Яа-яЁё]|[A-Za-zА-Яа-яЁё](?=[A-Za-zА-Яа-яЁё])|(?<=[A-Za-zА-Яа-яЁё][A-Za-zА-Яа-яЁё])[^A-Za-zА-Яа-яЁё\s]|[^A-Za-zА-Яа-яЁё\s](?=[A-Za-zА-Яа-яЁё][A-Za-zА-Яа-яЁё])", "g")
