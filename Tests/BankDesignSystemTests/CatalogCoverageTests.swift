import XCTest

/// Acessibilidade é obrigação do pacote. O que garante isso é a auditoria do sistema em cada página do catálogo,
/// então nenhum componente pode ficar fora do catálogo, e nenhuma página, fora da auditoria.
final class CatalogCoverageTests: XCTestCase {
    private let root = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    func testEveryComponentIsInTheCatalog() throws {
        let catalog = try contents(of: "Example/Catalog")
        let names = try contents(of: "Sources/BankDesignSystem/Components").matches(of: /public struct (Bank\w+)(?:<.*>)?: View/)
            .map { String($0.output.1) }
        XCTAssertGreaterThan(names.count, 40)
        for name in names {
            XCTAssertTrue(catalog.contains("\(name)(") || catalog.contains("\(name) {"), "\(name) não está no catálogo")
        }
    }

    func testEveryPageIsAudited() throws {
        let pages = try contents(of: "Example/Catalog").matches(of: /case \w+ = "(.+)"/).map { String($0.output.1) }
        let tests = try contents(of: "Example/CatalogUITests")
        XCTAssertGreaterThan(pages.count, 10)
        for page in pages {
            XCTAssertTrue(tests.contains("audit(\"\(page)\")"), "A página \(page) não passa pela auditoria")
        }
    }

    private func contents(of folder: String) throws -> String {
        try FileManager.default
            .contentsOfDirectory(at: root.appending(path: folder), includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" }
            .map { try String(contentsOf: $0, encoding: .utf8) }
            .joined(separator: "\n")
    }
}
