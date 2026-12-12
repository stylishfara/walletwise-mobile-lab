import SwiftUI

/// "8 · Habit", Figma node 6412:165607.
/// No motion in Figma; assumed: the calendar drops in and swings on its rings before settling and floating,
/// the day chips pop in Monday to Sunday, a soft highlight steps from Monday to Saturday, then Saturday lights up.
struct WrapHabitView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false
    @State private var saturdayLit = false
    @State private var sweep: Int? = nil // day the moving highlight is on
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let days = ["M", "T", "W", "T", "F", "S", "S"]
    private let saturday = 5

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x8127E9), Color(hex: 0x220B3D)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                // Glow, Figma "Vector 6407": #9B50D9, blur 55.9, exported 526.6 × 477.6 at (-59.8, 18.2).
                WrapGlow(shape: HabitGlowShape(), color: Color(hex: 0x9B50D9), blur: 55.9, shown: shown)
                    .at(-59.8, 18.2, 526.6, 477.6)

                WrapChrome()

                calendar
                    .at(97.5, 149, 211, 235) // row centred in the 314pt column, 16pt left padding

                HStack(spacing: 8) {
                    ForEach(Array(days.enumerated()), id: \.offset) { i, d in
                        dayChip(d, index: i)
                    }
                }
                .at(38, 408, 314, 38)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Busiest day: Saturday")

                VStack(spacing: 23) {
                    Text("\(Text("You're a ").font(WW.unbounded(21, weight: 600)))\(Text("Weekend Spender").font(WW.unbounded(34, weight: 600)).foregroundStyle(Color(hex: 0xB195F1)))")
                        .frame(width: 293)
                        .reveal(shown, delay: 1.25, duration: 0.7, y: 16, scale: 0.96)
                    Text("Most of your spending happened on Saturdays, around 7pm.")
                        .inter(16, 400, lineHeight: 24)
                        .frame(width: 307)
                        .reveal(shown, delay: 1.4, y: 12)
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .at(24, top: 530, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.6, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .sensoryFeedback(.impact(weight: .light), trigger: saturdayLit)
        .task {
            shown = true
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.3 : 0.95))
            if !reduceMotion {
                // Highlight walks Monday → Friday, then lands on Saturday.
                for day in 0..<saturday {
                    sweep = day
                    WrapSound.shared.play(.tick, volume: min(1, 0.6 + Float(day) * 0.08)) // steps get a little louder towards Saturday
                    try? await Task.sleep(for: .seconds(0.16))
                }
                sweep = nil
            }
            saturdayLit = true
            WrapSound.shared.play(.ding)
            try? await Task.sleep(for: .seconds(0.2))
            landed = true
        }
    }

    /// 211 × 235 crop of a 1254² render, drawn at 268.8 × 268.7 and shifted (-0.6, -10.8).
    private var calendar: some View {
        Image("WrapCalendar")
            .resizable()
            .frame(width: 268.77, height: 268.65)
            .offset(x: -0.61, y: -10.78)
            .frame(width: 211, height: 235)
            .clipped()
            .accessibilityHidden(true)
            .floating(landed, by: 5, tilt: 1.5, period: 3.2)
            .keyframeAnimator(initialValue: CalendarPose(), trigger: shown) { view, pose in
                view
                    .rotationEffect(.degrees(pose.swing), anchor: .top) // hangs from its rings
                    .scaleEffect(pose.scale)
                    .offset(y: pose.y)
                    .opacity(pose.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.y) {
                    CubicKeyframe(10, duration: 0.4)
                    SpringKeyframe(0, duration: 0.5, spring: .init(response: 0.4, dampingRatio: 0.6))
                }
                KeyframeTrack(\.swing) {
                    CubicKeyframe(7, duration: 0.4)
                    CubicKeyframe(-4, duration: 0.3)
                    CubicKeyframe(2, duration: 0.25)
                    SpringKeyframe(0, duration: 0.4)
                }
                KeyframeTrack(\.scale) {
                    CubicKeyframe(1.02, duration: 0.4)
                    SpringKeyframe(1, duration: 0.5)
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 0.25)
                }
            }
    }

    /// 38pt circle: white 18% with white letter; Saturday flips to solid white with a purple letter.
    private func dayChip(_ letter: String, index: Int) -> some View {
        let lit = index == saturday && saturdayLit
        let passing = sweep == index
        return Text(letter)
            .font(WW.inter(12, weight: 600))
            .foregroundStyle(lit ? WW.primary : .white)
            .frame(width: 38, height: 38)
            // #FFFFFF2E at rest; 45% while the highlight passes; solid white once Saturday lights.
            .background(lit ? Color.white : Color.white.opacity(passing ? 0.45 : 0.18), in: Circle())
            .scaleEffect(passing ? 1.08 : 1)
            .animation(.easeOut(duration: passing ? 0.12 : 0.35), value: passing) // quick on, slow fade off leaves a trail
            .animation(.easeOut(duration: 0.2), value: lit)
            // Pops when it lights up, then settles back to its Figma size.
            .phaseAnimator([1.0, 1.22, 1.0], trigger: lit) { view, scale in
                view.scaleEffect(scale)
            } animation: { _ in .spring(response: 0.28, dampingFraction: 0.55) }
            .reveal(shown, delay: 0.45 + Double(index) * 0.06, duration: 0.5, y: 10, scale: 0.6)
    }
}

private struct CalendarPose {
    var y: CGFloat = -110
    var swing: Double = -10
    var scale: CGFloat = 0.9
    var opacity: Double = 0
}

/// Outline of the habit glow, in its 526.6 × 477.6 export's coordinates.
private struct HabitGlowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 526.6, sy = rect.height / 477.6
        let points: [(CGFloat, CGFloat)] = [
            (343.05, 149.388), (220.78, 111.8), (111.8, 180.844), (111.8, 345.459),
            (170.461, 365.8), (363.411, 365.8), (414.8, 270.491),
        ]
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.0 * sx, y: rect.minY + $0.1 * sy) })
        path.closeSubpath()
        return path
    }
}
