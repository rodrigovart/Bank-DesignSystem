import SwiftUI

/// Resultado de uma ação: deu certo ou não.
public enum BankOutcome: Hashable, Sendable {
    case success, failure

    var icon: BankIcon {
        switch self {
        case .success: .success
        case .failure: .error
        }
    }

    var color: Color {
        switch self {
        case .success: .income
        case .failure: .danger
        }
    }

    var feedback: SensoryFeedback {
        switch self {
        case .success: .success
        case .failure: .error
        }
    }
}
