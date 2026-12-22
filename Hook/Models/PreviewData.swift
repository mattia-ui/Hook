import SwiftData

/// Dati finti per le anteprime di Xcode.
@MainActor
enum PreviewData {
    static let container: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        // swiftlint:disable:next force_try
        let container = try! ModelContainer(for: Capo.self, Outfit.self, configurations: config)
        let esempi: [(Categoria, String, String)] = [
            (.top, "Camicia azzurra", "#C9D6EA"), (.top, "Maglia pesca", "#E9A78B"), (.pantaloni, "Jeans", "#3F557A"),
            (.scarpe, "Sneakers", "#D98E6B"), (.capispalla, "Trench", "#8FA3B8"), (.accessori, "Occhiali", "#26313F"),
        ]
        var capi: [Capo] = []
        for (categoria, nome, colore) in esempi {
            let capo = Capo(nome: nome, categoria: categoria, foto: nil, miniatura: nil, coloreHex: colore)
            container.mainContext.insert(capo)
            capi.append(capo)
        }
        container.mainContext.insert(Outfit(nome: "Ufficio", capi: [capi[0], capi[2], capi[3]]))
        return container
    }()
}
