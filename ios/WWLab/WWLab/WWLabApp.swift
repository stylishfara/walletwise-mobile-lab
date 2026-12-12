import SwiftUI

@main
struct WWLabApp: App {
    init() { WW.registerFonts() }

    var body: some Scene {
        WindowGroup {
            LabRoot()
        }
    }
}

/// Opens straight into the 2026 Wrap. Closing it leaves a replay button so the flow can be tested again.
struct LabRoot: View {
    @State private var showWrap = true

    var body: some View {
        ZStack {
            WrapSummaryView.gradient.ignoresSafeArea()
            Button("Replay 2026 Wrap") { showWrap = true }
                .font(WW.inter(16, weight: 500))
                .foregroundStyle(.white)
        }
        .preferredColorScheme(.dark) // white status bar on the purple background
        .fullScreenCover(isPresented: $showWrap) {
            WrapFlow()
        }
    }
}

/// The Wrap screens in order.
enum WrapStep: String, CaseIterable {
    case intro, transactions, moneyMoved, topCategory, biggestMove, topPerson, busiestMonth, habit, patterns, rewards, planner, connector, milestones, summary
}

/// Always opens on the Intro. Swipe up for the next screen, down for the previous one;
/// the screen follows the finger and rubber-bands at the first and last screen.
struct WrapFlow: View {
    @State private var step: WrapStep = WrapFlow.firstStep

    /// Always the Intro. Debug builds accept a WRAP_STEP environment variable to open one screen directly for checks.
    private static var firstStep: WrapStep {
        #if DEBUG
        if let raw = ProcessInfo.processInfo.environment["WRAP_STEP"], let step = WrapStep(rawValue: raw) { return step }
        #endif
        return .intro
    }
    @State private var forward = true
    @State private var dragY: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                screen
                    .id(step)
                    .transition(.asymmetric(
                        insertion: .move(edge: forward ? .bottom : .top),
                        removal: .move(edge: forward ? .top : .bottom)
                    ))
                    .offset(y: dragY)

                // Stays put while screens slide underneath it.
                FigmaCanvas {
                    WrapProgress(count: WrapStep.allCases.count, current: index)
                        .at(20, 48, 350, 3)
                }
                .allowsHitTesting(false)

                // Mute button, top right, level with the close button.
                FigmaCanvas {
                    WrapSoundToggle().at(336, 48 + wrapChromeDrop, 44, 44)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            // Simultaneous, so taps and the Summary card's sideways flip keep working.
            .simultaneousGesture(swipe(height: geo.size.height))
        }
        .background(Color(hex: 0x311471).ignoresSafeArea()) // shows behind a screen while it slides
        .sensoryFeedback(.selection, trigger: step)
        .onAppear {
            WrapSound.shared.prepare()
            WrapSound.shared.startBed()
        }
        .onDisappear { WrapSound.shared.stop() }
        #if DEBUG
        // Debug builds only: WRAP_AUTOPLAY=<seconds> advances through every screen on its own, for screen recordings.
        .task {
            guard let raw = ProcessInfo.processInfo.environment["WRAP_AUTOPLAY"], let hold = Double(raw) else { return }
            while hasNext {
                try? await Task.sleep(for: .seconds(step == .habit || step == .connector ? hold + 0.8 : hold))
                next()
            }
        }
        #endif
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private var screen: some View {
        switch step {
        case .intro: WrapIntroView(onStart: next)
        case .transactions: WrapTransactionsView(onNext: next)
        case .moneyMoved: WrapMoneyMovedView(onNext: next)
        case .topCategory: WrapTopCategoryView(onNext: next)
        case .biggestMove: WrapBiggestMoveView(onNext: next)
        case .topPerson: WrapTopPersonView(onNext: next)
        case .busiestMonth: WrapBusiestMonthView(onNext: next)
        case .habit: WrapHabitView(onNext: next)
        case .patterns: WrapPatternsView(onNext: next)
        case .rewards: WrapRewardsView(onNext: next)
        case .milestones: WrapMilestonesView(onNext: next)
        case .planner: WrapPlannerView(onNext: next)
        case .connector: WrapConnectorView(onNext: next)
        case .summary: WrapSummaryView()
        }
    }

    private func swipe(height: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                let t = value.translation
                guard abs(t.height) > abs(t.width) else { return } // sideways drags belong to the flip card
                let canMove = t.height < 0 ? hasNext : hasPrevious
                dragY = canMove ? t.height : t.height * 0.25 // resist past the ends
            }
            .onEnded { value in
                let t = value.translation
                let flick = value.predictedEndTranslation.height
                let vertical = abs(t.height) > abs(t.width)
                if vertical && (t.height < -height * 0.2 || flick < -height * 0.4) && hasNext {
                    next()
                } else if vertical && (t.height > height * 0.2 || flick > height * 0.4) && hasPrevious {
                    previous()
                }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { dragY = 0 }
            }
    }

    private var index: Int { WrapStep.allCases.firstIndex(of: step) ?? 0 }
    private var hasNext: Bool { index + 1 < WrapStep.allCases.count }
    private var hasPrevious: Bool { index > 0 }

    private func next() {
        guard hasNext else { return }
        move(to: WrapStep.allCases[index + 1], forward: true)
    }

    private func previous() {
        guard hasPrevious else { return }
        move(to: WrapStep.allCases[index - 1], forward: false)
    }

    private func move(to target: WrapStep, forward isForward: Bool) {
        forward = isForward
        WrapSound.shared.play(.swipe)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            step = target
            dragY = 0
        }
    }
}
