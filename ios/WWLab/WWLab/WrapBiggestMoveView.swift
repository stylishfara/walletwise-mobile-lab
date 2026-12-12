import SwiftUI

/// "5 · Biggest move", Figma node 6412:165525.
/// No motion in Figma; assumed: the note tips forward into place in 3D, then floats; ₦150K counts up.
struct WrapBiggestMoveView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false
    @State private var amount: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            WrapOrangeBackground()

            FigmaCanvas {
                // Glow, Figma "Ellipse 2933": 300 × 206 ellipse, #FBDFA1 at 46%, blur 60.7.
                WrapGlow(shape: Ellipse(), color: Color(hex: 0xFBDFA1, opacity: 0.46), blur: 60.69, shown: shown)
                    .at(46, 205, 300, 206)

                WrapChrome()

                VStack(spacing: 24) {
                    // 300.8 × 170 crop of a 1536 × 1024 render, drawn at 362.9 × 241.9 and shifted 5.9pt down.
                    Image("WrapNote")
                        .resizable()
                        .frame(width: 362.88, height: 241.93)
                        .offset(y: 5.89)
                        .frame(width: 300.769, height: 170)
                        .clipped()
                        .accessibilityHidden(true)
                        .floating(landed, by: 5, tilt: 1.2, period: 3.4)
                        .keyframeAnimator(initialValue: NotePose(), trigger: shown) { view, pose in
                            view
                                .rotation3DEffect(.degrees(pose.tilt), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.6)
                                .rotationEffect(.degrees(pose.spin))
                                .scaleEffect(pose.scale)
                                .offset(y: pose.y)
                                .opacity(pose.opacity)
                        } keyframes: { _ in
                            KeyframeTrack(\.tilt) {
                                CubicKeyframe(-8, duration: 0.55)
                                SpringKeyframe(0, duration: 0.6, spring: .init(response: 0.5, dampingRatio: 0.6))
                            }
                            KeyframeTrack(\.spin) {
                                CubicKeyframe(3, duration: 0.5)
                                SpringKeyframe(0, duration: 0.6)
                            }
                            KeyframeTrack(\.y) {
                                CubicKeyframe(-6, duration: 0.5)
                                SpringKeyframe(0, duration: 0.6)
                            }
                            KeyframeTrack(\.scale) {
                                CubicKeyframe(1.04, duration: 0.5)
                                SpringKeyframe(1, duration: 0.6)
                            }
                            KeyframeTrack(\.opacity) {
                                LinearKeyframe(1, duration: 0.3)
                            }
                        }

                    NairaCount(value: amount)
                        .foregroundStyle(.white)
                        .fixedSize()
                        .frame(height: 60 * 1.05)
                        .reveal(shown, delay: 0.3, y: 14)
                        .accessibilityLabel("150 thousand naira")
                }
                .at(24, top: 205, width: 342)

                Image("WrapSparkleBig1").twinkle(shown, delay: 0.7).at(70, 170, 22, 22)
                Image("WrapSparkleBig2").twinkle(shown, delay: 0.85, period: 2.2).at(300, 150, 26, 26)

                VStack(spacing: 16) {
                    Text("Your biggest payment was \(Text("₦150,000").foregroundStyle(Color(hex: 0xDA9058)))")
                        .font(WW.inter(24, weight: 600))
                        .frame(width: 293)
                        .reveal(shown, delay: 0.9, y: 16)
                    Text("Sent to a bank account on 14 March. Your smallest? ₦50 of airtime.")
                        .inter(16, 400, lineHeight: 24)
                        .frame(width: 307)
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
        .soundCue(.page, at: 0.15) // note tips in
        .task {
            shown = true
            if reduceMotion {
                amount = 150
            } else {
                withAnimation(.timingCurve(0.22, 1, 0.36, 1, duration: 1.4).delay(0.35)) { amount = 150 }
            }
            try? await Task.sleep(for: .seconds(1.2))
            landed = true
        }
    }
}

private struct NotePose {
    var tilt: Double = 70     // starts tipped back, lying almost flat
    var spin: Double = -6
    var y: CGFloat = 50
    var scale: CGFloat = 0.85
    var opacity: Double = 0
}

/// "₦150K": ₦ in Inter Bold, the figure in Unbounded Black, both 60pt. Counts up as `value` animates.
private struct NairaCount: View, Animatable {
    var value: Double
    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text("\(Text("₦").font(WW.inter(60, weight: 700)))\(Text("\(Int(value.rounded()))K").font(WW.unbounded(60)))")
            .monospacedDigit()
    }
}
