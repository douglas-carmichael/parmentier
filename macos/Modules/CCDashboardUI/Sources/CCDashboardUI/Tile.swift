import SwiftUI

/// A consistent card container used by every dashboard tile.
public struct Tile<Content: View>: View {
    @Environment(\.palette) private var palette
    let title: String?
    let icon: String?
    @ViewBuilder let content: () -> Content

    public init(title: String? = nil, icon: String? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.icon = icon
        self.content = content
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: tileSpacing) {
            if title != nil || icon != nil {
                HStack(spacing: 8) {
                    if let icon {
                        Image(systemName: icon)
                            .foregroundStyle(palette.accent)
                            .font(.system(size: titleFontSize))
                    }
                    if let title {
                        Text(title)
                            .font(.system(size: titleFontSize, weight: .semibold, design: .rounded))
                            .foregroundStyle(palette.secondary)
                            .textCase(.uppercase)
                    }
                    Spacer()
                }
            }
            content()
        }
        .padding(tilePadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: tileCornerRadius, style: .continuous)
                .fill(palette.surface)
        )
        #if os(tvOS)
        .foregroundStyle(.primary)
        #else
        .foregroundStyle(palette.primary)
        #endif
    }

    #if os(tvOS)
    private var titleFontSize: CGFloat { 26 }
    private var tilePadding: CGFloat { 36 }
    private var tileCornerRadius: CGFloat { 28 }
    private var tileSpacing: CGFloat { 18 }
    #else
    private var titleFontSize: CGFloat { 14 }
    private var tilePadding: CGFloat { 20 }
    private var tileCornerRadius: CGFloat { 18 }
    private var tileSpacing: CGFloat { 12 }
    #endif
}
