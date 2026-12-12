import SwiftUI

/// "9 · Your patterns", Figma node 6412:165634.
/// No motion in Figma; assumed: the moon rises into place with a slow turn, glows softly and rocks like
/// it's hanging in the sky; the three stat cards pop in one by one.
struct WrapPatternsView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let stats = [("Airtime", "Most used"), ("7pm", "Peak time"), ("₦4,800", "Average")]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x10143F), Color(hex: 0x525252)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                WrapChrome()

                Image("WrapSparkleNight1").twinkle(shown, delay: 0.8).at(60, 150, 18, 18)
                Image("WrapSparkleNight2").twinkle(shown, delay: 0.95, period: 2.3).at(300, 160, 24, 24)
                Image("WrapSparkleNight3").twinkle(shown, delay: 1.1, period: 1.6).at(320, 320, 16, 16)

                moon.at(41, 161, 309, 309)

                VStack(spacing: 16) {
                    VStack(spacing: 0) {
                        Text("You're a").font(WW.unbounded(21, weight: 600))
                        Text("Night owl").font(WW.unbounded(34, weight: 600))
                    }
                    .frame(width: 272)
                    .reveal(shown, delay: 0.8, duration: 0.7, y: 16, scale: 0.96)

                    Text("62% of your transactions happened after 6pm.")
                        .inter(16, 400, lineHeight: 24)
                        .frame(width: 307)
                        .reveal(shown, delay: 0.95, y: 12)

                    HStack(spacing: 8) {
                        ForEach(Array(stats.enumerated()), id: \.offset) { i, s in
                            VStack(spacing: 2) {
                                Text(s.0).font(WW.inter(14, weight: 600))
                                Text(s.1).font(WW.inter(10, weight: 500))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color(hex: 0xF5F5F5, opacity: 0.14), in: RoundedRectangle(cornerRadius: 12)) // #F5F5F524
                            .reveal(shown, delay: 1.1 + Double(i) * 0.1, duration: 0.55, y: 14, scale: 0.85)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .at(24, top: 493, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.5, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.night, at: 0.3) // moon rises
        .task {
            shown = true
            try? await Task.sleep(for: .seconds(1.2))
            landed = true
        }
    }

    private var moon: some View {
        Image("WrapMoon")
            .resizable()
            .scaledToFill()
            .accessibilityHidden(true)
            // Soft moonlight that brightens and fades.
            .shadow(color: .white.opacity(landed && !reduceMotion ? 0.35 : 0.15), radius: landed ? 28 : 16)
            .animation(landed ? .easeInOut(duration: 2.6).repeatForever(autoreverses: true) : .default, value: landed)
            // Gentle rock, pivoting from above as if hung in the sky.
            .rotationEffect(.degrees(landed && !reduceMotion ? 4 : 0), anchor: UnitPoint(x: 0.6, y: -0.2))
            .animation(landed ? .easeInOut(duration: 3.6).repeatForever(autoreverses: true) : .default, value: landed)
            .keyframeAnimator(initialValue: MoonPose(), trigger: shown) { view, pose in
                view
                    .rotationEffect(.degrees(pose.turn))
                    .scaleEffect(pose.scale)
                    .offset(x: pose.x, y: pose.y)
                    .opacity(pose.opacity)
            } keyframes: { _ in
                // Rises on a shallow arc from lower right.
                KeyframeTrack(\.x) {
                    CubicKeyframe(0, duration: 1.0)
                }
                KeyframeTrack(\.y) {
                    CubicKeyframe(-8, duration: 0.75)
                    SpringKeyframe(0, duration: 0.5, spring: .init(response: 0.5, dampingRatio: 0.7))
                }
                KeyframeTrack(\.turn) {
                    CubicKeyframe(4, duration: 0.8)
                    SpringKeyframe(0, duration: 0.5)
                }
                KeyframeTrack(\.scale) {
                    CubicKeyframe(1.02, duration: 0.75)
                    SpringKeyframe(1, duration: 0.5)
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 0.5)
                }
            }
    }
}

private struct MoonPose {
    var x: CGFloat = 60
    var y: CGFloat = 120
    var turn: Double = -40
    var scale: CGFloat = 0.7
    var opacity: Double = 0
}
