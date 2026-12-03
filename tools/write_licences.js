// Dec 3 (release readiness, Part C.3): writes the build's THIRD_PARTY_LICENSES.txt - the licence page followed by the full
// licence files it names (the fonts' Open Font Licence, the icons' licence), with Windows line endings.
//   node tools/write_licences.js <page.md> <out.txt> <licence file>...
const fs = require('fs');
const [page, out, ...files] = process.argv.slice(2);
if (!page || !out) {
	console.error('usage: node tools/write_licences.js <page.md> <out.txt> <licence file>...');
	process.exit(2);
}
let text = fs.readFileSync(page, 'utf8');
const rule = '='.repeat(78);
for (const file of files) {
	text += '\n\n' + rule + '\n' + file + '\n' + rule + '\n\n' + fs.readFileSync(file, 'utf8');
}
fs.writeFileSync(out, text.replace(/\r?\n/g, '\r\n'));
console.log('licences: ' + out + ' (' + text.split('\n').length + ' lines, ' + files.length + ' licence files)');
