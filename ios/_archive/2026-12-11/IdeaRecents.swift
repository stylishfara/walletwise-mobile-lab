import SwiftUI

/// Idea B: recents and quick picks.
/// - Most airtime top-ups are repeats, so recent numbers come first: one tap fills number and network.
/// - Networks are four visible tiles instead of a hidden dropdown.
/// - Common amounts are tiles; "Other amount" covers the rest.
/// - Wallets sit side by side with their balances, so the choice is visible without opening anything.
struct RecentsView: View {
    private struct Recent: Identifiable {
        let name: String
        let number: String
        var id: String { number }
        var initials: String { String(name.prefix(2)).uppercased() }
    }

    private let recents = [
        Recent(name: "Me", number: "08031234567"),
        Recent(name: "Ada", number: "08029876543"),
        Recent(name: "Tunde", number: "08051112222"),
        Recent(name: "Mum", number: "08094445555"),
        Recent(name: "Kemi", number: "07061239876"),
    ]
    private let amounts: [Double] = [100, 200, 500, 1000, 2000, 5000]

    @State private var phone = "08031234567"
    @State private var network: Network? = .mtn
    @State private var picked: Double? = 500
    @State private var other = ""
    @State private var wallet = labWallets[0]

    private var value: Double { picked ?? Double(other) ?? 0 }
    private var canContinue: Bool {
        network != nil && phone.filter(\.isNumber).count == 11 && value > 0 && value <= wallet.balance
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "Airtime")

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    section("Recent") { recentsRow }
                    section("Network") { networkRow }
                    FormField(label: "Phone number") { phoneBox }.padding(.horizontal, 24)
                    section("Amount") { amountGrid }
                    section("Pay from") { walletRow }
                }
                .padding(.top, 16)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize) // fits on a 390x844 screen; only scrolls when the keyboard is up or on smaller phones

            PrimaryButton(title: "Continue", enabled: canContinue) {}
        }
        .background(WW.background)
        .onChange(of: phone) { _, new in
            if let detected = Network.detect(new) { network = detected }
        }
    }

    private func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .padding(.horizontal, title == "Recent" ? 24 : 0)
            content()
        }
        .padding(.horizontal, title == "Recent" ? 0 : 24)
    }

    private var recentsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(recents) { recent in
                    let selected = phone == recent.number
                    Button { phone = recent.number } label: {
                        VStack(spacing: 6) {
                            Text(recent.initials)
                                .font(WW.inter(15, weight: 600))
                                .foregroundStyle(selected ? WW.primary : WW.foreground)
                                .frame(width: 52, height: 52)
                                .background(selected ? WW.primary.opacity(0.08) : WW.overlay, in: Circle())
                                .overlay(Circle().strokeBorder(selected ? WW.primary : .clear, lineWidth: 1.5))
                            Text(recent.name)
                                .font(WW.inter(12, weight: 500))
                                .foregroundStyle(selected ? WW.foreground : WW.muted)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)
            .animation(.easeOut(duration: 0.15), value: phone)
        }
    }

    private var networkRow: some View {
        HStack(spacing: 8) {
            ForEach(Network.allCases) { item in
                SelectableTile(selected: network == item) { network = item } label: {
                    Text(item.rawValue)
                        .font(WW.inter(14, weight: 500))
                        .foregroundStyle(WW.foreground)
                }
            }
        }
    }

    private var phoneBox: some View {
        HStack(spacing: 8) {
            TextField("", text: $phone, prompt: Text("Enter phone number").foregroundStyle(WW.muted))
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .keyboardType(.phonePad)
            Image(systemName: "person.crop.circle")
                .font(.system(size: 18))
                .foregroundStyle(WW.muted)
                .accessibilityLabel("Choose from contacts")
        }
        .frame(height: 21)
        .padding(.top, 13)
        .padding(.bottom, 14)
        .padding(.horizontal, 16)
        .fieldChrome()
    }

    private var amountGrid: some View {
        VStack(spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(amounts, id: \.self) { amount in
                    SelectableTile(selected: picked == amount, height: 44) {
                        picked = amount
                        other = ""
                    } label: {
                        Text(naira(amount, decimals: false))
                            .font(WW.inter(15, weight: 600))
                            .foregroundStyle(WW.foreground)
                    }
                }
            }
            TextField("", text: $other, prompt: Text("Other amount").foregroundStyle(WW.muted))
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .keyboardType(.numberPad)
                .frame(height: 21)
                .padding(.top, 13)
                .padding(.bottom, 14)
                .padding(.horizontal, 16)
                .fieldChrome()
                .onChange(of: other) { _, new in if !new.isEmpty { picked = nil } }
        }
    }

    private var walletRow: some View {
        HStack(spacing: 8) {
            ForEach(labWallets) { item in
                SelectableTile(selected: wallet == item, height: 56) { wallet = item } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.shortName).font(WW.inter(14, weight: 500)).foregroundStyle(WW.foreground)
                        Text(naira(item.balance)).font(WW.inter(12, weight: 500)).foregroundStyle(WW.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14)
                }
            }
        }
    }
}

#Preview { RecentsView() }
