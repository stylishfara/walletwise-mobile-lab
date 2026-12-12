import SwiftUI

/// 2026 Wrap, "13 · Summary". Figma node 6412:165984 (390 × 844).
struct WrapSummaryView: View {
    /// Placeholder figures from the Figma frame; swap for each customer's real wrap data.
    var stats: [WrapStat] = [
        .init(value: "103", label: "Number of transactions"),
        .init(value: "Transfer", label: "Top category"),
        .init(value: "December", label: "Busiest Month"),
        .init(value: "Night Owl", label: "Personality"),
    ]
    var percentile = 20

    static let gradient = LinearGradient(
        stops: [
            .init(color: Color(hex: 0x5A27CC), location: 0.12678),
            .init(color: Color(hex: 0x9475F2), location: 1),
        ],
        startPoint: .top, endPoint: .bottom
    )

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var shareImage: Image?
    @State private var showingBack = false

    private func title(_ text: String) -> some View {
        Text(text)
            .font(WW.inter(20, weight: 600))
            .lineSpacing(26 - 24.2) // 26pt line height
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .frame(maxWidth: 326)
    }

    var body: some View {
        VStack(spacing: 0) {
            closeButton
                .padding(.top, 12 + wrapChromeDrop) // Figma: icon at y 58, status bar ends at 46; dropped for the progress bar

            // Front title from node 6412:167030, back title from node 6412:165984. Card top stays at y 168 in both.
            ZStack(alignment: .top) {
                // Replaces the frame's leftover placeholder title.
                title("My 2026 with WalletWise").opacity(showingBack ? 0 : 1)
                title("Share your year and keep growing with WalletWise in 2027").opacity(showingBack ? 1 : 0)
            }
            .frame(height: 52, alignment: .top)
            .animation(.easeOut(duration: 0.2), value: showingBack)
            .padding(.top, 10 - wrapChromeDrop) // keeps the title at Figma y 92 after the close button moved down
            .entrance(appeared, delay: 0, reduceMotion: reduceMotion)

            WrapFlipCard(percentile: percentile, showingBack: $showingBack)
                .padding(.top, 24)
                .scaleEffect(appeared || reduceMotion ? 1 : 0.94)
                .entrance(appeared, delay: 0.08, reduceMotion: reduceMotion)

            statsList
                .padding(.top, 40)
                .padding(.horizontal, 24)

            Spacer(minLength: 24)

            shareButton
                .padding(.horizontal, 24)
                .padding(.bottom, 22) // Figma: 56 from the bottom edge, less the 34pt home indicator
                .entrance(appeared, delay: 0.4, reduceMotion: reduceMotion)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            ZStack(alignment: .bottom) {
                Self.gradient
                // "2026" watermark: 396.665 × 177.997 at x -6.77, top 47pt above the frame's bottom edge.
                Image("Wrap2026")
                    .frame(width: 396.665, height: 177.997)
                    .offset(x: -6.77 + (396.665 - 390) / 2, y: 177.997 - 47)
                    .accessibilityHidden(true)
            }
            .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
        .soundCue(.sparkle, at: 0.15, volume: 0.7) // finale
        .task {
            shareImage = renderShareCard()
            withAnimation(.smooth(duration: 0.6)) { appeared = true }
        }
    }

    private var closeButton: some View {
        Button { dismiss() } label: {
            Image("WrapClose")
                .frame(width: 24, height: 24)
                .padding(10)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(-10) // 44pt hit area, icon keeps its Figma position
        .padding(.leading, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityLabel("Close")
    }

    private var statsList: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(stats.enumerated()), id: \.element.id) { index, stat in
                if index > 0 {
                    Image("WrapDivider")
                        .resizable()
                        .frame(height: 1)
                        .accessibilityHidden(true)
                }
                HStack(alignment: .lastTextBaseline, spacing: 5) {
                    Text(stat.value)
                        .font(WW.inter(24, weight: 600))
                        .frame(width: 144, alignment: .leading)
                    Text(stat.label)
                        .font(WW.inter(16, weight: 500))
                }
                .foregroundStyle(.white)
                .frame(height: 28, alignment: .bottom)
                .accessibilityElement(children: .combine)
                .entrance(appeared, delay: 0.16 + Double(index) * 0.05, reduceMotion: reduceMotion)
            }
        }
    }

