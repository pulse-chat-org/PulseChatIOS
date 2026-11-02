import UIKit

@MainActor
final class InfiniteListCollectionLayout: UICollectionViewCompositionalLayout {
    private final class Metrics {
        var insets: NSDirectionalEdgeInsets = .zero
        var spacing: CGFloat = .zero
    }

    private let metrics: Metrics
    var resolveViewportOffset: (() -> CGPoint?)?
    var pinnedEdge: PaginationEdge?

    init() {
        let metrics = Metrics()
        self.metrics = metrics
        var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
        configuration.showsSeparators = false
        configuration.backgroundColor = .clear
        super.init(sectionProvider: { _, environment in
            let section = NSCollectionLayoutSection.list(
                using: configuration,
                layoutEnvironment: environment
            )
            section.contentInsets = metrics.insets
            section.interGroupSpacing = metrics.spacing
            return section
        })
    }

    required init?(coder: NSCoder) { return nil }

    func updateMetrics(insets: NSDirectionalEdgeInsets, spacing: CGFloat) {
        guard metrics.insets != insets || metrics.spacing != spacing else { return }
        metrics.insets = insets
        metrics.spacing = spacing
        invalidateLayout()
    }

    override func targetContentOffset(
        forProposedContentOffset proposedContentOffset: CGPoint
    ) -> CGPoint {
        if let offset = resolveViewportOffset?() { return offset }
        guard let collectionView, let pinnedEdge else {
            return super.targetContentOffset(
                forProposedContentOffset: proposedContentOffset
            )
        }
        let inset = collectionView.adjustedContentInset
        let top = -inset.top
        let bottom = max(
            top,
            collectionViewContentSize.height
                - collectionView.bounds.height + inset.bottom
        )
        return CGPoint(
            x: proposedContentOffset.x,
            y: pinnedEdge == .start ? top : bottom
        )
    }

    // Preserve the reading position when a measured row above it changes height.
    override func invalidationContext(
        forPreferredLayoutAttributes preferredAttributes: UICollectionViewLayoutAttributes,
        withOriginalAttributes originalAttributes: UICollectionViewLayoutAttributes
    ) -> UICollectionViewLayoutInvalidationContext {
        let context = super.invalidationContext(
            forPreferredLayoutAttributes: preferredAttributes,
            withOriginalAttributes: originalAttributes
        )
        guard let collectionView else { return context }
        let inset = collectionView.adjustedContentInset
        let heightChange = preferredAttributes.size.height
            - originalAttributes.size.height
        if let pinnedEdge {
            let top = -inset.top
            let bottom = max(
                top,
                collectionViewContentSize.height + heightChange
                    - collectionView.bounds.height + inset.bottom
            )
            context.contentOffsetAdjustment.y =
                (pinnedEdge == .start ? top : bottom)
                - collectionView.contentOffset.y
        } else if resolveViewportOffset == nil,
                  originalAttributes.frame.maxY
                    <= collectionView.contentOffset.y + inset.top {
            context.contentOffsetAdjustment.y = heightChange
        }
        return context
    }
}
