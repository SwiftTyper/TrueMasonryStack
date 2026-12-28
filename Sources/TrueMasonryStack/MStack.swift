// The Swift Programming Language
// https://docs.swift.org/swift-book
//
//  MStack.swift
//  Wigion
//
//  Created by Wit Owczarek on 22/10/2024.
//

import SwiftUI

public struct MStack: Layout {
    public init(horizontalSpacing: CGFloat = 8, verticalSpacing: CGFloat = 8) {
        self.horizontalSpacing = horizontalSpacing
        self.verticalSpacing = verticalSpacing
    }
    
    let horizontalSpacing: CGFloat
    let verticalSpacing: CGFloat
    
    public func makeCache(subviews: some Subviews) -> Cache {
        Cache()
    }
    
    public func sizeThatFits(proposal: ProposedViewSize, subviews: some Subviews, cache: inout Cache) -> CGSize {
        let containerWidth = proposal.width ?? .infinity
        calculateLayout(in: containerWidth, proposal: proposal, subviews: subviews, cache: &cache)

        let contentWidth = cache.rows.map(\.width).max() ?? 0
        let height = cache.rows.last.map { $0.yOffset + $0.height } ?? 0

        return CGSize(width: containerWidth.isFinite ? containerWidth : contentWidth, height: height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: some Subviews, cache: inout Cache) {
        calculateLayout(in: bounds.width, proposal: proposal, subviews: subviews, cache: &cache)

        for row in cache.rows {
            for item in row.items {
                let adjustedFrame = item.frame.offsetBy(dx: bounds.minX, dy: bounds.minY + row.yOffset)
                subviews[item.index].place(
                    at: adjustedFrame.origin,
                    anchor: .topLeading,
                    proposal: ProposedViewSize(item.frame.size)
                )
            }
        }
    }
    
    func calculateLayout(
        in containerWidth: CGFloat,
        proposal: ProposedViewSize,
        subviews: some Subviews,
        cache: inout Cache
    ) {
        cache = Cache()
        let sizes = subviews.map { $0.sizeThatFits(proposal) }
        
        for index in subviews.indices {
            let size = sizes[index]
            var itemPlaced = false
            
            for rowIndex in 0..<cache.rows.count {
                if let availableSpace = cache.rows[rowIndex].findAvailableSpace(
                    for: size,
                    horizontalSpacing: horizontalSpacing,
                    verticalSpacing: verticalSpacing,
                    containerWidth: containerWidth
                ) {
                    cache.rows[rowIndex].items.append(.init(index: index, frame: availableSpace))
                    itemPlaced = true
                    break
                }
            }
            
            if !itemPlaced {
                let itemFrame = CGRect(origin: .zero, size: size)
                cache.rows.append(Row(items: [.init(index: index, frame: itemFrame)]))
            }
        }
        
        var y: CGFloat = 0
        for index in 0..<cache.rows.count {
            cache.rows[index].yOffset = y
            y += cache.rows[index].height + verticalSpacing
        }
    }
}

extension MStack {
    public struct Cache {
        var rows: [Row] = []
    }
}
