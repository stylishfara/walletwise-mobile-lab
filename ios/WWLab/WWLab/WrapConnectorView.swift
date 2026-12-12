import SwiftUI

/// "12 · Money personality" — The Connector, Figma node 6412:165712.
/// No motion in Figma; assumed: "You" pops in, the dashed links draw outward one by one,
/// each person bubbles in at the end of its link (Ademola last, as the top contact),
/// then the network drifts gently and a soft ping ripples out from "You".
struct WrapConnectorView: View {
    var onNext: () -> Void = {}

    @State private var shown = false
    @State private var landed = false

    /// The "Network" frame's origin on the canvas; nodes below are in its coordinates.
    private let origin = CGPoint(x: 24, y: 120)
    private let hub = CGPoint(x: 171, y: 150)

    /// Link angles in Figma's rotation (negative = upward), in drawing order.
    private let links: [Double] = [180, -144, -108, -72, -36, 0]

    private struct Person { let label: String; let x, y: CGFloat; var size: CGFloat = 40; var top = false }
    private let people: [Person] = [
        Person(label: "T", x: 51, y: 130),
        Person(label: "C", x: 70.1, y: 71.22),
        Person(label: "B", x: 181.9, y: 34.89),
        Person(label: "O", x: 231.9, y: 71.22),
        Person(label: "+18", x: 251, y: 130),
        Person(label: "A", x: 116.1, y: 30.89, size: 48, top: true),
    ]

    private let stats = [("23", "people paid"), ("75%", "on transfers"), ("Ademola", "sent to most")]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0xE9A827), Color(hex: 0x402103)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            FigmaCanvas {
                WrapChrome()

                network

                Image("WrapSparkleBig1").twinkle(shown, delay: 1.3).at(34, 300, 22, 22)
                Image("WrapSparkleCat2").twinkle(shown, delay: 1.45, period: 2.2).at(336, 300, 24, 24)
                Image("WrapSparkleSmall").twinkle(shown, delay: 1.6, period: 1.6).at(330, 140, 16, 16)

                VStack(spacing: 0) {
                    Text("You’re").font(WW.unbounded(21, weight: 900)).frame(height: 21 * 1.05)
                    Text("The Connector").font(WW.unbounded(34, weight: 900)).frame(height: 34 * 1.05)
                }
                .foregroundStyle(.white)
                .fixedSize()
                .reveal(shown, delay: 1.1, duration: 0.7, y: 16, scale: 0.96)
                .frame(width: 390)
                .at(0.5, top: 376, width: 390)

                VStack(spacing: 16) {
                    Text("Transfers were your biggest category, and you sent money to 23 different people this year.")
                        .inter(14, 400, lineHeight: 21)
                        .padding(.vertical, 2) // half-leading of the 21pt line
                        .frame(maxWidth: .infinity)
                        .reveal(shown, delay: 1.25, y: 12)

                    HStack(spacing: 8) {
                        ForEach(Array(stats.enumerated()), id: \.offset) { i, s in
                            VStack(spacing: 2) {
                                Text(s.0).font(WW.inter(14, weight: 600))
                                Text(s.1).font(WW.inter(10, weight: 500))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color(hex: 0x926821), in: RoundedRectangle(cornerRadius: 12))
                            .reveal(shown, delay: 1.4 + Double(i) * 0.1, duration: 0.55, y: 14, scale: 0.85)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .at(25, top: 546, width: 342)

                WrapSwipeHint()
                    .reveal(shown, delay: 1.8, y: 6)
                    .at(24, 783, 342, 44)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onNext)
        .soundCue(.pop, at: 0.15, volume: 0.8) // "You" appears
        .soundCue(.pop, at: 0.6, volume: 0.55)
        .soundCue(.pop, at: 0.68, volume: 0.55)
        .soundCue(.pop, at: 0.76, volume: 0.55)
        .soundCue(.pop, at: 0.84, volume: 0.55)
        .soundCue(.pop, at: 0.92, volume: 0.55)
        .soundCue(.pop, at: 1.05, volume: 0.8) // top contact
        .task {
            shown = true
            try? await Task.sleep(for: .seconds(1.6))
            landed = true
        }
    }

    @ViewBuilder private var network: some View {
        let cx = origin.x + hub.x, cy = origin.y + hub.y

        // Dashed links (72 long), each drawn outward from the hub.
        ForEach(Array(links.enumerated()), id: \.offset) { i, angle in
            NetworkLink(shown: shown, delay: 0.35 + Double(i) * 0.08)
                .frame(width: 144, height: 1.5)
                .rotationEffect(.degrees(angle))
                .at(cx - 72, cy - 0.75, 144, 1.5)
        }

        YouPing(active: landed).at(origin.x + 131, origin.y + 110, 80, 80)

        // "You": white 80pt disc, shadow 0 10 24 #260D66 at 30%.
        Circle()
            .fill(.white)
            .overlay { Image("WrapIconUsers").frame(width: 36, height: 36) }
            .shadow(color: Color(hex: 0x260D66, opacity: 0.3), radius: 12, y: 10)
            .reveal(shown, delay: 0.15, duration: 0.55, scale: 0.4)
            .accessibilityLabel("You")
            .at(origin.x + 131, origin.y + 110, 80, 80)

        ForEach(Array(people.enumerated()), id: \.offset) { i, p in
            PersonBubble(label: p.label, top: p.top)
                .modifier(BubblePop(shown: shown, delay: p.top ? 1.05 : 0.6 + Double(i) * 0.08))
                .floating(landed, by: p.top ? 4 : 3, tilt: 0, period: 2.6 + Double(i) * 0.35)
                .at(origin.x + p.x, origin.y + p.y, p.size, p.size)
        }
    }
}

/// One dashed link: the "Line" asset in the right half of a 144pt strip, so rotating the strip turns it about the hub.
private struct NetworkLink: View {
    let shown: Bool
    let delay: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image("WrapNetworkLine")
            .frame(width: 72, height: 1.5)
            .mask(alignment: .leading) {
                Rectangle().frame(width: shown || reduceMotion ? 72 : 0)
            }
            .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.5).delay(delay), value: shown)
            .frame(width: 144, alignment: .trailing)
            .accessibilityHidden(true)
    }
}

