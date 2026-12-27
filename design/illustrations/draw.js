// Draws every illustration of the app. One palette, one outline, one shadow direction.
// The shadow and every cut run at 30°, the angle of the facets in the Splitwise icon.
const K = '#373B3F', S = '#52595F', G = '#1CC29F', M = '#ACE4D6', W = '#FFFFFF', O = '#EC5600', P = '#FFC2A3';

const el = (tag, attrs) => `<${tag} ${Object.entries(attrs).map(([k, v]) => `${k}="${v}"`).join(' ')}/>`;
let pen = 5;
const path = (d, fill = 'none', more = {}) => el('path', { d, fill, stroke: K, 'stroke-width': pen, 'stroke-linejoin': 'round', 'stroke-linecap': 'round', ...more });
const line = (d, width = pen, stroke = K) => path(d, 'none', { 'stroke-width': width, stroke });
const circle = (cx, cy, r, fill = 'none', more = {}) => el('circle', { cx, cy, r, fill, stroke: K, 'stroke-width': pen, ...more });
const dot = (cx, cy, r, fill = K) => el('circle', { cx, cy, r, fill });
const ellipse = (cx, cy, rx, ry, fill = 'none', more = {}) => el('ellipse', { cx, cy, rx, ry, fill, stroke: K, 'stroke-width': pen, ...more });
const box = (x, y, w, h, r, fill = 'none', more = {}) => el('rect', { x, y, width: w, height: h, rx: r, fill, stroke: K, 'stroke-width': pen, 'stroke-linejoin': 'round', ...more });
const g = (inner, transform) => `<g transform="${transform}">${inner}</g>`;
/** A solid block behind a shape: the shape itself, swept along 30°. */
const block = (shape, depth) => {
  const flat = shape.replace(/fill="(?!none)[^"]*"/g, `fill="${K}"`);
  let out = '';
  for (let t = depth; t > 0; t -= 1.5) out += g(flat, `translate(${(t * 0.866).toFixed(2)} ${(t * 0.5).toFixed(2)})`);
  return out;
};
const solid = (shape, depth = 16) => block(shape, depth) + shape;

/** An arm that reaches in from the right along the x axis. The hand is at 0,0. */
const arm = (sleeve, length = 120, skin = W) => {
  const finger = (x, y, w, turn) => g(box(0, -8, w, 16, 8, skin), `translate(${x} ${y}) rotate(${turn})`);
  const hand = finger(-16, 22, 44, -10) + path('M60 -21 C40 -25 22 -24 10 -18 C4 -8 4 14 10 22 C24 27 42 25 60 23 Z', skin)
    + finger(-22, 5, 46, -3) + finger(-20, -11, 48, 2);
  const cuff = path(`M56 -28 L${length} -34 L${length} 36 L56 30 Z`, sleeve) + line('M70 -29 L70 31', pen);
  return hand + cuff;
};
const note = (w = 96, h = 52) => box(-w / 2, -h / 2, w, h, 6, G) + circle(0, 0, 12, W) + line(`M${-w / 2 + 12} ${-h / 2 + 12} h7 M${w / 2 - 12} ${h / 2 - 12} h-7`);

