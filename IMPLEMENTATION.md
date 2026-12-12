# 2026 Wrap: implementation guide

This guide explains how to build the 2026 Wrap in the WalletWise app. It covers layout, navigation, every animation, the data each screen needs, and the places where the build deliberately differs from Figma.

The SwiftUI project in `ios/WWLab` is the working reference. Run it next to this guide (see [README.md](README.md)): when this document and the prototype disagree, the prototype shows the intended result. Every value below is taken from that code, so you can reproduce it in SwiftUI, UIKit, React Native or Flutter.

The Figma source is the "Wrap" section (node `6412:165334`) of the WalletWise Ltd file. Each screen's node id is listed in its section below.

---

## 1. Global rules

### Layout
- **Design frame:** 390 × 844 pt, matching Figma. All coordinates in this guide are Figma coordinates.
- **Safe area:** Figma's y 46, the bottom of its status bar, maps to the device's safe-area top. The frame is centred horizontally on wider phones.
- **Backgrounds:** gradients fill the whole screen, including under the status bar and home indicator. Content stays inside the safe area.
- **Reference code:** `FigmaCanvas` and `.at(x, y, w, h)` in `WrapKit.swift` do this mapping.

### Fonts
| Use | Font | Notes |
|---|---|---|
| Headlines, big numbers | **Unbounded**, weight 900 (Black) | Line height 1.05. Some titles use 600 (see each screen). |
| Everything else | **Inter**, 400 / 500 / 600 / 700 | Line heights as in Figma (e.g. 16/24, 14/21, 20/26). |

Both are variable fonts in `ios/WWLab/WWLab/Fonts/` and use the SIL Open Font License. Set the weight on the `wght` axis.

### Colours used across screens
| Token | Value |
|---|---|
| Primary (buttons, accents) | `#5A27CC` |
| Lilac accent text | `#B195F1` |
| Body text on light backgrounds | `#262626` |
| Flow background (shows between screens while sliding) | `#311471` |

Each screen's background gradient is listed in its section.

### Navigation
- The Wrap is presented **full screen** and **always opens on the Intro**.
- **Swipe up** goes to the next screen and **swipe down** to the previous one. **Tapping** anywhere on a story screen also goes to the next one. The Intro moves on only through its "Let's go" button, and the Summary is the end.
- **Swipe rules:**
  - Only vertical-dominant drags count; sideways drags are left for the Summary card.
  - The screen follows the finger while dragging.
  - Moving past the first or last screen gives 25% rubber-band resistance.
  - A swipe moves on when the drag passes **20% of screen height**, or when the predicted flick passes **40%**.
  - On release, the screen springs back with response 0.4s and damping 0.85.
- **Screen change:** the new screen slides in from the bottom (going forward) or the top (going back), using a spring with response 0.45s and damping 0.9.
- **Haptic:** a light selection tick on every screen change.
- The **close (X)** button, top left, dismisses the whole Wrap. Its hit area is 44 × 44 pt.

### Progress bar (not in Figma; added on purpose)
- **Position:** 14 segments, one per screen, at Figma (20, 48), 350 × 3 pt, with a 4 pt gap between segments.
- **States:**
  - Track: white at 14%.
  - Completed segments: white at 40%.
  - Current segment: fills left to right over **1.6 s, ease-in-out**, and refills from empty every time you arrive on it.
- It stays fixed while screens slide underneath it.
- Because of the bar, the close button and the small W logo sit **8 pt lower** than in Figma (y 66 and 70).

### Swipe hint (replaces Figma's "Next screen" label)
- **Content:** "Swipe up to continue" in Inter 12 / 400, white at 50%, with an up-chevron above it.
- **Position:** centred at y ≈ 783–827.
- **Motion:** the chevron nudges up 3 pt and back every 0.9 s.

### Reduce Motion
When the system Reduce Motion setting is on:
- Every entrance becomes a plain fade, with no movement or scaling.
- Looping motion stops: floating, twinkling, pulsing and flicker.
- Counters jump to their final value.

Keep this behaviour; it's an accessibility requirement.

---

## 2. Motion vocabulary

