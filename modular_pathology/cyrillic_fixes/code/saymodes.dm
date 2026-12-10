/// Latin letter -> Cyrillic letter on the same physical key (QWERTY -> JCUKEN).
GLOBAL_LIST_INIT(en_to_ru_layout, list(
	"q" = "й", "w" = "ц", "e" = "у", "r" = "к", "t" = "е", "y" = "н", "u" = "г", "i" = "ш", "o" = "щ", "p" = "з",
	"a" = "ф", "s" = "ы", "d" = "в", "f" = "а", "g" = "п", "h" = "р", "j" = "о", "k" = "л", "l" = "д",
	"z" = "я", "x" = "ч", "c" = "с", "v" = "м", "b" = "и", "n" = "т", "m" = "ь",
))

/// Returns the key typed on a Russian layout, or null if it has a character with no Cyrillic counterpart.
/proc/en_key_to_ru_layout(key)
	. = ""
	for(var/i in 1 to length_char(key))
		var/ru_char = GLOB.en_to_ru_layout[copytext_char(key, i, i + 1)]
		if(!ru_char)
			return null
		. += ru_char

/// Adds a Russian layout alias for every Latin key of `keys`, unless that alias is already a key.
/proc/add_ru_layout_aliases(list/keys)
	for(var/key in keys.Copy())
		var/ru_key = en_key_to_ru_layout(key)
		if(ru_key && !(ru_key in keys))
			keys[ru_key] = keys[key]

// Not in SSradio/PreInit(): it runs before GLOB is initialized.
/datum/modpack/cyrillic_fixes/initialize()
	. = ..()
	add_ru_layout_aliases(GLOB.department_radio_keys)
	add_ru_layout_aliases(SSradio.saymodes)
