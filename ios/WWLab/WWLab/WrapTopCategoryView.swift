import SwiftUI

/// "4 · Top category", Figma node 6412:165492.
/// No motion in Figma; assumed: the coins drop in with a spin and bounce, then float; category bars fill in turn.
struct WrapTopCategoryView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false
    private let accent = Color(hex: 0xDA9058)

    private let categories: [(icon: String, name: String, value: String, fill: CGFloat)] = [
        ("WrapIconSend", "Transfers", "₦1.8M · 75%", 257),
        ("WrapIconPhone", "Airtime and data", "₦360k · 15%", 51),
        ("WrapIconZap", "Electricity", "₦240k · 10%", 34),
    ]

    var body: some View {
        ZStack {
            WrapOrangeBackground()

            FigmaCanvas {
                WrapChrome()

                Image("WrapSparkleCat1").twinkle(shown, delay: 0.7).at(50, 160, 20, 20)
                Image("WrapSparkleCat2").twinkle(shown, delay: 0.85, period: 2.2).at(320, 170, 24, 24)

                // Glow, Figma "Ellipse 2933": 300pt circle, #FBDFA1 at 46%, blur 60.7.
                WrapGlow(shape: Circle(), color: Color(hex: 0xFBDFA1, opacity: 0.46), blur: 60.69, shown: shown)
                    .at(46, 147, 300, 300)

                Image("WrapCoins")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 293, height: 320)
                    .accessibilityHidden(true)
                    .floating(landed, by: 6, tilt: 2, period: 3.2)
                    .keyframeAnimator(initialValue: CoinPose(), trigger: shown) { view, pose in
                        view
                            .scaleEffect(pose.scale)
                            .rotationEffect(.degrees(pose.angle))
                            .offset(y: pose.y)
                            .opacity(pose.opacity)
                    } keyframes: { _ in
                        KeyframeTrack(\.y) {
                            CubicKeyframe(14, duration: 0.45)   // falls a little past its spot
                            SpringKeyframe(0, duration: 0.6, spring: .init(response: 0.45, dampingRatio: 0.6))
                        }
                        KeyframeTrack(\.angle) {
                            CubicKeyframe(4, duration: 0.5)
                            SpringKeyframe(0, duration: 0.6, spring: .init(response: 0.5, dampingRatio: 0.6))
                        }
                        KeyframeTrack(\.scale) {
                            CubicKeyframe(1.03, duration: 0.45)
                            SpringKeyframe(1, duration: 0.6)
                        }
                        KeyframeTrack(\.opacity) {
                            LinearKeyframe(1, duration: 0.25)
                        }
                    }
                    .at(48, 135, 293, 320)

                VStack(spacing: 12) {
                    // Explicit break: iOS's balanced wrapping would otherwise move "to" down a line.
                    Text("Most of your money went to\n\(Text("Transfers").font(WW.inter(20, weight: 700)).foregroundStyle(accent))")
                        .font(WW.inter(20, weight: 500))
                        .lineSpacing(26 - 24.2)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .reveal(shown, delay: 0.6, y: 14)

                    VStack(spacing: 16) {
                        ForEach(Array(categories.enumerated()), id: \.offset) { i, c in
                            categoryRow(c, delay: 0.8 + Double(i) * 0.12)
                        }
                    }
                    .padding(.top, 4)
                }
                .foregroundStyle(.white)
                .at(24, top: 530, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.3, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.coins, at: 0.45) // coins land
        .task {
            shown = true
            try? await Task.sleep(for: .seconds(1.1))
            landed = true
        }
    }

    private func categoryRow(_ c: (icon: String, name: String, value: String, fill: CGFloat), delay: Double) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(c.icon)
                Text(c.name).frame(maxWidth: .infinity, alignment: .leading)
                Text(c.value)
            }
            .font(WW.inter(14, weight: 500))

            // Track #653613, fill #DA9058, both 8pt tall; fill widths from Figma (257 / 51 / 34 of 342).
            ZStack(alignment: .leading) {
                Capsule().fill(Color(hex: 0x653613))
                Capsule()
                    .fill(accent)
                    .frame(width: shown ? c.fill : 0)
                    .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 1.1).delay(delay + 0.15), value: shown)
            }
            .frame(height: 8)
        }
        .reveal(shown, delay: delay, y: 10)
        .accessibilityElement(children: .combine)
    }
}

private struct CoinPose {
    var y: CGFloat = -90
    var angle: Double = -14
    var scale: CGFloat = 0.82
    var opacity: Double = 0
}
