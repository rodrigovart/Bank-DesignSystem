import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankAdaptiveRowTests: XCTestCase {
    func testItemsStackOnlyWhenTheyDoNotFit() {
        XCTAssertLessThan(height(.large), 70)
        XCTAssertGreaterThan(height(.accessibility5), 150)
    }

    private func height(_ size: DynamicTypeSize) -> CGFloat {
        let row = BankAdaptiveRow {
            Button("Está certo") {}.buttonStyle(.primary)
            Button("Outra categoria") {}.buttonStyle(.secondary)
        }
        .environment(\.dynamicTypeSize, size)
        return UIHostingController(rootView: row).sizeThatFits(in: CGSize(width: 360, height: 1000)).height
    }
}
