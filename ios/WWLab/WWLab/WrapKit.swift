import SwiftUI

// Shared pieces for the 2026 Wrap screens.

/// Lays out children in Figma's 390 × 844 frame coordinates.
/// Figma y 46 (bottom of its status bar) lines up with the device's safe-area top; the frame is centred horizontally.
struct FigmaCanvas<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) { content }
                .frame(width: 390, height: 844, alignment: .topLeading)
                .position(x: geo.size.width / 2, y: 844 / 2 - 46)
        }
    }
}

extension View {
    /// Places a view at Figma x, y with a fixed size.
    func at(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> some View {
        frame(width: w, height: h).position(x: x + w / 2, y: y + h / 2)
    }

    /// Places a view whose height comes from its content, top edge at Figma y.
    func at(_ x: CGFloat, top y: CGFloat, width w: CGFloat) -> some View {
        frame(width: w, height: 600, alignment: .top).position(x: x + w / 2, y: y + 300)
    }

    /// One step of a timed entrance: fade, rise and scale in after `delay`.
    /// Curve is Figma's cubic-bezier(0.22, 1, 0.36, 1). Reduce Motion keeps the fade only.
    func reveal(_ shown: Bool, delay: Double, duration: Double = 0.6,
                y: CGFloat = 0, scale: CGFloat = 1, fades: Bool = true, opacity: Double = 1) -> some View {
        modifier(Reveal(shown: shown, delay: delay, duration: duration, y: y, scale: scale, fades: fades, opacity: opacity))
    }
}

private struct Reveal: ViewModifier {
    let shown: Bool, delay: Double, duration: Double, y: CGFloat, scale: CGFloat, fades: Bool, opacity: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let still = shown || reduceMotion
        content
            .opacity(fades ? (shown ? opacity : 0) : opacity)
            .scaleEffect(still ? 1 : scale)
            .offset(y: still ? 0 : y)
            .animation(.timingCurve(0.22, 1, 0.36, 1, duration: duration).delay(delay), value: shown)
    }
}

/// How far the close button and small logo sit below their Figma spot (y 58 / 62),
/// to leave room under the progress bar. Requested by the user; not in Figma.
let wrapChromeDrop: CGFloat = 8

/// The white X at Figma (20, 58 + drop), with a 44pt hit area. Closes the whole Wrap.
struct WrapCloseButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button { dismiss() } label: {
            Image("WrapClose")
                .frame(width: 24, height: 24)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Close")
        .at(10, 48 + wrapChromeDrop, 44, 44)
    }
}

/// Inter at a Figma line height (SwiftUI only adds space, so this pads Inter's natural ~1.21 line).
extension Text {
    func inter(_ size: CGFloat, _ weight: CGFloat, lineHeight: CGFloat) -> some View {
        font(WW.inter(size, weight: weight)).lineSpacing(max(0, lineHeight - size * 1.21))
    }
}

/// A number that counts up when its value animates.
struct CountingText: View, Animatable {
    var value: Double
    let font: Font

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text("\(Int(value.rounded()))").font(font).monospacedDigit()
    }
}

/// Faint "Swipe up to continue" at the bottom of a screen, with a chevron that nudges upward.
/// Replaces Figma's "Next screen" label. Assumed: 12pt Inter, white at 50%.
struct WrapSwipeHint: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var nudge = false

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "chevron.up")
                .font(.system(size: 11, weight: .semibold))
                .offset(y: nudge ? -3 : 0)
            Text("Swipe up to continue")
                .font(WW.inter(12, weight: 400))
        }
        .foregroundStyle(.white.opacity(0.5))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Swipe up to continue")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { nudge = true }
        }
    }
}

