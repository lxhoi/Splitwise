"""Copies the iOS views and swaps the parts that macOS draws differently.

Usage: adapt.py <ios/SplitConcept> <output folder>
Every edit must match exactly once, so a change in the iOS code that breaks the
preview fails the build here instead of being skipped. The iOS files are only read.
"""
import json
import pathlib
import re
import sys

src, out = map(pathlib.Path, sys.argv[1:3])
FILES = ["AddExpenseView", "SettleView", "Style", "TripStore", "TripView"]
code = {name: (src / f"{name}.swift").read_text(encoding="utf-8") for name in FILES}


def swap(name, pattern, new, regex=False):
    pattern = pattern if regex else re.escape(pattern)
    code[name], count = re.subn(pattern, lambda _: new, code[name], flags=re.S)
    if count != 1:
        sys.exit(f"adapt.py: expected 1 match in {name}.swift, found {count}: {pattern}")


# Colours: actool is not part of the Command Line Tools, so read the asset catalog here.
for asset in ["Brand", "OnBrand", "Owe", "Back", "Panel"]:
    colors = json.loads((src / f"Assets.xcassets/{asset}.colorset/Contents.json").read_text())["colors"]
    light, dark = ("0x" + "".join(c["color"]["components"][k][2:] for k in ("red", "green", "blue")) for c in colors)
    swap("Style", f'Color("{asset}")', f"Color.adaptive({light}, {dark})")

# Room for the home indicator, and a data file outside the Documents folder.
swap("Style", ".padding(.vertical, 12)\n            .background(.background)",
     ".padding(.top, 12)\n            .padding(.bottom, Phone.bottom + 6)\n            .background(.background)")
swap("TripStore", '.documentsDirectory.appending(path: "trip.json")', "TripStore.previewFile")

# Navigation, sheet and menu stay inside the phone (see PhoneShell).
for name in ["AddExpenseView", "SettleView"]:
    swap(name, r"@Environment(\.dismiss)", r"@Environment(\.phoneDismiss)")
swap("TripView", r"        \.navigationTitle\(.*?\.animation\(\.snappy, value: store\.entries\)",
     "        .animation(.snappy, value: store.entries)\n"
     "        .modifier(PhoneShell(isSettling: $isSettling, isAdding: $isAdding))", regex=True)
swap("SettleView", r'        \.navigationTitle\("Settle up"\).*?#endif\n', "", regex=True)
swap("AddExpenseView", "        NavigationStack {", "        Group {")
swap("AddExpenseView", r'            \.navigationTitle\("Add expense"\).*?ToolbarItem[^\n]*\n            \}\n', "", regex=True)

# Segmented pickers.
for name, title, new in [
    ("TripView", "View", "Segments(selection: $tab, items: Tab.allCases.map { ($0, $0.rawValue) })"),
    ("SettleView", "Payment", r'Segments(selection: $picked, items: mine.indices.map { ($0, "\(store.name(iPay ? mine[$0].to : mine[$0].from)) \(Money.short(mine[$0].amount))") })'),
    ("SettleView", "Routes", r'Segments(selection: $showsOriginal, items: [(false, "Fewest: \(fewest.count) payments"), (true, "Original: \(original.count)")])'),
    ("AddExpenseView", "Who paid?", "Segments(selection: $payer, items: store.people.map { ($0.id, $0.name) })"),
    ("AddExpenseView", "Split", 'Segments(selection: $isExact, items: [(false, "Equally"), (true, "Exact amounts")])'),
]:
    swap(name, r'Picker\("' + re.escape(title) + r'".*?\.pickerStyle\(\.segmented\)', new, regex=True)

# macOS shows a text field's title as a label, so pass it as the prompt.
swap("AddExpenseView", 'TextField("0.00", text: $amountText)', 'TextField("", text: $amountText, prompt: Text("0.00"))')
swap("AddExpenseView", 'TextField("What was it for?", text: $title)', 'TextField("", text: $title, prompt: Text("What was it for?"))')
swap("AddExpenseView", 'TextField("0.00", text: Binding(get: { exact[person.id] ?? "" }, set: { exact[person.id] = $0 }))',
     'TextField("", text: Binding(get: { exact[person.id] ?? "" }, set: { exact[person.id] = $0 }), prompt: Text("0.00"))')

# macOS text styles are smaller than the iOS ones.
SIZES = {
    ".font(.footnote)": ".font(.system(size: 13))",
    ".font(.subheadline)": ".font(.system(size: 15))",
    ".font(.headline)": ".font(.system(size: 17, weight: .semibold))",
    ".system(.largeTitle, weight: .bold)": ".system(size: 34, weight: .bold)",
}
for name, text in code.items():
    for old, new in SIZES.items():
        text = text.replace(old, new)
    (out / f"{name}.swift").write_text(text, encoding="utf-8")
