import SwiftUI

/// Idea C: same form, fixed.
/// Keeps the original structure (lowest change cost) and fixes what is off:
/// - Labels match their fields ("Network", not "First name"); the phone field loses its chevron.
/// - The wallet leaves the amount field and becomes its own "Pay from" field with the balance shown.
/// - The amount checks the balance as you type.
/// - A summary card above the button confirms recipient, amount and fee before paying.
struct SummaryView: View {
    @State private var network: Network? = nil
    @State private var phone = "08031234567"
    @State private var amount = "500"
    @State private var wallet = labWallets[0]
    @State private var pickingNetwork = false
    @State private var pickingWallet = false

    private var detected: Network? { Network.detect(phone) }
    private var chosenNetwork: Network? { network ?? detected }
    private var value: Double { Double(amount) ?? 0 }
    private var overBalance: Bool { value > wallet.balance }
    private var ready: Bool {
        chosenNetwork != nil && phone.filter(\.isNumber).count == 11 && value > 0 && !overBalance
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "Airtime")

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    FormField(label: "Network") {
                        Button { pickingNetwork = true } label: {
                            ValueSelect(
                                value: chosenNetwork?.rawValue,
                                placeholder: "Select network",
                                hint: network == nil && detected != nil ? "Detected" : nil
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    FormField(label: "Phone number") {
                        InputBox(placeholder: "Enter phone number", text: $phone, keyboard: .phonePad)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        FormField(label: "Amount") {
                            InputBox(placeholder: "₦ 0.00", text: $amount, keyboard: .decimalPad)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .strokeBorder(overBalance ? WWExtra.danger : .clear, lineWidth: 1)
                                )
                        }
                        Text(overBalance
                             ? "That's more than your \(wallet.name) balance"
                             : "Balance after: \(naira(max(wallet.balance - value, 0)))")
                            .font(WW.inter(12, weight: 500))
                            .foregroundStyle(overBalance ? WWExtra.danger : WW.muted)
                    }
                    FormField(label: "Pay from") {
                        Button { pickingWallet = true } label: {
                            ValueSelect(value: wallet.name, placeholder: "", trailing: naira(wallet.balance))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 32)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)

            if ready, let net = chosenNetwork {
                summary(net)
                    .padding(.horizontal, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            PrimaryButton(title: ready ? "Pay \(naira(value, decimals: false))" : "Continue", enabled: ready) {}
        }
        .background(WW.background)
        .animation(.easeOut(duration: 0.2), value: ready)
        .sheet(isPresented: $pickingWallet) { WalletSheet(selected: $wallet) }
        .sheet(isPresented: $pickingNetwork) { networkSheet }
    }

    private func summary(_ net: Network) -> some View {
        VStack(spacing: 10) {
            summaryRow("Recipient", "\(net.rawValue) · \(formatPhone(phone))")
            summaryRow("Airtime", naira(value))
            summaryRow("Fee", "Free")
        }
        .padding(16)
        .background(WW.overlay, in: RoundedRectangle(cornerRadius: 12))
    }

    private func summaryRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(WW.muted)
            Spacer()
            Text(value).foregroundStyle(WW.foreground)
        }
        .font(WW.inter(13, weight: 500))
    }

    private var networkSheet: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Network")
                .font(WW.inter(18, weight: 600))
                .foregroundStyle(WW.foreground)
                .padding(.bottom, 4)
            ForEach(Network.allCases) { item in
                Button {
                    network = item
                    pickingNetwork = false
                } label: {
                    HStack {
                        Text(item.rawValue).font(WW.inter(14, weight: 500)).foregroundStyle(WW.foreground)
                        Spacer()
                        if item == chosenNetwork {
                            Image("IconCheck").frame(width: 16, height: 16)
                        }
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 48)
                    .fieldChrome()
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(330)])
        .presentationCornerRadius(24)
    }
}

/// Select field that shows its chosen value (the original only shows a placeholder).
private struct ValueSelect: View {
    let value: String?
    let placeholder: String
    var hint: String? = nil
    var trailing: String? = nil

    var body: some View {
        HStack(spacing: 8) {
            Text(value ?? placeholder)
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(value == nil ? WW.muted : WW.foreground)
            if let hint {
                Text(hint)
                    .font(WW.inter(11, weight: 500))
                    .foregroundStyle(WW.primary)
                    .padding(.horizontal, 6)
                    .frame(height: 20)
                    .background(WW.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 5))
            }
            Spacer(minLength: 0)
            if let trailing {
                Text(trailing).font(WW.inter(13, weight: 500)).foregroundStyle(WW.muted)
            }
            Image("ChevronDown20").frame(width: 20, height: 20)
        }
        .frame(height: 21)
        .padding(.top, 13)
        .padding(.bottom, 14)
        .padding(.horizontal, 16)
        .fieldChrome()
        .contentShape(Rectangle())
    }
}

#Preview { SummaryView() }
