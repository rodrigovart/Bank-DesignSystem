import SwiftUI
import XCTest
@testable import BankDesignSystem

@MainActor
final class BankChipPickerTests: XCTestCase {
    func testChipsAreTallEnoughToTouch() {
        XCTAssertGreaterThanOrEqual(height(["Todos", "Banco Azul"], .xSmall), 44)
    }

    /// O que não cabe na largura fica para o lado, e nunca em outra linha.
    func testManyOptionsStayInOneRow() {
        let many = (1...12).map { "Cooperativa número \($0)" }
        for size in [DynamicTypeSize.large, .accessibility5] {
            XCTAssertEqual(height(many, size), height(["Todos"], size), accuracy: 0.5, "\(size)")
        }
    }

    private func height(_ names: [String], _ size: DynamicTypeSize) -> CGFloat {
        let picker = BankChipPicker("Banco", selection: .constant(names[0]), options: names.map { BankPickerOption($0, $0) })
            .environment(\.dynamicTypeSize, size)
        return UIHostingController(rootView: picker).sizeThatFits(in: CGSize(width: 320, height: 1000)).height
    }
}
