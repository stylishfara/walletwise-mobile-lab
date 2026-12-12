import SwiftUI

/// "2 · Transactions", Figma node 6412:165458.
/// No motion in Figma for this frame; the entrance (plane drifts in, number counts up) is assumed, in the Intro's style.
struct WrapTransactionsView: View {
    var count = 103
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var counted: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x6F54E8), Color(hex: 0x311471)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                // Purple glow behind the plane, Figma "Vector 6407": #8823DC, blurred 55.9.
                // The SVG's blur filter doesn't survive the asset catalog, so the shape is drawn here.
                GlowShape()
                    .fill(Color(hex: 0x8823DC))
                    .blur(radius: 55.9)
                    .at(-151.8, -13.8, 647.6, 580.6)
                    .allowsHitTesting(false)

                WrapChrome()

                VStack(spacing: 24) {
                    PlaneSwirl(shown: shown) {
                        Image("WrapPlane")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 300, height: 200)
                            .accessibilityHidden(true)
                    }

                    CountingText(value: counted, font: WW.unbounded(72))
                        .foregroundStyle(.white)
                        .fixedSize()
                        .frame(height: 72 * 1.05)
                        .reveal(shown, delay: 0.25, duration: 0.6, y: 16)
                        .accessibilityLabel("\(count)")
                }
                // Column is vertically centred at Figma y 318 (50% − 104); 200 + 24 + 75.6 tall.
                .at(24, 318 - 149.8, 342, 299.6)

                Image("WrapSparkleTx1").reveal(shown, delay: 0.6, duration: 0.64, y: 6, scale: 0.72).at(70, 150, 24, 24)
                Image("WrapSparkleTx2").reveal(shown, delay: 0.75, duration: 0.64, y: 5, scale: 0.72).at(311, 195, 14, 14)

                VStack(spacing: 16) {
                    Text("\(Text("You made").font(WW.inter(24, weight: 500))) \(Text("\(count) transactions").font(WW.inter(24, weight: 600))) \(Text("this year").font(WW.inter(24, weight: 500)))")
                        .frame(width: 272)
                        .reveal(shown, delay: 0.9, y: 16)
                    Text("That's about 2 a week, more than 80% of WalletWise users.")
                        .inter(16, 500, lineHeight: 24)
                        .frame(width: 264)
                        .reveal(shown, delay: 1.05, y: 12)
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .at(24, top: 607, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.3, y: 6)
                    .at(24, 783, 342, 44) // where Figma's "Next screen" label sat (y 796)
            }
        }
        // Tapping anywhere else moves on too, like a story.
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.whoosh, at: 0.05) // plane swirls in
        .task {
            shown = true
            if reduceMotion {
                counted = Double(count)
            } else {
                withAnimation(.timingCurve(0.22, 1, 0.36, 1, duration: 1.4).delay(0.3)) { counted = Double(count) }
            }
        }
    }
}

/// The paper plane flies in from the lower left on a curve: it climbs past its spot, banks round,
/// and settles with a small overshoot, then floats gently. About 1.3s; Reduce Motion just fades it in.
private struct PlaneSwirl<Content: View>: View {
    let shown: Bool
    @ViewBuilder var content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var landed = false

    private struct Pose {
        var x: CGFloat = -230, y: CGFloat = 190
        var angle: Double = -38, scale: CGFloat = 0.55, opacity: Double = 0
    }

    var body: some View {
        if reduceMotion {
            content.opacity(shown ? 1 : 0).animation(.easeOut(duration: 0.4), value: shown)
        } else {
            content
                // Idle float once it has landed: 2.8s drift of 4pt with a slight tilt.
                .offset(y: landed ? -4 : 0)
                .rotationEffect(.degrees(landed ? -1.5 : 0))
                .animation(landed ? .easeInOut(duration: 2.8).repeatForever(autoreverses: true) : .default, value: landed)
                .keyframeAnimator(initialValue: Pose(), trigger: shown) { view, pose in
                    view
                        .scaleEffect(pose.scale)
                        .rotationEffect(.degrees(pose.angle))
                        .offset(x: pose.x, y: pose.y)
                        .opacity(pose.opacity)
                } keyframes: { _ in
                    // Path: lower left → up and past to the right → back round into place.
                    KeyframeTrack(\.x) {
                        CubicKeyframe(-60, duration: 0.45)
                        CubicKeyframe(36, duration: 0.4)
                        SpringKeyframe(0, duration: 0.55, spring: .init(response: 0.5, dampingRatio: 0.7))
                    }
                    KeyframeTrack(\.y) {
                        CubicKeyframe(-40, duration: 0.5)
                        CubicKeyframe(-22, duration: 0.35)
                        SpringKeyframe(0, duration: 0.55, spring: .init(response: 0.5, dampingRatio: 0.7))
                    }
                    KeyframeTrack(\.angle) {
                        CubicKeyframe(14, duration: 0.55)   // banks into the turn
                        CubicKeyframe(-6, duration: 0.35)
                        SpringKeyframe(0, duration: 0.5, spring: .init(response: 0.45, dampingRatio: 0.65))
                    }
                    KeyframeTrack(\.scale) {
                        CubicKeyframe(1.06, duration: 0.6)
                        SpringKeyframe(1, duration: 0.7, spring: .init(response: 0.5, dampingRatio: 0.75))
                    }
                    KeyframeTrack(\.opacity) {
                        LinearKeyframe(1, duration: 0.25)
                    }
                }
                .task(id: shown) {
                    guard shown else { return }
                    try? await Task.sleep(for: .seconds(1.4))
                    landed = true
                }
        }
    }
}

/// Outline of Figma "Vector 6407", in the coordinates of its 647.6 × 580.6 export.
private struct GlowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 647.6, sy = rect.height / 580.6
        let points: [(CGFloat, CGFloat)] = [
            (535.8, 111.8), (306.197, 170.45), (111.8, 254.6), (123.28, 343.85),
            (237.316, 343.85), (280.941, 468.8), (326.861, 412.7), (425.591, 468.8),
        ]
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.0 * sx, y: rect.minY + $0.1 * sy) })
        path.closeSubpath()
        return path
    }
}
