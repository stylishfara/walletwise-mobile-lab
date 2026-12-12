import SwiftUI

/// "3 · Money moved", Figma node 6412:165473.
/// No motion in Figma; assumed: the In and Out bars grow up from the baseline one after the other.
struct WrapMoneyMovedView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    private let lilac = Color(hex: 0xA395CB)

    var body: some View {
        ZStack {
            WrapPurpleBackground()

            FigmaCanvas {
                // Glow, Figma "Ellipse 2933": #7E27D5, blur 53.4, exported 488.4 × 490.3 at (-61.8, 78.2).
                WrapGlow(shape: MoneyGlowShape(), color: Color(hex: 0x7E27D5), blur: 53.41, shown: shown)
                    .at(-61.83, 78.17, 488.366, 490.337)

                WrapChrome()

                // Bars: column bottoms sit at Figma y 421 (190 + 231), so they grow upward.
                HStack(alignment: .bottom, spacing: 24) {
                    bar(amount: "₦2.6M", label: "In", height: 173, fill: .white, delay: 0.15)
                    bar(amount: "₦2.4M", label: "Out", height: 144, fill: .white.opacity(0.55), delay: 0.35) // #FFFFFF8C
                }
                .frame(width: 342, height: 231, alignment: .bottom)
                .at(24, 190, 342, 231)

                VStack(spacing: 16) {
                    Text("\(Text("₦2.6M").foregroundStyle(lilac)) came in and \(Text("₦2.4M").foregroundStyle(lilac)) went out")
                        .font(WW.inter(24, weight: 600))
                        .frame(width: 252)
                        .reveal(shown, delay: 0.9, y: 16)
                    Text("You kept ₦200k more than you spent. Nice work.")
                        .inter(16, 400, lineHeight: 24)
                        .frame(width: 252)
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
        .soundCue(.pop, at: 0.3, volume: 0.7) // In bar
        .soundCue(.pop, at: 0.5, volume: 0.6) // Out bar
        .task { shown = true }
    }

    private func bar(amount: String, label: String, height: CGFloat, fill: Color, delay: Double) -> some View {
        VStack(spacing: 8) {
            Text(amount)
                .font(WW.inter(16, weight: 600))
                .foregroundStyle(.white)
                .reveal(shown, delay: delay + 0.35, y: 8)
            RoundedRectangle(cornerRadius: 12)
                .fill(fill)
                .frame(width: 72, height: shown ? height : 0)
                .animation(.spring(response: 0.7, dampingFraction: 0.72).delay(delay), value: shown)
            Text(label)
                .font(WW.inter(12, weight: 500))
                .foregroundStyle(.white.opacity(0.85)) // #FFFFFFD9
        }
        .accessibilityElement(children: .combine)
    }
}

/// Outline of the money-moved glow, in its 488.366 × 490.337 export's coordinates.
private struct MoneyGlowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 488.366, sy = rect.height / 490.337
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy) }
        var path = Path()
        path.move(to: p(365.148, 144.83))
        path.addCurve(to: p(337.865, 366.605), control1: p(365.148, 217.736), control2: p(416.302, 366.605))
        path.addCurve(to: p(124.886, 306.321), control1: p(259.428, 366.605), control2: p(101.129, 431.73))
        path.addCurve(to: p(106.828, 126.348), control1: p(124.886, 233.415), control2: p(116.97, 169.912))
        path.addCurve(to: p(365.148, 144.83), control1: p(185.265, 126.348), control2: p(365.148, 71.9229))
        path.closeSubpath()
        return path
    }
}
