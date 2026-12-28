import XCTest

/// TEMPORÁRIO: mede em que condição a auditoria da página "Avisos" falha. Sai antes da revisão.
/// As variantes se alternam para que uma máquina lenta pese igual em todas.
final class InvestigationUITests: UITestCase {
    func testNoticesAuditByVariant() throws {
        continueAfterFailure = true
        let variants = ["controle", "espera", "sem-loader", "loader-escondido", "sem-marcas"]
        let arguments = app.launchArguments
        var failures: [String: Int] = [:]

        for round in 1...10 {
            for variant in variants {
                app.terminate()
                app.launchArguments = arguments + ["-variant", variant]
                app.launch()
                openPage("Avisos")
                if variant == "espera" { Thread.sleep(forTimeInterval: 3) }

                let start = Date()
                var issues: [String] = []
                try app.performAccessibilityAudit(for: .all.subtracting([.dynamicType, .contrast])) { issue in
                    let time = String(format: "%.1f", Date().timeIntervalSince(start))
                    issues.append("\(issue.compactDescription) [\(issue.element?.label ?? "?")] aos \(time)s")
                    return true
                }
                if !issues.isEmpty { failures[variant, default: 0] += 1 }
                let total = String(format: "%.1f", Date().timeIntervalSince(start))
                print("INVESTIGA rodada \(round) \(variant) \(total)s: \(issues.isEmpty ? "ok" : issues.joined(separator: " | "))")
            }
        }
        for variant in variants { print("INVESTIGA total \(variant): \(failures[variant, default: 0]) de 10 com falha") }
    }
}
