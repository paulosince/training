import SwiftUI
import UniformTypeIdentifiers

/// Perfil: plano de treino (upload e versões), dias de descanso, preferências
/// do treino, exercícios disponíveis e dados do aparelho.
struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @State private var importing = false
    @State private var importResult: ImportResult?
    @State private var confirmingErase = false

    var body: some View {
        NavigationStack {
            Form {
                planSection
                RestDaysSection()
                preferencesSection
                catalogSection
                dataSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(AppTab.profile.title)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                handleImport(result)
            }
            .alert(item: $importResult) { result in
                Alert(title: Text(result.title), message: Text(result.message), dismissButton: .default(Text("OK")))
            }
            .confirmationDialog("Apagar todos os dados?", isPresented: $confirmingErase, titleVisibility: .visible) {
                Button("Apagar tudo", role: .destructive) {
                    appState.eraseAllData()
                    appState.feedback.success()
                }
            } message: {
                Text("Planos, histórico de treinos, sequência e ajustes deste iPhone serão apagados. Não dá para desfazer.")
            }
        }
    }

    // MARK: Plano

    private var planSection: some View {
        Section {
            if let current = appState.data.currentVersion {
                LabeledContent("Em uso", value: current.plan.name)
                LabeledContent("Começou em", value: current.startDay.date(in: appState.calendar).formatted(date: .abbreviated, time: .omitted))
                LabeledContent("Treinos", value: "\(current.queue.count) em \(current.plan.phases.count) \(current.plan.phases.count == 1 ? "fase" : "fases")")
                NavigationLink("Versões enviadas (\(appState.data.versions.count))") {
                    VersionsView()
                }
            }
            Button {
                appState.feedback.tap()
                importing = true
            } label: {
                Label("Enviar plano (.json)", systemImage: "square.and.arrow.up")
            }
            .accessibilityIdentifier("uploadPlan")
            Button {
                showResult(appState.importSamplePlan())
            } label: {
                Label("Usar plano de exemplo", systemImage: "wand.and.stars")
            }
            .accessibilityIdentifier("useSamplePlan")
        } header: {
            Text("Plano de treino")
        } footer: {
            Text("Cada envio vira uma versão nova, que passa a valer no próximo dia de treino. O histórico e a sequência continuam.")
        }
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .failure:
            importResult = ImportResult(title: "Não consegui abrir o arquivo", message: "Tente escolher o arquivo de novo.")
        case .success(let url):
            let accessing = url.startAccessingSecurityScopedResource()
            defer { if accessing { url.stopAccessingSecurityScopedResource() } }
            guard let data = try? Data(contentsOf: url) else {
                importResult = ImportResult(title: "Não consegui ler o arquivo", message: "Tente escolher o arquivo de novo.")
                return
            }
            showResult(appState.importPlan(data, fileName: url.lastPathComponent))
        }
    }

    private func showResult(_ result: Result<PlanVersion, PlanValidator.Failure>) {
        switch result {
        case .success(let version):
            let start = version.startDay.date(in: appState.calendar).formatted(.dateTime.day().month(.wide))
            importResult = ImportResult(title: "Plano aceito",
                                        message: "\(version.plan.name) começa em \(start).")
        case .failure(let failure):
            let list = failure.messages.prefix(8).map { "• \($0)" }.joined(separator: "\n")
            let more = failure.messages.count > 8 ? "\n…e mais \(failure.messages.count - 8)." : ""
            importResult = ImportResult(title: "Plano recusado", message: "Nada foi alterado.\n\n\(list)\(more)")
        }
    }

    // MARK: Preferências

    private var preferencesSection: some View {
        Section {
            Toggle("Som nos segundos finais", isOn: binding(\.sound))
            Toggle("Vibração", isOn: binding(\.haptics))
        } header: {
            Text("Durante o treino")
        }
    }

    private func binding(_ keyPath: WritableKeyPath<Preferences, Bool>) -> Binding<Bool> {
        Binding {
            appState.data.preferences[keyPath: keyPath]
        } set: { value in
            var preferences = appState.data.preferences
            preferences[keyPath: keyPath] = value
            appState.setPreferences(preferences)
            appState.feedback.selection()
        }
    }

    // MARK: Catálogo

    private var catalogSection: some View {
        Section {
            ForEach(appState.catalog.exercises) { entry in
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.name)
                    Text("\(entry.code) · \(entry.kind == .time ? "por tempo (duracao_s)" : "por repetições (repeticoes)")")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                .textSelection(.enabled)
            }
        } header: {
            Text("Exercícios disponíveis")
        } footer: {
            Text("Os planos só podem usar estes códigos. As demonstrações ainda são provisórias e precisam de revisão técnica antes do uso real.")
        }
    }

    // MARK: Dados

    private var dataSection: some View {
        Section {
            Button("Apagar todos os dados", role: .destructive) {
                confirmingErase = true
            }
        } header: {
            Text("Dados")
        } footer: {
            Text("Tudo fica só neste iPhone: não há login nem servidor. Versão \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?").")
        }
    }
}

private struct ImportResult: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

/// Dias de descanso, escolhidos tocando nos dias da semana.
private struct RestDaysSection: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let rest = appState.restWeekdays
        let calendar = appState.calendar
        let first = calendar.firstWeekday
        let order = (0..<7).map { (first - 1 + $0) % 7 + 1 }

        Section {
            HStack(spacing: 6) {
                ForEach(order, id: \.self) { weekday in
                    let isRest = rest.contains(weekday)
                    Button {
                        toggle(weekday, in: rest)
                    } label: {
                        Text(calendar.veryShortStandaloneWeekdaySymbols[weekday - 1])
                            .font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .foregroundStyle(isRest ? Color.white : Color.primary)
                            .background(Circle().fill(isRest ? Color.indigo.opacity(0.75) : Color(.tertiarySystemFill)))
                    }
                    .buttonStyle(.press)
                    .disabled(!isRest && rest.count >= 6)
                    .accessibilityLabel(calendar.standaloneWeekdaySymbols[weekday - 1])
                    .accessibilityValue(isRest ? "descanso" : "treino")
                    .accessibilityAddTraits(isRest ? .isSelected : [])
                }
            }
            .padding(.vertical, 4)
            .animation(Motion.animation(Motion.snappy, reduceMotion: reduceMotion), value: rest)
        } header: {
            Text("Dias de descanso")
        } footer: {
            Text("Toque para marcar os dias de descanso. A mudança vale a partir de hoje; o passado não muda.")
        }
    }

    private func toggle(_ weekday: Int, in rest: Set<Int>) {
        var updated = rest
        if updated.contains(weekday) { updated.remove(weekday) } else { updated.insert(weekday) }
        appState.setRestWeekdays(updated)
        appState.feedback.selection()
    }
}

/// Versões do plano enviadas, a mais recente primeiro.
private struct VersionsView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        List {
            ForEach(Array(appState.data.versions.reversed().enumerated()), id: \.element.id) { item in
                let version = item.element
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(version.plan.name).font(.headline)
                        if item.offset == 0 {
                            Text("em uso")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 8).padding(.vertical, 2)
                                .background(Capsule().fill(Color.accentColor.opacity(0.18)))
                        }
                    }
                    Text("Enviado em \(version.uploadedAt.formatted(date: .abbreviated, time: .shortened))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let fileName = version.fileName {
                        Text(fileName).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Versões do plano")
    }
}