const big = {
  // MARK: Groups. The app cuts these into one piece per person.
  trip() {
    const body = box(46, 74, 140, 116, 20, G);
    const handle = path('M92 74 V54 Q92 42 104 42 H128 Q140 42 140 54 V74', 'none', { 'stroke-width': 14 }) + line('M92 74 V54 Q92 42 104 42 H128 Q140 42 140 54 V74', 5, W);
    return block(handle, 10) + handle + solid(body, 24)
      + path('M46 98 V94 Q46 74 66 74 H78 V190 H66 Q46 190 46 170 Z', M) + path('M154 74 H166 Q186 74 186 94 V170 Q186 190 166 190 H154 Z', M)
      + circle(116, 122, 20, W) + path('M106 128 L116 110 L126 128 Z', O)
      + box(94, 156, 44, 18, 6, W) + line('M102 165 H130', 4)
      + box(60, 188, 18, 12, 4, K) + box(154, 188, 18, 12, 4, K);
  },
  home() {
    const wall = path('M52 104 L120 54 L188 104 V196 H52 Z', M);
    const roof = path('M36 110 L120 46 L204 110 L192 124 L120 70 L48 124 Z', G);
    const chimney = path('M154 72 V44 H176 V88 Z', W);
    return block(chimney, 14) + chimney + solid(wall, 24) + block(roof, 14) + roof
      + path('M102 196 V154 Q102 138 118 138 H122 Q138 138 138 154 V196 Z', O) + dot(129, 170, 3.5, W)
      + box(66, 134, 24, 26, 4, W) + line('M78 134 V160 M66 147 H90', 4)
      + box(150, 134, 24, 26, 4, W) + line('M162 134 V160 M150 147 H174', 4) + circle(120, 104, 10, W);
  },
  couple() {
    const cone = path('M76 122 L120 214 L164 122 Z', W);
    return block(cone, 22) + cone + line('M92 122 L132 190 M118 122 L146 166 M146 122 L108 188 M120 122 L94 164', 3.5)
      + solid(circle(92, 84, 38, G), 18) + solid(circle(150, 80, 38, M), 20)
      + path('M62 116 H178 Q186 116 184 125 Q180 138 168 132 Q158 146 146 134 Q134 148 120 134 Q106 148 94 134 Q80 144 70 132 Q58 136 56 124 Q56 116 62 116 Z', W)
      + line('M72 78 Q78 64 90 62', 5, W) + line('M128 70 Q134 58 146 56', 5, W)
      + dot(84, 92, 4.5) + dot(104, 92, 4.5) + line('M90 101 Q94 106 98 101', 4)
      + dot(140, 88, 4.5) + dot(160, 88, 4.5) + line('M146 97 Q150 102 154 97', 4);
  },
  other() {
    const pie = path('M36 88 Q120 26 204 88 L120 212 Z', W);
    return solid(pie, 24) + path('M50 92 Q120 44 190 92 L120 196 Z', W, { 'stroke-width': 4 })
      + path('M36 88 Q120 26 204 88 L194 104 Q120 48 46 104 Z', G)
      + circle(100, 112, 14, O) + circle(144, 116, 12, O) + circle(120, 154, 12, O)
      + dot(122, 100, 3.5) + dot(122, 130, 3.5) + dot(96, 138, 3.5) + dot(144, 142, 3.5);
  },
  loose() {
    const back = circle(150, 92, 50, M), front = circle(96, 136, 60, G);
    return solid(back, 18) + line('M150 66 V118', 5) + solid(front, 24) + circle(96, 136, 46, 'none', { 'stroke-width': 4 })
      + path('M112 120 Q110 110 96 110 Q80 110 80 122 Q80 133 96 135 Q114 138 114 150 Q114 163 96 163 Q80 163 78 152 M96 102 V110 M96 163 V171', 'none', { 'stroke-width': 7 });
  },

  // The overall balance: one piece for each person you still have something open with.
  pizza() {
    return solid(circle(112, 112, 84, G), 28) + circle(112, 112, 66, W, { 'stroke-width': 4 })
      + circle(92, 78, 13, O) + circle(140, 90, 13, O) + circle(78, 122, 13, O) + circle(120, 134, 13, O) + circle(150, 142, 9, M) + circle(112, 104, 8, M) + circle(96, 158, 9, M)
      + dot(120, 68, 3.5) + dot(66, 96, 3.5) + dot(160, 116, 3.5) + dot(126, 162, 3.5);
  },

  // MARK: Scenes
  stairs() {
    const steps = path('M24 206 V166 H72 V130 H120 V96 H168 V206 Z', W);
    const flag = path('M146 92 V30', 'none', { 'stroke-width': 7 }) + path('M146 32 Q164 22 178 32 Q192 42 208 32 V66 Q192 76 178 66 Q164 56 146 66 Z', O);
    return solid(steps, 34) + line('M72 166 V206 M120 130 V206', 4) + flag
      + g(solid(circle(0, 0, 19, G), 8) + dot(-3, -3, 3) + dot(8, -3, 3) + line('M-2 5 Q3 10 8 5', 3.5), 'translate(48 142)')
      + line('M34 112 L28 104 M50 106 V96 M66 112 L72 104', 4.5);
  },
  handoff() {
    const fingers = g(box(0, -8, 46, 16, 8, W), 'translate(-22 5) rotate(-3)') + g(box(0, -8, 48, 16, 8, W), 'translate(-20 -11) rotate(2)');
    return g(g(arm(M, 100), 'translate(152 92) rotate(-14)') + g(arm(G, 100), 'translate(88 160) rotate(166)')
        + g(solid(note(104, 56), 12), 'translate(118 124) rotate(-22)')
        + g(fingers, 'translate(152 92) rotate(-14)') + g(fingers, 'translate(88 160) rotate(166)'), 'translate(22 22) scale(0.82)');
  },
  cheers() {
    const mug = (fill) => solid(path('M-28 -34 H28 V30 Q28 40 18 40 H-18 Q-28 40 -28 30 Z', fill), 14) + path('M-28 -18 H-40 Q-50 -18 -50 -8 V8 Q-50 18 -40 18 H-28', 'none', { 'stroke-width': 9 })
      + path('M-34 -30 Q-40 -46 -24 -48 Q-18 -60 -4 -54 Q10 -62 18 -50 Q36 -50 34 -34 Q32 -22 22 -26 Q18 -10 8 -22 Q-4 -14 -12 -24 Q-24 -18 -34 -30 Z', W);
    return g(mug(G) + dot(-8, 2, 4) + dot(10, 2, 4) + line('M-4 12 Q1 18 6 12', 4), 'translate(80 146) rotate(14)')
      + g(`<g transform="scale(-1 1)">${mug(M)}</g>` + dot(-10, 2, 4) + dot(8, 2, 4) + line('M-6 12 Q-1 18 4 12', 4), 'translate(164 138) rotate(-14)')
      + line('M122 66 V42 M98 72 L84 54 M146 70 L160 52', 6, K);
  },
  bell() {
    const shell = path('M60 160 Q74 146 74 112 Q74 64 120 64 Q166 64 166 112 Q166 146 180 160 Z', G);
    return solid(path('M100 164 Q104 188 122 188 Q140 188 144 164 Z', O), 10) + solid(shell, 22) + block(circle(120, 54, 11, W), 6) + circle(120, 54, 11, W)
      + path('M64 156 Q74 144 74 128 H166 Q166 144 176 156 L180 160 H60 Z', M) + line('M92 106 Q94 84 110 80', 6, W)
      + line('M46 84 Q36 100 40 118 M196 78 Q208 92 206 108', 6);
  },
  search() {
    return solid(path('M140 150 L156 134 L204 182 Q210 190 202 198 Q194 206 186 198 Z', O), 12) + solid(circle(104, 100, 62, G), 20) + circle(104, 100, 44, W)
      + dot(90, 98, 6) + dot(118, 98, 6) + line('M94 120 Q104 112 114 120', 5);
  },
  receipt() {
    const paper = path('M64 34 H176 V198 L160 186 L144 198 L128 186 L112 198 L96 186 L80 198 L64 186 Z', W);
    return solid(paper, 22) + path('M64 34 H176 V66 H64 Z', G) + dot(104, 50, 4) + dot(136, 50, 4) + line('M116 53 Q120 57 124 53', 3.5)
      + line('M82 90 H128 M82 110 H118 M82 130 H132', 5) + line('M150 90 H158 M150 110 H158 M150 130 H158', 5) + box(80, 146, 80, 22, 6, M);
  },
  lock() {
    const shackle = path('M88 112 V78 Q88 46 120 46 Q152 46 152 78 V112', 'none', { 'stroke-width': 22 }) + line('M88 112 V78 Q88 46 120 46 Q152 46 152 78 V112', 12, W);
    return block(shackle, 10) + shackle + solid(box(60, 104, 120, 94, 20, G), 24) + dot(100, 142, 6) + dot(140, 142, 6) + line('M104 162 Q120 176 136 162', 6);
  },
  mail() {
    const back = path('M36 92 L120 36 L204 92 V194 H36 Z', G);
    return solid(back, 22) + path('M62 60 H178 V150 H62 Z', W) + circle(120, 92, 18, O) + line('M112 92 L118 98 L129 86', 5, W) + line('M84 128 H156', 5)
      + path('M36 94 L120 154 L204 94 V194 H36 Z', M) + line('M36 194 L98 138 M204 194 L142 138', 5);
  },
  bank() {
    const base = path('M36 176 H204 V200 H36 Z', G), roof = path('M30 92 L120 40 L210 92 V104 H30 Z', G), col = (x) => path(`M${x} 104 H${x + 24} V176 H${x} Z`, W);
    return solid(path('M44 104 H196 V176 H44 Z', K), 18) + col(54) + col(108) + col(162) + solid(base, 18) + block(roof, 16) + roof + circle(120, 74, 11, O);
  },
  crown() {
    const c = path('M44 82 L84 116 L120 52 L156 116 L196 82 L182 178 H58 Z', M);
    return solid(c, 24) + path('M58 178 L62 152 H178 L182 178 Z', G) + solid(circle(44, 78, 10, O), 6) + solid(circle(120, 48, 11, O), 6) + solid(circle(196, 78, 10, O), 6)
      + dot(104, 128, 5.5) + dot(136, 128, 5.5) + line('M112 137 Q120 144 128 137', 5);
  },
  empty() {
    const front = path('M44 108 H176 V200 H44 Z', G);
    return solid(front, 26) + path('M44 108 L66 82 H200 L176 108 Z', K) + path('M44 108 L20 128 L44 134 L70 108 Z', M) + path('M176 108 L200 82 L224 96 L200 122 Z', M)
      + dot(92, 148, 6) + dot(128, 148, 6) + line('M98 170 Q110 160 122 170', 6)
      + line('M104 62 Q96 52 106 44 Q118 36 110 22 M144 66 Q138 58 146 50', 5);
  },
  charts() {
    return solid(circle(112, 126, 72, M), 24) + path('M112 126 V54 A72 72 0 0 1 178 154 Z', G) + path('M112 126 L178 154 A72 72 0 0 1 90 194 Z', W)
      + g(solid(path('M0 0 V-62 A62 62 0 0 1 54 -32 Z', O), 10), 'translate(134 98)') + dot(72, 124, 5) + dot(94, 124, 5) + line('M76 136 Q83 143 90 136', 4.5);
  },
  scan() {
    return solid(box(74, 28, 92, 176, 20, G), 20) + box(86, 52, 68, 116, 6, W) + dot(120, 186, 6, W)
      + box(98, 72, 16, 16, 3, K) + box(126, 72, 16, 16, 3, K) + box(98, 100, 16, 16, 3, K) + line('M126 102 H134 M142 110 V116 M126 116 H128', 6) + line('M80 140 H160', 7, O);
  },
};

