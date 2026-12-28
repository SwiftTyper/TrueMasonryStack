//
//  File.swift
//  TrueMasonryStack
//
//  Created by Wit Owczarek on 29/11/2024.
//

import Foundation
import SwiftUI

struct Row {
    static let tolerance: CGFloat = 0.01

    var items: [Item] = []
    var yOffset: CGFloat = 0

    var width: CGFloat {
        items.map(\.frame.maxX).max() ?? 0
    }

    var height: CGFloat {
        items.map(\.frame.maxY).max() ?? 0
    }

    func findAvailableSpace(
        for size: CGSize,
        horizontalSpacing: CGFloat,
        verticalSpacing: CGFloat,
        containerWidth: CGFloat
    ) -> CGRect? {
        guard !items.isEmpty else { return CGRect(origin: .zero, size: size) }

        let newX = width + horizontalSpacing
        if newX + size.width <= containerWidth + Self.tolerance {
            return CGRect(origin: .init(x: newX, y: 0), size: size)
        }

        let maxX = containerWidth - size.width + Self.tolerance
        let maxY = height - size.height + Self.tolerance
        let xPositions = ([0] + items.map { $0.frame.maxX + horizontalSpacing }).filter { $0 <= maxX }.sorted()
        let yPositions = ([0] + items.map { $0.frame.maxY + verticalSpacing }).filter { $0 <= maxY }.sorted()

        for y in yPositions {
            for x in xPositions {
                let proposedFrame = CGRect(origin: .init(x: x, y: y), size: size)
                if !overlapsItems(proposedFrame, horizontalSpacing: horizontalSpacing, verticalSpacing: verticalSpacing) {
                    return proposedFrame
                }
            }
        }
        return nil
    }

    private func overlapsItems(
        _ frame: CGRect,
        horizontalSpacing: CGFloat,
        verticalSpacing: CGFloat
    ) -> Bool {
        items.contains { item in
            frame.minX < item.frame.maxX + horizontalSpacing - Self.tolerance
                && item.frame.minX < frame.maxX + horizontalSpacing - Self.tolerance
                && frame.minY < item.frame.maxY + verticalSpacing - Self.tolerance
                && item.frame.minY < frame.maxY + verticalSpacing - Self.tolerance
        }
    }
}
