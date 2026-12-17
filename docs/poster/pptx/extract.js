// Runs inside the poster page: measures every box, line, image and text block and writes the
// result as JSON into <pre id="__layout">, so `chrome --dump-dom` can hand it to build.js.
(async () => {
  await document.fonts.ready;
  await new Promise(r => setTimeout(r, 300));
  const items = [];
  const rgb = c => {
    const m = c && c.match(/rgba?\(([^)]+)\)/);
    if (!m) return null;
    const p = m[1].split(',').map(s => parseFloat(s));
    const a = p.length > 3 ? p[3] : 1;
    if (a === 0) return null;
    return { hex: p.slice(0, 3).map(x => Math.round(x).toString(16).padStart(2, '0')).join('').toUpperCase(), a };
  };
  const px = v => parseFloat(v) || 0;
  const R = el => { const r = el.getBoundingClientRect(); return { x: r.left, y: r.top, w: r.width, h: r.height }; };
  const isInline = el => getComputedStyle(el).display.startsWith('inline') && getComputedStyle(el).display !== 'inline-block';
  const isBox = el => {
    const t = el.tagName.toLowerCase();
    if (t === 'img' || t === 'svg') return true;
    if (rgb(getComputedStyle(el).backgroundColor)) return true;
    return !!el.querySelector('img,svg');
  };
  const hasDirectText = el => [...el.childNodes].some(n => n.nodeType === 3 && n.textContent.trim());
  const isTextContainer = el => {
    if (!el.textContent.trim()) return false;
    if (hasDirectText(el)) return true;
    const kids = [...el.children];
    return kids.length > 0 && kids.every(c => (isInline(c) || c.tagName === 'BR') && !isBox(c));
  };

  function radius(cs, r) {
    const br = cs.borderTopLeftRadius;
    if (br.endsWith('%') && parseFloat(br) >= 50) return 'ellipse';
    return Math.min(px(br), r.w / 2, r.h / 2);
  }

  function borders(el, cs, r) {
    for (const side of ['Top', 'Right', 'Bottom', 'Left']) {
      const w = px(cs[`border${side}Width`]);
      const st = cs[`border${side}Style`];
      const col = rgb(cs[`border${side}Color`]);
      if (!w || st === 'none' || !col) continue;
      let l;
      if (side === 'Left') l = { x1: r.x + w / 2, y1: r.y, x2: r.x + w / 2, y2: r.y + r.h };
      if (side === 'Right') l = { x1: r.x + r.w - w / 2, y1: r.y, x2: r.x + r.w - w / 2, y2: r.y + r.h };
      if (side === 'Top') l = { x1: r.x, y1: r.y + w / 2, x2: r.x + r.w, y2: r.y + w / 2 };
      if (side === 'Bottom') l = { x1: r.x, y1: r.y + r.h - w / 2, x2: r.x + r.w, y2: r.y + r.h - w / 2 };
      items.push({ kind: 'line', ...l, w, color: col.hex, dash: st === 'dashed' });
    }
  }

  function before(el, r) {
    const ps = getComputedStyle(el, '::before');
    if (!ps || ps.content === 'none') return;
    const bg = rgb(ps.backgroundColor);
    if (!bg) return;
    const w = px(ps.width), h = px(ps.height);
    let x, y;
    if (ps.position === 'absolute') {
      const cs = getComputedStyle(el);
      x = r.x + px(cs.borderLeftWidth) + px(ps.left);
      y = r.y + px(cs.borderTopWidth) + px(ps.top);
    } else {
      const tn = [...el.childNodes].find(n => n.textContent.trim());
      const range = document.createRange();
      range.selectNodeContents(tn || el);
      const fr = range.getClientRects()[0] || el.getBoundingClientRect();
      x = fr.left - w - px(ps.marginRight);
      y = fr.top + (fr.height - h) / 2;
    }
    const br = ps.borderTopLeftRadius;
    items.push({ kind: 'rect', x, y, w, h, fill: bg.hex, alpha: bg.a,
      radius: br.endsWith('%') && parseFloat(br) >= 50 ? 'ellipse' : Math.min(px(br), w / 2, h / 2) });
  }

  function textBlock(el) {
    const paras = [[]];
    const rects = [];
    const skipped = [];
    const cs0 = getComputedStyle(el);
    const brk = () => { if (paras[paras.length - 1].length) paras.push([]); };
    function runs(node) {
      for (const n of node.childNodes) {
        if (n.nodeType === 3) {
          let t = n.textContent.replace(/\s+/g, ' ');
          if (!t.trim() && !t.length) continue;
          const cs = getComputedStyle(n.parentElement);
          const range = document.createRange();
          range.selectNodeContents(n);
          for (const rr of range.getClientRects()) if (rr.width > 0) rects.push(rr);
          paras[paras.length - 1].push({
            text: t, family: cs.fontFamily.split(',')[0].replace(/["']/g, '').trim(),
            weight: parseInt(cs.fontWeight, 10), size: px(cs.fontSize), color: rgb(cs.color).hex,
            italic: cs.fontStyle === 'italic', ls: cs.letterSpacing === 'normal' ? 0 : px(cs.letterSpacing),
          });
        } else if (n.nodeType === 1) {
          const t = n.tagName.toLowerCase();
          if (t === 'br') { paras.push([]); continue; }
          if (isBox(n)) { skipped.push(n); continue; }
          const block = !getComputedStyle(n).display.startsWith('inline');
          if (block) brk();
          runs(n);
          if (block) brk();
        }
      }
    }
    runs(el);
    before(el, R(el));
    const clean = paras.map(p => {
      const q = p.map(r => ({ ...r }));
      if (q.length) { q[0].text = q[0].text.replace(/^\s+/, ''); q[q.length - 1].text = q[q.length - 1].text.replace(/\s+$/, ''); }
      return q.filter(r => r.text.length);
    }).filter(p => p.length);
    if (rects.length && clean.length) {
      const x1 = Math.min(...rects.map(r => r.left)), y1 = Math.min(...rects.map(r => r.top));
      const x2 = Math.max(...rects.map(r => r.right)), y2 = Math.max(...rects.map(r => r.bottom));
      const lh = cs0.lineHeight === 'normal' ? px(cs0.fontSize) * 1.2 : px(cs0.lineHeight);
      const lines = new Set(rects.map(r => Math.round(r.top))).size;
      items.push({ kind: 'text', x: x1, y: y1, w: x2 - x1, h: y2 - y1, paras: clean, align: cs0.textAlign,
        lineHeight: lh, lines, boxW: R(el).w, boxX: R(el).x, firstIndent: rects[0].left - x1 });
    }
    skipped.forEach(walk);
  }

  function walk(el) {
    const cs = getComputedStyle(el);
    if (cs.display === 'none' || cs.visibility === 'hidden') return;
    const tag = el.tagName.toLowerCase();
    const r = R(el);
    if (tag === 'img') { items.push({ kind: 'img', src: el.getAttribute('src'), alt: el.getAttribute('alt') || '', ...r }); return; }
    if (tag === 'svg') {
      const c = el.cloneNode(true);
      c.setAttribute('xmlns', 'http://www.w3.org/2000/svg');
      c.setAttribute('width', Math.round(r.w * 6)); c.setAttribute('height', Math.round(r.h * 6));
      items.push({ kind: 'svg', svg: c.outerHTML, ...r });
      return;
    }
    const bg = rgb(cs.backgroundColor);
    if (bg && tag !== 'body' && tag !== 'html') items.push({ kind: 'rect', ...r, fill: bg.hex, alpha: bg.a, radius: radius(cs, r) });
    borders(el, cs, r);
    if (isTextContainer(el)) { textBlock(el); return; }
    before(el, r);
    [...el.children].forEach(walk);
  }

  walk(document.querySelector('.poster'));
  const pre = document.createElement('pre');
  pre.id = '__layout';
  pre.textContent = JSON.stringify({ page: { w: 2245, h: 3179 }, items });
  document.body.appendChild(pre);
})();