    @ViewBuilder private var shareButton: some View {
        let label = HStack(spacing: 8) {
            Image("WrapShare")
            Text("Share my wrap")
                .font(WW.inter(16, weight: 500))
                .foregroundStyle(WW.foreground)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 48)
        .background(WW.overlay, in: Capsule())
        .contentShape(Capsule())

        if let shareImage {
            ShareLink(
                item: shareImage,
                preview: SharePreview("My 2026 WalletWise Wrap", image: shareImage)
            ) { label }
            .buttonStyle(PressScale())
        } else {
            label.opacity(0.6)
        }
    }

    /// The image that gets shared: the banner and stats on the wrap gradient.
    @MainActor private func renderShareCard() -> Image? {
        let card = VStack(spacing: 32) {
            WrapBanner(percentile: percentile)
            VStack(alignment: .leading, spacing: 14) {
                ForEach(stats) { stat in
                    HStack(alignment: .lastTextBaseline, spacing: 5) {
                        Text(stat.value).font(WW.inter(24, weight: 600)).frame(width: 144, alignment: .leading)
                        Text(stat.label).font(WW.inter(16, weight: 500))
                    }
                    .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(24)
        .frame(width: 390)
        .background(Self.gradient)

        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        return renderer.uiImage.map { Image(uiImage: $0) }
    }
}

struct WrapStat: Identifiable {
    var id: String { label }
    let value: String
    let label: String
}

/// "You're Top 20 % of WalletWise Users" card. 342 × 259, #491497, radius 16, shadow 0 4 20 black 20%.
struct WrapBanner: View {
    let percentile: Int

    var body: some View {
        ZStack {
            Color(hex: 0x491497)
            Image("WrapBannerLines") // decorative line group from Figma (renders empty in the export)
                .accessibilityHidden(true)
            VStack(spacing: -2) {
                Text("You’re")
                    .font(WW.inter(16, weight: 500))
                    .opacity(0.6)
                Text("Top\n\(percentile) %")
                    .font(WW.unbounded(52, weight: 900))
                    .lineSpacing(52 * 1.15 - 64) // 1.15 line height
                    .multilineTextAlignment(.center)
                Text("of WalletWise Users")
                    .font(WW.inter(16, weight: 500))
                    .opacity(0.6)
            }
            .foregroundStyle(.white)
            .offset(x: 0.5, y: 0.5)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("You’re in the top \(percentile) percent of WalletWise users")
        }
        .frame(width: 342, height: 259)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
    }
}

/// The wrap card. Front: WalletWise mark (node 6412:167211). Back: "Top 20 %" (node 6412:166165).
/// Drag sideways and the card turns with the finger; release past halfway (or flick) and it flips. Tap also flips.
struct WrapFlipCard: View {
    let percentile: Int
    @Binding var showingBack: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var angle: Double = 0      // settled angle, a multiple of 180
    @State private var dragAngle: Double = 0  // live offset while dragging

    private let width: CGFloat = 342

    var body: some View {
        FlipFaces(angle: angle + dragAngle, percentile: percentile)
            .contentShape(Rectangle())
            .gesture(drag)
            .onTapGesture { settle(at: angle + 180) }
            .sensoryFeedback(.impact(weight: .light), trigger: showingBack)
            .onChange(of: showingBack) { WrapSound.shared.play(.flip) }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Flips the card")
            .accessibilityAction { settle(at: angle + 180) }
            #if DEBUG
            // Debug builds only: during WRAP_AUTOPLAY recordings, flip to the back and back again.
            .task {
                guard ProcessInfo.processInfo.environment["WRAP_AUTOPLAY"] != nil else { return }
                try? await Task.sleep(for: .seconds(2.2))
                settle(at: angle + 180)
                try? await Task.sleep(for: .seconds(2.6))
                settle(at: angle + 180)
            }
            #endif
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { value in
                // Up/down drags are screen swipes; only sideways drags turn the card.
                if dragAngle == 0 && abs(value.translation.height) > abs(value.translation.width) { return }
                dragAngle = max(-180, min(180, Double(value.translation.width / width) * 180))
                showingBack = Self.isBack(angle + dragAngle)
            }
            .onEnded { value in
                if dragAngle == 0 && abs(value.translation.height) > abs(value.translation.width) { return }
                // Land on the face nearest to where the flick would carry the card.
                let flick = max(-180, min(180, Double(value.predictedEndTranslation.width / width) * 180))
                let goal = ((angle + flick) / 180).rounded() * 180
                angle += dragAngle
                dragAngle = 0
                settle(at: goal)
            }
    }

    /// Animates to the given angle. With Reduce Motion on, swaps faces without turning.
    private func settle(at goal: Double) {
        showingBack = Self.isBack(goal)
        if reduceMotion {
            angle = goal
        } else {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) { angle = goal }
        }
    }

    static func isBack(_ angle: Double) -> Bool {
        let a = (angle.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        return a > 90 && a < 270
    }
}

/// Draws whichever face points at the viewer for the current (animated) angle.
private struct FlipFaces: View, Animatable {
    var angle: Double
    let percentile: Int

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    var body: some View {
        ZStack {
            if WrapFlipCard.isBack(angle) {
                WrapBanner(percentile: percentile)
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                    .turned(angle)
            } else {
                WrapFrontSurface().turned(angle)
                // The logo turns around a point behind it, so it sits in front of the card and moves more than the surface.
                WrapFrontLogo().turned(angle, raisedBy: WrapFrontLogo.height)
            }
        }
        .frame(width: 342, height: 259)
    }
}

private extension View {
    func turned(_ angle: Double, raisedBy height: CGFloat = 0) -> some View {
        frame(width: 342, height: 259) // same frame on every layer so they share one perspective
            .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), anchorZ: -height, perspective: 0.5)
    }
}

/// Front card surface: #491497, radius 16, grid lines (node 6412:167212), shadow 0 4 20 black 20%.
private struct WrapFrontSurface: View {
    var body: some View {
        ZStack {
            Color(hex: 0x491497)
            // Exported 342.605 × 260.59: overhangs 0.8 top and bottom, 0.6 right.
            Image("WrapGrid")
                .frame(width: 342.605, height: 260.59)
                .offset(x: 0.3)
                .accessibilityHidden(true)
        }
        .frame(width: 342, height: 259)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.2), radius: 10, y: 4)
    }
}

