import SwiftUI

/// Tre pagine al primo avvio. Spiega anche perché verrà chiesta la posizione,
/// così la richiesta di iOS non arriva a sorpresa.
struct IntroduzioneView: View {
    /// `true` se l'utente vuole aggiungere subito il primo capo.
    let fine: (Bool) -> Void

    @State private var pagina = 0

    struct Pagina: Identifiable {
        let id: Int
        let titolo: String
        let testo: String
        let fondo: Color
    }

    static let pagine = [
        Pagina(id: 0, titolo: "Il tuo armadio,\nsempre con te",
               testo: "Fotografa i tuoi capi: Hook toglie lo sfondo e li mette in ordine da solo.",
               fondo: Tema.cieloPioggia),
        Pagina(id: 1, titolo: "Abbina senza\nsvuotare i cassetti",
               testo: "Scegli i capi, guarda come stanno insieme e salva gli outfit che ti piacciono.",
               fondo: Tema.cieloSereno),
        Pagina(id: 2, titolo: "Ogni mattina,\nun’idea pronta",
               testo: "Hook guarda il meteo e propone un look con i tuoi capi. Per questo ti chiederà la posizione approssimativa.",
               fondo: Tema.accentoTenue),
    ]

    private var ultima: Bool { pagina == Self.pagine.count - 1 }

    var body: some View {
        let corrente = Self.pagine[pagina]
        VStack(spacing: 0) {
            TabView(selection: $pagina) {
                ForEach(Self.pagine) { elemento in
                    IllustrazioneIntroduzione(numero: elemento.id)
                        .tag(elemento.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            pannello(corrente)
        }
        .background(corrente.fondo.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.3), value: pagina)
        .foregroundStyle(Tema.inchiostro)
        .sensoryFeedback(.selection, trigger: pagina)
    }

    private func pannello(_ corrente: Pagina) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(corrente.titolo)
                .font(.system(.title, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            // Lo spazio per tre righe evita che i pulsanti saltino da una pagina all'altra.
            Text(corrente.testo)
                .foregroundStyle(Tema.tenue)
                .lineLimit(3...6)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                ForEach(Self.pagine) { elemento in
                    Capsule()
                        .fill(elemento.id == pagina ? Tema.accento : Tema.tenue.opacity(0.3))
                        .frame(width: elemento.id == pagina ? 20 : 7, height: 7)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Pagina \(pagina + 1) di \(Self.pagine.count)")

            Button(ultima ? "Aggiungi il primo capo" : "Avanti") {
                if ultima { fine(true) } else { pagina += 1 }
            }
            .buttonStyle(BottonePieno())

            Button(ultima ? "Più tardi" : "Salta") { fine(false) }
                .font(.subheadline)
                .foregroundStyle(Tema.tenue)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .padding(.horizontal, 28)
        .padding(.top, 32)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32, style: .continuous)
                .fill(Tema.sfondo)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

/// Le illustrazioni sono disegnate su una tela 390 x 440 e poi adattate allo schermo.
private struct IllustrazioneIntroduzione: View {
    let numero: Int
    private let tela = CGSize(width: 390, height: 440)

    var body: some View {
        GeometryReader { spazio in
            let scala = min(spazio.size.width / tela.width, spazio.size.height / tela.height)
            disegno
                .frame(width: tela.width, height: tela.height)
                .scaleEffect(scala)
                .position(x: spazio.size.width / 2, y: spazio.size.height / 2)
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var disegno: some View {
        switch numero {
        case 0: Appendiabiti()
        case 1: abbinamento
        default: meteo
        }
    }

    private var abbinamento: some View {
        ZStack {
            CapoDisegnato(categoria: .top, colore: .white)
                .frame(width: 165, height: 165).position(x: 110, y: 145)
            CapoDisegnato(categoria: .pantaloni, colore: Tema.accento)
                .frame(width: 175, height: 175).position(x: 275, y: 145)
            CapoDisegnato(categoria: .scarpe, colore: Color(red: 0.85, green: 0.56, blue: 0.42))
                .frame(width: 125, height: 125).position(x: 115, y: 335)
            CapoDisegnato(categoria: .borse, colore: Color(red: 0.49, green: 0.37, blue: 0.29))
                .frame(width: 115, height: 115).position(x: 275, y: 325)
        }
    }

    private var meteo: some View {
        ZStack {
            Circle().fill(Tema.pesca)
                .frame(width: 96, height: 96).position(x: 275, y: 85)
            Path(tracciato: "M50 120 C10 120 6 66 48 62 C54 14 124 8 142 50 C190 40 222 72 206 104 C200 118 188 120 176 120 Z")
                .fill(.white)
                .frame(width: 230, height: 130).position(x: 185, y: 125)
            CapoDisegnato(categoria: .capispalla, colore: Tema.accento)
                .frame(width: 210, height: 210).position(x: 195, y: 320)
        }
    }
}

/// Due capi appesi che dondolano appena quando si apre l'app.
private struct Appendiabiti: View {
    @Environment(\.accessibilityReduceMotion) private var menoMovimento
    @State private var angolo: Double = 5

    var body: some View {
        ZStack {
            Rectangle().fill(Tema.inchiostro)
                .frame(width: 1200, height: 4).position(x: 195, y: 90)
            appeso(.top, colore: .white, x: 100, verso: 1)
            appeso(.capispalla, colore: Tema.accento, x: 290, verso: -1)
        }
        .onAppear {
            if menoMovimento {
                angolo = 0
            } else {
                withAnimation(.interpolatingSpring(stiffness: 28, damping: 2.2)) { angolo = 0 }
            }
        }
    }

    private func appeso(_ categoria: Categoria, colore: Color, x: CGFloat, verso: Double) -> some View {
        VStack(spacing: -20) {
            Path(tracciato: "M12 14 C12 0 30 0 30 16 C30 30 20 30 20 52")
                .stroke(Tema.inchiostro, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                .frame(width: 40, height: 54)
            CapoDisegnato(categoria: categoria, colore: colore)
                .frame(width: 190, height: 190)
        }
        .rotationEffect(.degrees(angolo * verso), anchor: .top)
        .position(x: x, y: 190)
    }
}

#Preview {
    IntroduzioneView { _ in }
}
