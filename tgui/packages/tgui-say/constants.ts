/** Window sizes in pixels */
export enum WINDOW_SIZES {
  small = 30,
  medium = 50,
  large = 70,
  width = 231,
}

/** Line lengths for autoexpand */
export enum LINE_LENGTHS {
  small = 22,
  medium = 45,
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
  ':m ': 'Med',
  ':n ': 'Sci',
  ':o ': 'AI',
  ':s ': 'Sec',
  ':t ': 'Synd',
  ':u ': 'Supp',
  ':v ': 'Svc',
  ':y ': 'CCom',
  // PATHOLOGY ADDITION START - cyrillic_fixes: Cyrillic radio prefixes (same keys on the russian layout)
  ':ф ': 'Hive',
  ':и ': 'io',
  ':с ': 'Cmd',
  ':у ': 'Engi',
  ':ь ': 'Med',
  ':т ': 'Sci',
  ':щ ': 'AI',
  ':ы ': 'Sec',
  ':е ': 'Synd',
  ':г ': 'Supp',
  ':м ': 'Svc',
  ':н ': 'CCom',
  // PATHOLOGY ADDITION END
} as const;
