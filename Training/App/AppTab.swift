/// As três abas aprovadas: Jornada, Treino e Perfil.
enum AppTab: String, CaseIterable, Identifiable {
    case journey
    case workout
    case profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .journey: "Jornada"
        case .workout: "Treino"
        case .profile: "Perfil"
        }
    }

    var systemImage: String {
        switch self {
        case .journey: "calendar"
        case .workout: "figure.run"
        case .profile: "person.crop.circle"
        }
    }
}
