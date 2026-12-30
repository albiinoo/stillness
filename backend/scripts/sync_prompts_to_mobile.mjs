import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DAILY_PROMPTS_30 } from '../src/db/seed_prompts.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const repoRoot = path.resolve(__dirname, '../..');

const jsonPath = path.join(repoRoot, 'mobile/assets/data/daily_prompts.json');
const dartPath = path.join(
  repoRoot,
  'mobile/lib/features/daily_prompt/data/daily_prompts_bank.dart',
);

fs.mkdirSync(path.dirname(jsonPath), { recursive: true });
fs.writeFileSync(jsonPath, `${JSON.stringify(DAILY_PROMPTS_30, null, 2)}\n`, 'utf8');

const esc = (s) =>
  s.replace(/\\/g, '\\\\').replace(/'/g, "\\'").replace(/\$/g, '\\$');

const entries = DAILY_PROMPTS_30.map((p) => {
  const opts = p.options
    .map((o) => `      PromptOption(code: '${esc(o.code)}', label: '${esc(o.label)}'),`)
    .join('\n');
  return [
    '  DailyPromptTemplate(',
    `    dayIndex: ${p.dayIndex},`,
    `    topic: '${esc(p.topic)}',`,
    `    question: '${esc(p.question)}',`,
    `    subtitle: '${esc(p.subtitle)}',`,
    '    options: [',
    opts,
    '    ],',
    '  ),',
  ].join('\n');
}).join('\n');

const dart = `import '../../../core/domain/models/prompt.dart';

/// Template satu Daily Prompt pada bank rotasi 30 hari Stillness.
/// Disinkronkan 1:1 dengan \`backend/src/db/seed_prompts.js\` dan \`assets/data/daily_prompts.json\`.
class DailyPromptTemplate {
  const DailyPromptTemplate({
    required this.dayIndex,
    required this.topic,
    required this.question,
    required this.subtitle,
    required this.options,
  });

  final int dayIndex;
  final String topic;
  final String question;
  final String subtitle;
  final List<PromptOption> options;

  Prompt toPrompt(String dateKey) {
    final dayNum = (dayIndex + 1).toString().padLeft(2, '0');
    return Prompt(
      id: 'prompt-day-$dayNum',
      dateKey: dateKey,
      topic: topic,
      question: question,
      subtitle: subtitle,
      options: options,
    );
  }
}

const List<DailyPromptTemplate> kDailyPrompts30 = [
${entries}
];
`;

fs.writeFileSync(dartPath, dart, 'utf8');
console.log(`Synced ${DAILY_PROMPTS_30.length} prompts to mobile assets & Dart bank.`);
