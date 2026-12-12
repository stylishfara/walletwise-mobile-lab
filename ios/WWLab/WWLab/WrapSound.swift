import AVFoundation
import SwiftUI

/// Sound for the Wrap: short effects on key moments plus a quiet music bed.
///
/// - `.ambient` session: obeys the silent switch and mixes with the user's own music.
/// - Every effect is preloaded when the Wrap opens, with a small pool of players so quick repeats overlap.
/// - Mix levels are set per cue in `level(for:)`; the files themselves are all normalised to the same loudness.
/// - VoiceOver: ticks and the music bed are skipped and other effects play at half volume, so nothing talks over speech.
/// - The speaker button (`WrapSoundToggle`) mutes everything; the choice is remembered. Haptics are unaffected.
///
/// Sounds are CC0 (public domain) from Freesound; sources are listed in IMPLEMENTATION.md.
@MainActor
final class WrapSound {
    static let shared = WrapSound()

    /// One entry per sound. Raw value = file name in `Sounds/`.
    enum Cue: String, CaseIterable {
        case swipe, shimmer, whoosh, coins, tick, pop, ding, ping, night, ignite, chime, sparkle, flip, page
    }

    private(set) var isEnabled: Bool = !UserDefaults.standard.bool(forKey: "wrapSoundMuted")

    private var pools: [Cue: [AVAudioPlayer]] = [:]
    private var lastPlayed: [Cue: CFTimeInterval] = [:]
    private var bed: AVAudioPlayer?
    private var prepared = false

    private init() {}

    // MARK: Lifecycle

    /// Sets up the audio session and loads every sound. Call when the Wrap opens.
    func prepare() {
        guard !prepared else { return }
        prepared = true
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        try? AVAudioSession.sharedInstance().setActive(true)
        for cue in Cue.allCases {
            guard let url = Bundle.main.url(forResource: cue.rawValue, withExtension: "caf") else { continue }
            pools[cue] = (0..<3).compactMap { _ in
                let player = try? AVAudioPlayer(contentsOf: url)
                player?.prepareToPlay()
                return player
            }
        }
        if let url = Bundle.main.url(forResource: "bed", withExtension: "m4a") {
            bed = try? AVAudioPlayer(contentsOf: url)
            bed?.numberOfLoops = -1
            bed?.prepareToPlay()
        }
    }

    /// Starts the music bed with a gentle fade, unless muted, VoiceOver is on, or the user is already playing audio.
    func startBed() {
        guard isEnabled, !UIAccessibility.isVoiceOverRunning,
              !AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint,
              let bed, !bed.isPlaying else { return }
        bed.volume = 0
        bed.play()
        bed.setVolume(Self.bedLevel, fadeDuration: 1.2)
        Self.log("bed", Self.bedLevel)
    }

    /// Fades everything out. Call when the Wrap closes.
    func stop() {
        guard let bed, bed.isPlaying else { return }
        bed.setVolume(0, fadeDuration: 0.4)
        Task { try? await Task.sleep(for: .seconds(0.45)); bed.stop() }
    }

    func setEnabled(_ on: Bool) {
        isEnabled = on
        UserDefaults.standard.set(!on, forKey: "wrapSoundMuted")
        if on { startBed() } else {
            bed?.stop()
            pools.values.flatMap { $0 }.forEach { $0.stop() }
        }
    }

    // MARK: Effects

    func play(_ cue: Cue, volume: Float = 1) {
        guard isEnabled else { return }
        let voiceOver = UIAccessibility.isVoiceOverRunning
        if voiceOver && (cue == .tick || cue == .swipe) { return }
        if !prepared { prepare() }
        // Ignore the same sound fired again within 60 ms, so fast taps don't stack into a flam.
        let now = CACurrentMediaTime()
        if let last = lastPlayed[cue], now - last < 0.06 { return }
        lastPlayed[cue] = now

        guard let pool = pools[cue], !pool.isEmpty else { return }
        let player = pool.first { !$0.isPlaying } ?? pool[0]
        player.currentTime = 0
        player.volume = Self.level(for: cue) * volume * (voiceOver ? 0.5 : 1)
        player.play()
        Self.log(cue.rawValue, player.volume)
    }

    /// Debug builds only: with WRAP_SOUNDLOG set, prints each sound with a wall-clock time, so a screen
    /// recording (which carries no app audio) can have the soundtrack mixed back in at the right moments.
    private static func log(_ name: String, _ volume: Float) {
        #if DEBUG
        guard ProcessInfo.processInfo.environment["WRAP_SOUNDLOG"] != nil else { return }
        print("WRAPSOUND \(name) \(volume) \(Date().timeIntervalSince1970)")
        fflush(stdout)
        #endif
    }

    /// Mix. Hero moments (one or two in the story) sit highest, reveals in the middle, ticks and the swipe lowest.
    private static func level(for cue: Cue) -> Float {
        switch cue {
        case .chime, .shimmer, .ignite: 0.8          // hero
        case .night, .ding, .coins, .whoosh, .flip, .page, .sparkle: 0.55  // reveal
        case .pop, .ping: 0.4
        case .tick: 0.3
        case .swipe: 0.22                              // every screen change: barely there
        }
    }

    private static let bedLevel: Float = 0.18
}

extension View {
    /// Plays a sound `delay` seconds after the view appears. Cancelled if the screen is left first.
    func soundCue(_ cue: WrapSound.Cue, at delay: Double = 0, volume: Float = 1) -> some View {
        task {
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            WrapSound.shared.play(cue, volume: volume)
        }
    }
}

/// Speaker button at the top right of every Wrap screen. Mutes or unmutes all Wrap sound.
struct WrapSoundToggle: View {
    @State private var on = WrapSound.shared.isEnabled

    var body: some View {
        Button {
            on.toggle()
            WrapSound.shared.setEnabled(on)
        } label: {
            Image(systemName: on ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(on ? "Mute sound" : "Turn sound on")
    }
}
