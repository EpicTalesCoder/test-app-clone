// Evidence: AudioSessionManager / just_audio.framework / AVSpeechSynthesizer offline listening playback
// Port of AudioSessionManager (Migii JLPT) + HSK/TOEIC/TOPIK listening playback

import AVFoundation
import Combine
import Foundation

@MainActor
final class AudioPlayerService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isPlaying: Bool = false
    @Published var activeTrackLabel: String = ""
    @Published var playbackRate: Double = 1.0

    private let synthesizer = AVSpeechSynthesizer()
    private var avPlayer: AVPlayer?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func playQuestionAudio(text: String, languageCode: String, remoteURL: String? = nil, rate: Double = 1.0) {
        stop()
        playbackRate = rate
        configureAudioSession()

        if let remoteURL = remoteURL,
           let url = URL(string: remoteURL),
           remoteURL.hasPrefix("https://") {
            let item = AVPlayerItem(url: url)
            let player = AVPlayer(playerItem: item)
            player.rate = Float(rate)
            avPlayer = player
            activeTrackLabel = url.lastPathComponent
            isPlaying = true
            player.play()
            return
        }

        let cleaned = HTMLTextCleaner.plainText(from: text)
        guard !cleaned.isEmpty else { return }
        let utterance = AVSpeechUtterance(string: cleaned)
        utterance.voice = AVSpeechSynthesisVoice(language: languageCode)
        // Map 0.75x / 1.0x / 1.25x smoothly around AVSpeechUtteranceDefaultSpeechRate
        let baseRate = AVSpeechUtteranceDefaultSpeechRate
        utterance.rate = min(AVSpeechUtteranceMaximumSpeechRate, max(AVSpeechUtteranceMinimumSpeechRate, baseRate * Float(rate)))
        activeTrackLabel = languageCode
        isPlaying = true
        synthesizer.speak(utterance)
    }

    func togglePlayPause(text: String, languageCode: String, remoteURL: String? = nil, rate: Double = 1.0) {
        if isPlaying {
            stop()
        } else {
            playQuestionAudio(text: text, languageCode: languageCode, remoteURL: remoteURL, rate: rate)
        }
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        if let player = avPlayer {
            player.pause()
            avPlayer = nil
        }
        isPlaying = false
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isPlaying = false
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isPlaying = false
        }
    }
}
