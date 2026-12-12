import SwiftUI

/// Home, from Figma: WalletWise-Ltd node 5692:91929.
/// The page scrolls under a fixed floating tab bar. Airtime opens idea A.
struct HomeView: View {
    @State private var balanceHidden = false
    @State private var tab: HomeTab = .home

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                ScrollView {
                    content
                        .padding(.top, geo.safeAreaInsets.top + 11) // Figma: header at y 70 under a 59pt status area
                        .padding(.bottom, 24 + 63 + 24)              // clears the floating tab bar
                        .background(alignment: .top) {
                            // Figma: 548pt tall, #5E34BD to #F8F8F8 from 53.5% to 92.3%
                            LinearGradient(
                                stops: [
                                    .init(color: Color(hex: 0x5E34BD), location: 0.535),
                                    .init(color: Home.page, location: 0.923),
                                ],
                                startPoint: .top, endPoint: .bottom
                            )
                            .frame(height: 548)
                            // Keeps the purple behind the header when pulling past the top.
                            .background(alignment: .top) {
                                Color(hex: 0x5E34BD).frame(height: 1000).offset(y: -1000)
                            }
                        }
                }
                .scrollIndicators(.hidden)
                .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y < 240 } action: { _, onPurple in
                    LabChrome.shared.lightStatusBar = onPurple // dark status text once the purple has scrolled away
                }

                HomeTabBar(selected: $tab)
                    .padding(.bottom, 24)
            }
            .background(Home.page)
            .ignoresSafeArea()
        }
    }

    private var content: some View {
        VStack(spacing: 16) {
            header
            balanceCard.padding(.top, 16) // Figma: cards start at y 142, header ends at y 110
            servicesCard
            insightsCard
            transactionsCard
        }
        .padding(.horizontal, 16)
    }

    // MARK: Header

    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                ZStack(alignment: .bottom) {
                    Color(hex: 0xB190B6)
                    Image("HomeAnimoji")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 38, height: 38) // Figma insets: 4.98% top, ~2.5% sides
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Welcome back,")
                        .font(WW.inter(12, weight: 500))
                        .frame(height: 18)
                    Text("Anthony")
                        .font(WW.inter(14, weight: 600))
                        .frame(height: 21)
                }
                .foregroundStyle(.white)
            }
            Spacer()
            Button {} label: {
                Image("HomeBell")
                    .frame(width: 24, height: 24)
                    .padding(8)
            }
            .buttonStyle(.plain)
            .glassEffect(.clear.interactive(), in: .circle) // was white 8% fill; clear glass suits the purple header
            .accessibilityLabel("Notifications")
        }
    }

    // MARK: Balance

    private var balanceCard: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 14.757) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image("FlagUS")
                            .offset(x: 1.79, y: 1.78) // Figma: 38.5pt flag at -7.47, -7.48 inside a 20pt circle
                            .frame(width: 20, height: 20)
                            .background(.white)
                            .clipShape(Circle())
                        Text("USD Balance")
                            .font(WW.inter(14, weight: 500))
                            .foregroundStyle(Home.foreground)
                            .frame(height: 21)
                    }
                    HStack(spacing: 8) {
                        Text(balanceHidden ? "$••••••" : "$2,900.00")
                            .font(WW.inter(32, weight: 600))
                            .foregroundStyle(Home.foreground)
                            .contentTransition(.opacity)
                        Button { withAnimation(.easeOut(duration: 0.15)) { balanceHidden.toggle() } } label: {
                            Image("HomeView").frame(width: 16, height: 16)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(balanceHidden ? "Show balance" : "Hide balance")
                    }
                }
                Button {} label: {
                    HStack(spacing: 4) {
                        Image("HomeBank").frame(width: 20, height: 20)
                        Text("Get Account")
                            .font(WW.inter(12, weight: 500))
                            .foregroundStyle(Home.foreground)
                            .frame(height: 18)
                        Image("ChevronRight20").frame(width: 20, height: 20)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(hex: 0xF5F5F5), in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                OutlineButton(title: "Add", icon: "IconPlus20")
                OutlineButton(title: "Send", icon: "IconArrowUpRight20")
            }

            HStack(spacing: 3) {
                Capsule().fill(Color(hex: 0xE2E2E2)).frame(width: 8, height: 5)
                Capsule().fill(WW.primary).frame(width: 21, height: 5)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 28)
        .background(.white, in: RoundedRectangle(cornerRadius: 20))
    }

    // MARK: Services

    private var servicesCard: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Services")
                .font(WW.inter(16, weight: 600))
                .foregroundStyle(Home.foreground)
                .frame(height: 24)
            HStack(alignment: .top) {
                serviceColumn(.init("Airtime", "SvcAirtime", opens: .amountFirst), .init("QR Pay", "SvcQR"))
                Spacer(minLength: 0)
                serviceColumn(.init("Data", "SvcData"), .init("Electricity", "SvcElectricity"))
                Spacer(minLength: 0)
                serviceColumn(.init("Betting", "SvcBetting"), .init("Gift card", "SvcGift"))
                Spacer(minLength: 0)
                serviceColumn(.init("Cable", "SvcCable"), .init("More", "SvcMore"))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
    }

    private struct Service {
        let title: String
        let icon: String
        var opens: LabScreen? = nil
        init(_ title: String, _ icon: String, opens: LabScreen? = nil) {
            self.title = title; self.icon = icon; self.opens = opens
        }
    }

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
                .foregroundStyle(Home.muted)
        }
        .contentShape(Rectangle())

        if let screen = service.opens {
            NavigationLink(value: screen) { label }.buttonStyle(.plain)
        } else {
            Button {} label: { label }.buttonStyle(.plain)
        }
    }

    // MARK: Insights

    private var insightsCard: some View {
        Button {} label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Insights")
                        .font(WW.inter(16, weight: 600))
                        .foregroundStyle(WW.foreground)
                        .frame(height: 24)
                    Text("See what your money is doing")
                        .font(WW.inter(14, weight: 500))
                        .foregroundStyle(WW.muted)
                        .frame(height: 21)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image("ChevronRight24").frame(width: 24, height: 24)
            }
            .padding(.leading, 88)
            .padding(.trailing, 16)
            .padding(.vertical, 16)
            .background(alignment: .topLeading) {
                // Figma: 76x84 crop box at (2, 12.24); image is 139.84% x 126.47% offset -19.51%, -13.77%
                Image("HomeInsights")
                    .resizable()
                    .frame(width: 76 * 1.3984, height: 84 * 1.2647)
                    .offset(x: -76 * 0.1951, y: -84 * 0.1377)
                    .frame(width: 76, height: 84, alignment: .topLeading)
                    .clipped()
                    .offset(x: 2, y: 12.24)
            }
            .background(
                LinearGradient(colors: [Color(hex: 0xEEE9FA), Color(hex: 0xE7DFFA)], startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    // MARK: Transactions

    private var transactionsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Transactions")
                    .font(WW.inter(16, weight: 600))
                    .foregroundStyle(Home.foreground)
                    .frame(height: 24)
                Spacer()
                Button("View all") {}
                    .font(WW.inter(14, weight: 600))
                    .foregroundStyle(WW.primary)
                    .buttonStyle(.plain)
            }
            VStack(spacing: 0) {
                TransactionRow(avatar: .glo, title: "Airtime", time: "5:30AM", amount: "$200")
                TransactionRow(avatar: .mtn, title: "Airtime", time: "5:30AM", amount: "$390")
                TransactionRow(avatar: .mtn, title: "Airtime", time: "5:30AM", amount: "$390")
            }
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Tokens used only on this screen

private enum Home {
    static let page = Color(hex: 0xF8F8F8)
    static let foreground = Color(hex: 0x333333) // WalletWise/Foreground
    static let muted = Color(hex: 0x777777)      // WalletWise/Muted
}

// MARK: - Pieces

/// Lume outline button, as in Figma: white, #E5E5E5 border, pill, 48pt, shadow 0 1 1 5%.
/// Kept off Liquid Glass on purpose: on a still white card the glass only adds a large soft shadow.
private struct OutlineButton: View {
    let title: String
    let icon: String

    var body: some View {
        Button {} label: {
            HStack(spacing: 8) {
                Text(title)
                    .font(WW.inter(16, weight: 500))
                    .foregroundStyle(Home.foreground)
                Image(icon).frame(width: 20, height: 20)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                Capsule()
                    .fill(.white)
                    .shadow(color: .black.opacity(0.05), radius: 0.5, y: 1)
            )
            .overlay(Capsule().strokeBorder(Color(hex: 0xE5E5E5), lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct TransactionRow: View {
    enum Avatar { case glo, mtn }
    let avatar: Avatar
    let title: String
    let time: String
    let amount: String

    var body: some View {
        HStack {
            HStack(spacing: 8) {
                avatarImage
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(WW.inter(16, weight: 500))
                        .foregroundStyle(Home.foreground)
                        .frame(height: 24)
                    Text(time)
                        .font(WW.inter(14, weight: 500))
                        .foregroundStyle(Home.muted)
                        .frame(height: 21)
                }
            }
            Spacer()
            Text(amount)
                .font(WW.inter(16, weight: 600))
                .foregroundStyle(Home.foreground)
        }
        .padding(.vertical, 12)
    }

    @ViewBuilder private var avatarImage: some View {
        switch avatar {
        case .glo:
            // Figma stacks two fills: a cover-cropped base and the logo stretched to the 48pt box.
            ZStack {
                Image("TxGloBase").resizable().scaledToFill()
                Image("TxGlo").resizable()
            }
        case .mtn:
            Image("TxMTN").resizable().scaledToFill()
        }
    }
}

enum HomeTab: CaseIterable {
    case home, services, commissions, profile

    var title: String {
        switch self {
        case .home: "Home"
        case .services: "Services"
        case .commissions: "Commisions" // spelt as in Figma
        case .profile: "Profile"
        }
    }

    var icon: String {
        switch self {
        case .home: "TabHome"
        case .services: "TabServices"
        case .commissions: "TabWallet"
        case .profile: "TabProfile"
        }
    }
}

/// Floating tab bar, 328x63, as Liquid Glass. The Figma white fill, border and lg shadow
/// become the glass material; the selected pill is a soft tint that slides between tabs.
private struct HomeTabBar: View {
    @Binding var selected: HomeTab
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(HomeTab.allCases, id: \.self) { item in
                Button {
                    withAnimation(.spring(duration: 0.3, bounce: 0.15)) { selected = item }
                } label: {
                    VStack(spacing: 4) {
                        Image(item.icon).frame(width: 27, height: 27)
                        Text(item.title)
                            .font(WW.geist(10, weight: 500))
                            .foregroundStyle(WW.foreground)
                            .frame(height: 15)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background {
                        if selected == item {
                            Capsule()
                                .fill(.black.opacity(0.08)) // reads like #EAEAEA over the glass
                                .matchedGeometryEffect(id: "pill", in: pill)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .frame(width: 328, height: 63)
        .glassEffect(.regular.interactive(), in: .capsule)
    }
}

#Preview { NavigationStack { HomeView() } }
