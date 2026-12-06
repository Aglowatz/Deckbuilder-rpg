// Dec 5 night (Part C4): what is inside an exported .pck - every entry with its size, summed by top folder and by file type, and the
// largest entries. Answers "is anything shipped that should not be" (source PNGs beside their imported copies, docs, shots, tools,
// tests, sims) without guessing.
// Usage: node tools/pck_list.js <file.pck> [--top=40] [--csv=<out.csv>] [--grep=<regex>]
const fs = require("fs");

const args = process.argv.slice(2);
const file = args.find((a) => !a.startsWith("--"));
if (!file) { console.error("usage: node tools/pck_list.js <file.pck> [--top=N] [--csv=out.csv] [--grep=regex]"); process.exit(2); }
const opt = (name, fallback) => { const a = args.find((x) => x.startsWith("--" + name + "=")); return a ? a.slice(name.length + 3) : fallback; };
const top = Number(opt("top", 40));
const fd = fs.openSync(file, "r");
const size = fs.fstatSync(fd).size;
function read(pos, len) { const buf = Buffer.alloc(len); fs.readSync(fd, buf, 0, len, pos); return buf; }

const head = read(0, 40);
if (head.toString("latin1", 0, 4) !== "GDPC") { console.error("not a standalone pck"); process.exit(1); }
const format = head.readUInt32LE(4);
const dirPos = format >= 3 ? Number(head.readBigUInt64LE(32)) : 4 + 4 * 5 + 8 + 16 * 4;
// the directory in one read (it is a few MB at most)
const dir = read(dirPos, Math.min(size - dirPos, 64 * 1024 * 1024));
let pos = 0;
const count = dir.readUInt32LE(pos); pos += 4;
const entries = [];
for (let i = 0; i < count; i++) {
	const slen = dir.readUInt32LE(pos); pos += 4;
	const name = dir.toString("utf8", pos, pos + slen).replace(/\0+$/, "").replace(/^res:\/\//, ""); pos += slen;
	const bytes = Number(dir.readBigUInt64LE(pos + 8));
	const flags = dir.readUInt32LE(pos + 32);
	pos += 36;
	if (!(flags & 2)) entries.push({ name, bytes });
}
const mb = (n) => (n / 1048576).toFixed(1);
const total = entries.reduce((s, e) => s + e.bytes, 0);
console.log(`${file}: ${entries.length} entries, ${mb(total)} MB of files (pack ${mb(size)} MB, format ${format})`);

function table(title, keyOf, limit) {
	const sums = new Map();
	for (const e of entries) { const k = keyOf(e.name); const s = sums.get(k) || { n: 0, bytes: 0 }; s.n++; s.bytes += e.bytes; sums.set(k, s); }
	console.log(`\n${title}`);
	[...sums.entries()].sort((a, b) => b[1].bytes - a[1].bytes).slice(0, limit).forEach(([k, s]) => console.log(`${mb(s.bytes).padStart(8)} MB ${String(s.n).padStart(6)}  ${k}`));
}
// an imported file's real name: .godot/imported/<name>.<ext>-<md5>.<kind> -> the kind (ctex, oggvorbisstr, sample, scn, fontdata...)
const kindOf = (name) => { const m = name.match(/\.([A-Za-z0-9_]+)$/); return m ? m[1].toLowerCase() : "(none)"; };
table("By top folder", (n) => n.split("/").slice(0, n.startsWith(".godot/") ? 2 : (n.startsWith("assets/") ? 3 : 1)).join("/"), 40);
table("By file type", kindOf, 40);
// what an imported entry was made from: .godot/imported/NAME.webp-<md5>.ctex -> webp
table("Imported files by the source's type", (n) => { const m = n.match(/^\.godot\/imported\/.*\.([A-Za-z0-9]+)-[0-9a-f]{32}\./); return m ? "from ." + m[1].toLowerCase() : "(not an imported file)"; }, 20);

console.log(`\nLargest ${top} entries`);
[...entries].sort((a, b) => b.bytes - a.bytes).slice(0, top).forEach((e) => console.log(`${mb(e.bytes).padStart(8)} MB  ${e.name}`));

// source files that should never ship
const suspects = entries.filter((e) => /\.(png|jpg|jpeg|psd|xcf|kra|blend|wav|tga|bmp|exr|hdr|svg|md|csv|py|js|sh|ps1|txt)$/i.test(e.name) || /^(docs|tests|tools|_logs|_screenshots|builds|marketing|addons\/gut|_tmp_tools|_reference|_art_inbox|_art_source)\//.test(e.name));
console.log(`\nSource or working files in the pack: ${suspects.length}, ${mb(suspects.reduce((s, e) => s + e.bytes, 0))} MB`);
const bySuspect = new Map();
for (const e of suspects) { const k = e.name.split("/").slice(0, 2).join("/") + " *." + kindOf(e.name); const s = bySuspect.get(k) || { n: 0, bytes: 0 }; s.n++; s.bytes += e.bytes; bySuspect.set(k, s); }
[...bySuspect.entries()].sort((a, b) => b[1].bytes - a[1].bytes).slice(0, 30).forEach(([k, s]) => console.log(`${mb(s.bytes).padStart(8)} MB ${String(s.n).padStart(6)}  ${k}`));

const grep = opt("grep", "");
if (grep) { const re = new RegExp(grep, "i"); console.log(`\nMatching ${grep}`); entries.filter((e) => re.test(e.name)).sort((a, b) => b.bytes - a.bytes).slice(0, 200).forEach((e) => console.log(`${mb(e.bytes).padStart(8)} MB  ${e.name}`)); }
const csv = opt("csv", "");
if (csv) { fs.writeFileSync(csv, "bytes,path\n" + entries.map((e) => `${e.bytes},${e.name}`).join("\n") + "\n"); console.log(`\nwritten ${csv}`); }
