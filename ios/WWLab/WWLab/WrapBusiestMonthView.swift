import SwiftUI

/// "7 · Busiest month", Figma node 6412:165558.
/// No motion in Figma; assumed: the month bars grow left to right, then December shoots up last with a bounce
/// and a soft glow, and its name lands under it.
struct WrapBusiestMonthView: View {
    var onNext: () -> Void = {}

    @State private var shown = false

    /// Bar heights from Figma, Jan to Dec.
    private let months: [(label: String, height: CGFloat)] = [
        ("J", 39), ("F", 46), ("M", 62), ("A", 54), ("M", 69), ("J", 46),
        ("J", 77), ("A", 62), ("S", 54), ("O", 85), ("N", 69), ("D", 146),
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1221EB), Color(hex: 0x0D1261)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                // Glow: 346 × 179 pill, #574BDC, blur 70.
                WrapGlow(shape: Capsule(), color: Color(hex: 0x574BDC), blur: 70, shown: shown)
                    .at(20, 216, 346, 179)

                WrapChrome()

                VStack(spacing: 24) {
                    // Chart: 167pt tall (146 bar + 6 + 15 label), bars bottom-aligned so they grow upward.
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(Array(months.enumerated()), id: \.offset) { i, m in
                            monthBar(m.label, height: m.height, peak: i == months.count - 1, index: i)
                        }
                    }
                    .frame(height: 167, alignment: .bottom)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Monthly activity, highest in December")

                    Text("December")
                        .font(WW.unbounded(40))
                        .foregroundStyle(.white)
                        .fixedSize()
                        .frame(height: 40 * 1.05)
                        .reveal(shown, delay: 1.05, duration: 0.7, y: 18, scale: 0.92)
                }
                .at(24, top: 208, width: 342)

                VStack(spacing: 12) {
                    Text("December was your busiest month")
                        .font(WW.inter(24, weight: 600))
                        .frame(width: 293)
                        .reveal(shown, delay: 1.2, y: 16)
                    Text("19 transactions and ₦420k moved. Festive season, sorted.")
                        .inter(16, 400, lineHeight: 24)
                        .frame(width: 307)
                        .reveal(shown, delay: 1.35, y: 12)
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .at(24, top: 607, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.5, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.ping, at: 0.85) // December peaks
        .task { shown = true }
    }

    /// 18pt bar, radius 6, white at 45% (December solid white); 10pt label at 70% (December solid).
    private func monthBar(_ label: String, height: CGFloat, peak: Bool, index: Int) -> some View {
        let delay = peak ? 0.75 : 0.1 + Double(index) * 0.04
        return VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 6)
                .fill(.white.opacity(peak ? 1 : 0.45)) // #FFFFFF73
                .frame(width: 18, height: shown ? height : 0)
                .shadow(color: .white.opacity(peak && shown ? 0.45 : 0), radius: 12)
                .animation(peak
                    ? .spring(response: 0.6, dampingFraction: 0.55).delay(delay)
                    : .spring(response: 0.55, dampingFraction: 0.8).delay(delay), value: shown)
            Text(label)
                .font(WW.inter(10, weight: 500))
                .foregroundStyle(.white.opacity(peak ? 1 : 0.7)) // #FFFFFFB3
                .frame(height: 15)
                .reveal(shown, delay: delay, duration: 0.4)
        }
    }
}
