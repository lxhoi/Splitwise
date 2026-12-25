const test = require("node:test");
const assert = require("node:assert/strict");
const E = require("../prototype/engine.js");
const { PEOPLE, ENTRIES } = require("../prototype/data.js");
const ids = PEOPLE.map((p) => p.id);
const total = (list) => list.reduce((a, b) => a + b, 0);

test("the sample trip matches the numbers quoted in the case study", () => {
  assert.deepEqual(E.totals(ENTRIES, "you"), { paid: 11400, share: 20900, settled: 0, net: -9500 });
  assert.equal(E.direct(ENTRIES, "you", "khoa").amount, 10600);
  assert.equal(E.direct(ENTRIES, "you", "mai").amount, -800);
  assert.equal(E.direct(ENTRIES, "you", "linh").amount, -300);
  assert.equal(E.directRoutes(ENTRIES, ids).length, 6);
  assert.equal(E.simplify(ENTRIES, ids).length, 3);
});

test("the last running balance equals the net balance", () => {
  for (const id of ids) assert.equal(E.ledger(ENTRIES, id).at(-1).balance, E.totals(ENTRIES, id).net);
});

test("equal splits never lose a cent", () => {
  for (const amount of [1, 100, 1000, 9999]) assert.equal(total(Object.values(E.splitEqually(amount, ids.slice(0, 3)))), amount);
});

/* Random groups: rerouting must never change what a person owes overall. */
test("simplified and direct routes both settle everyone", () => {
  let seed = 7;
  const rnd = (n) => (seed = (seed * 48271) % 2147483647) % n;
  for (let run = 0; run < 300; run++) {
    const entries = Array.from({ length: 1 + rnd(12) }, (_, i) => {
      const amount = 1 + rnd(50000);
      if (rnd(5) === 0) { const f = rnd(4); return { type: "payment", title: "p" + i, from: ids[f], to: ids[(f + 1 + rnd(3)) % 4], amount }; }
      const some = ids.filter(() => rnd(2));
      return { type: "expense", title: "x" + i, amount, payer: ids[rnd(4)], split: E.splitEqually(amount, some.length ? some : ids) };
    });
    for (const routes of [E.simplify(entries, ids), E.directRoutes(entries, ids)]) {
      const pay = routes.map((r) => ({ type: "payment", title: "s", ...r }));
      for (const id of ids) assert.equal(E.totals([...entries, ...pay], id).net, 0);
    }
  }
});
