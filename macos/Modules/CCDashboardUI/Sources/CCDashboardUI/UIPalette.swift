import SwiftUI

public struct UIPalette {
    public let background: Color
    public let surface: Color
    public let primary: Color
    public let secondary: Color
    public let accent: Color
    public let warning: Color

    public init(background: Color, surface: Color, primary: Color, secondary: Color, accent: Color, warning: Color) {
        self.background = background
        self.surface = surface
        self.primary = primary
        self.secondary = secondary
        self.accent = accent
        self.warning = warning
    }

    public static let dark = UIPalette(
        background: Color(red: 0.04, green: 0.04, blue: 0.06),
        surface: Color(red: 0.10, green: 0.10, blue: 0.13),
        primary: .white,
        secondary: Color.white.opacity(0.65),
        accent: Color(red: 0.40, green: 1.0, blue: 0.39),
        warning: Color(red: 1.0, green: 0.55, blue: 0.20)
    )
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue: UIPalette = .dark
}

public extension EnvironmentValues {
    var palette: UIPalette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}
