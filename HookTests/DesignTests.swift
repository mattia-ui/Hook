import SwiftUI
import Testing
import UIKit
@testable import Hook

@MainActor
struct DesignTests {
    @Test(arguments: Categoria.allCases)
    func ogniCategoriaHaUnaSagoma(categoria: Categoria) {
        let area = CGRect(x: 0, y: 0, width: 100, height: 100)
        let contorno = SagomaCapo(categoria: categoria).path(in: area).boundingRect
        #expect(contorno.width > 60)
        #expect(area.contains(contorno))
    }

    @Test func laSagomaRestaCentrataEInProporzione() {
        let limiti = SagomaCapo(categoria: .top).path(in: CGRect(x: 0, y: 0, width: 300, height: 100)).boundingRect
        #expect(abs(limiti.midX - 150) < 1)
        #expect(limiti.width <= 100)
    }

    @Test(arguments: [
        [Categoria.top], [.scarpe], [.top, .pantaloni], [.top, .capispalla, .pantaloni, .scarpe, .borse],
        [.vestiti, .scarpe, .accessori], [.top, .top, .gonne, .pantaloni, .scarpe, .scarpe, .borse], [],
    ])
    func iCapiNonSiSovrappongono(categorie: [Categoria]) {
        let riquadri = Disposizione.riquadri(per: categorie)
        #expect(riquadri.count == categorie.count)
        let limite = CGRect(x: -0.001, y: -0.001, width: 1.002, height: 1.002)
        for (indice, riquadro) in riquadri.enumerated() {
            #expect(riquadro.width > 0)
            #expect(riquadro.height > 0)
            #expect(limite.contains(riquadro))
            for altro in riquadri.dropFirst(indice + 1) {
                // Un margine minimo assorbe gli arrotondamenti sui bordi in comune.
                #expect(!riquadro.insetBy(dx: 0.001, dy: 0.001).intersects(altro.insetBy(dx: 0.001, dy: 0.001)))
            }
        }
    }

    @Test(arguments: ["Sfondo", "Superficie", "Riquadro", "Inchiostro", "Tenue", "AccentColor", "AccentoTenue",
                      "SuAccento", "Pesca", "CieloSereno", "CieloNuvole", "CieloPioggia", "CieloNeve"])
    func iColoriEsistono(nome: String) {
        #expect(UIColor(named: nome) != nil)
    }

    @Test func ilFilePrivacyENellApp() {
        #expect(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy") != nil)
    }

    @Test(arguments: [(0, Meteo.Cielo.sereno), (3, .nuvole), (61, .pioggia), (73, .neve), (95, .pioggia)])
    func ilCieloSegueIlCodiceMeteo(codice: Int, atteso: Meteo.Cielo) {
        let meteo = Meteo(temperatura: 10, minima: 5, massima: 15, probabilitaPioggia: 0, codice: codice)
        #expect(meteo.cielo == atteso)
    }
}