Every screen is built from these few patterns. Build them once as shared components.

| Name | What it does | Default values |
|---|---|---|
| **Reveal** | Fades in, rises and optionally scales into place after a delay. | Curve `cubic-bezier(0.22, 1, 0.36, 1)`, duration 0.6 s. Each use sets `delay`, `y` (rise distance) and `scale` (start scale). |
| **Twinkle** (sparkles) | Pops in as a Reveal (0.64 s, rise 6 pt, from scale 0.6). It then pulses forever between full and 40% opacity and between scale 1 and 0.8. | Pulse starts 0.7 s after its reveal. Period 1.8 s unless stated, ease-in-out, auto-reverse. |
| **Float** (illustrations) | After the entrance settles, drifts up and back with a slight tilt, forever. | Up 6 pt, tilt −1.5°, period 3 s, ease-in-out, auto-reverse. Screens override these values. |
| **Glow** | A coloured shape with a heavy blur behind the illustration. It fades in over 1 s, then "breathes" between scale 1 and 1.06. | Breath period 3.2 s, auto-reverse. |
| **Count-up** | A number animates from 0 to its value. | Curve `cubic-bezier(0.22, 1, 0.36, 1)`. Duration and delay are given per screen. |

> **Glows:** Figma draws glows as vector shapes with a layer blur. Blur filters don't survive SVG export, so draw the shape in code and blur it at runtime. The blur radius is given per screen.

**Reading the timelines below:** times are seconds after the screen appears. "Rise 16" means the element starts 16 pt lower and moves up into place. "Scale 0.6" means it starts at 60% size.

---

## 3. Screens

### 1 · Intro (`6412:165335`)
**Background:** `#4B27E9` → `#999999` (top to bottom). A tiled W-logo pattern at 7% opacity fades out down to 60% of the height.

The timings come from Figma's motion timeline, shifted to start at 0.25 s.

| Time | Element | Motion |
|---|---|---|
| 0.25 | Bottom white glow (ellipse 639 × 374, blur 70) | Reveal, 0.97 s, rise 80 |
| 0.25 | Glass W logo + "2026 / WRAP" | Rise 110 from scale 1.08, 0.85 s. No fade: they slide up into view. |
| 1.11 / 1.25 / 1.39 | Three sparkles | Reveal, 0.64 s, rise 6 / 8 / 5, from scale 0.72 |
| 1.13 | "YEAR IN REVIEW" | Reveal, 0.5 s, rise 10 |
| 1.27 | "Your 2026 Wrap is here" | Reveal, rise 16 |
| 1.43 | Subtitle | Reveal, rise 12 |
| 1.63 | "Let's go" button | Reveal, 0.66 s, rise 12, from scale 0.98. Pressed state: scale 0.97. |

### 2 · Transactions (`6412:165458`)
**Background:** `#6F54E8` → `#311471`. **Glow:** `#8823DC`.

| Time | Element | Motion |
|---|---|---|
| 0 | Paper plane | **Swirl in** (keyframes, below), then floats with a 2.8 s period |
| 0.3 | "103" | Count-up over 1.4 s |
| 0.6 / 0.75 | Sparkles | Reveal |
| 0.9 / 1.05 | Heading / body | Reveal, rise 16 / 12 |
| 1.3 | Swipe hint | Reveal, rise 6 |

**Plane swirl.** It starts at offset (−230, +190), rotation −38°, scale 0.55, invisible.
- **x:** −60 (0.45 s) → +36 (0.4 s) → 0 (spring, response 0.5, damping 0.7)
- **y:** −40 (0.5 s) → −22 (0.35 s) → 0 (spring)
- **Rotation:** +14° (0.55 s, banks into the turn) → −6° (0.35 s) → 0 (spring, response 0.45, damping 0.65)
- **Scale:** 1.06 (0.6 s) → 1 (spring)
- **Opacity:** reaches 1 within 0.25 s

### 3 · Money moved (`6412:165473`)
**Background:** purple, as screen 2. **Glow:** `#7E27D5`, blur 53.