/// Faint segmented progress across the top: one segment per Wrap screen, filled up to the current one.
/// Sits between the status bar and the close button (Figma y 48). Not in Figma; sizes are assumed.
/// Earlier segments are full; the current one fills from empty each time you arrive on a screen.
struct WrapProgress: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<count, id: \.self) { i in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.14))
                    if i < current {
                        Capsule().fill(.white.opacity(0.4))
                    } else if i == current {
                        SegmentFill().id(current) // fresh fill on every arrival
                    }
                }
                .frame(height: 3)
                .clipShape(Capsule())
            }
        }
        .animation(.easeOut(duration: 0.3), value: current)
        .accessibilityElement()
        .accessibilityLabel("Screen \(current + 1) of \(count)")
    }

    private struct SegmentFill: View {
        @State private var amount: CGFloat = 0
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            Capsule()
                .fill(.white.opacity(0.4))
                .scaleEffect(x: amount, anchor: .leading)
                .onAppear {
                    if reduceMotion { amount = 1; return }
                    withAnimation(.easeInOut(duration: 1.6)) { amount = 1 }
                }
        }
    }
}

/// Close button and the small W at the top of the story screens (Figma x 179, y 62).
struct WrapChrome: View {
    var body: some View {
        WrapCloseButton()
        Image("WrapMiniLogo")
            .accessibilityHidden(true)
            .at(179, 62 + wrapChromeDrop, 32.495, 17.93)
    }
}

/// A blurred colour glow (Figma layer blur). SVG blur filters are dropped by the asset catalog,
/// so the shape is drawn and blurred here. It fades in, then breathes slowly.
struct WrapGlow<S: Shape>: View {
    let shape: S
    let color: Color
    let blur: CGFloat
    var shown = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathe = false

    var body: some View {
        shape
            .fill(color)
            .blur(radius: blur)
            .scaleEffect(breathe ? 1.06 : 1)
            .opacity(shown ? 1 : 0)
            .animation(.easeOut(duration: 1), value: shown)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) { breathe = true }
            }
    }
}

extension View {
    /// Pops a sparkle in, then keeps it gently twinkling.
    func twinkle(_ shown: Bool, delay: Double, period: Double = 1.8) -> some View {
        modifier(Twinkle(shown: shown, delay: delay, period: period))
    }

    /// Slow up-and-down drift with a slight tilt, for illustrations once they have landed.
    func floating(_ active: Bool, by distance: CGFloat = 6, tilt: Double = 1.5, period: Double = 3) -> some View {
        modifier(Floating(active: active, distance: distance, tilt: tilt, period: period))
    }
}

private struct Twinkle: ViewModifier {
    let shown: Bool, delay: Double, period: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dim = false

    func body(content: Content) -> some View {
        content
            .opacity(dim ? 0.4 : 1)
            .scaleEffect(dim ? 0.8 : 1)
            .reveal(shown, delay: delay, duration: 0.64, y: 6, scale: 0.6)
            .task(id: shown) {
                guard shown, !reduceMotion else { return }
                try? await Task.sleep(for: .seconds(delay + 0.7))
                withAnimation(.easeInOut(duration: period).repeatForever(autoreverses: true)) { dim = true }
            }
    }
}

private struct Floating: ViewModifier {
    let active: Bool, distance: CGFloat, tilt: Double, period: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    func body(content: Content) -> some View {
        content
            .offset(y: up ? -distance : 0)
            .rotationEffect(.degrees(up ? -tilt : 0))
            .task(id: active) {
                guard active, !reduceMotion else { return }
                withAnimation(.easeInOut(duration: period).repeatForever(autoreverses: true)) { up = true }
            }
    }
}

/// Orange story background (screens 4 and 5): CSS linear-gradient(163.19deg, #E97B27 6.12%, #35271C 76.92%) on 390 × 844.
struct WrapOrangeBackground: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: Color(hex: 0xE97B27), location: 0.0612),
                .init(color: Color(hex: 0x35271C), location: 0.7692),
            ],
            startPoint: UnitPoint(x: 0.159, y: -0.022),
            endPoint: UnitPoint(x: 0.841, y: 1.022)
        )
        .ignoresSafeArea()
    }
}

/// Purple story background (screens 2 and 3): #6F54E8 → #311471.
struct WrapPurpleBackground: View {
    var body: some View {
        LinearGradient(colors: [Color(hex: 0x6F54E8), Color(hex: 0x311471)], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

/// Primary purple, 48pt pill (Figma "Buttons", radius 24).
struct WrapPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(WW.inter(16, weight: 500))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(WW.primary, in: Capsule())
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