// Welcome: four people, one pizza.
const hero = () => {
  const [cx, cy, r] = [180, 190, 96];
  const at = (deg, d) => [cx + d * Math.cos(deg * Math.PI / 180), cy + d * Math.sin(deg * Math.PI / 180)];
  const slice = (from, to, push) => {
    const mid = (from + to) / 2, [ox, oy] = [push * Math.cos(mid * Math.PI / 180), push * Math.sin(mid * Math.PI / 180)];
    const [x1, y1] = at(from, r), [x2, y2] = at(to, r), [a1, b1] = at(from, r - 16), [a2, b2] = at(to, r - 16);
    const shape = path(`M${cx} ${cy} L${x1} ${y1} A${r} ${r} 0 0 1 ${x2} ${y2} Z`, G);
    const cheese = path(`M${cx} ${cy} L${a1} ${b1} A${r - 16} ${r - 16} 0 0 1 ${a2} ${b2} Z`, M, { 'stroke-width': 4 });
    const [p, q] = at(mid - 17, 58), [s, t] = at(mid + 20, 46), [u, v] = at(mid + 8, 70);
    return { block: g(block(shape, 22), `translate(${ox} ${oy})`), top: g(shape + cheese + circle(p, q, 9, O) + circle(s, t, 8, O) + dot(u, v, 3), `translate(${ox} ${oy})`) };
  };
  const parts = [[-150, -60], [-60, 30], [30, 120], [120, 210]].map(([a, b]) => slice(a, b, 13));
  const reach = (deg, d, sleeve, len, turn = deg) => { const [x, y] = at(deg, d); return g(arm(sleeve, len), `translate(${x} ${y}) rotate(${turn})`); };
  return parts.map((p) => p.block).join('') + parts.map((p) => p.top).join('')
    + reach(-105, 104, O, 150) + reach(-15, 104, K, 150) + reach(64, 102, W, 190, 38) + reach(165, 104, M, 150);
};

