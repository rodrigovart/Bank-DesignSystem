import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankBrandTests: XCTestCase {
    func testRecognizesTheNamesThatComeFromTheConnection() {
        let names: [(String, BankBrand)] = [
            ("Itaú", .itau), ("ITAÚ UNIBANCO", .itau), ("Nubank", .nubank), ("C6 Bank", .c6), ("Mercado Pago", .mercadoPago),
            ("Banco Inter", .inter), ("Banco do Brasil", .bancoDoBrasil), ("Caixa Econômica Federal", .caixa),
            ("Santander Empresas", .santander), ("XP Investimentos", .xp), ("BTG Pactual", .btg),
        ]
        for (name, brand) in names { XCTAssertEqual(BankBrand(name: name), brand, name) }
    }

    /// Uma cor errada engana mais do que as iniciais.
    func testDoesNotGuess() {
        for name in ["", "Banco Horizonte", "Intermedium", "Mercado", "Banco do Nordeste", "Brasil"] {
            XCTAssertNil(BankBrand(name: name), name)
        }
    }

    func testTheTextIsReadableOnEveryBrand() {
        let environment = EnvironmentValues()
        for brand in BankBrand.allCases {
            let ink = luminance(brand.cardInk.resolve(in: environment))
            for color in brand.cardColors {
                let background = luminance(color.resolve(in: environment))
                XCTAssertGreaterThanOrEqual((max(ink, background) + 0.05) / (min(ink, background) + 0.05), 4.5, brand.rawValue)
            }
        }
    }

    /// Verde, vermelho e cinza não se leem sobre a cor de um banco.
    func testARowUsesOnlyTheColorOfTheCard() throws {
        for brand in [BankBrand.nubank, .c6] {
            let colored = BankListRow(
                "Conta", subtitle: "Aviso", subtitleColor: .danger, badge: nil, value: "R$ 1,00", valueColor: .income,
                showsDisclosure: true
            )
            let plain = BankListRow(
                "Conta", subtitle: "Aviso", subtitleColor: brand.cardInk, badge: nil, value: "R$ 1,00",
                valueColor: brand.cardInk, showsDisclosure: true
            )
            XCTAssertEqual(try png(colored, brand), try png(plain, brand), brand.rawValue)
        }
    }

    /// O verde do app some sobre o azul-escuro de um banco que o pacote não conhece.
    func testAnIconUsesTheColorOfTheCard() throws {
        for isAlert in [false, true] {
            let badge = BankIconBadge(.bank, isAlert: isAlert)
            XCTAssertEqual(
                try png(badge.themePalette(.green), .nubank), try png(badge.themePalette(.orange), .nubank), "\(isAlert)"
            )
        }
    }

    /// O círculo na cor do banco sumiria sobre o cartão da mesma cor.
    func testTheInitialsStandOutOnTheCardOfTheBank() throws {
        for brand in [BankBrand.nubank, .c6] {
            let badge = BankMonogramBadge("Nu", color: brand.cardColors[0])
            let expected = BankMonogramBadge("Nu", color: brand.cardInk)
            XCTAssertEqual(try png(badge, brand), try png(expected, brand), brand.rawValue)
            XCTAssertNotEqual(try png(badge, brand), try png(Color.clear.frame(width: 1, height: 1), brand), brand.rawValue)
        }
    }

    func testEveryDeclaredLogoIsInThePackage() {
        for brand in BankBrand.allCases {
            XCTAssertEqual(brand.logo != nil, UIImage(named: brand.rawValue, in: .module, with: nil) != nil, brand.rawValue)
        }
    }

    func testTheBadgeHasTheSameSizeAsTheOthers() throws {
        for size in [DynamicTypeSize.large, .accessibility5] {
            let icon = ImageRenderer(content: BankIconBadge(.tag).environment(\.dynamicTypeSize, size)).uiImage
            for brand in [BankBrand.itau, .bradesco] {
                let badge = BankBrandBadge(brand, initials: "Ab").environment(\.dynamicTypeSize, size)
                XCTAssertEqual(try XCTUnwrap(ImageRenderer(content: badge).uiImage).size, try XCTUnwrap(icon).size, "\(brand) \(size)")
            }
        }
    }

    private func png(_ view: some View, _ brand: BankBrand) throws -> Data {
        try XCTUnwrap(ImageRenderer(content: view.frame(width: 300).brandCard(brand)).uiImage?.pngData())
    }

    private func luminance(_ color: Color.Resolved) -> Float {
        0.2126 * color.linearRed + 0.7152 * color.linearGreen + 0.0722 * color.linearBlue
    }
}
