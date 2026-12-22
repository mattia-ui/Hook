import SwiftUI
import SwiftData

/// Decide dove mettere ogni capo in un outfit: sopra a sinistra, sotto a destra,
/// scarpe, borse e accessori in una riga in basso. Coordinate da 0 a 1.
enum Disposizione {
    static func riquadri(per categorie: [Categoria]) -> [CGRect] {
        func indici(_ gruppo: Set<Categoria>) -> [Int] {
            categorie.indices.filter { gruppo.contains(categorie[$0]) }
        }
        let sopra = indici([.top, .capispalla, .vestiti])
        let sotto = indici([.pantaloni, .gonne])
        let piccoli = indici([.scarpe, .borse, .accessori])

        var risultato = [CGRect](repeating: .zero, count: categorie.count)
        let altezzaGrandi: CGFloat = piccoli.isEmpty ? 1 : (sopra.isEmpty && sotto.isEmpty ? 0 : 0.7)

        func colonna(_ elementi: [Int], x: CGFloat, larghezza: CGFloat) {
            let altezza = altezzaGrandi / CGFloat(max(elementi.count, 1))
            for (posizione, indice) in elementi.enumerated() {
                risultato[indice] = CGRect(x: x, y: CGFloat(posizione) * altezza, width: larghezza, height: altezza)
            }
        }
        func riga(_ elementi: [Int], y: CGFloat, altezza: CGFloat) {
            let larghezza = 1 / CGFloat(max(elementi.count, 1))
            for (posizione, indice) in elementi.enumerated() {
                risultato[indice] = CGRect(x: CGFloat(posizione) * larghezza, y: y, width: larghezza, height: altezza)
            }
        }

        if !sopra.isEmpty && !sotto.isEmpty {
            colonna(sopra, x: 0, larghezza: 0.5)
            colonna(sotto, x: 0.5, larghezza: 0.5)
        } else {
            riga(sopra + sotto, y: 0, altezza: altezzaGrandi)
        }
        riga(piccoli, y: altezzaGrandi, altezza: 1 - altezzaGrandi)
        return risultato
    }
}

/// I capi di un outfit appoggiati insieme, come su un tavolo.
struct ComposizioneOutfit: View {
    let capi: [Capo]
    var raggio: CGFloat = Tema.raggio

    private struct Posto: Identifiable {
        let id: PersistentIdentifier
        let capo: Capo
        let riquadro: CGRect
    }

    private var posti: [Posto] {
        let riquadri = Disposizione.riquadri(per: capi.map { $0.categoria })
        return zip(capi, riquadri).map { capo, riquadro in
            Posto(id: capo.persistentModelID, capo: capo, riquadro: riquadro)
        }
    }

    var body: some View {
        GeometryReader { spazio in
            let bordo = min(spazio.size.width, spazio.size.height) * 0.06
            let larghezza = max(0, spazio.size.width - bordo * 2)
            let altezza = max(0, spazio.size.height - bordo * 2)
            ZStack(alignment: .topLeading) {
                ForEach(posti) { posto in
                    ImmagineCapo(capo: posto.capo)
                        .padding(bordo * 0.3)
                        .frame(width: larghezza * posto.riquadro.width, height: altezza * posto.riquadro.height)
                        .offset(x: bordo + larghezza * posto.riquadro.minX, y: bordo + altezza * posto.riquadro.minY)
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
            }
        }
        .background(Tema.riquadro)
        .clipShape(RoundedRectangle(cornerRadius: raggio, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(capi.map { $0.titolo }.joined(separator: ", "))
    }
}
