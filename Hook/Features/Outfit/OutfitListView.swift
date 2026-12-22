import SwiftUI
import SwiftData

/// Galleria degli outfit salvati.
struct OutfitListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Outfit.creatoIl, order: .reverse) private var outfit: [Outfit]
    @Query private var capi: [Capo]
    @State private var mostraNuovo = false

    private let colonne = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            Group {
                if outfit.isEmpty {
                    StatoVuoto(
                        titolo: "Nessun outfit",
                        testo: capi.isEmpty
                            ? "Aggiungi prima qualche capo all'armadio."
                            : "Combina i tuoi capi e salva i look che ti piacciono.",
                        azione: capi.isEmpty ? nil : "Crea un outfit"
                    ) { mostraNuovo = true }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: colonne, spacing: 20) {
                            ForEach(outfit) { elemento in
                                NavigationLink(value: elemento) {
                                    OutfitCard(outfit: elemento)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                        Button {
                                            elemento.preferito.toggle()
                                        } label: {
                                            Label(elemento.preferito ? "Togli dai preferiti" : "Aggiungi ai preferiti",
                                                  systemImage: elemento.preferito ? "heart.slash" : "heart")
                                        }
                                        Button(role: .destructive) {
                                            context.delete(elemento)
                                        } label: {
                                            Label("Elimina outfit", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(Tema.sfondo.ignoresSafeArea())
            .navigationTitle("Outfit")
            .navigationDestination(for: Outfit.self) { elemento in
                OutfitDettaglioView(outfit: elemento)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        mostraNuovo = true
                    } label: {
                        Label("Nuovo outfit", systemImage: "plus")
                    }
                    .disabled(capi.isEmpty)
                }
            }
            .sheet(isPresented: $mostraNuovo) {
                NuovoOutfitView()
            }
        }
    }
}

/// "Cartolina" di un outfit: la composizione dei capi e il nome.
struct OutfitCard: View {
    let outfit: Outfit

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ComposizioneOutfit(capi: outfit.capiOrdinati)
                .aspectRatio(4 / 5, contentMode: .fit)
            HStack(spacing: 6) {
                Text(outfit.titolo)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                Spacer(minLength: 0)
                if outfit.preferito {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundStyle(Tema.accento)
                        .accessibilityLabel("Preferito")
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    OutfitListView()
        .modelContainer(PreviewData.container)
}
