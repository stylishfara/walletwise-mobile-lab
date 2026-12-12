import SwiftUI

/// "1 · Intro", Figma node 6412:165335.
/// Entrance timings come from the Figma motion timeline (4.91s loop). Its first 2s are a hold,
/// so here the sequence starts 0.25s after the screen appears and plays once.
struct WrapIntroView: View {
    var onStart: () -> Void = {}

    @State private var shown = false

    var body: some View {
        ZStack {
            background

            FigmaCanvas {
                WrapCloseButton()

                // Bottom glow, Figma "Curve": white ellipse 639 × 374 blurred 70, rises 80pt and fades in.
                Ellipse()
                    .fill(.white)
                    .blur(radius: 70)
                    .reveal(shown, delay: 0.25, duration: 0.97, y: 80)
                    .at(-124, 541, 639, 374)
                    .allowsHitTesting(false)

                hero

                sparkle("WrapSparkleIntro1", delay: 1.11, y: 6).at(70, 164, 22, 22)
                sparkle("WrapSparkleIntro2", delay: 1.25, y: 8).at(310, 150, 28, 28)
                sparkle("WrapSparkleIntro3", delay: 1.39, y: 5).at(329, 310, 18, 18)

                VStack(spacing: 12) {
                    Text("\(Text("Your ").font(WW.inter(24, weight: 500)))\(Text("2026 Wrap").font(WW.inter(24, weight: 600)).foregroundStyle(WW.primary))\(Text(" is here").font(WW.inter(24, weight: 500)))")
                        .reveal(shown, delay: 1.27, y: 16)
                    Text("A look back at how you moved your money with WalletWise this year.")
                        .inter(16, 500, lineHeight: 24)
                        .frame(width: 272)
                        .reveal(shown, delay: 1.43, y: 12)
                }
                .multilineTextAlignment(.center)
                .foregroundStyle(WW.foreground)
                .at(24, top: 580, width: 342)

                Button("Let's go", action: onStart)
                    .buttonStyle(WrapPrimaryButtonStyle())
                    .reveal(shown, delay: 1.63, duration: 0.66, y: 12, scale: 0.98)
                    .at(24, 730, 342, 48)
            }
        }
        .task { shown = true }
        .soundCue(.shimmer, at: 0.25) // logo and 2026 WRAP rise
    }

    /// Figma fill: #4B27E9 → #999999, with a faint tiled W pattern across the top.
    private var background: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x4B27E9), Color(hex: 0x999999)], startPoint: .top, endPoint: .bottom)
            WPattern()
                .mask(LinearGradient(colors: [.black, .black.opacity(0)], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.6)))
        }
        .ignoresSafeArea()
    }

    /// Glass W, "2026 WRAP" and "YEAR IN REVIEW". Column at x 25, y 163, gap 16.
    private var hero: some View {
        VStack(spacing: 16) {
            // 160 × 90 crop of a 1536 × 1024 render: image drawn at 242.3 × 161.4, shifted -42.3, -38.6.
            Image("WrapGlassLogo")
                .resizable()
                .frame(width: 242.3, height: 161.4)
                .offset(x: -1.15, y: -2.87) // image centre sits at (78.85, 42.13) in the 160 × 90 crop
                .frame(width: 160, height: 90)
                .clipped()
                .accessibilityHidden(true)
                .reveal(shown, delay: 0.25, duration: 0.85, y: 110, scale: 1.08, fades: false)

            VStack(spacing: 0) {
                ForEach(["2026", "WRAP"], id: \.self) { line in
                    Text(line)
                        .font(WW.unbounded(64))
                        .fixedSize()
                        .frame(height: 64 * 1.05) // 1.05 line height
                }
            }
            .foregroundStyle(.white)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("2026 Wrap")
            .reveal(shown, delay: 0.25, duration: 0.85, y: 110, scale: 1.08, fades: false)

            Text("YEAR IN REVIEW")
                .font(WW.inter(14, weight: 600))
                .foregroundStyle(.white.opacity(0.85)) // #FFFFFFD9
                .reveal(shown, delay: 1.13, duration: 0.5, y: 10)
        }
        .at(25, top: 163, width: 342)
    }

    private func sparkle(_ name: String, delay: Double, y: CGFloat) -> some View {
        // Each SVG carries its own opacity (0.39 / 0.85 / 0.46), so the reveal fades to 1.
        Image(name)
            .accessibilityHidden(true)
            .reveal(shown, delay: delay, duration: 0.64, y: y, scale: 0.72)
    }
}

/// Faint staggered W marks behind the Intro. Not in the Figma export (it comes through as a plain gradient),
/// so spacing and opacity are measured from the Figma screenshot: 37 × 23pt grid, alternate rows offset, 7% white.
private struct WPattern: View {
    var body: some View {
        Canvas { context, size in
            guard let mark = context.resolveSymbol(id: 0) else { return }
            let dx: CGFloat = 37, dy: CGFloat = 23
            var row = 0
            var y: CGFloat = 4
            while y < size.height {
                var x: CGFloat = row.isMultiple(of: 2) ? 2 : 2 + dx / 2
                while x < size.width + dx {
                    context.draw(mark, at: CGPoint(x: x, y: y))
                    x += dx
                }
                y += dy
                row += 1
            }
        } symbols: {
            Image("WrapLogo")
                .resizable()
                .frame(width: 19, height: 10.5)
                .opacity(0.07)
                .tag(0)
        }
        .accessibilityHidden(true)
    }
}