| Time | Element | Motion |
|---|---|---|
| 0.15 | "In" bar (72 × 173, radius 12, white) | Grows up from the baseline, spring (response 0.7, damping 0.72) |
| 0.35 | "Out" bar (72 × 144, white 55%) | Same as the In bar |
| 0.5 / 0.7 | Amount labels above each bar | Reveal, rise 8 |
| 0.9 / 1.05 / 1.3 | Heading / body / hint | Reveal |

### 4 · Top category (`6412:165492`)
**Background:** orange, `#E97B27` → `#35271C` at 163°.

| Time | Element | Motion |
|---|---|---|
| 0 | Coins | **Drop**: start 90 pt up, rotation −14°, scale 0.82. They fall 14 pt past their spot (0.45 s), then spring back (response 0.45, damping 0.6). Rotation goes +4° then 0, and scale 1.03 then 1. Float starts at 1.1 s (6 pt, 2° tilt, 3.2 s). |
| 0.6 | Heading | Reveal, rise 14 |
| 0.8 / 0.92 / 1.04 | Category rows | Reveal, rise 10. Each bar's fill grows 0.15 s later over 1.1 s. Fill widths: 257 / 51 / 34 of 342. Track `#653613`, fill `#DA9058`, 8 pt tall. |

### 5 · Biggest move (`6412:165525`)
**Background:** orange.

| Time | Element | Motion |
|---|---|---|
| 0 | Banknote | **Tips forward in 3D**: starts tilted back 70° on the x-axis (lying almost flat), 50 pt low, scale 0.85. It overshoots to −8° (0.55 s), then springs to 0. Float starts at 1.2 s. |
| 0.3 | "₦150K" | Reveal, then count-up 0 → 150 over 1.4 s, starting at 0.35 s. "₦" is Inter 700; the number is Unbounded. |
| 0.9 / 1.05 / 1.3 | Text / hint | Reveal |

### 6 · Top person (`6412:165540`)
| Time | Element | Motion |
|---|---|---|
| 0.1 | Avatar circle (150 pt) | Reveal, 0.8 s, rise 20, from scale 0.6 |
| 0.45 | "Top person" tag | Reveal, rise 12, from scale 0.85 |
| 0.9 → | Avatar | Two soft rings grow out from it (to 1.45×) and fade, looping every 2.4 s, half a cycle apart |
| 0.9 → | Heart in the tag | Double beat (scale 1 → 1.3 → 1 → 1.2 → 1, 0.12 s per step) every 2.2 s |

### 7 · Busiest month (`6412:165558`)
**Bars:** 12 month bars, 18 pt wide, radius 6, white at 45%. December is solid white. Heights: 39, 46, 62, 54, 69, 46, 77, 62, 54, 85, 69, 146.

| Time | Element | Motion |
|---|---|---|
| 0.1 + 0.04 × month | Jan–Nov bars | Grow up in a left-to-right wave, spring (response 0.55, damping 0.8) |
| 0.75 | December | Shoots up last with a bouncier spring (response 0.6, damping 0.55) and a white glow (radius 12, 45%) |
| 1.05 / 1.2 / 1.35 / 1.5 | Text / hint | Reveal |

### 8 · Habit, "Weekend Spender" (`6412:165607`)
| Time | Element | Motion |
|---|---|---|
| 0 | Calendar | **Drops and swings on its rings**, pivoting from the top. It starts 110 pt up, swung −10°. It falls 10 pt past its spot, then springs back. The swing goes 7° → −4° → 2° → 0. Float starts at ~1.1 s. |
| 0.45 + 0.06 × day | Day chips M–S (38 pt) | Reveal, 0.5 s, rise 10, from scale 0.6 |
| 0.95 | Highlight | Steps Monday → Friday, 0.16 s per day. The chip it's on goes to white 45% and scale 1.08; on 0.12 s, off 0.35 s, which leaves a trail. |
| ~1.75 | Saturday | Lights up solid white with a pop (1 → 1.22 → 1, spring) and a light haptic |
| 1.25 / 1.4 / 1.6 | Text / hint | Reveal |

### 9 · Your patterns, "Night owl" (`6412:165634`)
**Background:** `#10143F` → `#525252`.

