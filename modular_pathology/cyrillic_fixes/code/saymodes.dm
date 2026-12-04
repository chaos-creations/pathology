/// Russian layout aliases for saymode keys (same physical key as the english one).
/// Radio channel keys already have russian aliases upstream, in GLOB.department_radio_keys.
GLOBAL_LIST_INIT(ru_saymode_key_aliases, list(
	"ф" = MODE_KEY_ALIEN,
	"и" = MODE_KEY_BINARY,
	"п" = MODE_KEY_CHANGELING,
	"р" = MODE_KEY_HOLOPAD,
	"ч" = MODE_KEY_VOCALCORDS,
))

/datum/controller/subsystem/radio/PreInit()
	. = ..()
	for(var/ru_key in GLOB.ru_saymode_key_aliases)
		var/datum/saymode/saymode = saymodes[GLOB.ru_saymode_key_aliases[ru_key]]
		if(saymode)
			saymodes[ru_key] = saymode
