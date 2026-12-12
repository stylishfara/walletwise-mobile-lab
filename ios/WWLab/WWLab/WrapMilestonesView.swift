import SwiftUI

/// "11 · Milestones", Figma node 6412:165671 (shown just before the Summary).
/// No motion in Figma; assumed: the trophy rises and lands with a bounce, a light sweep shines across it,
/// then it floats; the timeline rows slide in from the left one by one.
struct WrapMilestonesView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false
    @State private var shine = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let milestones = [
        ("3 Jan", "First transaction of the year"),
        ("14 Mar", "Biggest payment, ₦150,000"),
        ("21 May", "Reached Tier 2"),
        ("24 Dec", "Busiest day, 7 transactions"),
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x8127E9), Color(hex: 0x220B3D)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                // "Vector 6407": #9B50D9, blur 55.9, exported 526.6 × 559.6 at (-51.8, -13.8).
                WrapGlow(shape: TrophyGlowShape(), color: Color(hex: 0x9B50D9), blur: 55.9, shown: shown)
                    .at(-51.81, -13.79, 526.6, 559.6)

                WrapChrome()

                trophy.at(75, 158, 240, 285)

                Image("WrapSparkleDim1").twinkle(shown, delay: 0.8).at(60, 170, 22, 22)
                Image("WrapSparkleDim3").twinkle(shown, delay: 0.95, period: 2.2).at(310, 160, 24, 24)

                VStack(spacing: 42) {
                    VStack(spacing: 10) {
                        Text("Happy Anniversary")
                            .font(WW.inter(20, weight: 500))
                            .frame(height: 26)
                            .reveal(shown, delay: 0.6, y: 12)
                        Text("2 YEARS")
                            .font(WW.unbounded(48))
                            .fixedSize()
                            .frame(height: 48 * 1.05)
                            .reveal(shown, delay: 0.7, duration: 0.7, y: 16, scale: 0.92)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(Array(milestones.enumerated()), id: \.offset) { i, m in
                            HStack(spacing: 10) {
                                Image("WrapDot")
                                    .reveal(shown, delay: 0.95 + Double(i) * 0.12, duration: 0.4, scale: 0.2)
                                Text(m.0)
                                    .foregroundStyle(Color(hex: 0xB195F1))
                                    .frame(width: 54, alignment: .leading)
                                Text(m.1)
                                    .foregroundStyle(.white)
                                    .fixedSize()
                            }
                            .font(WW.inter(14, weight: 500))
                            .frame(height: 21)
                            .modifier(SlideIn(shown: shown, delay: 0.95 + Double(i) * 0.12))
                            .accessibilityElement(children: .combine)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // "Line 2046": 1pt #B195F1 joining the first and last dots; it draws down as the rows arrive.
                    .background(alignment: .topLeading) {
                        Rectangle()
                            .fill(Color(hex: 0xB195F1))
                            .frame(width: 1, height: 37 * CGFloat(milestones.count - 1))
                            .scaleEffect(x: 1, y: shown || reduceMotion ? 1 : 0, anchor: .top)
                            .animation(.easeInOut(duration: 0.5).delay(0.95), value: shown)
                            .offset(x: 3.7, y: 10.5)
                            .accessibilityHidden(true)
                    }
                }
                .frame(width: 280.5)
                .at(55, top: 471, width: 280.5)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.6, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.chime, at: 0.45) // trophy lands
        .soundCue(.sparkle, at: 0.9, volume: 0.6) // shine sweeps
        .task {
            shown = true
            try? await Task.sleep(for: .seconds(0.85))
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9)) { shine = true }
            try? await Task.sleep(for: .seconds(0.3))
            landed = true
        }
    }

    /// 240 × 285 crop of a 1127 × 1395 render, drawn at 307.5 × 381.2 and shifted (0.4, -2.5); shadow 0 4 20 black 35%.
    private var trophy: some View {
        Image("WrapTrophy")
            .resizable()
            .frame(width: 307.54, height: 381.19)
            .offset(x: 0.43, y: -2.46)
            .frame(width: 240, height: 285)
            .clipped()
            // A diagonal light sweep, clipped to the trophy's own shape.
            .overlay {
                LinearGradient(colors: [.clear, .white.opacity(0.55), .clear], startPoint: .leading, endPoint: .trailing)
                    .frame(width: 70)
                    .rotationEffect(.degrees(20))
                    .offset(x: shine ? 200 : -200)
                    .blendMode(.plusLighter)
                    .mask {
                        Image("WrapTrophy")
                            .resizable()
                            .frame(width: 307.54, height: 381.19)
                            .offset(x: 0.43, y: -2.46)
                            .frame(width: 240, height: 285)
                            .clipped()
                    }
            }
            .shadow(color: .black.opacity(0.35), radius: 10, y: 4)
            .accessibilityHidden(true)
            .floating(landed, by: 5, tilt: 1, period: 3.4)
            .keyframeAnimator(initialValue: TrophyPose(), trigger: shown) { view, pose in
                view
                    .scaleEffect(pose.scale, anchor: .bottom)
                    .offset(y: pose.y)
                    .opacity(pose.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.y) {
                    CubicKeyframe(-14, duration: 0.45)
                    SpringKeyframe(0, duration: 0.55, spring: .init(response: 0.45, dampingRatio: 0.55))
                }
                KeyframeTrack(\.scale) {
                    CubicKeyframe(1.05, duration: 0.45)
                    SpringKeyframe(1, duration: 0.55, spring: .init(response: 0.45, dampingRatio: 0.55))
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 0.25)
                }
            }
    }
}

private struct TrophyPose {
    var y: CGFloat = 90
    var scale: CGFloat = 0.75
    var opacity: Double = 0
}

/// Slides a timeline row in from the left.
private struct SlideIn: ViewModifier {
    let shown: Bool
    let delay: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(x: shown || reduceMotion ? 0 : -24)
            .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.6).delay(delay), value: shown)
    }
}

/// Outline of the milestones glow, in its 526.6 × 559.6 export's coordinates.
private struct TrophyGlowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 526.6, sy = rect.height / 559.6
        let points: [(CGFloat, CGFloat)] = [
            (343.05, 161.523), (220.78, 111.8), (111.8, 203.133), (111.8, 420.892),
            (170.461, 447.8), (363.411, 447.8), (414.8, 321.721),
        ]
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.0 * sx, y: rect.minY + $0.1 * sy) })
        path.closeSubpath()
        return path
    }
}
