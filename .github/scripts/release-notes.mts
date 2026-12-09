/// <reference lib="es2023" />
// Writes the release.json the dashboard's POST /api/v1/releases takes, for one git tag
// (.agents/rules/release-changelog.md, .docs/how-to/send-release-changelog-from-ci.md).
//
//   node .github/scripts/release-notes.mts <tag> [--out release.json]
//
// When `.changelog/<tag>.md` exists, its Markdown is the notes (a first `# ` heading is the
// release's name). Otherwise the notes are written from the Conventional Commits since the
// previous tag of the same series: features, fixes and improvements are listed in plain words,
// grouped by scope; refactors and style changes are left out; docs, chores, CI, tests and build
// changes are merged into one "Behind the scenes" line. No dependency: Node.js 23.6+ (which
// strips the types) and git only. Keep this file the same in every repository that has it.

import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import process from 'node:process';

interface Change {
  /** The commit scope in plain words; empty for none. */
  area: string;
  text: string;
}

interface Notes {
  name?: string;
  notes: string;
}

const SECTIONS = {
  breaking: 'Breaking changes',
  feat: 'New',
  perf: 'Improvements',
  fix: 'Fixes',
  other: 'Other changes',
} as const;
type Section = keyof typeof SECTIONS;

/** Merged into the single "Behind the scenes" line, by what a reader calls them. */
const BEHIND_THE_SCENES: Record<string, string> = {
  docs: 'documentation',
  test: 'tests',
  ci: 'CI',
  build: 'build tooling',
  chore: 'maintenance',
  deps: 'dependencies',
};

/** Left out: they change no behaviour a user can see. */
const DROPPED = new Set(['refactor', 'style', 'revert', 'wip']);

const ACRONYMS = new Set(['ai', 'api', 'ci', 'cli', 'mcp', 'pdf', 'sdk', 'seo', 'ui', 'url', 'ux']);

const args = process.argv.slice(2);
const outIndex = args.indexOf('--out');
const out = outIndex === -1 ? undefined : args[outIndex + 1];
const tag = args.find(
  (arg, index) => !arg.startsWith('--') && (outIndex === -1 || index !== outIndex + 1),
);
if (!tag) {
  process.stderr.write(
    'Usage: node .github/scripts/release-notes.mts <tag> [--out release.json]\n',
  );
  process.exit(1);
}

const git = (...gitArgs: string[]): string =>
  execFileSync('git', gitArgs, { encoding: 'utf8' }).trim();

const tryGit = (...gitArgs: string[]): string | undefined => {
  try {
    return git(...gitArgs);
  } catch {
    return undefined;
  }
};

const repositoryUrl =
  process.env.GITHUB_SERVER_URL && process.env.GITHUB_REPOSITORY
    ? `${process.env.GITHUB_SERVER_URL}/${process.env.GITHUB_REPOSITORY}`
    : undefined;

/** The tag before `tag` in the same series: `v1.2.0` follows `v1.1.0`, not `desktop-v0.2.1`. */
function previousTag(current: string): string | undefined {
  const series = current.replace(/\d.*$/, '');
  return tryGit('describe', '--tags', '--abbrev=0', '--match', `${series}[0-9]*`, `${current}^`);
}

const capitalize = (text: string): string => text.charAt(0).toUpperCase() + text.slice(1);

/** "project-payments" → "Project payments"; "mcp" → "MCP". */
const humanize = (scope: string): string =>
  scope
    .split(/[-_/\s]+/)
    .filter(Boolean)
    .map((word, index) => {
      if (ACRONYMS.has(word.toLowerCase())) return word.toUpperCase();
      return index === 0 ? capitalize(word) : word.toLowerCase();
    })
    .join(' ');

/** "a", "a and b", "a, b and c". */
const listOf = (items: string[]): string =>
  items.length <= 1 ? (items[0] ?? '') : `${items.slice(0, -1).join(', ')} and ${items.at(-1)}`;

/**
 * One bullet per change, the changes of one area aggregated under it: changes without a scope
 * first, then areas by name, oldest change first within an area.
 */
function bullets(changes: Change[]): string[] {
  const byArea = new Map<string, string[]>();
  for (const { area, text } of changes.toReversed()) {
    const texts = byArea.get(area) ?? [];
    texts.push(text);
    byArea.set(area, texts);
  }
  const lines: string[] = [];
  for (const area of [...byArea.keys()].toSorted((a, b) => a.localeCompare(b))) {
    const texts = byArea.get(area) ?? [];
    if (!area) lines.push(...texts.map((text) => `- ${text}`));
    else if (texts.length === 1) lines.push(`- **${area}**: ${texts[0]}`);
    else lines.push(`- **${area}**`, ...texts.map((text) => `  - ${text}`));
  }
  return lines;
}

