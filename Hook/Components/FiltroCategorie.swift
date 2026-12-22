import SwiftUI

/// Riga di chip per filtrare per categoria, con il numero di capi. `nil` significa "Tutti".
/// Mostra solo le categorie che contengono qualcosa.
struct FiltroCategorie: View {
    @Binding var selezione: Categoria?
    let capi: [Capo]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(titolo: "Tutti", numero: capi.count, attivo: selezione == nil) { selezione = nil }
                ForEach(Categoria.allCases) { categoria in
                    let numero = capi.filter { $0.categoria == categoria }.count
                    if numero > 0 || selezione == categoria {
                        chip(titolo: categoria.nome, numero: numero, attivo: selezione == categoria) {
                            selezione = selezione == categoria ? nil : categoria
                        }
                    }
                }
            }
            .padding(.horizontal, Tema.margine)
        }
    }

    private func chip(titolo: String, numero: Int, attivo: Bool, azione: @escaping () -> Void) -> some View {
        Button(action: azione) {
            HStack(spacing: 6) {
                Text(titolo).fontWeight(.medium)
                Text("\(numero)").opacity(0.6).monospacedDigit()
            }
            .font(.subheadline)
            .padding(.horizontal, 15)
            .frame(minHeight: 38)
            .background(attivo ? Tema.inchiostro : Tema.riquadro, in: Capsule())
            .foregroundStyle(attivo ? Tema.sfondo : Tema.inchiostro)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(titolo), \(numero)")
        .accessibilityAddTraits(attivo ? .isSelected : [])
    }
}

/// Griglia per scegliere la categoria di un capo.
struct SceltaCategoria: View {
    @Binding var selezione: Categoria

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 8)], spacing: 8) {
            ForEach(Categoria.allCases) { categoria in
                let attiva = categoria == selezione
                Button {
                    selezione = categoria
                } label: {
                    VStack(spacing: 6) {
                        IconaCategoria(categoria: categoria, dimensione: 30)
                        Text(categoria.nome)
                            .font(.caption)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity, minHeight: 74)
                    .background(
                        attiva ? Tema.accentoTenue : Color.clear,
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
                    .foregroundStyle(attiva ? Tema.accento : Tema.tenue)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(attiva ? .isSelected : [])
            }
        }
    }
}
