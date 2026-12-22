import SwiftUI
import SwiftData

/// Creazione di un outfit scegliendo i capi, divisi per categoria.
/// In alto si vede subito come stanno insieme.
struct NuovoOutfitView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Capo.creatoIl, order: .reverse) private var capi: [Capo]

    @State private var selezionati: Set<PersistentIdentifier> = []
    @State private var nome = ""

    private var scelti: [Capo] {
        Outfit.ordina(capi.filter { selezionati.contains($0.persistentModelID) })
    }

    private var categoriePresenti: [Categoria] {
        Categoria.allCases.filter { categoria in capi.contains { $0.categoria == categoria } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ComposizioneOutfit(capi: scelti)
                        .overlay {
                            if scelti.isEmpty {
                                Text("Tocca i capi qui sotto per provarli insieme")
                                    .font(.subheadline)
                                    .foregroundStyle(Tema.tenue)
                                    .padding()
                            }
                        }
                        .frame(height: 300)
                        .padding(.horizontal)
                        .animation(.snappy, value: selezionati)

                    TextField("Nome (facoltativo)", text: $nome)
                        .font(.title3)
                        .padding(.horizontal)

                    ForEach(categoriePresenti) { categoria in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(categoria.nome)
                                .font(.headline)
                                .padding(.horizontal)
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 10) {
                                    ForEach(capi.filter { $0.categoria == categoria }) { capo in
                                        cella(capo)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Tema.sfondo.ignoresSafeArea())
            .navigationTitle("Nuovo outfit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annulla") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") { salva() }
                        .disabled(selezionati.count < 2)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Text(selezionati.count < 2
                     ? "Scegli almeno due capi"
                     : "\(selezionati.count) capi selezionati")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(.bar)
            }
        }
    }

    private func cella(_ capo: Capo) -> some View {
        let attivo = selezionati.contains(capo.persistentModelID)
        return Button {
            if attivo {
                selezionati.remove(capo.persistentModelID)
            } else {
                selezionati.insert(capo.persistentModelID)
            }
        } label: {
            CapoThumbnail(capo: capo, cornerRadius: 18)
                .frame(width: 96, height: 112)
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(attivo ? Tema.accento : .clear, lineWidth: 2.5)
                }
                .overlay(alignment: .topTrailing) {
                    if attivo {
                        Image(systemName: "checkmark.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(Tema.suAccento, Tema.accento)
                            .font(.title3)
                            .padding(6)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(attivo ? .isSelected : [])
    }

    private func salva() {
        let outfit = Outfit(nome: nome.trimmingCharacters(in: .whitespacesAndNewlines), capi: scelti)
        context.insert(outfit)
        dismiss()
    }
}

#Preview {
    NuovoOutfitView()
        .modelContainer(PreviewData.container)
}
