// Cyrillic versions of speech effects. slur(), stutter(), muffle() and unintelligize() are edited in place in upstream files.

/// Sounds slur() replaces, lowercase letter = replacement.
GLOBAL_LIST_INIT(cyrillic_slur_sounds, list(
	"с" = "ш", "з" = "ж", "ч" = "щ", "ц" = "с", "о" = "у", "а" = "аа",
))

/// Returns the muffled sound for a Cyrillic letter, or null for any other character.
/proc/muffle_cyrillic_letter(char)
	var/static/regex/cyrillic_letter = regex(@"[А-Яа-яЁё]")
	if(!cyrillic_letter.Find(char))
		return null
	. = pick("м", "н", "х", "ф")
	if(char != lowertext(char))
		. = uppertext(.)

/mob/living/carbon/handle_tongueless_speech(mob/living/carbon/speaker, list/speech_args)
	. = ..()
	var/static/regex/tongueless_lower = regex(@"[гднтке]+", "g")
	var/static/regex/tongueless_upper = regex(@"[ГДНТКЕ]+", "g")
	var/message = speech_args[SPEECH_MESSAGE]
	if(message[1] != "*")
		message = tongueless_lower.Replace(message, pick("аа", "оо", "'"))
		speech_args[SPEECH_MESSAGE] = tongueless_upper.Replace(message, pick("АА", "ОО", "'"))

/obj/item/organ/tongue/lizard/handle_speech(datum/source, list/speech_args)
	. = ..()
	var/datum/language/language = speech_args[SPEECH_LANGUAGE]
	if(initial(language.flags) & NO_HISS)
		return
	speech_args[SPEECH_MESSAGE] = stretch_letters(speech_args[SPEECH_MESSAGE], list("с", "С", "ш", "Ш"))

/obj/item/organ/tongue/fly/handle_speech(datum/source, list/speech_args)
	. = ..()
	speech_args[SPEECH_MESSAGE] = stretch_letters(speech_args[SPEECH_MESSAGE], list("з", "З", "ж", "Ж"))

/// Makes every run of each of `letters` three letters long. Leaves emotes alone.
/proc/stretch_letters(message, list/letters)
	if(message[1] == "*")
		return message
	for(var/letter in letters)
		var/regex/letter_run = regex("[letter]+", "g")
		message = letter_run.Replace(message, "[letter][letter][letter]")
	return message

// Replaces the upstream proc, which reads the message by bytes.
/obj/item/organ/tongue/snail/handle_speech(datum/source, list/speech_args)
	var/static/regex/any_letter = regex(@"([A-Za-zА-Яа-яЁё])", "g")
	speech_args[SPEECH_MESSAGE] = any_letter.Replace(speech_args[SPEECH_MESSAGE], "$1$1$1")
