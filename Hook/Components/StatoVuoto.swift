import SwiftUI

/// Schermata senza contenuti: due sagome, una frase e al massimo un'azione.
struct StatoVuoto: View {
    let titolo: String
    let testo: String
    var azione: String?
    var esegui: () -> Void = {}

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: -10) {
                CapoDisegnato(categoria: .top, colore: Tema.pesca)
                    .frame(width: 120, height: 120)
                CapoDisegnato(categoria: .pantaloni, colore: Tema.accento)
                    .frame(width: 120, height: 120)
            }
            .padding(.bottom, 12)
            Text(titolo)
                .font(.title2.weight(.semibold))
            Text(testo)
                .foregroundStyle(Tema.tenue)
            if let azione {
                Button(azione, action: esegui)
                    .buttonStyle(BottonePieno())
                    .padding(.top, 12)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: 320)
        .padding(Tema.margine)
    }
}