| Time | Element | Motion |
|---|---|---|
| 0 | Moon | **Rises on an arc**: from (+60, +120), turned −40°, scale 0.7. It overshoots 8 pt up, then springs into place (~1.25 s). From 1.2 s, its glow brightens and dims (2.6 s) and it rocks ±4° from a pivot above it (3.6 s). |
| 0.8 / 0.95 / 1.1 | Sparkles | Twinkle |
| 0.8 / 0.95 | Title / body | Reveal |
| 1.1 + 0.1 × card | Three stat cards | Reveal, 0.55 s, rise 14, from scale 0.85 |

### 10 · Rewards (`6412:165656`)
**Background:** orange. **Glows:** `#FEC92F` circle, and `#D3902B` shape with blur 72.

| Time | Element | Motion |
|---|---|---|
| 0 | Flame illustration | **Ignites**: stretches from its base to 1.12× height and 0.9× width (0.4 s), then springs back (response 0.4, damping 0.5) |
| 0.4 | "146" | Count-up over 1.5 s |
| 0.9 → | Flame | **Flicker**, forever, from its base: height 1 + 0.025·sin(7.1t) + 0.015·sin(13.3t), width 1 − 0.015·sin(7.1t + 0.6), lean 1.6°·sin(3.7t) + 0.8°·sin(9.2t) |
| 0.9 → | Warm halo behind the flame | Radial `#FFB13B` (55%) → transparent, 230 × 240, blur 18. Pulses irregularly: scale 1 + 0.08·sin(5.3t) + 0.05·sin(11.7t). |
| 1.0 / 1.15 / 1.4 | Text / hint | Reveal |

Keep the flame as the 3D illustration from Figma. A code-drawn particle fire was tried and rejected.

### 11 · Money personality: The Planner (`6412:165699`)
**Background:** `#8127E9` → `#220B3D`. **Glows:** `#9B50D9` shape (blur 56), and a `#FEA82F` circle bottom left.

| Time | Element | Motion |
|---|---|---|
| 0 | Planner book | **Stands up from lying flat**: rotates on the x-axis from 75° (pivot at its bottom edge) to −8° over 0.55 s, then springs to 0. It also starts 40 pt low, turned −6°, at scale 0.85. Float starts at 1.1 s (5 pt, 1.2°, 3.6 s). |
| 0.75 | "You're / The Planner" | Reveal, 0.7 s, rise 16, from scale 0.96 |
| 0.8 / 0.95 | Sparkles | Twinkle |
| 0.9 / 1.4 | Body / hint | Reveal |

### 12 · Money personality: The Connector (`6412:165712`)
**Background:** `#E9A827` → `#402103`.

| Time | Element | Motion |
|---|---|---|
| 0.15 | "You" disc (80 pt, white, people icon) | Reveal, 0.55 s, from scale 0.4 |
| 0.35 + 0.08 × link | Six dashed links (72 pt) | Each **draws outward** from the hub over 0.5 s (reveal the line from its centre end) |
| 0.6 + 0.08 × person | Contact bubbles T, C, B, O, +18 | **Pop**: from scale 0.2 with a spring (response 0.45, damping 0.55) |
| 1.05 | "A" (Ademola, top contact, 48 pt white) | Pops in last |
| 1.1 / 1.25 / 1.4+ | Title / body / stat cards | Reveal |
| 1.6 → | Network | Bubbles drift 3–4 pt with different periods (2.6–4.4 s). A soft ring ripples out from "You" every 2.4 s. |

> **Product decision needed:** screens 11 and 12 are two possible results of the same "money personality" screen. The prototype shows both so they can be compared. The app should show **one**, chosen from the customer's data. The Summary card's "Personality" row should then match it. It currently says "Night Owl".

### 13 · Milestones (`6412:165671`)
**Background:** `#8127E9` → `#220B3D`. **Glow:** `#9B50D9` shape, blur 56.

