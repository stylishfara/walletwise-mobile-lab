# Learnings

Traps and techniques worth not re-discovering. Newest last.

- **Prefix every Xcode command with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.** The active developer dir is Command Line Tools, so `xcodebuild`/`simctl` fail or pick the wrong toolchain without it. Xcode 27 has no Simulator.app; the simulator window is DeviceHub (`Xcode.app/Contents/Applications/DeviceHub.app`). (2026-12-11)

- **Figma SVG exports lose their blur and shadow filters in the asset catalog.** Glows come out as hard-edged blobs or vanish. Redraw them in SwiftUI as the exported shape + `.fill` + `.blur(radius:)` (see `WrapGlow` and the `*GlowShape` paths), and add shadows with `.shadow`. (2026-12-11)

- **Don't wrap the flow in `.ignoresSafeArea()`.** `FigmaCanvas` maps Figma y 46 to the safe-area top; ignoring the safe area pushes every screen under the status bar. Put `.ignoresSafeArea()` on backgrounds only. (2026-12-11)

- **A ViewModifier that switches between `if`/`else` branches can drop its content when the condition flips** (the flame image disappeared). Keep one view structure and scale the effect with a 0/1 strength factor. (2026-12-11)

- **Setting a `@State Date` from `onChange(initial:)` or `.task(id:)` to drive a `TimelineView`/`Canvas` intensity never took effect.** The fire stayed invisible, and the cause was not found. What works: draw at full strength and animate entry with `.scaleEffect`/`.opacity` on the Bool. (2026-12-11)

- **iOS balanced line wrapping moves the last word of a centred heading onto its own line**, which differs from Figma. Where Figma breaks the line, put an explicit `"\n"` in the string. (2026-12-11)

- **When comparing simulator screenshots with Figma renders, the two don't line up 1:1.** The iPhone 17 is 402×874pt against Figma's 390×844, and simulator = Figma + (6, 16)pt. Equal-height strips look misaligned when they aren't, so convert coordinates before "fixing" offsets. (2026-12-11)
