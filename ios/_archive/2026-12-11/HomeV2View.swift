import SwiftUI

/// Home v2, from Figma: WalletWise-Ltd node 5542:17038.
/// Same base as HomeView, plus a Naira balance, a savings promo, a Transaction flow chart
/// and the reworked nav (Services / Savings with a "New" badge).
/// The whole page scrolls; the bottom padding lets the last card clear the floating nav.
/// Liquid Glass follows the decision on HomeView: nav and bell only, card buttons stay flat.
struct HomeV2View: View {
    @State private var balanceHidden = false
    @State private var flowHidden = false
    @State private var showPromo = true
    @State private var flow: Flow = .moneyIn
    @State private var period = 2
    @State private var tab: HomeV2Tab = .home
    @Namespace private var periodPill

    private let periods = ["1D", "1M", "6M", "6M", "1Y"] // as in Figma, "6M" appears twice

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                ScrollView {
                    content
                        .padding(.top, geo.safeAreaInsets.top + 11) // Figma: header at y 70
                        .padding(.bottom, 24 + 63 + 16)              // last card clears the floating nav
                        .background(alignment: .top) {
                            // Figma: 686pt tall, #5A27CC to #F5F5F5 from 53.5% to 82.7%
                            LinearGradient(
                                stops: [
                                    .init(color: WW.primary, location: 0.535),
                                    .init(color: H2.page, location: 0.827),
                                ],
                                startPoint: .top, endPoint: .bottom
                            )
                            .frame(height: 686)
                            .background(alignment: .top) {
                                WW.primary.frame(height: 1000).offset(y: -1000) // purple when pulling past the top
                            }
                        }
                }
                .scrollIndicators(.hidden)
                .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y < 310 } action: { _, onPurple in
                    LabChrome.shared.lightStatusBar = onPurple // dark status text once the purple has scrolled away
                }

                HomeV2TabBar(selected: $tab)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
            }
            .background(H2.page)
            .ignoresSafeArea()
        }
    }

    private var content: some View {
        VStack(spacing: 8) {
            header.padding(.bottom, 24) // Figma: cards start at y 142, header ends at y 110
            balanceCard
            if showPromo {
                promoCard.transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
            }
            servicesCard
            transactionsCard
            flowCard
        }
        .padding(.horizontal, 16)
    }

    // MARK: Header

    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                ZStack(alignment: .bottom) {
                    WW.primary
                    Image("HomeAnimoji")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 38, height: 38)
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Welcome back,").font(WW.inter(12, weight: 500)).frame(height: 18)
                    Text("Anthony").font(WW.inter(14, weight: 600)).frame(height: 21)
                }
                .foregroundStyle(.white)
            }
            Spacer()
            Button {} label: {
                Image("H2Bell")
                    .frame(width: 24, height: 24)
                    .padding(8)
            }
            .buttonStyle(.plain)
            .glassEffect(.clear.interactive(), in: .circle)
            .accessibilityLabel("Notifications")
        }
    }

    // MARK: Balance

    private var balanceCard: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 14.757) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image("FlagNG")
                            .offset(x: 0.25, y: 0.25) // Figma: 33.5pt flag at -6.5, -6.5 in a 20pt circle
                            .frame(width: 20, height: 20)
                            .background(.white)
                            .clipShape(Circle())
                        Text("Naira Balance")
                            .font(WW.inter(14, weight: 500))
                            .foregroundStyle(WW.foreground)
                            .frame(height: 21)
                    }
                    HStack {
                        Text(balanceHidden ? "₦••••••" : "₦129,993.98")
                            .font(WW.inter(32, weight: 600))
                            .foregroundStyle(WW.foreground)
                            .contentTransition(.opacity)
                        Spacer()
                        Button { withAnimation(.easeOut(duration: 0.15)) { balanceHidden.toggle() } } label: {
                            Image("H2View").frame(width: 20, height: 20)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(balanceHidden ? "Show balance" : "Hide balance")
                    }
                }
                Button {} label: {
                    HStack(spacing: 8) {
                        Text("See virtual account")
                            .font(WW.inter(12, weight: 500))
                            .foregroundStyle(WW.foreground)
                        Image("ArrowLeft16")
                            .frame(width: 16, height: 16)
                            .scaleEffect(x: -1) // Figma flips ArrowLeft to point right
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 28)
                    .background(WW.overlay, in: Capsule())
                    .overlay(Capsule().strokeBorder(WW.borderLight, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                FlatOutlineButton(title: "Add", icon: "H2Plus")
                FlatOutlineButton(title: "Send", icon: "H2ArrowUpRight")
            }

            HStack(spacing: 3) {
                Capsule().fill(WW.primary).frame(width: 21, height: 5)
                Capsule().fill(Color(hex: 0xE2E2E2)).frame(width: 8, height: 5)
                Capsule().fill(Color(hex: 0xE2E2E2)).frame(width: 8, height: 5)
            }
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .frame(height: 271.757)
        .card(radius: 20, border: WW.borderLight, lineWidth: 1.476)
    }

    // MARK: Savings promo

    private var promoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                NewBadge(size: .large)
                Spacer()
                Button { withAnimation(.easeOut(duration: 0.25)) { showPromo = false } } label: {
                    Image("IconX20").frame(width: 20, height: 20).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss")
            }
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Earn up to 15% yearly on your savings")
                        .font(WW.inter(16, weight: 600))
                        .foregroundStyle(WW.foreground)
                    Text("Choose a plan that fits you, from flexible to fixed.")
                        .font(WW.inter(16, weight: 500))
                        .foregroundStyle(WW.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .lineSpacing(4) // 16pt type on a 24pt line
                Button {} label: {
                    HStack(spacing: 8) {
                        Text("Explore plans")
                            .font(WW.inter(16, weight: 500))
                            .foregroundStyle(WW.primary)
                        Image("ArrowRight20").frame(width: 20, height: 20)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            // Figma: 119.8deg, white at 51.4% to #EAE5F5 at 115.9% (clipped to the card at #EFEBF8)
            LinearGradient(
                stops: [.init(color: .white, location: 0.514), .init(color: Color(hex: 0xEFEBF8), location: 1)],
                startPoint: UnitPoint(x: 0.02, y: -0.08), endPoint: UnitPoint(x: 0.98, y: 1.08)
            ),
            in: RoundedRectangle(cornerRadius: 16)
        )
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color(hex: 0xE5E5E5), lineWidth: 1))
    }

    // MARK: Services

    private var servicesCard: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Services")
                .font(WW.inter(16, weight: 600))
                .foregroundStyle(WW.foreground)
                .frame(height: 24)
            HStack(alignment: .top) {
                serviceColumn(("Airtime", "H2Airtime", .amountFirst), ("QR Pay", "H2QR", nil))
                Spacer(minLength: 0)
                serviceColumn(("Data", "H2Data", nil), ("Electricity", "H2Electricity", nil))
                Spacer(minLength: 0)
                serviceColumn(("Betting", "H2Betting", nil), ("Gift card", "H2Gift", nil))
                Spacer(minLength: 0)
                serviceColumn(("Cable", "H2Cable", nil), ("More", "H2More", nil))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private typealias Service = (title: String, icon: String, opens: LabScreen?)

    private func serviceColumn(_ top: Service, _ bottom: Service) -> some View {
        VStack(spacing: 32) {
            serviceItem(top)
            serviceItem(bottom)
        }
    }

    @ViewBuilder
    private func serviceItem(_ service: Service) -> some View {
        let label = VStack(spacing: 16) {
            Image(service.icon).frame(width: 24, height: 24)
            Text(service.title)
                .font(WW.inter(12, weight: 600))
                .foregroundStyle(WW.muted)
        }
        .contentShape(Rectangle())

        if let screen = service.opens {
            NavigationLink(value: screen) { label }.buttonStyle(.plain)
        } else {
            Button {} label: { label }.buttonStyle(.plain)
        }
    }

    // MARK: Transactions

    private var transactionsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Transactions")
                    .font(WW.inter(16, weight: 600))
                    .foregroundStyle(WW.foreground)
                    .frame(height: 24)
                Spacer()
                Button("View all") {}
                    .font(WW.inter(14, weight: 600))
                    .foregroundStyle(WW.primary)
                    .buttonStyle(.plain)
            }
            VStack(spacing: 0) {
                TxRow(glo: true, amount: "₦200")
                TxRow(glo: false, amount: "₦390")
                TxRow(glo: false, amount: "₦390")
            }
        }
        .padding(16)
        .card()
    }

    // MARK: Transaction flow

    enum Flow: String, CaseIterable { case moneyIn = "Money in", moneyOut = "Money out" }

    private var flowCard: some View {
        VStack(spacing: 32) {
            VStack(spacing: 16) {
                HStack {
                    Text("Transaction flow")
                        .font(WW.inter(16, weight: 600))
                        .foregroundStyle(WW.foreground)
                        .frame(height: 24)
                    Spacer()
                    Button { withAnimation(.easeOut(duration: 0.15)) { flowHidden.toggle() } } label: {
                        Image("H2Eye").frame(width: 20, height: 20)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(flowHidden ? "Show amount" : "Hide amount")
                }
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(flow == .moneyIn ? "Total money in" : "Total money out")
                            .font(WW.inter(14, weight: 400))
                            .foregroundStyle(WW.muted)
                            .frame(height: 21)
                        Text(flowHidden ? "₦••••••" : "₦390,000.00")
                            .font(WW.inter(20, weight: 600))
                            .foregroundStyle(WW.foreground)
                            .frame(height: 28)
                            .contentTransition(.opacity)
                    }
                    Spacer()
                    Menu {
                        Picker("Flow", selection: $flow) {
                            ForEach(Flow.allCases, id: \.self) { Text($0.rawValue) }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(flow.rawValue)
                                .font(WW.inter(12, weight: 500))
                                .foregroundStyle(WW.foreground)
                            Image("ChevronsUpDown16").frame(width: 16, height: 16)
                        }
                        .padding(.horizontal, 10)
                        .frame(height: 32)
                        .background(.white, in: Capsule())
                        .overlay(Capsule().strokeBorder(WW.borderLight, lineWidth: 1))
                    }
                }
            }

            VStack(spacing: 24) {
                chart
                HStack(spacing: 24) {
                    ForEach(periods.indices, id: \.self) { i in
                        Button {
                            withAnimation(.spring(duration: 0.3, bounce: 0.15)) { period = i }
                        } label: {
                            Text(periods[i])
                                .font(WW.inter(14, weight: 600))
                                .foregroundStyle(WW.foreground)
                                .fixedSize()
                                .frame(width: 17) // keeps every label the same slot so the pill can slide
                                .padding(8)
                                .background {
                                    if period == i {
                                        RoundedRectangle(cornerRadius: 9)
                                            .fill(WW.overlay)
                                            .matchedGeometryEffect(id: "period", in: periodPill)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, -8) // Figma spaces the text 24 apart; only the selected one shows its 8pt padding
                    }
                }
            }
        }
        .padding(16)
        .card()
    }

    /// Figma: line vector (327x126.4, offset -0.49, -1.3) over the area fill (326x125, offset 0, 1).
    private var chart: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .topLeading) {
                Image("ChartFill")
                    .resizable()
                    .frame(width: w, height: 125)
                    .offset(y: 1)
                Image("ChartLine")
                    .resizable()
                    .frame(width: w * 327 / 326, height: 126.409)
                    .offset(x: -0.49 * w / 326, y: -1.3)
            }
        }
        .frame(height: 125)
    }
}

