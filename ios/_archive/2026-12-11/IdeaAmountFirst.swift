import SwiftUI

/// Idea A, synced with Figma: WalletWise-Ltd › Services › "Airtime · Idea A (amount input + pay from)"
/// Screen 5675:5564 and sheet screen 5676:5711.
/// - The network is read from the number's prefix and shown as a badge in the phone field.
/// - The amount is a regular input with a "Balance after" hint underneath.
/// - The wallet is its own "Pay from" row; Change opens the Pay from sheet.
struct AmountFirstView: View {
    @State private var phone = "0803 123 4567"
    @State private var amount = "500.00"
    @State private var wallet = labWallets[0]
    @State private var pickingWallet = false

    private var network: Network? { Network.detect(phone) }
    private var value: Double { Double(amount.replacingOccurrences(of: ",", with: "")) ?? 0 }
    private var overBalance: Bool { value > wallet.balance }

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "Airtime")

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    FormField(label: "Phone number") { phoneBox }

                    VStack(alignment: .leading, spacing: 8) {
                        FormField(label: "Amount") { amountBox }
                        Text(overBalance
                             ? "More than your \(wallet.name) balance"
                             : "Balance after: \(naira(wallet.balance - value))")
                            .font(WW.inter(14, weight: 500))
                            .foregroundStyle(overBalance ? WWExtra.danger : WW.muted)
                            .frame(height: 21)
                    }

                    FormField(label: "Pay from") { walletRow }
                }
                .padding(.horizontal, 24)
                .padding(.top, 32)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)

            PrimaryButton(
                title: value > 0 ? "Buy \(naira(value, decimals: false)) airtime" : "Enter an amount",
                enabled: value > 0 && !overBalance && network != nil
            ) {}
        }
        .background(WW.background)
        .sheet(isPresented: $pickingWallet) { PayFromSheet(selected: $wallet) }
    }

    // MARK: Fields

    private var phoneBox: some View {
        HStack(spacing: 8) {
            TextField("", text: $phone, prompt: Text("Enter phone number").foregroundStyle(WW.muted))
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .keyboardType(.phonePad)
            if let network {
                NetworkBadge(title: network.rawValue)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .frame(height: 21)
        .padding(.top, 13)
        .padding(.bottom, 14)
        .padding(.horizontal, 16)
        .fieldChrome()
        .animation(.easeOut(duration: 0.15), value: network)
    }

    private var amountBox: some View {
        HStack(spacing: 0) {
            Text("₦")
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(amount.isEmpty ? WW.muted : WW.foreground)
            TextField("", text: $amount, prompt: Text("0.00").foregroundStyle(WW.muted))
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .keyboardType(.decimalPad)
        }
        .frame(height: 21)
        .padding(.top, 13)
        .padding(.bottom, 14)
        .padding(.horizontal, 16)
        .fieldChrome()
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(overBalance ? WWExtra.danger : .clear, lineWidth: 1)
        )
    }

    /// Figma component: Pay from / Wallet row (5675:5539)
    private var walletRow: some View {
        HStack(spacing: 12) {
            // Lume "Icon container" (Default, 40) with Lume "Icon / Wallet"
            Image("IconWallet")
                .frame(width: 20, height: 20)
                .frame(width: 40, height: 40)
                .background(WW.overlay, in: RoundedRectangle(cornerRadius: 6.67))
            VStack(alignment: .leading, spacing: 2) {
                Text(wallet.name)
                    .font(WW.inter(14, weight: 500))
                    .foregroundStyle(WW.foreground)
                    .frame(height: 21)
                Text(naira(wallet.balance))
                    .font(WW.inter(12, weight: 500))
                    .foregroundStyle(WW.muted)
                    .frame(height: 18)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Change") { pickingWallet = true }
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.primary)
                .buttonStyle(.plain)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .fieldChrome()
    }
}

/// Lume Badge1, Variant=Secondary: #F5F5F5 fill, #171717 1pt outline, Geist SemiBold 10/15.
private struct NetworkBadge: View {
    let title: String

    var body: some View {
        Text(title)
            .font(WW.geist(10, weight: 600))
            .foregroundStyle(WW.foreground)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(WW.overlay, in: Capsule())
            .overlay(Capsule().strokeBorder(Color(hex: 0x171717), lineWidth: 1))
    }
}

// MARK: - Pay from sheet (Figma 5676:5711)

private struct PayFromSheet: View {
    @Binding var selected: LabWallet
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Capsule()
                .fill(WW.muted.opacity(0.3))
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 4) {
                Text("Pay from")
                    .font(WW.inter(18, weight: 600))
                    .foregroundStyle(WW.foreground)
                    .frame(height: 27)
                Text("Choose the wallet to pay for this airtime.")
                    .font(WW.inter(14, weight: 500))
                    .foregroundStyle(WW.muted)
                    .frame(height: 21)
            }

            VStack(spacing: 12) {
                ForEach(labWallets) { wallet in
                    WalletOption(wallet: wallet, selected: wallet == selected) {
                        selected = wallet
                        dismiss()
                    }
                }
            }
        }
        .padding(.top, 12)
        .padding(.horizontal, 24)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(253)]) // Figma sheet is 287 incl. 34pt home-indicator area
        .presentationCornerRadius(24)
        .presentationDragIndicator(.hidden) // drawn above to match the design
    }
}

/// Figma component set: Pay from / Wallet option (Selected=on|off), radio from Lume.
private struct WalletOption: View {
    let wallet: LabWallet
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(wallet.name)
                        .font(WW.inter(14, weight: 500))
                        .foregroundStyle(WW.foreground)
                        .frame(height: 21)
                    Text(naira(wallet.balance))
                        .font(WW.inter(12, weight: 500))
                        .foregroundStyle(WW.muted)
                        .frame(height: 18)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                RadioIndicator(on: selected)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(WW.background, in: RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(selected ? WW.primary : WW.borderLight, lineWidth: selected ? 1.5 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Lume radio, recoloured to the WalletWise primary when on. 14pt ring in a 16pt box, 8pt dot.
private struct RadioIndicator: View {
    let on: Bool

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(on ? WW.primary : Color(hex: 0xE5E5E5), lineWidth: 1.5)
                .frame(width: 14, height: 14)
            if on {
                Circle().fill(WW.primary).frame(width: 8, height: 8)
            }
        }
        .frame(width: 16, height: 16)
    }
}

#Preview { AmountFirstView() }
