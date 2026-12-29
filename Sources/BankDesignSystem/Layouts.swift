import SwiftUI

/// Põe as views lado a lado e passa para a linha de baixo a que não couber.
struct WrappingLayout: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, within: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, frame) in zip(subviews, arrange(subviews, within: bounds.width).frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func arrange(_ subviews: Subviews, within width: CGFloat) -> (frames: [CGRect], size: CGSize) {
        var frames: [CGRect] = []
        var origin = CGPoint.zero
        var lineHeight: CGFloat = 0
        var size = CGSize.zero
        for subview in subviews {
            // O nome que não cabe sozinho em uma linha recebe a largura toda e quebra dentro do botão.
            let item = subview.sizeThatFits(ProposedViewSize(width: width.isFinite ? width : nil, height: nil))
            if origin.x > 0, origin.x + item.width > width {
                origin = CGPoint(x: 0, y: origin.y + lineHeight + spacing)
                lineHeight = 0
            }
            frames.append(CGRect(origin: origin, size: item))
            size.width = max(size.width, origin.x + item.width)
            lineHeight = max(lineHeight, item.height)
            size.height = origin.y + lineHeight
            origin.x += item.width + spacing
        }
        return (frames, size)
    }
}

/// Divide a largura em partes iguais. A largura ideal conta o nome mais longo em todas elas:
/// é o que faz o `ViewThatFits` desistir da fila antes de cortar esse nome.
struct EqualWidthRow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal = subviews.map { $0.sizeThatFits(.unspecified) }
        let gaps = spacing * CGFloat(max(subviews.count - 1, 0))
        let widest = ideal.map(\.width).max() ?? 0
        let width = proposal.width ?? widest * CGFloat(subviews.count) + gaps
        return CGSize(width: width, height: ideal.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let gaps = spacing * CGFloat(subviews.count - 1)
        let size = CGSize(width: (bounds.width - gaps) / CGFloat(subviews.count), height: bounds.height)
        for (index, subview) in subviews.enumerated() {
            let x = bounds.minX + CGFloat(index) * (size.width + spacing)
            subview.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(size))
        }
    }
}

/// Dois itens lado a lado ou, quando não cabem, um embaixo do outro. O segundo ocupa o que sobra da largura.
/// Ao contrário do `ViewThatFits`, as views são as mesmas nos dois casos: mudar a letra não as recria.
struct SideBySideOrStacked: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let frames = arrange(subviews, within: proposal.width)
        return CGSize(width: frames.map(\.maxX).max() ?? 0, height: frames.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, frame) in zip(subviews, arrange(subviews, within: bounds.width)) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func arrange(_ subviews: Subviews, within width: CGFloat?) -> [CGRect] {
        guard subviews.count == 2 else { return [] }
        let first = subviews[0].sizeThatFits(.unspecified)
        let ideal = subviews[1].sizeThatFits(.unspecified)
        let width = width ?? first.width + spacing + ideal.width
        let rest = width - first.width - spacing
        if ideal.width <= rest {
            let second = subviews[1].sizeThatFits(ProposedViewSize(width: rest, height: nil))
            let height = max(first.height, second.height)
            return [
                CGRect(origin: CGPoint(x: 0, y: (height - first.height) / 2), size: first),
                CGRect(origin: CGPoint(x: first.width + spacing, y: (height - second.height) / 2), size: second)
            ]
        }
        let second = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil))
        return [
            CGRect(origin: CGPoint(x: (width - first.width) / 2, y: 0), size: first),
            CGRect(origin: CGPoint(x: 0, y: first.height + spacing), size: second)
        ]
    }
}
