/* Balance engine. All amounts are integer cents, so nothing drifts.
   Every number shown in the prototype comes from here; none is typed into the UI. */
(function (root) {
  const sum = (list) => list.reduce((a, b) => a + b, 0);

  /* Split evenly; leftover cents go to the first people in the list. */
  function splitEqually(amount, ids) {
    if (!ids.length) return {};
    const base = Math.floor(amount / ids.length);
    const extra = amount - base * ids.length;
    return Object.fromEntries(ids.map((id, i) => [id, base + (i < extra ? 1 : 0)]));
  }

  /* How one entry moves one person's balance. Positive: the group owes them more. */
  function effect(entry, who) {
    if (entry.type === "payment") {
      return (entry.from === who ? entry.amount : 0) - (entry.to === who ? entry.amount : 0);
    }
    return (entry.payer === who ? entry.amount : 0) - (entry.split[who] || 0);
  }

  /* Entries in time order, each with its effect and the balance after it. */
  function ledger(entries, who) {
    let balance = 0;
    return entries.map((entry) => {
      const change = effect(entry, who);
      balance += change;
      return { entry, change, balance };
    });
  }

  function totals(entries, who) {
    const expenses = entries.filter((e) => e.type === "expense");
    const payments = entries.filter((e) => e.type === "payment");
    const paid = sum(expenses.filter((e) => e.payer === who).map((e) => e.amount));
    const share = sum(expenses.map((e) => e.split[who] || 0));
    const settled = sum(payments.map((e) => effect(e, who)));
    return { paid, share, settled, net: paid - share + settled };
  }

  /* What `who` owes `other` before any rerouting, with the entries behind it. */
  function direct(entries, who, other) {
    const parts = [];
    for (const e of entries) {
      let amount = 0;
      if (e.type === "payment") {
        if (e.from === who && e.to === other) amount = -e.amount;
        if (e.from === other && e.to === who) amount = e.amount;
      } else if (e.payer === other) amount = e.split[who] || 0;
      else if (e.payer === who) amount = -(e.split[other] || 0);
      if (amount) parts.push({ title: e.title, amount });
    }
    return { other, amount: sum(parts.map((p) => p.amount)), parts };
  }

  function directRoutes(entries, ids) {
    const routes = [];
    ids.forEach((a, i) => ids.slice(i + 1).forEach((b) => {
      const { amount } = direct(entries, a, b);
      if (amount > 0) routes.push({ from: a, to: b, amount });
      if (amount < 0) routes.push({ from: b, to: a, amount: -amount });
    }));
    return routes;
  }

  /* Greedy: the largest debtor pays the largest creditor until all are at zero. */
  function simplify(entries, ids) {
    const nets = ids.map((id) => ({ id, net: totals(entries, id).net }));
    const routes = [];
    for (;;) {
      const debtor = nets.reduce((a, b) => (b.net < a.net ? b : a));
      const creditor = nets.reduce((a, b) => (b.net > a.net ? b : a));
      if (debtor.net >= 0 || creditor.net <= 0) return routes;
      const amount = Math.min(-debtor.net, creditor.net);
      routes.push({ from: debtor.id, to: creditor.id, amount });
      debtor.net += amount;
      creditor.net -= amount;
    }
  }

  const api = { splitEqually, effect, ledger, totals, direct, directRoutes, simplify };
  if (typeof module !== "undefined") module.exports = api;
  else root.Engine = api;
})(this);
