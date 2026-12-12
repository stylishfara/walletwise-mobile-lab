import SwiftUI

/// "6 · Top person", Figma node 6412:165540.
/// No motion in Figma; assumed: the avatar pops in and sends out soft rings like a heartbeat, the tag rises
/// under it, and the heart in the tag beats every couple of seconds.
struct WrapTopPersonView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x242EBA), Color(hex: 0x0D1261)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                // Two "Glow" circles, 360pt, #5450D9, blur 70; the lower one at 77%.
                WrapGlow(shape: Circle(), color: Color(hex: 0x5450D9), blur: 70, shown: shown).at(166, -103, 360, 360)
                WrapGlow(shape: Circle(), color: Color(hex: 0x5450D9, opacity: 0.77), blur: 70, shown: shown).at(-138, 591, 360, 360)

                WrapChrome()

                VStack(spacing: 32) {
                    avatar
                    tag
                }
                .at(24, top: 202, width: 342)

                Image("WrapSparkleBig1").twinkle(shown, delay: 0.7).at(80, 160, 22, 22)
                Image("WrapSparkleCat1").twinkle(shown, delay: 0.85, period: 2.2).at(290, 200, 20, 20)

                VStack(spacing: 12) {
                    // Explicit break to match Figma; iOS's balanced wrapping would move "to" down a line.
                    Text("You sent the most to\n\(Text("Ademola").foregroundStyle(Color(hex: 0x8C92EF)))")
                        .font(WW.inter(24, weight: 600))
                        .frame(width: 293)
                        .reveal(shown, delay: 0.9, y: 16)
                    Text("14 transfers, ₦65.6k in total. More than anyone else.")
                        .inter(16, 400, lineHeight: 24)
                        .frame(width: 250)
                        .reveal(shown, delay: 1.05, y: 12)
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .at(24, top: 607, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.3, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.pop, at: 0.15) // avatar pops in
        .task {
            shown = true
            try? await Task.sleep(for: .seconds(0.9))
            landed = true
        }
    }

    /// 150pt circle: white 20% fill, 3pt white 60% border, shadow 0 12 30 #260D66 at 35%.
    private var avatar: some View {
        ZStack {
            PulseRings(active: landed)
            Circle()
                .fill(.white.opacity(0.2))
                .overlay(Circle().strokeBorder(.white.opacity(0.6), lineWidth: 3))
                .shadow(color: Color(hex: 0x260D66, opacity: 0.35), radius: 15, y: 12)
            Text("A")
                .font(WW.unbounded(64))
                .foregroundStyle(.white)
        }
        .frame(width: 150, height: 150)
        .reveal(shown, delay: 0.1, duration: 0.8, y: 20, scale: 0.6)
        .accessibilityLabel("Ademola")
    }

    private var tag: some View {
        HStack(spacing: 6) {
            HeartBeat(active: landed)
            Text("Top person")
                .font(WW.inter(12, weight: 600))
                .foregroundStyle(WW.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.white, in: Capsule())
        .reveal(shown, delay: 0.45, y: 12, scale: 0.85)
    }
}

/// Soft rings that grow out of the avatar and fade, one after another.
private struct PulseRings: View {
    let active: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if active && !reduceMotion {
            TimelineView(.animation) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                ZStack {
                    ForEach(0..<2, id: \.self) { i in
                        let phase = ((t / 2.4) + Double(i) * 0.5).truncatingRemainder(dividingBy: 1)
                        Circle()
                            .stroke(.white.opacity(0.35 * (1 - phase)), lineWidth: 2)
                            .scaleEffect(1 + phase * 0.45)
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }
}

/// The tag's heart: a quick double beat every 2.2s.
private struct HeartBeat: View {
    let active: Bool
    @State private var beats = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image("WrapHeart")
            .phaseAnimator([1.0, 1.3, 1.0, 1.2, 1.0], trigger: beats) { view, scale in
                view.scaleEffect(scale)
            } animation: { _ in .easeOut(duration: 0.12) }
            .task(id: active) {
                guard active, !reduceMotion else { return }
                while !Task.isCancelled {
                    beats += 1
                    try? await Task.sleep(for: .seconds(2.2))
                }
            }
    }
}
