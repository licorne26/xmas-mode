// Writes references/web/xmas-mode.css from the CSS inside xmas-mode.js, so the two never drift.
// Usage: node scripts/build-css.js          (write)
//        node scripts/build-css.js --check  (exit 1 if the file is out of date)
const fs = require('fs');
const path = require('path');
const dir = path.join(__dirname, '../skills/xmas-mode/references/web');
const { css, version } = require(path.join(dir, 'xmas-mode.js'));
const out = `/*! xmas-mode web v${version} · MIT License
 *  Styles for xmas-mode.js. Load this file when your Content-Security-Policy
 *  blocks inline <style> (style-src without 'unsafe-inline'):
 *    <link rel="stylesheet" href="/xmas-mode.css">
 *  The script sees these rules and skips injecting its own.
 *  Generated from xmas-mode.js by scripts/build-css.js. Do not edit by hand.
 */
${css.replace(/\}(?!\})/g, '}\n').replace(/\n\}/g, '}').trim()}
`;
const file = path.join(dir, 'xmas-mode.css');
if (process.argv.includes('--check')) {
  const same = fs.existsSync(file) && fs.readFileSync(file, 'utf8') === out;
  if (!same) { console.error('xmas-mode.css is out of date: run node scripts/build-css.js'); process.exit(1); }
  console.log('xmas-mode.css is up to date');
} else {
  fs.writeFileSync(file, out);
  console.log('wrote', path.relative(process.cwd(), file));
}