/** "Feature page, Project payments and 2 more": up to three scopes, then a count. */
function scopeList(scopes: string[]): string {
  const unique = [...new Set(scopes)];
  return unique.length <= 3
    ? listOf(unique)
    : `${unique.slice(0, 2).join(', ')} and ${unique.length - 2} more`;
}

/** The release's name, from the scopes of its features, else of its fixes. */
function releaseName(
  features: string[],
  fixes: string[],
  maintenance: boolean,
): string | undefined {
  if (features.length > 0) return scopeList(features);
  if (fixes.length > 0) return `Fixes to ${scopeList(fixes)}`;
  return maintenance ? 'Maintenance' : undefined;
}

function generate(range: string): Notes {
  const commits = git('log', '--no-merges', '--format=%s%x1f%b%x1e', range)
    .split('\x1e')
    .map((entry) => entry.trim())
    .filter(Boolean)
    .map((entry) => {
      const [subject = '', body = ''] = entry.split('\x1f');
      return { subject: subject.trim(), body };
    });

  const sections: Record<Section, Change[]> = {
    breaking: [],
    feat: [],
    perf: [],
    fix: [],
    other: [],
  };
  const behind = new Map<string, number>();
  const seen = new Set<string>();
  const featureScopes: string[] = [];
  const fixScopes: string[] = [];

  for (const { subject, body } of commits) {
    const match = /^(\w+)(?:\(([^)]+)\))?(!)?:\s*(.+)$/.exec(subject);
    if (!match) {
      if (!/^(merge|wip|bump)\b/i.test(subject)) {
        sections.other.push({ area: '', text: capitalize(subject) });
      }
      continue;
    }
    const [, rawType = '', scope, bang, rawDescription = ''] = match;
    const type = rawType.toLowerCase();
    if (DROPPED.has(type)) continue;

    const breaking = Boolean(bang) || /^BREAKING[ -]CHANGE:/m.test(body);
    const kind = scope === 'deps' ? 'deps' : type;
    if (!breaking && kind in BEHIND_THE_SCENES) {
      behind.set(kind, (behind.get(kind) ?? 0) + 1);
      continue;
    }

    const pr = /\s*\(#(\d+)\)\s*$/.exec(rawDescription);
    const description = capitalize(pr ? rawDescription.slice(0, pr.index) : rawDescription);
    let link = '';
    if (pr)
      link = repositoryUrl ? ` ([#${pr[1]}](${repositoryUrl}/pull/${pr[1]}))` : ` (#${pr[1]})`;
    const area = scope ? humanize(scope) : '';
    const text = `${description}${link}`;
    if (seen.has(`${area}\n${text}`)) continue;
    seen.add(`${area}\n${text}`);

    let section: Section = 'other';
    if (breaking) section = 'breaking';
    else if (type === 'feat' || type === 'perf' || type === 'fix') section = type;
    sections[section].push({ area, text });
    if (area && type === 'feat') featureScopes.push(area);
    if (area && type === 'fix') fixScopes.push(area);
  }

  const lines: string[] = [];
  for (const section of Object.keys(SECTIONS) as Section[]) {
    if (sections[section].length === 0) continue;
    lines.push(`## ${SECTIONS[section]}`, '', ...bullets(sections[section]), '');
  }
  if (behind.size > 0) {
    const kinds = [...behind.keys()].map((kind) => BEHIND_THE_SCENES[kind] ?? kind);
    const count = [...behind.values()].reduce((sum, n) => sum + n, 0);
    lines.push(
      '## Behind the scenes',
      '',
      `- ${capitalize(listOf(kinds))} updates (${count} ${count === 1 ? 'change' : 'changes'}).`,
      '',
    );
  }
  if (lines.length === 0) lines.push('No user-facing change in this release.');

  return {
    name: releaseName(featureScopes, fixScopes, behind.size > 0),
    notes: lines.join('\n').trim(),
  };
}

function fromFile(path: string): Notes {
  const markdown = readFileSync(path, 'utf8').trim();
  const heading = /^#\s+(.+)\n?/.exec(markdown);
  return heading?.[1]
    ? { name: heading[1].trim(), notes: markdown.slice(heading[0].length).trim() }
    : { notes: markdown };
}

const previous = previousTag(tag);
const file = `.changelog/${tag}.md`;
const fromChangelog = existsSync(file);
const { name, notes } = fromChangelog
  ? fromFile(file)
  : generate(previous ? `${previous}..${tag}` : tag);

const release = {
  version: tag,
  ...(name ? { name: name.slice(0, 120) } : {}),
  releasedAt: git('log', '-1', '--format=%cI', tag),
  notes,
  ...(repositoryUrl ? { url: `${repositoryUrl}/releases/tag/${encodeURIComponent(tag)}` } : {}),
};

const json = `${JSON.stringify(release, null, 2)}\n`;
if (out) writeFileSync(out, json);
else process.stdout.write(json);
process.stderr.write(
  `${tag}: notes from ${fromChangelog ? file : `${previous ?? 'the first commit'}..${tag}`}\n`,
);
