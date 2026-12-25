/* Sample trip. People and expenses are invented for the prototype. */
(function (root) {
  const E = typeof module !== "undefined" ? require("./engine.js") : root.Engine;
  const PEOPLE = [
    { id: "you", name: "You" },
    { id: "khoa", name: "Khoa" },
    { id: "mai", name: "Mai" },
    { id: "linh", name: "Linh" },
  ];
  const all = PEOPLE.map((p) => p.id);
  const expense = (id, date, title, icon, amount, payer, ids) =>
    ({ id, type: "expense", date, title, icon, amount, payer, split: E.splitEqually(amount, ids) });

  const ENTRIES = [
    expense("e1", "Nov 1", "Villa", "home", 28000, "khoa", all),
    expense("e2", "Nov 1", "Groceries", "cart", 6400, "mai", all),
    expense("e3", "Nov 2", "Motorbikes", "bike", 9600, "you", all),
    expense("e4", "Nov 2", "Dinner", "food", 12000, "linh", all),
    expense("e5", "Nov 3", "Canyon tour", "peak", 18000, "khoa", ["you", "khoa", "mai"]),
    expense("e6", "Nov 3", "Coffee", "cup", 1800, "you", ["you", "linh"]),
  ];
  const api = { PEOPLE, ENTRIES };
  if (typeof module !== "undefined") module.exports = api;
  else root.Data = api;
})(this);
