import XCTest

/// TEMPORÁRIO: mede em que condição a auditoria da página "Avisos" falha. Sai antes da revisão.
/// As variantes se alternam para que uma máquina lenta pese igual em todas.
final class InvestigationUITests: UITestCase {
    func testNoticesAuditByVariant() throws {
        continueAfterFailure = true
        let variants = ["controle", "parado", "indicador"]
        let arguments = app.launchArguments
        var failures: [String: Int] = [:]

        for round in 1...35 {
            for variant in variants {
                app.terminate()
                app.launchArguments = arguments + ["-variant", variant]
                app.launch()
                openPage("Avisos")

                var issues: [String] = []
                try app.performAccessibilityAudit(for: .all.subtracting([.dynamicType, .contrast])) { issue in
                    let element = issue.element
                    let type = element.map { String($0.elementType.rawValue) } ?? "?"
                    let frame = element.map { "\($0.frame)" } ?? "?"
                    issues.append("\(issue.compactDescription) [\(element?.label ?? "?")] tipo \(type) \(frame)")
                    return true
                }
                if !issues.isEmpty { failures[variant, default: 0] += 1 }
                print("INVESTIGA rodada \(round) \(variant): \(issues.isEmpty ? "ok" : issues.joined(separator: " | "))")
            }
        }
        for variant in variants { print("INVESTIGA total \(variant): \(failures[variant, default: 0]) de 35 com falha") }
    }
}