// MARK: - Tokens and shared pieces for this screen

private enum H2 {
    static let page = Color(hex: 0xF5F5F5)  // surface/ww-bg
    static let slate700 = Color(hex: 0x314158)
    static let badge = Color(hex: 0x7B52D6)  // surface/default
}

private extension View {
    /// White card with a 1pt #F5F5F5 border (surface/ww-bg-secondary, border/light).
    func card(radius: CGFloat = 16, border: Color = WW.borderLight, lineWidth: CGFloat = 1) -> some View {
        background(.white, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(border, lineWidth: lineWidth))
    }
}

/// Lume Badge1 in surface/default, Geist SemiBold. Large: 13/19.5, 26 tall. Small: 11/16.5, 22 tall.
private struct NewBadge: View {
    enum Size { case large, small }
    var size: Size

    var body: some View {
        Text("New")
            .font(WW.geist(size == .large ? 13 : 11, weight: 600))
            .foregroundStyle(.white)
            .padding(.horizontal, size == .large ? 8.667 : 7.333)
            .frame(height: size == .large ? 26 : 22)
            .background(H2.badge, in: Capsule())
    }
}

/// Outline button as in Figma, flat (no glass): white, #E5E5E5 border, pill, 48pt.
private struct FlatOutlineButton: View {
    let title: String
    let icon: String

