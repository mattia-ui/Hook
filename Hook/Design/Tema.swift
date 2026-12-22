import SwiftUI

/// Colori e misure dell'app. I colori stanno in Assets.xcassets, in versione chiara e scura:
/// per cambiare palette basta modificarli lì.
enum Tema {
    static let sfondo = Color("Sfondo")
    static let superficie = Color("Superficie")
    /// Il fondo su cui si appoggiano i capi.
    static let riquadro = Color("Riquadro")
    static let inchiostro = Color("Inchiostro")
    static let tenue = Color("Tenue")
    static let accento = Color("AccentColor")
    static let accentoTenue = Color("AccentoTenue")
    static let suAccento = Color("SuAccento")
    static let pesca = Color("Pesca")

    static let cieloSereno = Color("CieloSereno")
    static let cieloNuvole = Color("CieloNuvole")
    static let cieloPioggia = Color("CieloPioggia")
    static let cieloNeve = Color("CieloNeve")

    static let raggio: CGFloat = 24
    static let margine: CGFloat = 16
}

/// Il pulsante principale di una schermata: uno solo alla volta.
struct BottonePieno: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        AspettoBottone(configurazione: configuration, testo: Tema.suAccento, fondo: Tema.accento)
    }
}

/// Azioni secondarie.
struct BottoneTenue: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        AspettoBottone(configurazione: configuration, testo: Tema.accento, fondo: Tema.accentoTenue)
    }
}

private struct AspettoBottone: View {
    let configurazione: ButtonStyleConfiguration
    let testo: Color
    let fondo: Color
    @Environment(\.isEnabled) private var attivo

    var body: some View {
        configurazione.label
            .font(.body.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(testo)
            .background(fondo, in: Capsule())
            .contentShape(Capsule())
            .opacity(attivo ? (configurazione.isPressed ? 0.8 : 1) : 0.4)
            .scaleEffect(configurazione.isPressed ? 0.98 : 1)
            .animation(.snappy(duration: 0.15), value: configurazione.isPressed)
    }
}
