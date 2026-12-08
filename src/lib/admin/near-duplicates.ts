/**
 * Collection names that look like one series but do not link up, such as
 * ALCO and ALCOVE or RECTO and RECTO S, for the Collections screen to warn
 * about. Nothing is linked automatically: staff decide, by setting a Series.
 *
 * Two names are flagged when one, ignoring case, spacing and punctuation,
 * starts with the other (at least 3 characters), and neither collection
 * has a Series set. Setting one, even to its own name, is the decision, so
 * the warning goes away.
 */
export interface NamedCollection {
  id: string;
  name: string;
  series: string;
  categoryName: string;
}

const key = (name: string) => name.toLowerCase().replace(/[^a-z0-9]/g, "");

export function nearDuplicates<T extends NamedCollection>(collections: T[]): Array<[T, T]> {
  const open = collections
    .filter((c) => c.series.trim() === "" && key(c.name).length >= 3)
    .sort((a, b) => key(a.name).length - key(b.name).length || a.name.localeCompare(b.name));
  const pairs: Array<[T, T]> = [];
  for (let i = 0; i < open.length; i++) {
    for (let j = i + 1; j < open.length; j++) {
      const short = key(open[i]!.name);
      const long = key(open[j]!.name);
      if (short !== long && long.startsWith(short)) pairs.push([open[i]!, open[j]!]);
    }
  }
  return pairs;
}
