import SwiftUI

struct RootView: View {
    enum Scheda: Hashable {
        case oggi, armadio, outfit
    }

    @AppStorage("introduzioneVista") private var introduzioneVista = false
    @State private var scheda: Scheda = .oggi
    @State private var mostraAggiunta = false

    var body: some View {
        Group {
            if introduzioneVista {
                schede
            } else {
                IntroduzioneView { aggiungiSubito in
                    if aggiungiSubito {
                        scheda = .armadio
                        mostraAggiunta = true
                    }
                    withAnimation { introduzioneVista = true }
                }
            }
        }
        .foregroundStyle(Tema.inchiostro)
        .tint(Tema.accento)
    }

    private var schede: some View {
        TabView(selection: $scheda) {
            OggiView {
                scheda = .armadio
                mostraAggiunta = true
            }
            .tabItem { Label("Oggi", systemImage: "sun.max") }
            .tag(Scheda.oggi)

            ArmadioView(mostraAggiunta: $mostraAggiunta)
                .tabItem { Label("Armadio", systemImage: "hanger") }
                .tag(Scheda.armadio)

            OutfitListView()
                .tabItem { Label("Outfit", systemImage: "square.grid.2x2") }
                .tag(Scheda.outfit)
        }
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
