import SwiftUI
import PCore

public struct StatusTile: View {
    public let nextSlot: TimeSlot?
    public let lastAnnouncement: Date?
    public let isPlaying: Bool
    public let language: AppLanguage
    public let onAnnounceNow: () -> Void

    @Environment(\.palette) private var palette

    public init(
        nextSlot: TimeSlot?,
        lastAnnouncement: Date?,
        isPlaying: Bool,
        language: AppLanguage,
        onAnnounceNow: @escaping () -> Void
    ) {
        self.nextSlot = nextSlot
        self.lastAnnouncement = lastAnnouncement
        self.isPlaying = isPlaying
        self.language = language
        self.onAnnounceNow = onAnnounceNow
    }

    #if os(tvOS)
    private let slotSize: CGFloat = 90
    private let waveformSize: CGFloat = 44
    private let lastSize: CGFloat = 22
    private let buttonSize: CGFloat = 26
    #else
    private let slotSize: CGFloat = 56
    private let waveformSize: CGFloat = 28
    private let lastSize: CGFloat = 12
    private let buttonSize: CGFloat = 13
    #endif

    public var body: some View {
        Tile(title: UIStrings.nextAnnouncement(language), icon: "speaker.wave.2.fill") {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(nextSlot?.description ?? "—")
                        .font(.system(size: slotSize, weight: .thin, design: .rounded))
                        .monospacedDigit()
                    if isPlaying {
                        Image(systemName: "waveform")
                            .symbolEffect(.variableColor.iterative)
                            .foregroundStyle(palette.accent)
                            .font(.system(size: waveformSize))
                    }
                }
                if let last = lastAnnouncement {
                    Text(lastText(last))
                        .font(.system(size: lastSize))
                        .foregroundStyle(palette.secondary)
                }
                #if os(tvOS)
                HStack(spacing: 8) {
                    Image(systemName: isPlaying ? "waveform" : "playpause.circle.fill")
                        .font(.system(size: isPlaying ? buttonSize : buttonSize + 4))
                    Text(isPlaying
                         ? (language == .french ? "En cours…" : "Playing…")
                         : (language == .french ? "Pour annoncer" : "To announce"))
                }
                .font(.system(size: buttonSize, weight: .semibold))
                .foregroundStyle(isPlaying ? palette.accent : palette.secondary)
                #else
                Button(action: onAnnounceNow) {
                    Label(UIStrings.playNow(language), systemImage: "play.fill")
                        .font(.system(size: buttonSize, weight: .semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(palette.accent.opacity(0.18))
                        .foregroundStyle(palette.accent)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(isPlaying)
                #endif
            }
        }
    }

    private func lastText(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = language.locale
        f.timeStyle = .short
        let s = f.string(from: date)
        return language == .french
            ? "Dernière annonce : \(s)"
            : "Last announcement: \(s)"
    }
}
