// Turns layout.json (measured from the HTML poster) into an editable A1 .pptx: every text block is a
// text box, every card a shape, icons and the render are pictures.
const fs = require('fs');
const path = require('path');
const pptxgen = require('pptxgenjs');
const sharp = require('sharp');

const S = process.env.WORK_DIR;
const SITE = path.join(S, 'site');  // copy of docs/poster with extract.js injected
const OUT = process.argv[2];
const { page, items } = JSON.parse(fs.readFileSync(path.join(S, 'layout.json'), 'utf8'));
const IN = v => v / 96;   // CSS px → inches
const PT = v => v * 0.75; // CSS px → points

(async () => {
  const pres = new pptxgen();
  pres.defineLayout({ name: 'A1', width: IN(page.w), height: IN(page.h) });
  pres.layout = 'A1';
  pres.title = 'ViroVision: póster del Proyecto de Fin de Carrera 2026';
  pres.author = 'Abreu, Dellapiazza, Tauber';
  pres.theme = { headFontFace: 'Space Grotesk', bodyFontFace: 'IBM Plex Sans' };
  const slide = pres.addSlide();
  slide.background = { color: 'FFFFFF' };
  let n = 0;

  for (const it of items) {
    n++;
    if (it.kind === 'rect') {
      if (it.w < 0.5 || it.h < 0.5) continue;
      const ell = it.radius === 'ellipse';
      const r = ell ? 0 : it.radius;
      const shape = ell ? pres.ShapeType.ellipse : r > 0.5 ? pres.ShapeType.roundRect : pres.ShapeType.rect;
      const o = { x: IN(it.x), y: IN(it.y), w: IN(it.w), h: IN(it.h), fill: { color: it.fill, transparency: Math.round((1 - it.alpha) * 100) }, line: { type: 'none' }, objectName: `shape-${n}` };
      if (shape === pres.ShapeType.roundRect) o.rectRadius = IN(r);
      slide.addShape(shape, o);
    } else if (it.kind === 'line') {
      const horiz = Math.abs(it.y1 - it.y2) < 0.5;
      slide.addShape(pres.ShapeType.line, {
        x: IN(it.x1), y: IN(it.y1), w: horiz ? IN(it.x2 - it.x1) : 0, h: horiz ? 0 : IN(it.y2 - it.y1),
        line: { color: it.color, width: PT(it.w), dashType: it.dash ? 'dash' : 'solid' }, objectName: `line-${n}`,
      });
    } else if (it.kind === 'svg' || it.kind === 'img') {
      let buf;
      if (it.kind === 'svg') buf = await sharp(Buffer.from(it.svg)).png().toBuffer();
      else {
        const f = path.join(SITE, it.src);
        buf = f.endsWith('.svg') ? await sharp(f, { density: 600 }).png().toBuffer() : fs.readFileSync(f);
      }
      slide.addImage({ data: 'image/png;base64,' + buf.toString('base64'), x: IN(it.x), y: IN(it.y), w: IN(it.w), h: IN(it.h), altText: it.alt || '', objectName: `picture-${n}` });
    } else if (it.kind === 'text') {
      const runs = [];
      it.paras.forEach((p, pi) => p.forEach((r, ri) => {
        const head = r.family.startsWith('Space');
        runs.push({ text: r.text, options: {
          fontFace: head ? 'Space Grotesk' : 'IBM Plex Sans', fontSize: Math.round(PT(r.size) * 2) / 2,
          bold: r.weight >= 600, italic: r.italic, color: r.color,
          charSpacing: r.ls ? Math.round(PT(r.ls) * 10) / 10 : undefined,
          breakLine: ri === p.length - 1 && pi < it.paras.length - 1,
        } });
      }));
      const size = Math.max(...it.paras.flat().map(r => r.size));
      // Text box: line boxes start half a leading above the glyphs Chrome measured.
      const lead = Math.max(0, (it.lineHeight - size * 1.3) / 2);
      const slack = it.lines === 1 ? 1.12 : 1.035;
      let w = it.w * slack + 4, x = it.x;
      if (it.align === 'center') x = it.x + it.w / 2 - w / 2;
      if (it.align === 'right' || it.align === 'end') x = it.x + it.w - w;
      slide.addText(runs, {
        x: IN(x), y: IN(it.y - lead), w: IN(w), h: IN(it.lines * it.lineHeight + 2),
        margin: 0, valign: 'top', align: it.align === 'center' ? 'center' : (it.align === 'right' || it.align === 'end') ? 'right' : 'left',
        lineSpacing: PT(it.lineHeight), isTextBox: true, fit: 'none', objectName: it.firstIndent > 4 && !['center','right','end'].includes(it.align) ? `indent-${Math.round(it.firstIndent * 9525)}` : `text-${n}`,
      });
    }
  }
  await pres.writeFile({ fileName: OUT });
  // pptxgenjs has no first-line indent: write it into the paragraph where an inline picture sat.
  const JSZip = require('jszip');
  const zip = await JSZip.loadAsync(fs.readFileSync(OUT));
  const f = 'ppt/slides/slide1.xml';
  let xml = await zip.file(f).async('string');
  xml = xml.replace(/name="indent-(\d+)"([\s\S]*?)indent="0"/g, (m, emu, mid) => `name="title"${mid}indent="${emu}"`);
  zip.file(f, xml);
  // Drop folder entries: cloud services (Canva, OneDrive) can refuse a .pptx that has them.
  Object.keys(zip.files).filter(k => zip.files[k].dir).forEach(k => zip.remove(k));
  fs.writeFileSync(OUT, await zip.generateAsync({ type: 'nodebuffer', compression: 'DEFLATE' }));
  console.log('wrote', OUT);
})();