// MARK: Categories. Drawn on a smaller sheet with a heavier line, for 44 point rows.
const small = {
  dining: () => solid(path('M16 58 H104 Q104 98 72 100 H48 Q16 98 16 58 Z', G), 9) + path('M22 58 Q30 40 44 50 Q56 34 68 48 Q82 36 98 58 Z', W) + line('M70 44 L92 14 M80 48 L104 24', 6),
  groceries: () => path('M34 54 L50 22 M86 54 L70 22', 'none') + solid(path('M14 52 H106 L94 100 H26 Z', G), 9) + line('M44 66 L47 88 M60 66 V88 M76 66 L73 88', 5) + path('M72 52 Q72 32 86 30 Q98 32 96 52 Z', O),
  coffee: () => solid(path('M22 44 H82 V78 Q82 98 62 98 H42 Q22 98 22 78 Z', G), 9) + path('M84 54 H92 Q104 54 104 66 Q104 80 88 80', 'none', { 'stroke-width': 7 }) + line('M40 30 Q34 22 42 14 M62 30 Q56 22 64 14', 6),
  lodging: () => solid(path('M58 52 L100 94 L88 106 L78 96 L70 104 L62 96 L70 88 L46 64 Z', M), 6) + solid(circle(42, 42, 27, G), 8) + circle(36, 36, 9, W),
  utilities: () => solid(path('M44 78 Q26 64 26 44 Q28 14 60 14 Q92 14 94 44 Q94 64 76 78 V84 H44 Z', M), 8) + path('M44 84 H76 V96 Q76 106 60 106 Q44 106 44 96 Z', G) + path('M64 28 L48 52 H60 L56 70 L74 46 H62 Z', O),
  internet: () => solid(box(14, 70, 92, 30, 10, G), 8) + dot(32, 85, 5) + dot(48, 85, 5) + line('M88 70 V54', 6) + line('M34 38 Q60 14 86 38 M46 52 Q60 40 74 52', 7),
  transport: () => line('M78 26 L92 78', 8) + solid(path('M10 74 Q10 52 30 52 H54 Q60 52 60 60 V70 H80 L72 34 H84 Q92 34 94 44 L102 78 H12 Z', G), 6)
    + path('M18 52 Q18 40 30 40 H52 Q60 40 60 48 V54 H18 Z', O) + line('M66 24 H84', 8) + circle(30, 86, 14, W) + dot(30, 86, 3) + circle(92, 86, 14, W) + dot(92, 86, 3),
  taxi: () => solid(path('M10 72 Q10 60 22 58 L34 36 Q38 30 46 30 H76 Q84 30 88 36 L98 58 Q110 60 110 72 V88 H10 Z', G), 7) + path('M36 56 L44 40 H57 V56 Z M65 56 V40 H76 L85 56 Z', W) + path('M50 30 V18 H72 V30 Z', O) + circle(32, 90, 12, W) + circle(88, 90, 12, W),
  flight: () => solid(path('M100 16 Q110 14 106 26 L82 54 L94 98 L82 104 L62 70 L44 88 L46 102 L36 106 L28 88 L12 80 L18 70 L32 74 L48 56 L16 36 L22 26 L64 38 Z', G), 7),
  fun: () => solid(path('M8 98 L46 34 L66 68 L78 50 L110 98 Z', G), 7) + path('M46 34 L61 59 L53 65 L46 57 L39 64 L31 61 Z', W, { 'stroke-width': 5 }) + circle(88, 26, 11, O),
  movies: () => solid(path('M10 42 H110 V54 Q98 60 110 70 V88 H10 V70 Q22 62 10 54 Z', G), 8) + line('M74 48 V54 M74 62 V68 M74 76 V82', 5) + path('M42 52 L46 62 L57 62 L48 69 L51 79 L42 73 L33 79 L36 69 L27 62 L38 62 Z', W, { 'stroke-width': 4 }),
  gifts: () => solid(path('M20 58 H100 V104 H20 Z', M), 8) + solid(path('M12 40 H108 V60 H12 Z', G), 6) + path('M52 40 H68 V104 H52 Z', O) + path('M60 40 Q34 38 34 24 Q36 12 48 18 Q58 24 60 40 Q62 24 72 18 Q84 12 86 24 Q86 38 60 40 Z', W),
  health: () => path('M42 40 V28 Q42 20 50 20 H70 Q78 20 78 28 V40', 'none', { 'stroke-width': 7 }) + solid(box(12, 38, 94, 62, 12, G), 8) + path('M52 50 H66 V62 H78 V76 H66 V88 H52 V76 H40 V62 H52 Z', W),
  general: () => solid(path('M28 12 H92 V104 L81 96 L70 104 L60 96 L49 104 L38 96 L28 104 Z', W), 8) + path('M28 12 H92 V34 H28 Z', G) + line('M42 50 H64 M42 64 H60 M42 78 H64 M78 50 H79 M78 64 H79 M78 78 H79', 6),
  payment: () => solid(path('M8 40 Q34 24 60 40 Q86 56 112 40 V82 Q86 98 60 82 Q34 66 8 82 Z', G), 8) + circle(60, 61, 13, W) + line('M22 52 V58 M98 64 V70', 6),
};