| Time | Element | Motion |
|---|---|---|
| 0 | Trophy | **Rises and lands**: from 90 pt low at scale 0.75. It overshoots 14 pt up to scale 1.05 (0.45 s), then springs down (response 0.45, damping 0.55). |
| 0.6 | "Happy Anniversary" | Reveal, rise 12 |
| 0.7 | "2 YEARS" | Reveal, 0.7 s, rise 16, from scale 0.92 |
| 0.85 | Trophy shine | A diagonal white light band sweeps across the trophy (0.9 s), masked to the trophy's shape and blended additively |
| 0.95 + 0.12 × row | Timeline rows | Slide in from 24 pt left and fade. Each dot pops from scale 0.2. |
| 0.95 | Timeline line (1 pt, `#B195F1`) | Draws downward over 0.5 s, from the first dot to the last |
| 1.15 → | Trophy | Float (5 pt, 1°, 3.4 s) |

### 14 · Summary (`6412:167030` front, `6412:165984` back)
- **Entrance** (smooth 0.6 s, rise 12):
  - 0 s: title.
  - 0.08 s: card (from scale 0.94).
  - 0.16 s onward: stat rows, 0.05 s apart.
  - 0.4 s: share button.
- **The card flips on its vertical axis:**
  - **Tap:** half-turn.
  - **Horizontal drag:** the card follows the finger. On release, it settles to the nearer face; a fast flick counts, using the predicted end position.
  - **Settle animation:** spring with response 0.55, damping 0.78. A light haptic plays when the face changes.
  - **Up/down drags** are ignored by the card, so they still change screens.
- The **title cross-fades** with the face (0.2 s):
  - Front: "My 2026 with WalletWise". Figma's front title is leftover placeholder copy.
  - Back: "Share your year and keep growing with WalletWise in 2027".
- **Front logo:**
  - The W sits slightly raised off the card with two purple shadows (`#1A0547`): 35% with radius 2 at y 2, and 25% with radius 8 at y 5.
  - It floats 1.5 pt on a 2.6 s cycle.
- **"Share my wrap"** opens the system share sheet with an image of the card.

---

## 4. Data to connect

Every figure in the prototype is placeholder data from Figma. Replace these with the customer's real values:

| Screen | Fields |
|---|---|
| 2 Transactions | Transaction count (103) |
| 3 Money moved | Total in (₦2.6M), total out (₦2.4M), difference ("₦200k more") |
| 4 Top category | Top three categories with name, icon, share %, and bar fill proportion |
| 5 Biggest move | Largest single transaction amount (₦150K) |
| 6 Top person | Most-paid contact name and initial |
| 7 Busiest month | Transactions per month (12 values); the peak month is highlighted |
| 8 Habit | Peak spending day of the week and time; the highlight sweep stops on that day |
| 9 Patterns | % after 6pm, most used service, peak time, average transaction |
| 10 Rewards | Check-in days, rewards earned, longest streak |
| 11 / 12 Personality | Which personality applies, plus that screen's stats (Connector: people paid, % on transfers, top contact) |
| 13 Milestones | Account age in years and four dated milestones |
| 14 Summary | Percentile ("Top 20%"), count, top category, busiest month, personality |

**Animation notes for real data:**
- Bar heights and widths should scale to the customer's values.
- Count-ups should animate to the real number.
- Format amounts the way the app does elsewhere (₦, K/M abbreviations).

---

## 5. Assets

All illustrations and icons are in `ios/WWLab/WWLab/Assets.xcassets`, exported from Figma.

- **3D illustrations** are single-resolution PNGs: plane, coins, note, calendar, moon, flame, trophy, planner and glass logo. Each screen crops them to its Figma frame, and the crop values are in the code comments. For production, re-export them at @2x and @3x from Figma.
- **Icons, sparkles and logos** are vector SVGs.
- **Glows** aren't image files; they're drawn in code (see section 2).

---

## 6. Deliberate differences from Figma

| Change | Why |
|---|---|
| Progress bar at the top; close button and logo 8 pt lower | Shows position in the story |
| "Swipe up to continue" with a nudging chevron instead of "Next screen" | Teaches the gesture |
| Summary front title changed to "My 2026 with WalletWise" | Figma has leftover placeholder copy |
| All animation | Figma has motion only for the Intro; everything else follows the patterns above |
| Some headings use a forced line break | iOS balanced wrapping otherwise breaks lines differently from Figma |

