import SwiftUI
import SwiftData

/// Schermata "Oggi": meteo del posto in cui sei e un outfit suggerito con i tuoi capi.
struct OggiView: View {
    /// Porta all'armadio e apre l'aggiunta di un capo.
    var aggiungiCapo: () -> Void = {}

    @Environment(\.modelContext) private var context
    @Query private var capi: [Capo]

    @State private var posizione = Posizione()
    @State private var stato: StatoMeteo = .caricamento
    @State private var rimescolamenti: UInt64 = 0
    @State private var salvato = false

    enum StatoMeteo: Equatable {
        case caricamento
        case pronto(Meteo)
        case permessoNegato
        case errore
    }

    private var meteo: Meteo? {
        if case .pronto(let meteo) = stato { return meteo }
        return nil
    }

    private var suggeriti: [Capo] {
        SuggerimentoOutfit.suggerisci(
            capi: capi,
            meteo: meteo,
            seme: SuggerimentoOutfit.semeDelGiorno() &+ rimescolamenti
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(.subheadline)
                        .foregroundStyle(Tema.tenue)
                        .padding(.bottom, -8)
                    schedaMeteo
                    schedaOutfit
                }
                .padding()
            }
            .background(Tema.sfondo.ignoresSafeArea())
            .navigationTitle("Oggi")
            .refreshable { await caricaMeteo() }
            .task { await caricaMeteo() }
            .sensoryFeedback(.success, trigger: salvato)
        }
    }

    // MARK: - Meteo

    @ViewBuilder
    private var schedaMeteo: some View {
        Group {
            switch stato {
            case .caricamento:
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Controllo il meteo…")
                        .foregroundStyle(Tema.tenue)
                }
                .frame(maxWidth: .infinity, minHeight: 110)
            case .pronto(let meteo):
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(Int(meteo.temperatura.rounded()))°")
                            .font(.system(size: 54, weight: .light))
                        Text(meteo.descrizione)
                            .font(.headline)
                        Text(meteo.consiglio)
                            .font(.subheadline)
                            .foregroundStyle(Tema.tenue)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 4) {
                        Image(systemName: meteo.simbolo)
                            .symbolRenderingMode(.hierarchical)
                            .font(.system(size: 34))
                            .padding(.vertical, 8)
                        Text("max \(Int(meteo.massima.rounded()))°")
                        Text("min \(Int(meteo.minima.rounded()))°")
                        Text("pioggia \(meteo.probabilitaPioggia)%")
                    }
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(Tema.tenue)
                }
                .accessibilityElement(children: .combine)
            case .permessoNegato:
                avviso(
                    titolo: "Posizione non disponibile",
                    testo: "Per il meteo serve la posizione approssimativa. Puoi attivarla in Impostazioni.",
                    azione: "Apri Impostazioni"
                ) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            case .errore:
                avviso(
                    titolo: "Meteo non disponibile",
                    testo: "Controlla la connessione e riprova.",
                    azione: "Riprova"
                ) {
                    Task { await caricaMeteo() }
                }
            }
        }
        .padding(20)
        .background(coloreCielo, in: RoundedRectangle(cornerRadius: Tema.raggio, style: .continuous))
    }

    /// La card prende il colore del cielo.
    private var coloreCielo: Color {
        switch meteo?.cielo {
        case .sereno: Tema.cieloSereno
        case .pioggia: Tema.cieloPioggia
        case .neve: Tema.cieloNeve
        case .nuvole, nil: Tema.cieloNuvole
        }
    }

    private func avviso(titolo: String, testo: String, azione: String, esegui: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(titolo, systemImage: "location.slash")
                .font(.headline)
            Text(testo)
                .font(.subheadline)
                .foregroundStyle(Tema.tenue)
            Button(azione, action: esegui)
                .buttonStyle(BottoneTenue())
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Outfit

    @ViewBuilder
    private var schedaOutfit: some View {
        let capiSuggeriti = Outfit.ordina(suggeriti)
        if capiSuggeriti.isEmpty {
            StatoVuoto(
                titolo: "Ancora pochi capi",
                testo: "Aggiungi una maglia e un paio di pantaloni, oppure un vestito, e qui troverai l'outfit del giorno.",
                azione: "Aggiungi un capo",
                esegui: aggiungiCapo
            )
            .frame(maxWidth: .infinity)
            .padding(.top, 12)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("Cosa mettere")
                    .font(.title3.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)

                ComposizioneOutfit(capi: capiSuggeriti)
                    .aspectRatio(1, contentMode: .fit)
                    .animation(.snappy, value: rimescolamenti)

                Text(capiSuggeriti.map { $0.titolo }.joined(separator: " · "))
                    .font(.subheadline)
                    .foregroundStyle(Tema.tenue)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                HStack(spacing: 10) {
                    Button("Cambia") {
                        rimescolamenti &+= 1
                        salvato = false
                    }
                    .buttonStyle(BottoneTenue())

                    Button {
                        salva(capiSuggeriti)
                    } label: {
                        if salvato {
                            Label("Salvato", systemImage: "checkmark")
                        } else {
                            Text("Salva outfit")
                        }
                    }
                    .buttonStyle(BottonePieno())
                    .disabled(salvato)
                }

                if meteo != nil {
                    Link("Dati meteo: Open-Meteo.com", destination: URL(string: "https://open-meteo.com/")!)
                        .font(.caption2)
                        .foregroundStyle(Tema.tenue)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    // MARK: - Azioni

    private func caricaMeteo() async {
        if meteo == nil { stato = .caricamento }
        do {
            let coordinate = try await posizione.attuale()
            let nuovo = try await MeteoService.carica(
                latitudine: coordinate.latitudine,
                longitudine: coordinate.longitudine
            )
            withAnimation { stato = .pronto(nuovo) }
        } catch Posizione.Errore.permessoNegato {
            stato = .permessoNegato
        } catch {
            if meteo == nil { stato = .errore }
        }
    }

    private func salva(_ capi: [Capo]) {
        let nome = "Look del " + Date.now.formatted(.dateTime.day().month(.wide))
        context.insert(Outfit(nome: nome, capi: capi))
        salvato = true
    }
}

#Preview {
    OggiView()
        .modelContainer(PreviewData.container)
}
