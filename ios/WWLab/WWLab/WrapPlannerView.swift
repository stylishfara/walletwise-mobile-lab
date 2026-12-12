import SwiftUI

/// "12 · Money personality" — The Planner, Figma node 6412:165699.
/// No motion in Figma; assumed: the planner swings up from lying flat (like a notebook being stood up),
/// settles with a small bounce, then floats; title and copy follow.
struct WrapPlannerView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x8127E9), Color(hex: 0x220B3D)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                // "Glow": 360pt circle, #FEA82F at 20%, layer 77%, blur 70.
                WrapGlow(shape: Circle(), color: Color(hex: 0xFEA82F, opacity: 0.2 * 0.77), blur: 70, shown: shown)
                    .at(-138, 591, 360, 360)
                // "Vector 6407": #9B50D9, blur 55.9, exported 558.6 × 497.6 at (-69.8, 57.2).
                WrapGlow(shape: PlannerGlowShape(), color: Color(hex: 0x9B50D9), blur: 55.9, shown: shown)
                    .at(-69.8, 57.2, 558.6, 497.6)

                WrapChrome()

                planner.at(48, 242, 295, 200)

                Image("WrapSparkleBig1").twinkle(shown, delay: 0.8).at(50, 160, 22, 22)
                Image("WrapSparkleCat2").twinkle(shown, delay: 0.95, period: 2.2).at(320, 180, 24, 24)

                VStack(spacing: 12) {
                    VStack(spacing: 0) {
                        Text("You’re").font(WW.unbounded(21, weight: 600)).foregroundStyle(.white)
                        Text("The Planner").font(WW.unbounded(34, weight: 600)).foregroundStyle(Color(hex: 0xB195F1))
                    }
                    .fixedSize()
                    .reveal(shown, delay: 0.75, duration: 0.7, y: 16, scale: 0.96)

                    Text("You pay bills early, top up before you run out and rarely send money late. Steady and in control.")
                        .inter(16, 400, lineHeight: 24)
                        .foregroundStyle(.white)
                        .frame(width: 318)
                        .reveal(shown, delay: 0.9, y: 12)
                }
                .multilineTextAlignment(.center)
                .at(24, top: 478, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.4, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.page, at: 0.4) // planner stands up
        .task {
            shown = true
            try? await Task.sleep(for: .seconds(1.1))
            landed = true
        }
    }

    /// 295 × 200 crop of a 1536 × 1024 render, drawn at 414.1 × 275.7 and shifted (3.2, -7.2).
    private var planner: some View {
        Image("WrapPlanner")
            .resizable()
            .frame(width: 414.09, height: 275.68)
            .offset(x: 3.18, y: -7.2)
            .frame(width: 295, height: 200)
            .clipped()
            .accessibilityHidden(true)
            .floating(landed, by: 5, tilt: 1.2, period: 3.6)
            .keyframeAnimator(initialValue: PlannerPose(), trigger: shown) { view, pose in
                view
                    .rotation3DEffect(.degrees(pose.tilt), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.6)
                    .rotationEffect(.degrees(pose.turn))
                    .scaleEffect(pose.scale, anchor: .bottom)
                    .offset(y: pose.y)
                    .opacity(pose.opacity)
            } keyframes: { _ in
                // Stands up from lying flat, overshoots slightly past upright, settles.
                KeyframeTrack(\.tilt) {
                    CubicKeyframe(-8, duration: 0.55)
                    SpringKeyframe(0, duration: 0.5, spring: .init(response: 0.4, dampingRatio: 0.6))
                }
                KeyframeTrack(\.y) {
                    CubicKeyframe(-10, duration: 0.5)
                    SpringKeyframe(0, duration: 0.5, spring: .init(response: 0.4, dampingRatio: 0.6))
                }
                KeyframeTrack(\.turn) {
                    CubicKeyframe(2, duration: 0.55)
                    SpringKeyframe(0, duration: 0.5)
                }
                KeyframeTrack(\.scale) {
                    CubicKeyframe(1.03, duration: 0.55)
                    SpringKeyframe(1, duration: 0.5)
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 0.25)
                }
            }
    }
}

private struct PlannerPose {
    var tilt: Double = 75
    var turn: Double = -6
    var y: CGFloat = 40
    var scale: CGFloat = 0.85
    var opacity: Double = 0
}

/// Outline of the planner glow, in its 558.6 × 497.6 export's coordinates.
private struct PlannerGlowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 558.6, sy = rect.height / 497.6
        let points: [(CGFloat, CGFloat)] = [
            (367.472, 152.348), (232.29, 111.8), (111.8, 186.28), (111.8, 363.857),
            (176.656, 385.8), (389.984, 385.8), (446.8, 282.986),
        ]
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.0 * sx, y: rect.minY + $0.1 * sy) })
        path.closeSubpath()
        return path
    }
}