/// 40pt contact bubble (48pt white for the top contact).
private struct PersonBubble: View {
    let label: String
    let top: Bool

    var body: some View {
        Circle()
            .fill(top ? Color.white : Color(hex: 0xFFFFFF, opacity: 0.22)) // #FFFFFF38
            .overlay { Circle().strokeBorder(Color(hex: 0xFFFFFF, opacity: 0.6), lineWidth: 1.5) } // #FFFFFF99
            .overlay {
                if label.hasPrefix("+") {
                    Text(label).font(WW.inter(10, weight: 500)).foregroundStyle(.white)
                } else {
                    Text(label).font(WW.inter(14, weight: 600)).foregroundStyle(top ? Color(hex: 0x815511) : .white)
                }
            }
            .accessibilityElement(children: .combine)
    }
}

/// Pops a bubble in with a springy overshoot.
private struct BubblePop: ViewModifier {
    let shown: Bool
    let delay: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(shown || reduceMotion ? 1 : 0.2)
            .opacity(shown ? 1 : 0)
            .animation(.spring(response: 0.45, dampingFraction: 0.55).delay(delay), value: shown)
    }
}

/// A soft ring that ripples out from "You" every couple of seconds.
private struct YouPing: View {
    let active: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if active && !reduceMotion {
            TimelineView(.animation) { context in
                let t = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2.4) / 2.4
                Circle()
                    .stroke(.white.opacity(0.5 * (1 - t)), lineWidth: 1.5)
                    .scaleEffect(1 + t * 0.9)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}