    var body: some View {
        Button {} label: {
            HStack(spacing: 8) {
                Text(title)
                    .font(WW.inter(16, weight: 500))
                    .foregroundStyle(WW.foreground)
                Image(icon).frame(width: 20, height: 20)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(.white, in: Capsule())
            .overlay(Capsule().strokeBorder(Color(hex: 0xE5E5E5), lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct TxRow: View {
    let glo: Bool
    let amount: String

    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Group {
                    if glo {
                        ZStack {
                            Image("TxGloBase").resizable().scaledToFill()
                            Image("TxGlo").resizable()
                        }
                    } else {
                        Image("TxMTN").resizable().scaledToFill()
                    }
                }
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Airtime")
                        .font(WW.inter(16, weight: 500))
                        .foregroundStyle(WW.foreground)
                        .frame(height: 24)
                    Text("5:30AM")
                        .font(WW.inter(14, weight: 500))
                        .foregroundStyle(WW.muted)
                        .frame(height: 21)
                }
            }
            Spacer()
            Text(amount)
                .font(WW.inter(16, weight: 600))
                .foregroundStyle(WW.foreground)
        }
        .padding(.vertical, 12)
    }
}

enum HomeV2Tab: CaseIterable {
    case home, services, savings, profile

    var title: String {
        switch self {
        case .home: "Home"
        case .services: "Services"
        case .savings: "Savings"
        case .profile: "Profile"
        }
    }

    var icon: String {
        switch self {
        case .home: "TabHome"
        case .services: "TabLayoutGrid"
        case .savings: "TabWallet"
        case .profile: "TabProfile"
        }
    }
}

/// Floating nav, 358x63 in Figma (full width less 16pt each side), as Liquid Glass.
/// Labels Geist SemiBold 10/15; the selected label is slate 700. Savings carries a "New" badge.
private struct HomeV2TabBar: View {
    @Binding var selected: HomeV2Tab
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(HomeV2Tab.allCases, id: \.self) { item in
                Button {
                    withAnimation(.spring(duration: 0.3, bounce: 0.15)) { selected = item }
                } label: {
                    VStack(spacing: 0) {
                        Image(item.icon).frame(width: 27, height: 27)
                        Text(item.title)
                            .font(WW.geist(10, weight: 600))
                            .foregroundStyle(selected == item ? H2.slate700 : WW.foreground)
                            .frame(height: 15)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background {
                        if selected == item {
                            Capsule()
                                .fill(.black.opacity(0.08))
                                .matchedGeometryEffect(id: "pill", in: pill)
                        }
                    }
                    .overlay(alignment: .top) {
                        if item == .savings {
                            // Figma: badge's left edge sits 2pt left of the item's centre, 7pt below the bar top
                            NewBadge(size: .small)
                                .fixedSize()
                                .offset(x: 16.5, y: 5) // badge is ~37pt wide: half of it, less 2
                                .allowsHitTesting(false)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .frame(height: 63)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}

#Preview { NavigationStack { HomeV2View() } }
