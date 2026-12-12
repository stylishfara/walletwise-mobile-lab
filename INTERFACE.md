# Interface conventions

The current UI/UX decisions for the WalletWise mobile lab. Update an entry in place when a decision changes.

## 2026 Wrap (`ios/WWLab`, SwiftUI)

- **Native SwiftUI, laid out in Figma coordinates.** Screens place elements with `FigmaCanvas` + `.at(x, y, w, h)` using the Figma 390×844 frame values directly, so the design file stays the source of truth. The canonical frames are in the Figma section "Wrap" (6412:165334).

- **Flow behaviour.**
  - The Wrap always opens on the Intro; there is no deep-linking in normal launches.
  - Swiping up or down moves between screens, and tapping also advances.
  - A faint segmented progress bar sits at the top, and each segment fills as you arrive on its screen.
  - A faint "Swipe up to continue" hint sits at the bottom, replacing Figma's "Next screen".
  - The close button and logo sit 8pt (`wrapChromeDrop`) below their Figma position so they clear the progress bar.

- **Every illustration animates.** Each one gets an entrance (rise, drop, swing or pop) and then a gentle idle motion such as floating, twinkling or a shine.
  - Entrances use the shared `.reveal()` with Figma's cubic-bezier (0.22, 1, 0.36, 1).
  - Reduce Motion is always respected.

- **Keep the client's 3D illustrations and animate the image itself.** A procedural particle fire was tried in place of the flame render and rejected; it "does not look good". Motion should be applied to the illustration itself: stretch, flicker, tilt, a glow behind it.

- **Illustration style mismatch.** The flame, trophy, moon and coins are glossy glass 3D. The Planner's book is softer clay-style 3D and looks out of place. Any replacement illustration should match the glass style, and should not be a calendar, because the Habit screen already uses one.
