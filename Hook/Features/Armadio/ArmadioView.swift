import SwiftUI
import SwiftData

/// Schermata principale: tutti i capi in griglia, con filtro per categoria.
struct ArmadioView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Capo.creatoIl, order: .reverse) private var capi: [Capo]

    @State private var filtro: Categoria?
    @Binding var mostraAggiunta: Bool
    @State private var daEliminare: Capo?

    private let colonne = [GridItem(.adaptive(minimum: 150), spacing: 14)]

    private var capiFiltrati: [Capo] {
        guard let filtro else { return capi }
        return capi.filter { $0.categoria == filtro }
    }

    var body: some View {
        NavigationStack {
            Group {
                if capi.isEmpty {
                    statoVuoto
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        FiltroCategorie(selezione: $filtro, capi: capi)
                            .padding(.vertical, 8)
                        if capiFiltrati.isEmpty {
                            Text("Nessun capo in questa categoria")
                                .foregroundStyle(Tema.tenue)
                                .padding(.top, 60)
                        } else {
                            griglia
                        }
                    }
                }
            }
            .background(Tema.sfondo.ignoresSafeArea())
            .navigationTitle("Armadio")
            .navigationDestination(for: Capo.self) { capo in
                CapoDettaglioView(capo: capo)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        mostraAggiunta = true
                    } label: {
                        Label("Aggiungi capo", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $mostraAggiunta) {
                AggiungiCapoView()
            }
            .confirmationDialog(
                "Eliminare questo capo?",
                isPresented: Binding(get: { daEliminare != nil }, set: { if !$0 { daEliminare = nil } }),
                titleVisibility: .visible,
                presenting: daEliminare
            ) { capo in
                Button("Elimina", role: .destructive) {
                    context.delete(capo)
                }
            } message: { _ in
                Text("Verrà tolto anche dagli outfit che lo contengono.")
            }
        }
    }

    private var griglia: some View {
        LazyVGrid(columns: colonne, spacing: 20) {
            ForEach(capiFiltrati) { capo in
                NavigationLink(value: capo) {
                    VStack(alignment: .leading, spacing: 8) {
                        CapoThumbnail(capo: capo)
                            .aspectRatio(7 / 8, contentMode: .fit)
                        HStack(spacing: 6) {
                            Text(capo.titolo)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                            if capo.preferito {
                                Image(systemName: "heart.fill")
                                    .font(.caption)
                                    .foregroundStyle(Tema.accento)
                                    .accessibilityLabel("Preferito")
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button {
                        capo.preferito.toggle()
                    } label: {
                        Label(capo.preferito ? "Togli dai preferiti" : "Aggiungi ai preferiti",
                              systemImage: capo.preferito ? "heart.slash" : "heart")
                    }
                    Button(role: .destructive) {
                        daEliminare = capo
                    } label: {
                        Label("Elimina", systemImage: "trash")
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom)
    }

    private var statoVuoto: some View {
        StatoVuoto(
            titolo: "Il tuo armadio è vuoto",
            testo: "Fotografa i tuoi capi per iniziare a creare outfit.",
            azione: "Aggiungi il primo capo"
        ) { mostraAggiunta = true }
    }
}

#Preview {
    ArmadioView(mostraAggiunta: .constant(false))
        .modelContainer(PreviewData.container)
}
