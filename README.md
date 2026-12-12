# WalletWise Mobile Lab

Playground for testing ideas for the WalletWise mobile app.

- `references/`: screens to react to (screenshots, Figma exports). Name them by screen, e.g. `home-current.png`.
- `explorations/`: one self-contained HTML mockup per idea, sized for 390 × 844.
- `index.html`: opens every exploration side by side in phone frames. Register new ones in the `explorations` array.

Open `index.html` in a browser to compare.

## Native iOS reproductions (`ios/WWLab`)

SwiftUI app for seeing Figma screens 1:1 in the iOS Simulator. Current build: the 2026 Wrap flow, Intro (6412:165335) → Transactions (6412:165458) → Summary (6412:167030 / 6412:165984). It always opens on the Intro; swipe up for the next screen, down for the previous. Earlier screens (Home, Airtime and its ideas) are archived in `ios/_archive/2026-12-11/` and are not built.
Open `ios/WWLab/WWLab.xcodeproj` in Xcode and run on an iPhone 16e (390 × 844, same frame as Figma).
