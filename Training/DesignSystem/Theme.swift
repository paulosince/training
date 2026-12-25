import SwiftUI

/// Cores e imagens compartilhadas, vindas do catálogo de assets.
enum Theme {
    static let background = Color("AppBackground")
    static let launchBackground = Color("LaunchBackground")
    static let capybara = Image("Capybara")
}

/// Cores das fases da Jornada. A mesma cor aparece suave para treinos
/// pendentes e vibrante para treinos feitos (PRODUCT.md, seção 2).
/// Paleta provisória: a definitiva ainda está em aberto.
enum PhasePalette {
    private static let hues: [Double] = [0.02, 0.40, 0.57, 0.76, 0.11]

    static func vibrant(_ phaseIndex: Int) -> Color {
        Color(hue: hues[phaseIndex % hues.count], saturation: 0.62, brightness: 0.82)
    }

    static func soft(_ phaseIndex: Int) -> Color {
        vibrant(phaseIndex).opacity(0.25)
    }
}