/// WalletWise mark (node 6412:167228, 145.05 × 80.035 at x 98, y 89.035), lifted off the card.
/// Assumed values, not in Figma: raised 28pt, deep purple shadow, slow 2.6s float.
private struct WrapFrontLogo: View {
    static let height: CGFloat = 10 // was 28; toned down so the mark sits closer to the card

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var floating = false

    var body: some View {
        let lift: CGFloat = floating ? 1.5 : 0
        Image("WrapLogo")
            .frame(width: 145.05, height: 80.035)
            // Tight contact shadow plus a wide soft one: reads as hovering above the surface.
            .shadow(color: Color(hex: 0x1A0547).opacity(0.35), radius: 2, y: 2 + lift)
            .shadow(color: Color(hex: 0x1A0547).opacity(0.25), radius: 8, y: 5 + lift)
            .offset(x: -0.5, y: -0.45 - lift)
            .accessibilityLabel("WalletWise 2026 Wrap card")
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) { floating = true }
            }
    }
}

private struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

private extension View {
    /// Fade and rise into place; reduce motion keeps the fade only.
    func entrance(_ shown: Bool, delay: Double, reduceMotion: Bool) -> some View {
        self
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 12)
            .animation(.smooth(duration: 0.6).delay(delay), value: shown)
    }
}
