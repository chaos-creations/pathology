/** Window sizes in pixels */
export enum WindowSize {
  Small = 30,
  Medium = 50,
  Large = 70,
  Width = 231,
}

/** Line lengths for autoexpand */
export enum LineLength {
  Small = 20,
  Medium = 39,
  Large = 59,
}

/**
 * Radio prefixes.
 * Displays the name in the left button, tags a css class.
 */
export const RADIO_PREFIXES = {
  ':a ': 'Hive',
  ':b ': 'io',
  ':c ': 'Cmd',
  ':e ': 'Engi',
  ':g ': 'Cling',
  ':m ': 'Med',
  ':n ': 'Sci',
  ':o ': 'AI',
  ':p ': 'Ent',
  ':s ': 'Sec',
  ':t ': 'Synd',
  ':u ': 'Supp',
  ':v ': 'Svc',
  ':y ': 'CCom',
  // PATHOLOGY ADDITION START - Cyrillic radio prefixes (same keys on the russian layout)
  ':ф ': 'Hive',
  ':и ': 'io',
  ':с ': 'Cmd',
  ':у ': 'Engi',
  ':п ': 'Cling',
  ':ь ': 'Med',
  ':т ': 'Sci',
  ':щ ': 'AI',
  ':з ': 'Ent',
  ':ы ': 'Sec',
  ':е ': 'Synd',
  ':г ': 'Supp',
  ':м ': 'Svc',
  ':н ': 'CCom',
  // PATHOLOGY ADDITION END
} as const;
