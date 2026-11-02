nonisolated enum PaginationBoundary {
    static func isBoundaryVisible<Item: Identifiable>(
        items: [Item],
        visibleIDs: Set<Item.ID>,
        edge: PaginationEdge
    ) -> Bool {
        let boundary: Item?

        switch edge {
        case .start:
            boundary = items.first
        case .end:
            boundary = items.last
        }

        guard let boundary else { return false }

        return visibleIDs.contains(boundary.id)
    }
}