---

## 7. Sound

The prototype plays short sound effects on each screen's main moment, plus a quiet music bed. The reference code is `WrapSound.swift`, and the sound files are in `ios/WWLab/WWLab/Sounds/`.

### Rules
- **Audio session:** `.ambient`. Sound obeys the silent switch and mixes with the user's own music, never stopping it.
- **Mute button:** a speaker icon at the top right (Figma x 336, level with the close button) mutes all Wrap sound. The choice is remembered. Haptics keep working when muted.
- **Restraint:** one sound per screen on its main "landing" moment, not on every reveal. The screen-change swish is very quiet.
- **VoiceOver:** the music bed, the swish and the ticks are skipped, and other effects play at half volume, so nothing talks over speech.
- **Music bed:** starts with a 1.2 s fade-in when the Wrap opens and fades out (0.4 s) when it closes. It doesn't start if the user is already playing audio (`secondaryAudioShouldBeSilencedHint`).
- **Preloading:** every sound is loaded when the Wrap opens, so there's no delay on first play. A repeat of the same sound within 60 ms is ignored.
- **Pairing:** sounds fire on the same frame as their haptic and visual landing.

### Files
- **Effects:** mono, 48 kHz, 16-bit `.caf`.
  - Low rumble below 120 Hz is removed (phone speakers can't play it).
  - Each is trimmed to 1.6 s or less with a soft fade-out.
  - All are normalised to the same loudness, about −20 dB RMS.
- **Mix:** relative levels are set in code (`WrapSound.level(for:)`), not baked into the files:
  | Tier | Sounds | Volume |
  |---|---|---|
  | Hero | chime, shimmer, ignite | 0.8 |
  | Reveal | night, ding, coins, whoosh, flip, page, sparkle | 0.55 |
  | Light | pop, ping | 0.4 |
  | Tick | tick | 0.3 |
  | Screen-change swish | swipe | 0.22 |
- **Music bed:** stereo AAC `.m4a`, loudness-normalised to −20 LUFS, looped, played at 0.18.

### Cue map
| Screen | Moment | Sound | Time (s) |
|---|---|---|---|
| Every screen change | Slide | `swipe` | on change |
| 1 Intro | Logo and "2026 WRAP" rise | `shimmer` | 0.25 |
| 2 Transactions | Plane swirls in | `whoosh` | 0.05 |
| 3 Money moved | In bar, Out bar | `pop` (0.7, 0.6) | 0.3, 0.5 |
| 4 Top category | Coins land | `coins` | 0.45 |
| 5 Biggest move | Note tips in | `page` | 0.15 |
| 6 Top person | Avatar pops in | `pop` | 0.15 |
| 7 Busiest month | December peaks | `ping` | 0.85 |
| 8 Habit | Highlight steps Mon–Fri, then Saturday lights | `tick` ×5, slightly louder each step, then `ding` | 0.95 → 1.75 |
| 9 Patterns | Moon rises | `night` | 0.3 |
| 10 Rewards | Flame ignites | `ignite` | 0.05 |
| 11 Planner | Planner stands up | `page` | 0.4 |
| 12 Connector | "You", then each contact, then Ademola | `pop` | 0.15, 0.6–0.92, 1.05 |
| 13 Milestones | Trophy lands, then shine | `chime`, `sparkle` (0.6) | 0.45, 0.9 |
| 14 Summary | Arrival, then each card flip | `sparkle` (0.7), `flip` | 0.15, on flip |

### Sources and licence
Every sound is **CC0 (public domain)** from Freesound: free for commercial use, no attribution required. Before release, download the **original** files (a free Freesound login is needed) and reprocess them as described above. The prototype uses Freesound's high-quality MP3 previews.

| File | Freesound sound | Author |
|---|---|---|
| `swipe` | [UI Hover Micro Swish](https://freesound.org/people/Qvantor/sounds/878248/) | Qvantor |
| `shimmer` | [Shine Chime](https://freesound.org/people/Qvantor/sounds/879797/) | Qvantor |
| `whoosh` | [Whoosh #1](https://freesound.org/people/Kinoton/sounds/427823/) | Kinoton |
| `coins` | [coins-falling-013](https://freesound.org/people/Gerent/sounds/558992/) | Gerent |
| `tick` | [UI Click Soft Tap](https://freesound.org/people/Qvantor/sounds/878237/) | Qvantor |
| `pop` | [UI Bubble Pop](https://freesound.org/people/Qvantor/sounds/878245/) | Qvantor |
| `ding` | [Notification Ding](https://freesound.org/people/Qvantor/sounds/879783/) | Qvantor |
| `ping` | [UI Hover Glass Ping](https://freesound.org/people/Qvantor/sounds/878247/) | Qvantor |
| `night` | [Celesta Chime Descending](https://freesound.org/people/Qvantor/sounds/879801/) | Qvantor |
| `ignite` | [Torch - Ignite flame on soft](https://freesound.org/people/ldezem/sounds/386385/) | ldezem |
| `chime` | [Success Vibraphone Triad](https://freesound.org/people/Qvantor/sounds/878602/) | Qvantor |
| `sparkle` | [Gem Sparkle](https://freesound.org/people/Qvantor/sounds/878614/) | Qvantor |
| `flip` | [flipCard.wav](https://freesound.org/people/Splashdust/sounds/84322/) | Splashdust |
| `page` | [Paper_Flip_01](https://freesound.org/people/Rookster/sounds/615337/) | Rookster |
| `bed` | [Calm Ambient Piano Loop](https://freesound.org/people/Jadis0x/sounds/832628/) | Jadis0x |

Most of the effects come from one designer's library (Qvantor), so they share one soft, synthesised character.

### Recording a demo video with sound
Simulator screen recordings (DeviceHub, or `xcrun simctl io <device> recordVideo`) capture **video only, never app audio**. To make a demo video with sound, record the screen and mix the soundtrack in afterwards.

Debug builds of the prototype have three test switches, passed as environment variables. Release builds ignore them.

| Variable | Effect |
|---|---|
| `WRAP_STEP=<screen>` | Opens one screen directly, e.g. `rewards`, `summary` |
| `WRAP_AUTOPLAY=<seconds>` | Advances through every screen on its own, holding each for that many seconds (Habit and Connector get 0.8 s extra). The Summary card flips over and back. |
| `WRAP_SOUNDLOG=1` | Prints every sound as it plays: `WRAPSOUND <file> <volume> <unix time>` |

1. **Start recording:** `xcrun simctl io <device> recordVideo --codec=h264 video.mp4`, and note when it prints "Recording started".
2. **Launch the app:** `SIMCTL_CHILD_WRAP_AUTOPLAY=4.3 SIMCTL_CHILD_WRAP_SOUNDLOG=1 xcrun simctl launch --console <device> com.walletwise.wwlab > app.log`
3. **Stop recording** with Ctrl-C once the Summary has flipped back.
4. **Mix the soundtrack.** For each `WRAPSOUND` line:
   - Subtract the recording's start time to get its offset.
   - Place that file from `Sounds/` at that offset, at the logged volume. With ffmpeg, use `adelay`, then `amix` with `normalize=0`.
   - Loop `bed.m4a` underneath from its logged time.
5. **Normalise for sharing:** about −16 LUFS (`loudnorm=I=-16:TP=-1.5`).

If the recording is silent, check the speaker button. A muted state is remembered between launches.

---

## 8. Checklist before release

- [ ] Every screen matches Figma at 390 × 844 and looks right on smaller and larger iPhones.
- [ ] Swipe, tap and close work, and the Summary card flips without changing screens.
- [ ] Reduce Motion: no movement, only fades; numbers show their final value.
- [ ] VoiceOver reads each screen's text and the progress ("Screen 3 of 14").
- [ ] Sound: silent switch silences it, the mute button works and is remembered, the user's own music keeps playing, levels sound even on the iPhone speaker at 50% volume.
- [ ] Real data in place, including long names and large numbers.
- [ ] One personality screen per customer, matching the Summary.
