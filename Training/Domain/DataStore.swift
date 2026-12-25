import Foundation

/// Guarda os dados num arquivo JSON no próprio aparelho.
/// Sem `url`, fica só na memória (testes e prévias).
struct DataStore {
    let url: URL?

    static let inMemory = DataStore(url: nil)

    static var onDevice: DataStore {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return DataStore(url: folder.appendingPathComponent("training-data.json"))
    }

    func load() -> StoredData {
        guard let url, let data = try? Data(contentsOf: url),
              let stored = try? JSONDecoder().decode(StoredData.self, from: data) else {
            return StoredData()
        }
        return stored
    }

    func save(_ stored: StoredData) {
        guard let url else { return }
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(stored)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
        } catch {
            assertionFailure("Não consegui salvar os dados: \(error)")
        }
    }
}
