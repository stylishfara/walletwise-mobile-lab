import SwiftUI

/// "10 · Rewards", Figma node 6412:165656.
/// No motion in Figma; assumed: the flame ignites up from its base, then keeps flickering;
/// 146 counts up as it catches.
struct WrapRewardsView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var lit = false
    @State private var days: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            WrapOrangeBackground()

            FigmaCanvas {
                // "Glow": 360pt circle, #FEC92F at 28% inside a 77% group, blur 70.
                WrapGlow(shape: Circle(), color: Color(hex: 0xFEC92F, opacity: 0.28 * 0.77), blur: 70, shown: shown)
                    .at(-138, 591, 360, 360)
                // "Vector 6407": #D3902B, blur 71.8, exported 570.6 × 582.8 at (-89.5, -13.1).
                WrapGlow(shape: FireGlowShape(), color: Color(hex: 0xD3902B), blur: 71.82, shown: shown)
                    .at(-89.52, -13.14, 570.562, 582.777)

                WrapChrome()

                VStack(spacing: 16) {
                    flame
                        .background { FlameHalo(active: lit && !reduceMotion).opacity(shown ? 1 : 0) }
                    CountingText(value: days, font: WW.unbounded(72))
                        .foregroundStyle(.white)
                        .fixedSize()
                        .frame(height: 72 * 1.05)
                        .reveal(shown, delay: 0.35, y: 14)
                        .accessibilityLabel("146")
                }
                .at(24, top: 150, width: 342)

                Image("WrapSparkleDim1").twinkle(shown, delay: 0.7).at(70, 160, 22, 22)
                Image("WrapSparkleDim2").twinkle(shown, delay: 0.85, period: 2.2).at(300, 190, 26, 26)

                VStack(spacing: 16) {
                    Text("You checked in \(Text("146 days").foregroundStyle(Color(hex: 0xDA9058)))")
                        .font(WW.inter(24, weight: 600))
                        .frame(width: 293)
                        .reveal(shown, delay: 1.0, y: 16)
                    Text("You earned ₦3,200 in rewards. Your longest streak was 21 days.")
                        .inter(16, 400, lineHeight: 24)
                        .frame(width: 307)
                        .reveal(shown, delay: 1.15, y: 12)
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .at(24, top: 635, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.4, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.ignite, at: 0.05) // flame ignites
        .task {
            shown = true
            if reduceMotion {
                days = 146
            } else {
                withAnimation(.timingCurve(0.22, 1, 0.36, 1, duration: 1.5).delay(0.4)) { days = 146 }
            }
            try? await Task.sleep(for: .seconds(0.9))
            lit = true
        }
    }

    /// 267pt flame. Ignites by stretching up from its base, then flickers.
    private var flame: some View {
        Image("WrapFire")
            .resizable()
            .scaledToFill()
            .frame(width: 267, height: 267)
            .accessibilityHidden(true)
            .modifier(Flicker(active: lit && !reduceMotion))
            .keyframeAnimator(initialValue: FlamePose(), trigger: shown) { view, pose in
                view
                    .scaleEffect(x: pose.width, y: pose.height, anchor: .bottom)
                    .opacity(pose.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.height) {
                    CubicKeyframe(1.12, duration: 0.4)
                    SpringKeyframe(1, duration: 0.6, spring: .init(response: 0.4, dampingRatio: 0.5))
                }
                KeyframeTrack(\.width) {
                    CubicKeyframe(0.9, duration: 0.4)
                    SpringKeyframe(1, duration: 0.6, spring: .init(response: 0.4, dampingRatio: 0.5))
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 0.2)
                }
            }
    }
}

private struct FlamePose {
    var width: CGFloat = 0.5
    var height: CGFloat = 0.1
    var opacity: Double = 0
}

/// Irregular flame flicker: two out-of-step waves on height, width and lean, all from the base.
private struct Flicker: ViewModifier {
    let active: Bool

    func body(content: Content) -> some View {
        // One structure throughout (switching branches dropped the image); `active` just sets the strength.
        TimelineView(.animation(paused: !active)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let k = active ? 1.0 : 0.0
            let h = 1 + k * (0.025 * sin(t * 7.1) + 0.015 * sin(t * 13.3))
            let w = 1 - k * 0.015 * sin(t * 7.1 + 0.6)
            let lean = k * (1.6 * sin(t * 3.7) + 0.8 * sin(t * 9.2))
            content
                .scaleEffect(x: w, y: h, anchor: .bottom)
                .rotationEffect(.degrees(lean), anchor: .bottom)
        }
    }
}

/// Outline of the rewards glow, in its 570.562 × 582.777 export's coordinates.
private struct FireGlowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 570.562, sy = rect.height / 582.777
        let points: [(CGFloat, CGFloat)] = [
            (338.916, 143.639), (227.14, 165.48), (194.38, 186.037), (143.639, 270.832),
            (143.647, 400.017), (214.931, 427.576), (295.23, 439.139), (378.101, 400.017),
            (426.923, 295.885), (412.791, 206.593),
        ]
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.0 * sx, y: rect.minY + $0.1 * sy) })
        path.closeSubpath()
        return path
    }
}

/// Warm light behind the flame that breathes unevenly, like firelight.
private struct FlameHalo: View {
    let active: Bool

    var body: some View {
        TimelineView(.animation(paused: !active)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let k = active ? 1.0 : 0.0
            let pulse = 1 + k * (0.08 * sin(t * 5.3) + 0.05 * sin(t * 11.7))
            Ellipse()
                .fill(RadialGradient(colors: [Color(hex: 0xFFB13B, opacity: 0.55), Color(hex: 0xFF6A00, opacity: 0)],
                                     center: .center, startRadius: 0, endRadius: 120))
                .frame(width: 230, height: 240)
                .scaleEffect(pulse, anchor: .bottom)
                .opacity(0.75 + 0.25 * (pulse - 1) / 0.13)
                .offset(y: 20)
                .blur(radius: 18)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
