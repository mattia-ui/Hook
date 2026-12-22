import SwiftUI
import SwiftData

/// Un outfit a tutto schermo, con nome, preferito ed eliminazione.
struct OutfitDettaglioView: View {
    @Bindable var outfit: Outfit
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confermaEliminazione = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ComposizioneOutfit(capi: outfit.capiOrdinati)
                    .aspectRatio(4 / 5, contentMode: .fit)

                TextField("Nome dell'outfit", text: $outfit.nome)
                    .font(.title2.weight(.semibold))
                    .submitLabel(.done)

                VStack(alignment: .leading, spacing: 14) {
                    ForEach(outfit.capiOrdinati) { capo in
                        HStack(spacing: 14) {
                            IconaCategoria(categoria: capo.categoria, dimensione: 24)
                                .foregroundStyle(Tema.tenue)
                            Text(capo.titolo)
                            Spacer()
                            if let colore = capo.nomeColore {
                                Text(colore).foregroundStyle(Tema.tenue)
                            }
                        }
                    }
                }
            }
            .padding(Tema.margine)
        }
        .background(Tema.sfondo.ignoresSafeArea())
        .navigationTitle(outfit.titolo)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    outfit.preferito.toggle()
                } label: {
                    Label(outfit.preferito ? "Togli dai preferiti" : "Aggiungi ai preferiti",
                          systemImage: outfit.preferito ? "heart.fill" : "heart")
                }
                Button {
                    confermaEliminazione = true
                } label: {
                    Label("Elimina outfit", systemImage: "trash")
                }
            }
        }
        .confirmationDialog("Eliminare questo outfit?", isPresented: $confermaEliminazione, titleVisibility: .visible) {
            Button("Elimina", role: .destructive) {
                context.delete(outfit)
                dismiss()
            }
        } message: {
            Text("I capi restano nell'armadio.")
        }
    }
}
