import SwiftUI

/// Solo il capo, senza riquadro: ritaglio con ombra, foto con angoli tondi oppure sagoma disegnata.
struct ImmagineCapo: View {
    let capo: Capo

    var body: some View {
        if let dati = capo.miniatura, let immagine = UIImage(data: dati) {
            if capo.fotoOriginale != nil {
                Image(uiImage: immagine)
                    .resizable()
                    .scaledToFit()
                    .shadow(color: .black.opacity(0.14), radius: 5, y: 4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Color.clear
                    .overlay {
                        Image(uiImage: immagine)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        } else {
            CapoDisegnato(
                categoria: capo.categoria,
                colore: capo.coloreHex.flatMap { UIColor(hex: $0) }.map { Color(uiColor: $0) } ?? Tema.tenue
            )
        }
    }
}

/// Miniatura di un capo sul suo riquadro, usata in griglie e caroselli.
struct CapoThumbnail: View {
    let capo: Capo
    var cornerRadius: CGFloat = Tema.raggio

    /// Le foto con lo sfondo riempiono il riquadro; ritagli e disegni respirano.
    private var riempie: Bool {
        capo.miniatura != nil && capo.fotoOriginale == nil
    }

    var body: some View {
        Tema.riquadro
            .overlay {
                ImmagineCapo(capo: capo)
                    .padding(riempie ? 0 : cornerRadius * 0.75)
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(capo.titolo)
    }
}
