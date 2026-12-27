# Splitwise redesign: where does $148 come from?

A concept redesign of Splitwise for iOS. Splitwise tells you what you owe; this version shows the sum behind the number, on the same screen.

| Trip | Settle up | Add expense |
|---|---|---|
| ![Trip screen](assets/after/home.png) | ![Settle up screen](assets/after/settle.png) | ![Add expense screen](assets/after/add.png) |

## View it

Open `index.html` for the case study (Vietnamese and English) or `prototype/index.html` for the prototype. There is nothing to install or build. It also works on GitHub Pages from the repository root.

## Files

- `index.html`, `styles.css`: the case study
- `prototype/engine.js`: balances, splits and payment routes, in whole cents
- `prototype/data.js`: the invented sample trip
- `prototype/app.js`, `prototype/style.css`: the interface
- `tests/engine.test.js`: run with `node --test tests/engine.test.js`
- `docs/shots.mjs`: re-creates the screenshots in `assets/after` with `node docs/shots.mjs`
- `docs/tuan-1-brief-function-list.md`: week 1 brief, function list and UX audit (in Vietnamese)
- `docs/tuan-2-define-look-feel.md`: week 2 information architecture, competitor audit, insights, user flows and two visual directions (in Vietnamese)
- `docs/tuan-3-design-system.md`: week 3 document (in Vietnamese): definition of done, design system, wireframe review and the first finished feature
- `docs/tuan-3/`: HTML wireframes, the AI draft (v1) and the corrected version (v2)
- `docs/tuan-4-tinh-nang-va-case-study.md`: week 4, add expense and settle up designs, checklists (Vietnamese)
- `docs/tuan-4-case-study.md`: the case study (Vietnamese)
- `docs/tuan-4-kich-ban-trinh-bay.md`: 15 minute presentation script with Q&A (Vietnamese)
- `docs/tuan-2-so-do.json`: data behind the week 2 IA and swimlane diagrams in Figma
- `CLAUDE.md`: working rules for this project (in Vietnamese)
- `CHANGELOG.md`: every change to the project, newest first (in Vietnamese)

## iOS app

`ios/` holds a SwiftUI prototype of the Splitwise flows with its own illustrated look: every drawing is cut into one piece per person and closes when you settle up (`docs/tuan-4-giao-dien-moi.md`, in Vietnamese). It has no backend: the sample data is built in and changes are saved on the device.

- Open `ios/SplitConcept.xcodeproj` in Xcode 16 or later and run it on an iPhone simulator (iOS 17+).
- `ios/TripLedger` is a Swift package with the balance calculations. Test it with `swift test --package-path ios/TripLedger` (needs Xcode).
- No Xcode? `ios/MacPreview/build.sh --open` builds the same views as a Mac app inside an iPhone frame. It needs macOS 15+ and the Command Line Tools (`xcode-select --install`). The app lands in `ios/MacPreview/.build`.

## Status

Self-initiated concept, not affiliated with Splitwise and not tested with users. The case study lists what is unproven.

## Credits

Screenshots in `assets/before` and `assets/refs` come from [Mobbin](https://mobbin.com) and belong to their owners. They are included for commentary. Typeface: Archivo (SIL OFL, licence in `assets/fonts`). Icons: Lucide (ISC).
