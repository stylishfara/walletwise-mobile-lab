import SwiftUI

struct Wallet: Identifiable, Equatable {
    let id: String
    let name: String
    let shortName: String
    let balance: String
}

private let wallets = [
    Wallet(id: "primary", name: "Primary Wallet", shortName: "Primary", balance: "₦ 200,00.00"),
    Wallet(id: "commission", name: "Commission Wallet", shortName: "Commission", balance: "₦ 50,00.00"),
]

/// Figma: WalletWise-Ltd › Services/electricity (3863:8993)
struct AirtimeView: View {
    @State private var phone = ""
    @State private var amount = ""
    @State private var wallet = wallets[0]
    @State private var walletMenuOpen = true // open by default to match the Figma frame
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.top, 15)   // Figma y 61 minus 46pt status bar
                .padding(.horizontal, 24)

            VStack(alignment: .leading, spacing: 16) {
                FormField(label: "First name") {
                    SelectBox(placeholder: "Select provider")
                }
                FormField(label: "Phone number") {
                    InputBox(placeholder: "Enter phone number", text: $phone, keyboard: .phonePad, showsChevron: true)
                }
                FormField(label: "Amount") {
                    amountBox
                }
                .zIndex(1)
            }
            .padding(.top, 32) // Figma: form at y 162, header ends at y 130
            .padding(.horizontal, 24)
            .zIndex(1)

            Spacer(minLength: 0)

            Button { walletMenuOpen = false } label: {
                Text("Continue")
                    .font(WW.inter(16, weight: 500))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(WW.primary, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.bottom, 9) // Figma: 43pt to screen bottom minus 34pt home indicator area
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(WW.background)
        .contentShape(Rectangle())
        .onTapGesture { walletMenuOpen = false }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button { dismiss() } label: {
                Image("ArrowTurnBackward")
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            Text("Airtime")
                .font(WW.inter(24, weight: 600))
                .foregroundStyle(WW.foreground)
        }
    }

    private var amountBox: some View {
        HStack(spacing: 0) {
            TextField("", text: $amount, prompt: Text("₦ 0.00").foregroundStyle(WW.muted))
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .keyboardType(.decimalPad)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                withAnimation(.easeOut(duration: 0.15)) { walletMenuOpen.toggle() }
            } label: {
                HStack(spacing: 4) {
                    Text(wallet.shortName)
                        .font(WW.inter(14, weight: 500))
                        .foregroundStyle(WW.foreground)
                        .lineSpacing(0)
                    Image("ChevronDown16")
                        .frame(width: 16, height: 16)
                }
                .padding(.leading, 10)
                .padding(.trailing, 8)
                .frame(height: 38)
                .background(WW.overlay, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 16)
        .padding(.trailing, 5)
        .padding(.vertical, 5)
        .fieldChrome()
        .overlay(alignment: .topTrailing) {
            if walletMenuOpen {
                WalletMenu(selected: wallet) { picked in
                    wallet = picked
                    withAnimation(.easeOut(duration: 0.15)) { walletMenuOpen = false }
                }
                .offset(y: 48 + 7) // 7pt below the field, right edges aligned
                .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .topTrailing)))
            }
        }
    }
}

// MARK: - Form pieces

struct FormField<Content: View>: View {
    let label: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .frame(height: 21)
            content
        }
    }
}

struct SelectBox: View {
    let placeholder: String

    var body: some View {
        HStack(spacing: 0) {
            Text(placeholder)
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image("ChevronDown20").frame(width: 20, height: 20)
        }
        .frame(height: 21)
        .padding(.top, 13)
        .padding(.bottom, 14)
        .padding(.horizontal, 16)
        .fieldChrome()
    }
}

struct InputBox: View {
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var showsChevron = false

    var body: some View {
        HStack(spacing: 0) {
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(WW.muted))
                .font(WW.inter(14, weight: 500))
                .foregroundStyle(WW.foreground)
                .keyboardType(keyboard)
                .frame(maxWidth: .infinity, alignment: .leading)
            if showsChevron {
                Image("ChevronDown20").frame(width: 20, height: 20)
            }
        }
        .frame(height: 21)
        .padding(.top, 13)
        .padding(.bottom, 14)
        .padding(.horizontal, 16)
        .fieldChrome()
    }
}

extension View {
    func fieldChrome() -> some View {
        background(WW.background, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(WW.borderLight, lineWidth: 1))
    }
}

// MARK: - Wallet dropdown

private struct WalletMenu: View {
    let selected: Wallet
    let onPick: (Wallet) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(wallets) { item in
                Button { onPick(item) } label: {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(item.name)
                                .font(WW.geist(14))
                                .foregroundStyle(WW.foreground)
                                .frame(height: 21)
                            Text(item.balance)
                                .font(WW.inter(12, weight: 500))
                                .foregroundStyle(WW.muted)
                                .frame(height: 18)
                        }
                        .lineLimit(1)
                        Spacer(minLength: 0)
                        if item == selected {
                            Image("IconCheck").frame(width: 16, height: 16)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(item == selected ? WW.overlay : .clear, in: RoundedRectangle(cornerRadius: 4))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .frame(width: 184)
        .background {
            // shadow/md: 0 4 6 -1 rgba(0,0,0,.1), 0 2 4 -2 rgba(0,0,0,.1). Applied to the card only, not its content.
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.1), radius: 2.5, x: 0, y: 4)
                .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 2)
        }
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(WW.borderLight, lineWidth: 1))
    }
}

#Preview { AirtimeView() }
