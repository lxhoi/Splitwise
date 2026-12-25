(function () {
  const E = window.Engine, { PEOPLE } = window.Data;
  const ids = PEOPLE.map((p) => p.id), ME = "you";
  const app = document.getElementById("app"), toast = Object.assign(document.createElement("div"), { id: "toast" });
  toast.setAttribute("role", "status");
  const name = (id) => PEOPLE.find((p) => p.id === id).name;
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
  const money = (c) => "$" + (Math.abs(c) / 100).toLocaleString("en-US", { minimumFractionDigits: 2 });
  const short = (c) => money(c).replace(".00", "");
  const signed = (c) => (c > 0 ? "+" : c < 0 ? "−" : "") + money(c);
  const tone = (c) => (c < 0 ? "owe" : c > 0 ? "back" : "");
  const cents = (v) => { const n = Number(String(v).replace(",", ".")); return Number.isFinite(n) && n > 0 ? Math.round(n * 100) : 0; };

  /* Icon paths from Lucide (ISC). */
  const P = {
    home: '<path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z"/><path d="M9 21v-8h6v8"/>',
    cart: '<circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/><path d="M2 2h2l2.7 12.4a2 2 0 0 0 2 1.6h9.7a2 2 0 0 0 2-1.6L22 7H5.1"/>',
    bike: '<circle cx="18.5" cy="17.5" r="3.5"/><circle cx="5.5" cy="17.5" r="3.5"/><circle cx="15" cy="5" r="1"/><path d="M12 17.5V14l-3-3 4-3 2 3h2"/>',
    food: '<path d="M3 2v7a2 2 0 0 0 2 2h4a2 2 0 0 0 2-2V2M7 2v20M21 15V2a5 5 0 0 0-5 5v6a2 2 0 0 0 2 2h3Zm0 0v7"/>',
    peak: '<path d="m8 3 4 8 5-5 5 15H2z"/>',
    cup: '<path d="M17 8h1a4 4 0 1 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4ZM6 2v2M10 2v2M14 2v2"/>',
    bill: '<path d="M4 2v20l3-2 2.5 2 2.5-2 2.5 2 2.5-2 3 2V2l-3 2-2.5-29.5"/><path d="M8 9h8M8 13h6"/>',
    pay: '<path d="M5 12h14M13 6l6 6-6 6"/>', back: '<path d="m15 18-6-6 6-6"/>', x: '<path d="M18 6 6 18M6 6l12 12"/>', ok: '<path d="M20 6 9 17l-5-5"/>',
  };
  const icon = (k) => `<svg class="i" viewBox="0 0 24 24" aria-hidden="true">${P[k]}</svg>`;

  let entries = window.Data.ENTRIES.slice(), undo = null, timer;
  const blankDraft = () => ({ title: "", raw: "", payer: ME, mode: "equal", who: ids.slice(), exact: {} });
  const ui = { screen: "home", tab: "ledger", open: null, routes: "few", pick: 0, draft: blankDraft() };

  /* ---------- trip ---------- */
  function home() {
    const t = E.totals(entries, ME);
    const head = t.net < 0 ? "You owe the group" : t.net > 0 ? "The group owes you" : "You’re settled up";
    const settled = t.settled ? `<span class="op">${t.settled > 0 ? "+" : "−"}</span><div><small>Payments</small><strong>${money(t.settled)}</strong></div>` : "";
    return `
    <header class="bar"><h1>Đà Lạt trip</h1><span class="note" style="padding:0">4 people</span></header>
    <div class="scroll">
      <div class="balance"><p class="label">${head}</p><p class="big ${tone(t.net)}">${money(t.net)}</p></div>
      <div class="sum">
        <div><small>You paid</small><strong>${money(t.paid)}</strong></div><span class="op">−</span>
        <div><small>Your share</small><strong>${money(t.share)}</strong></div>${settled}
        ${settled ? "" : `<div class="res"><small>Balance</small><strong class="${tone(t.net)}">${signed(t.net)}</strong></div>`}
      </div>
      <div class="tabs" role="tablist">
        <button role="tab" data-tab="ledger" aria-selected="${ui.tab === "ledger"}">Expenses</button>
        <button role="tab" data-tab="people" aria-selected="${ui.tab === "people"}">Everyone</button>
      </div>
      ${ui.tab === "ledger" ? ledger() : people()}
    </div>
    <div class="dock">
      <button class="btn alt" data-go="add">Add expense</button>
      ${t.net ? `<button class="btn" data-go="settle">Settle ${money(t.net)}</button>` : ""}
    </div>`;
  }

  function ledger() {
    const rows = E.ledger(entries, ME).reverse().map(({ entry: e, change, balance }) => {
      const pay = e.type === "payment", open = ui.open === e.id;
      const by = pay ? "Payment" : `${name(e.payer)} paid ${short(e.amount)}`;
      return `<button class="row ${pay ? "pay" : ""}" data-row="${e.id}" aria-expanded="${open}"><span>${icon(pay ? "pay" : e.icon)}
        <span class="what"><b>${esc(e.title)}</b><small>${e.date} · ${by}</small></span>
        <span class="num ${tone(change)}">${signed(change)}</span><span class="run">${signed(balance)}</span></span></button>${open ? detail(e) : ""}`;
    }).join("");
    return `<div class="cols" aria-hidden="true"><span>Change</span><span>Balance</span></div>${rows}`;
  }

  function detail(e) {
    if (e.type === "payment") return `<div class="detail">Recorded by you. Splitwise did not move any money.</div>`;
    const list = Object.keys(e.split).map((id) => `<li class="${id === ME ? "me" : ""}"><span>${id === ME ? "Your share" : name(id)}</span><span>${money(e.split[id])}</span></li>`).join("");
    return `<ul class="detail"><li><span>${name(e.payer)} paid</span><span>${money(e.amount)}</span></li>${list}</ul>`;
  }

  function people() {
    return ids.map((id) => {
      const t = E.totals(entries, id);
      const word = t.net < 0 ? "owes" : t.net > 0 ? "gets back" : "settled";
      return `<div class="person"><span class="av ${id}">${name(id)[0]}</span><div><b>${name(id)}</b><small>Paid ${money(t.paid)}, share ${money(t.share)}</small></div>
        <span class="num ${tone(t.net)}"><small>${id === ME && t.net < 0 ? "owe" : id === ME && t.net > 0 ? "get back" : word}</small>${money(t.net)}</span></div>`;
    }).join("") + `<p class="note">Everyone’s balances add up to zero.</p>`;
  }

  /* ---------- settle ---------- */
  function mine() { return E.simplify(entries, ids).filter((r) => r.from === ME || r.to === ME); }

  function settle() {
    const list = mine(), r = list[Math.min(ui.pick, list.length - 1)], out = r.from === ME, other = out ? r.to : r.from;
    const sign = out ? 1 : -1;
    const debts = ids.filter((id) => id !== ME).map((id) => E.direct(entries, ME, id)).filter((d) => d.amount)
      .sort((a, b) => (b.other === other) - (a.other === other));
    const parts = (d) => d.parts.map((p) => `${esc(p.title).replace(/ /g, "&nbsp;")}&nbsp;${p.amount * sign < 0 ? "−" : ""}${short(p.amount)}`).join(", ");
    const why = debts.map((d) => {
      const iOwe = d.amount > 0;
      const text = iOwe ? `You owe ${name(d.other)}` : `${name(d.other)} owes you`;
      const moved = d.other !== other && list.length === 1 && iOwe !== out ? `, and pays ${name(other)} instead` : "";
      return `<li><span>${text}${iOwe ? "" : moved}<small>${parts(d)}</small></span><span class="n">${d.amount * sign < 0 ? "−" : ""}${money(d.amount)}</span></li>`;
    }).join("");
    const total = list.reduce((a, x) => a + x.amount, 0);
    const few = E.simplify(entries, ids), all = E.directRoutes(entries, ids), shown = ui.routes === "few" ? few : all;
    const chips = list.length > 1 ? `<div class="field"><div class="chips" role="radiogroup" aria-label="Payment">${list.map((x, i) =>
      `<button role="radio" aria-checked="${x === r}" data-pick="${i}">${name(out ? x.to : x.from)} ${money(x.amount)}</button>`).join("")}</div></div>` : "";
    return `
    <header class="bar"><button class="icon-btn" data-go="home" aria-label="Back">${icon("back")}</button><h1>Settle up</h1><span style="width:28px"></span></header>
    <div class="scroll">
      <div class="pay-head"><p>${out ? `You pay ${name(other)}` : `${name(other)} pays you`}</p><p class="big ${out ? "owe" : "back"}">${money(r.amount)}</p></div>
      ${chips}
      <section><h2>How we got ${money(total)}</h2><ul class="lines">${why}
        <li class="total"><span>${list.length > 1 ? (out ? "You owe in total" : "You get back in total") : out ? `You pay ${name(other)}` : `${name(other)} pays you`}</span><span class="n">${money(total)}</span></li></ul></section>
      <section><h2>Who pays whom</h2>
        <div class="seg"><button data-routes="few" aria-pressed="${ui.routes === "few"}">Fewest: ${few.length} payments</button><button data-routes="all" aria-pressed="${ui.routes === "all"}">Original: ${all.length}</button></div>
        ${map(shown)}
        <p class="note">Everyone ends up paying or getting back the same amount either way.</p></section>
    </div>
    <div class="dock"><p>${out ? "This records a payment. Send the money first." : "This records a payment. Check that the money arrived."}</p>
      <button class="btn" data-paid>${out ? `I’ve paid ${name(other)} ${money(r.amount)}` : `I’ve received ${money(r.amount)}`}</button></div>`;
  }

  function map(routes) {
    const at = { you: [48, 112], khoa: [305, 112], mai: [176, 32], linh: [176, 192] };
    const color = { you: "#0b3b33", khoa: "#6b4ea8", mai: "#a63d6e", linh: "#2f64a8" };
    const lines = [], labels = [];
    routes.forEach((r) => {
      const [x1, y1] = at[r.from], [x2, y2] = at[r.to], len = Math.hypot(x2 - x1, y2 - y1), ux = (x2 - x1) / len, uy = (y2 - y1) / len;
      const cls = r.from === ME ? "mine" : "", gap = 25;
      const sx = x1 + ux * gap, sy = y1 + uy * gap, ex = x2 - ux * (gap + 3), ey = y2 - uy * (gap + 3);
      const hx = ex - ux * 7, hy = ey - uy * 7;
      lines.push(`<path class="route ${cls}" d="M${sx} ${sy}L${ex} ${ey}M${hx - uy * 5} ${hy + ux * 5}L${ex} ${ey}L${hx + uy * 5} ${hy - ux * 5}"/>`);
      /* The two diagonals cross in the middle, so their labels sit off centre. */
      const straight = Math.abs(ux) > .99 || Math.abs(uy) > .99, k = straight ? .3 : .5;
      const lx = x1 + (x2 - x1) * k, ly = y1 + (y2 - y1) * k, txt = short(r.amount), w = txt.length * 8 + 8;
      labels.push(`<g class="lab ${cls}"><rect x="${lx - w / 2}" y="${ly - 10}" width="${w}" height="20" rx="5"/><text x="${lx}" y="${ly + 4.5}" text-anchor="middle">${txt}</text></g>`);
    });
    const nodes = ids.map((id) => `<circle cx="${at[id][0]}" cy="${at[id][1]}" r="22" fill="${color[id]}"/><text x="${at[id][0]}" y="${at[id][1] + 4.5}" text-anchor="middle" fill="#fff">${name(id)}</text>`).join("");
    const label = routes.map((r) => `${name(r.from)} to ${name(r.to)} ${money(r.amount)}`).join("; ");
    return `<svg class="map" viewBox="0 0 353 224" role="img" aria-label="${label}">${lines.join("")}${labels.join("")}${nodes}</svg>`;
  }

  /* ---------- add ---------- */
  function draftEntry() {
    const d = ui.draft, amount = cents(d.raw);
    const split = d.mode === "equal" ? E.splitEqually(amount, d.who)
      : Object.fromEntries(ids.map((id) => [id, cents(d.exact[id])]).filter(([, v]) => v));
    const left = amount - Object.values(split).reduce((a, b) => a + b, 0);
    const problem = !amount ? "Enter an amount to see how it changes your balance."
      : d.mode === "equal" && !d.who.length ? "Choose at least one person."
      : left > 0 ? `${money(left)} still to assign.` : left < 0 ? `${money(left)} too much assigned.` : "";
    return { problem, entry: { id: "n" + Date.now(), type: "expense", date: "Today", icon: "bill", title: d.title.trim() || "Expense", amount, payer: d.payer, split } };
  }

  function add() {
    const d = ui.draft, { entry } = draftEntry();
    return `
    <header class="bar"><button class="icon-btn" data-go="home" aria-label="Close">${icon("x")}</button><h1>Add expense</h1><span style="width:28px"></span></header>
    <div class="scroll">
      <label class="amount">$<input id="amount" aria-label="Amount" inputmode="decimal" autocomplete="off" placeholder="0.00" value="${esc(d.raw)}"></label>
      <div class="field"><label for="title">What was it for?</label><input id="title" autocomplete="off" maxlength="40" value="${esc(d.title)}"></div>
      <div class="field"><span class="lbl">Who paid?</span><div class="chips" role="radiogroup" aria-label="Who paid?">${ids.map((id) =>
        `<button role="radio" aria-checked="${d.payer === id}" data-payer="${id}">${name(id)}</button>`).join("")}</div></div>
      <div class="field"><span class="lbl">Who shares it?</span>
        <div class="seg" role="radiogroup" aria-label="Split method"><button role="radio" aria-checked="${d.mode === "equal"}" data-mode="equal">Equally</button><button role="radio" aria-checked="${d.mode === "exact"}" data-mode="exact">Exact amounts</button></div>
        ${ids.map((id) => d.mode === "equal"
          ? `<button class="who" role="checkbox" aria-checked="${d.who.includes(id)}" data-who="${id}"><span class="box">${d.who.includes(id) ? icon("ok") : ""}</span><span class="name">${name(id)}</span><span class="n" data-share="${id}">${money(entry.split[id] || 0)}</span></button>`
          : `<label class="who"><span class="name">${name(id)}</span><input data-exact="${id}" inputmode="decimal" autocomplete="off" placeholder="0.00" value="${esc(d.exact[id] || "")}"></label>`).join("")}
      </div>
    </div>
    <div class="dock" id="effect">${effectBar()}</div>`;
  }

  function effectBar() {
    const { problem, entry } = draftEntry(), now = E.totals(entries, ME).net, next = now + E.effect(entry, ME);
    const body = problem ? `<p aria-live="polite">${problem}</p>`
      : `<div class="effect" aria-live="polite"><small>Your balance</small><span class="${tone(now)}">${signed(now)}</span>${icon("pay")}<span class="${tone(next)}">${signed(next)}</span></div>`;
    return `${body}<button class="btn" data-save ${problem ? "disabled" : ""}>Add expense</button>`;
  }

  /* Update numbers in place while typing, so the field keeps focus. */
  function refreshDraft() {
    const { entry } = draftEntry();
    app.querySelectorAll("[data-share]").forEach((n) => { n.textContent = money(entry.split[n.dataset.share] || 0); });
    document.getElementById("effect").innerHTML = effectBar();
  }

  /* ---------- wiring ---------- */
  function render(keep) {
    const top = keep && app.querySelector(".scroll") ? app.querySelector(".scroll").scrollTop : 0;
    if (ui.screen === "settle" && !mine().length) ui.screen = "home";
    app.innerHTML = { home, settle, add }[ui.screen]();
    app.querySelector(".dock").before(toast);
    app.querySelector(".scroll").scrollTop = top;
  }
  function commit(entry, message) {
    undo = entries; entries = [...entries, entry];
    Object.assign(ui, { screen: "home", tab: "ledger", open: null, pick: 0, routes: "few", draft: blankDraft() });
    render();
    toast.innerHTML = `<span>${message}</span><button data-undo>Undo</button>`;
    toast.classList.add("on"); clearTimeout(timer); timer = setTimeout(() => toast.classList.remove("on"), 6000);
  }

  document.querySelector(".phone").addEventListener("click", (ev) => {
    const b = ev.target.closest("button"); if (!b) return;
    const s = b.dataset, d = ui.draft;
    /* Re-rendering replaces the pressed button; remember it to give focus back. */
    const key = Object.keys(s)[0], again = key && `[data-${key}="${s[key]}"]`;
    if (s.go) { ui.screen = s.go; render(); if (s.go === "add") document.getElementById("amount").focus(); return; }
    if ("save" in s) return commit(draftEntry().entry, "Expense added");
    if ("paid" in s) {
      const r = mine()[ui.pick];
      const out = r.from === ME;
      return commit({ id: "n" + Date.now(), type: "payment", date: "Today", title: out ? `You paid ${name(r.to)}` : `${name(r.from)} paid you`, ...r }, "Payment recorded");
    }
    if ("undo" in s) { entries = undo; toast.classList.remove("on"); return render(); }
    if (s.tab) ui.tab = s.tab;
    if (s.row) ui.open = ui.open === s.row ? null : s.row;
    if (s.routes) ui.routes = s.routes;
    if (s.pick) ui.pick = Number(s.pick);
    if (s.payer) d.payer = s.payer;
    if (s.mode) d.mode = s.mode;
    if (s.who) d.who = ids.filter((id) => (id === s.who ? !d.who.includes(id) : d.who.includes(id)));
    render(true);
    const el = again && app.querySelector(again); if (el) el.focus({ preventScroll: true });
  });
  app.addEventListener("input", (ev) => {
    const t = ev.target;
    if (t.id === "amount") ui.draft.raw = t.value;
    else if (t.id === "title") { ui.draft.title = t.value; return; }
    else if (t.dataset.exact) ui.draft.exact[t.dataset.exact] = t.value;
    refreshDraft();
  });

  /* Deep links such as #settle, used for the case study screenshots. */
  const start = {
    expanded: () => { ui.open = "e5"; }, people: () => { ui.tab = "people"; },
    settle: () => { ui.screen = "settle"; }, original: () => { ui.screen = "settle"; ui.routes = "all"; },
    add: () => { ui.screen = "add"; Object.assign(ui.draft, { raw: "48", title: "Taxi to airport" }); },
  };
  const hash = location.hash.slice(1);
  if (start[hash]) start[hash]();
  render();
  if (hash === "original" || hash === "routes") app.querySelector(".scroll").scrollTop = 9999;
  if (hash === "done") { ui.screen = "settle"; render(); app.querySelector("[data-paid]").click(); }
})();
