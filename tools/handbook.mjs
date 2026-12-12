// Handbook as one HTML page (then PDF with a browser): Schülerheft + Lehrerhandbuch (de)
// or Cahier + Manuel (fr), with the pictures embedded and NOT written as a bar.
//   node tools/handbook.mjs de out.html
//   "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --no-pdf-header-footer --print-to-pdf=out.pdf out.html
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { toHtml } from '../web/js/core/notation.js';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const lang = process.argv[2] === 'fr' ? 'fr' : 'de';
const out = process.argv[3] ?? `Handbuch_${lang}.html`;
const files = lang === 'fr' ? ['docs/fr/Cahier_eleve.md', 'docs/fr/Manuel_enseignant.md'] : ['docs/de/Schuelerheft.md', 'docs/de/Lehrerhandbuch.md'];
const version = JSON.parse(readFileSync(join(root, 'shared/version.json'), 'utf8')).version;

const esc = (t) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
// inline: code, bold, italic, links, images; "¬…" in text becomes a bar
function inline(text, base) {
  const parts = text.split(/(`[^`]*`)/);
  return parts.map((p, i) => {
    if (i % 2) return `<code>${esc(p.slice(1, -1))}</code>`;
    let s = toHtml(p);       // escapes and draws the bars
    s = s.replace(/!\[([^\]]*)\]\(([^)]+)\)/g, (_, alt, src) => img(src, alt, base));
    s = s.replace(/\[([^\]]+)\]\(([^)]+)\)/g, (_, t, href) => (href.startsWith('#') ? t : `<a href="${href}">${t}</a>`));
    s = s.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>').replace(/(^|[\s(])\*([^*\s][^*]*)\*/g, '$1<em>$2</em>');
    return s;
  }).join('');
}
function img(src, alt, base) {
  const file = resolve(base, src);
  const data = readFileSync(file).toString('base64');
  return `<figure><img alt="${alt}" src="data:image/png;base64,${data}"><figcaption>${alt}</figcaption></figure>`;
}
function convert(md, base) {
  const lines = md.split('\n');
  const html = [];
  let i = 0;
  while (i < lines.length) {
    const l = lines[i];
    if (l.startsWith('```')) {
      const code = [];
      for (i += 1; i < lines.length && !lines[i].startsWith('```'); i += 1) code.push(lines[i]);
      html.push(`<pre>${code.map((c) => (c.includes('¬') ? toHtml(c) : esc(c))).join('\n')}</pre>`);
      i += 1;
      continue;
    }
    const hm = /^(#{1,4}) (.*)$/.exec(l);
    if (hm) { html.push(`<h${hm[1].length}>${inline(hm[2], base)}</h${hm[1].length}>`); i += 1; continue; }
    if (/^---+$/.test(l.trim())) { html.push('<hr>'); i += 1; continue; }
    if (l.startsWith('|')) {
      const rows = [];
      for (; i < lines.length && lines[i].startsWith('|'); i += 1) rows.push(lines[i]);
      const cells = (r) => r.replace(/\\\|/g, '\u0000').split('|').slice(1, -1).map((c) => c.replace(/\u0000/g, '|').trim());
      const head = cells(rows[0]);
      const body = rows.slice(2).map(cells);
      html.push(`<table><thead><tr>${head.map((c) => `<th>${inline(c, base)}</th>`).join('')}</tr></thead><tbody>${
        body.map((r) => `<tr>${r.map((c) => `<td>${inline(c, base)}</td>`).join('')}</tr>`).join('')}</tbody></table>`);
      continue;
    }
    if (/^\s*([-*]|\d+\.) /.test(l)) {
      const ordered = /^\s*\d+\. /.test(l);
      const items = [];
      for (; i < lines.length && /^\s*([-*]|\d+\.) /.test(lines[i]); i += 1) {
        let item = lines[i].replace(/^\s*([-*]|\d+\.) /, '');
        while (i + 1 < lines.length && /^\s{2,}\S/.test(lines[i + 1]) && !/^\s*([-*]|\d+\.) /.test(lines[i + 1])) { i += 1; item += ` ${lines[i].trim()}`; }
        items.push(`<li>${inline(item, base)}</li>`);
      }
      html.push(ordered ? `<ol>${items.join('')}</ol>` : `<ul>${items.join('')}</ul>`);
      continue;
    }
    if (l.startsWith('>')) {
      const q = [];
      for (; i < lines.length && lines[i].startsWith('>'); i += 1) q.push(lines[i].replace(/^>\s?/, ''));
      html.push(`<blockquote>${inline(q.join(' '), base)}</blockquote>`);
      continue;
    }
    if (!l.trim()) { i += 1; continue; }
    const para = [];
    for (; i < lines.length && lines[i].trim() && !/^(#|```|\||\s*[-*] |\s*\d+\. |>)/.test(lines[i]); i += 1) para.push(lines[i].trim());
    if (!para.length) { html.push(`<p>${inline(l, base)}</p>`); i += 1; continue; }
    html.push(`<p>${inline(para.join(' '), base)}</p>`);
  }
  return html.join('\n');
}

const title = lang === 'fr' ? 'Atelier numérique – Manuel' : 'Digital-Werkstatt – Handbuch';
const sub = lang === 'fr' ? 'Cahier de l’élève et manuel de l’enseignant' : 'Schülerheft und Lehrerhandbuch';
const body = files.map((f) => `<section class="part">${convert(readFileSync(join(root, f), 'utf8'), dirname(join(root, f)))}</section>`).join('\n');
const css = `
@page { size: A4; margin: 18mm 16mm 18mm 16mm; }
body { font-family: -apple-system, "Helvetica Neue", Arial, sans-serif; font-size: 10.5pt; line-height: 1.45; color: #111; }
.cover { height: 250mm; display: flex; flex-direction: column; justify-content: center; text-align: center; page-break-after: always; }
.cover h1 { font-size: 30pt; color: #8e1b6b; margin: 0 0 .3em; border: 0; }
.cover p { font-size: 14pt; color: #444; }
.part { page-break-before: always; }
h1 { color: #8e1b6b; font-size: 20pt; border-bottom: 2px solid #8e1b6b; padding-bottom: .2em; }
h2 { color: #8e1b6b; font-size: 14pt; margin-top: 1.4em; page-break-after: avoid; }
h3 { font-size: 11.5pt; margin-top: 1.1em; page-break-after: avoid; }
table { border-collapse: collapse; width: 100%; margin: .6em 0; font-size: 9.5pt; page-break-inside: avoid; }
th, td { border: 1px solid #bbb; padding: .25em .45em; text-align: left; vertical-align: top; }
th { background: #f1e6ee; }
code, pre { font-family: Menlo, monospace; font-size: 9pt; }
pre { background: #f6f6f6; padding: .5em .7em; border-left: 3px solid #8e1b6b; white-space: pre-wrap; }
figure { margin: .8em 0; text-align: center; page-break-inside: avoid; }
figure img { max-width: 100%; max-height: 120mm; border: 1px solid #ccc; }
figcaption { font-size: 9pt; color: #555; }
blockquote { border-left: 3px solid #ccc; margin: .6em 0; padding-left: .8em; color: #333; }
a { color: #8e1b6b; }
.ov { display: inline-block; line-height: 1.05; border-top: .075em solid currentColor; white-space: nowrap; }
`;
writeFileSync(out, `<!DOCTYPE html><html lang="${lang}"><head><meta charset="utf-8"><title>${title}</title><style>${css}</style></head><body>
<div class="cover"><h1>${title}</h1><p>${sub}</p><p>Version ${version}</p></div>
${body}
</body></html>`);
console.log(`${out} written`);
