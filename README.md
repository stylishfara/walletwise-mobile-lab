# WalletWise 2026 Wrap

A native iOS prototype of WalletWise's 2026 year-in-review ("Wrap"), built in SwiftUI from the Figma designs.

## Run it

1. Open `ios/WWLab/WWLab.xcodeproj` in Xcode.
2. Pick an iPhone simulator (iOS 26 or later) and press Run.

The Wrap opens straight away on the Intro. Swipe up for the next screen and down for the previous one; tapping also moves forward. Closing it leaves a "Replay 2026 Wrap" button.

## Screens

1. Intro
2. Transactions
3. Money moved
4. Top category
5. Biggest move
6. Top person
7. Busiest month
8. Habit (Weekend Spender)
9. Your patterns (Night owl)
10. Rewards
11. Money personality: The Planner
12. Money personality: The Connector
13. Milestones
14. Summary (a card that flips with a tap or a sideways drag, plus a share button)

Both money personality results are included so they can be compared. The final product would show one, chosen from the customer's data.

All figures are placeholder data from the Figma frames.

## Code layout (`ios/WWLab/WWLab`)

- `WWLabApp.swift`: app entry and `WrapFlow`, which orders the screens and handles swiping and the progress bar.
- `Wrap*View.swift`: one file per screen.
- `WrapKit.swift`: shared pieces:
  - `FigmaCanvas` and `.at()` place elements using Figma's 390 × 844 frame coordinates.
  - `.reveal()` runs entrance animations with Figma's easing.
  - Also here: glows, sparkles, the progress bar and the top bar.
- `WrapSound.swift`: sound effects, music bed and the mute button.
- `Theme.swift`: colours, fonts and font registration.
- `Fonts/`: Inter and Unbounded (SIL Open Font License).
- `Assets.xcassets`: illustrations and icons exported from Figma.
- `Sounds/`: sound effects and music bed (CC0, sources in IMPLEMENTATION.md).

Animations respect the system Reduce Motion setting. Sound follows the silent switch and can be muted with the speaker button at the top right.

For animation timings, data fields and build notes, see [IMPLEMENTATION.md](IMPLEMENTATION.md).