const svg = (inner, w, h, pad = 0) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="${-pad} ${-pad} ${w + 2 * pad} ${h + 2 * pad}">${inner}</svg>`;
const all = {};
for (const [name, make] of Object.entries(big)) { pen = 5; all[name] = { svg: svg(make(), 240, 240, 4), size: [240, 240] }; }
pen = 5; all.hero = { svg: svg(hero(), 360, 440).replace('width="360" height="440"', 'width="480" height="587"'), size: [360, 440] };
for (const [name, make] of Object.entries(small)) { pen = 6; all['cat-' + name] = { svg: svg(make(), 120, 120, 4), size: [120, 120] }; }
module.exports = { all };

// `node draw.js` writes every drawing into the app's asset catalog.
if (require.main === module) {
  const fs = require('fs'), path = require('path');
  const folder = path.join(__dirname, '../../ios/SplitConcept/Assets.xcassets/Art');
  fs.rmSync(folder, { recursive: true, force: true });
  fs.mkdirSync(folder, { recursive: true });
  const info = { author: 'xcode', version: 1 };
  fs.writeFileSync(`${folder}/Contents.json`, JSON.stringify({ info, properties: { 'provides-namespace': true } }, null, 2) + '\n');
  for (const [name, art] of Object.entries(all)) {
    const set = `${folder}/${name}.imageset`;
    fs.mkdirSync(set);
    fs.writeFileSync(`${set}/${name}.svg`, art.svg + '\n');
    fs.writeFileSync(`${set}/Contents.json`, JSON.stringify({ images: [{ filename: `${name}.svg`, idiom: 'universal' }], info }, null, 2) + '\n');
  }
}
