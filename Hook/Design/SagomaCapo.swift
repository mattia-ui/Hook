import SwiftUI

extension Path {
    /// Costruisce un tracciato da una stringa in stile SVG con i soli comandi assoluti M, L, C e Z,
    /// numeri separati da spazi (es. "M10 10 L20 10 Z").
    init(tracciato: String) {
        self.init()
        var comando: Character = "M"
        var numeri: [CGFloat] = []

        for pezzo in tracciato.split(separator: " ") {
            var testo = pezzo
            if let prima = testo.first, prima.isLetter {
                comando = prima
                numeri = []
                testo = testo.dropFirst()
            }
            if comando == "Z" {
                closeSubpath()
                continue
            }
            guard let numero = Double(testo) else { continue }
            numeri.append(CGFloat(numero))

            switch (comando, numeri.count) {
            case ("M", 2):
                move(to: CGPoint(x: numeri[0], y: numeri[1]))
                numeri = []
            case ("L", 2):
                addLine(to: CGPoint(x: numeri[0], y: numeri[1]))
                numeri = []
            case ("C", 6):
                addCurve(
                    to: CGPoint(x: numeri[4], y: numeri[5]),
                    control1: CGPoint(x: numeri[0], y: numeri[1]),
                    control2: CGPoint(x: numeri[2], y: numeri[3])
                )
                numeri = []
            default:
                break
            }
        }
    }
}

extension Categoria {
    /// Contorno del capo, disegnato in un quadrato 100 x 100.
    var contorno: String {
        switch self {
        case .top: "M34 14 C38 23 62 23 66 14 L80 19 L96 40 L82 50 L76 44 L76 88 L24 88 L24 44 L18 50 L4 40 L20 19 Z"
        case .capispalla: "M36 8 L50 26 L64 8 L79 15 L94 64 L81 68 L75 48 L77 92 L23 92 L25 48 L19 68 L6 64 L21 15 Z"
        case .pantaloni: "M29 8 L71 8 L81 92 L58 92 L50 40 L42 92 L19 92 Z"
        case .gonne: "M34 16 L66 16 L87 82 C70 91 30 91 13 82 Z"
        case .vestiti: "M35 8 C38 25 62 25 65 8 L74 10 L69 42 L87 89 C70 96 30 96 13 89 L31 42 L26 10 Z"
        case .scarpe: "M8 36 C15 43 27 41 31 29 L39 27 L63 50 C75 56 93 54 94 68 L94 79 L6 79 C4 63 4 50 8 36 Z"
        case .borse: "M19 42 L81 42 L89 89 L11 89 Z"
        case .accessori: "M7 50 C7 34 43 34 43 50 C43 71 7 71 7 50 Z M57 50 C57 34 93 34 93 50 C93 71 57 71 57 50 Z"
        }
    }

    /// Linee interne: cuciture, manici, lacci.
    var dettagli: String {
        switch self {
        case .top: ""
        case .capispalla: "M50 26 L50 92 M35 66 L42 66 M58 66 L65 66"
        case .pantaloni: "M28 18 L72 18"
        case .gonne: "M31 27 L69 27"
        case .vestiti: "M31 42 L69 42"
        case .scarpe: "M6 69 L94 69 M42 42 L49 35 M51 50 L58 43"
        case .borse: "M35 42 C35 11 65 11 65 42"
        case .accessori: "M43 48 C46 42 54 42 57 48"
        }
    }
}

/// La sagoma di un capo, sempre centrata e in proporzione. È la base di icone e illustrazioni.
struct SagomaCapo: Shape {
    enum Parte: Sendable {
        case contorno
        case dettagli
    }

    let categoria: Categoria
    var parte: Parte = .contorno

    func path(in rect: CGRect) -> Path {
        let lato = min(rect.width, rect.height)
        let trasformazione = CGAffineTransform(translationX: rect.midX - lato / 2, y: rect.midY - lato / 2)
            .scaledBy(x: lato / 100, y: lato / 100)
        let tracciato = parte == .contorno ? categoria.contorno : categoria.dettagli
        return Path(tracciato: tracciato).applying(trasformazione)
    }
}

/// Icona a linea di una categoria. Segue il colore del testo.
struct IconaCategoria: View {
    let categoria: Categoria
    var dimensione: CGFloat = 26

    var body: some View {
        let tratto = StrokeStyle(lineWidth: max(1.4, dimensione * 0.065), lineCap: .round, lineJoin: .round)
        ZStack {
            SagomaCapo(categoria: categoria).stroke(style: tratto)
            SagomaCapo(categoria: categoria, parte: .dettagli).stroke(style: tratto)
        }
        .frame(width: dimensione, height: dimensione)
        .accessibilityHidden(true)
    }
}

/// Un capo disegnato a tinta piatta, per illustrazioni e capi senza foto.
struct CapoDisegnato: View {
    let categoria: Categoria
    let colore: Color

    var body: some View {
        ZStack {
            SagomaCapo(categoria: categoria)
                .fill(colore)
                .shadow(color: .black.opacity(0.14), radius: 5, y: 4)
            GeometryReader { spazio in
                SagomaCapo(categoria: categoria, parte: .dettagli)
                    .stroke(
                        Color.black.opacity(0.3),
                        style: StrokeStyle(lineWidth: max(1, min(spazio.size.width, spazio.size.height) * 0.018), lineCap: .round)
                    )
            }
        }
        .accessibilityHidden(true)
    }
}
