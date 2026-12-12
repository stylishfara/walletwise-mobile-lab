import SwiftUI

// MARK: - Lab launcher

/// Lets a screen ask for white status bar text (purple header showing) or dark (scrolled onto white).
@Observable final class LabChrome {
    static let shared = LabChrome()
    var lightStatusBar = true
}

/// Home of the lab: the Figma reproduction plus each design idea.
/// Launch straight into a screen with `-screen original|amountFirst|recents|summary`.
struct LabHome: View {
    @State private var path: [LabScreen] = []

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section("Reproduction") {
                    row(.home)
                    row(.homeV2)
                    row(.original)
                }
                Section("Ideas: Airtime") {
                    row(.amountFirst)
                    row(.recents)
                    row(.summary)
                }
            }
            .navigationTitle("WW Lab")
            .navigationDestination(for: LabScreen.self) { screen in
                screen.view.toolbar(.hidden, for: .navigationBar)
            }
        }
        // Home screens have a purple header with a white status bar until it scrolls away; everything else is light.
        .preferredColorScheme([.home, .homeV2].contains(path.last) && LabChrome.shared.lightStatusBar ? .dark : .light)
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            if let i = args.firstIndex(of: "-screen"), i + 1 < args.count,
               let screen = LabScreen(rawValue: args[i + 1]), path.isEmpty {
                path = [screen]
            }
        }
    }

    private func row(_ screen: LabScreen) -> some View {
        NavigationLink(value: screen) {
            VStack(alignment: .leading, spacing: 2) {
                Text(screen.title).font(WW.inter(16, weight: 500)).foregroundStyle(WW.foreground)
                Text(screen.subtitle).font(WW.inter(13)).foregroundStyle(WW.muted)
            }
            .padding(.vertical, 4)
        }
    }
}

enum LabScreen: String, Hashable {
    case home, homeV2, original, amountFirst, recents, summary

    var title: String {
        switch self {
        case .home: "Home (Figma)"
        case .homeV2: "Home v2 (Figma)"
        case .original: "Original (Figma)"
        case .amountFirst: "A · Amount first"
        case .recents: "B · Recents and quick picks"
        case .summary: "C · Fixed form, live summary"
        }
    }

    var subtitle: String {
        switch self {
        case .home: "Home, node 5692:91929. Airtime opens idea A"
        case .homeV2: "Home with savings promo and transaction flow, node 5542:17038"
        case .original: "Airtime, node 3863:8993"
        case .amountFirst: "Synced with Figma: amount input, Pay from row and sheet"
        case .recents: "Tap a recent contact, pick a network and amount tile"
        case .summary: "Same layout, clearer labels, balance check and a pay summary"
        }
    }

    @ViewBuilder var view: some View {
        switch self {
        case .home: HomeView()
        case .homeV2: HomeV2View()
        case .original: AirtimeView()
        case .amountFirst: AmountFirstView()
        case .recents: RecentsView()
        case .summary: SummaryView()
        }
    }
}

// MARK: - Shared data

struct LabWallet: Identifiable, Hashable {
    let id: String
    let name: String
    let shortName: String
    let balance: Double
}

/// Balances read as ₦200,000.00 and ₦50,000.00 here. The Figma copy shows "200,00.00", taken as a typo.
let labWallets = [
    LabWallet(id: "primary", name: "Primary Wallet", shortName: "Primary", balance: 200_000),
    LabWallet(id: "commission", name: "Commission Wallet", shortName: "Commission", balance: 50_000),
]

enum Network: String, CaseIterable, Identifiable {
    case mtn = "MTN", airtel = "Airtel", glo = "Glo", nineMobile = "9mobile"
    var id: String { rawValue }

    /// Illustrative prefix map for the prototype. Check against the current NCC allocation before shipping.
    private static let prefixes: [Network: Set<String>] = [
        .mtn: ["0803", "0806", "0703", "0706", "0810", "0813", "0814", "0816", "0903", "0906"],
        .airtel: ["0802", "0808", "0708", "0701", "0812", "0901", "0902", "0907"],
        .glo: ["0805", "0807", "0705", "0811", "0815", "0905"],
        .nineMobile: ["0809", "0817", "0818", "0908", "0909"],
    ]

    static func detect(_ number: String) -> Network? {
        let digits = number.filter(\.isNumber)
        guard digits.count >= 4 else { return nil }
        let prefix = String(digits.prefix(4))
        return allCases.first { prefixes[$0]?.contains(prefix) == true }
    }
}

func naira(_ value: Double, decimals: Bool = true) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.minimumFractionDigits = decimals ? 2 : 0
    f.maximumFractionDigits = decimals ? 2 : 0
    return "₦" + (f.string(from: value as NSNumber) ?? "0")
}

/// 08031234567 → 0803 123 4567
func formatPhone(_ number: String) -> String {
    let d = Array(number.filter(\.isNumber))
    var out = ""
    for (i, c) in d.enumerated() {
        if i == 4 || i == 7 { out.append(" ") }
        out.append(c)
    }
    return out
}

// MARK: - Shared pieces

enum WWExtra {
    /// Not in the Figma tokens; assumed error red (Tailwind red-600). Swap for the real token.
    static let danger = Color(hex: 0xDC2626)
}

struct ScreenHeader: View {
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button { dismiss() } label: {
                Image("ArrowTurnBackward")
                    .frame(width: 24, height: 24)
                    .padding(10)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .padding(-10) // the 44pt glass circle grows around the icon; the icon and title keep their Figma positions
            .accessibilityLabel("Back")

            Text(title)
                .font(WW.inter(24, weight: 600))
                .foregroundStyle(WW.foreground)
        }
        .padding(.top, 15)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrimaryButton: View {
    let title: String
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(WW.inter(16, weight: 500))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .contentShape(Capsule())
                .contentTransition(.numericText())
        }
        .buttonStyle(.plain)
        // Liquid Glass tinted with the primary purple.
        // Disabled look is assumed (40% opacity); no disabled state in the Figma frame.
        .glassEffect(.regular.tint(WW.primary.opacity(enabled ? 1 : 0.4)).interactive(enabled), in: .capsule)
        .disabled(!enabled)
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 9)
    }
}

struct WalletSheet: View {
    @Binding var selected: LabWallet
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pay from")
                .font(WW.inter(18, weight: 600))
                .foregroundStyle(WW.foreground)
                .padding(.bottom, 4)
            ForEach(labWallets) { wallet in
                Button {
                    selected = wallet
                    dismiss()
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(wallet.name).font(WW.inter(14, weight: 500)).foregroundStyle(WW.foreground)
                            Text(naira(wallet.balance)).font(WW.inter(12, weight: 500)).foregroundStyle(WW.muted)
                        }
                        Spacer()
                        Image(systemName: wallet == selected ? "largecircle.fill.circle" : "circle")
                            .font(.system(size: 20))
                            .foregroundStyle(wallet == selected ? WW.primary : WW.muted.opacity(0.5))
                    }
                    .padding(16)
                    .fieldChrome()
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(250)])
        .presentationCornerRadius(24)
    }
}

struct SelectableTile<Label: View>: View {
    let selected: Bool
    var height: CGFloat = 44
    let action: () -> Void
    @ViewBuilder var label: Label

    var body: some View {
        Button(action: action) {
            label
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(selected ? WW.primary.opacity(0.06) : WW.background, in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(selected ? WW.primary : WW.borderLight, lineWidth: selected ? 1.5 : 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.15), value: selected)
    }
}
