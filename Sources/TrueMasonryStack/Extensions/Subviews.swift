//
//  Subviews.swift
//  TrueMasonryStack
//
//  Created by Wit Owczarek on 29/11/2024.
//

import Foundation
import SwiftUI

protocol Subviews: RandomAccessCollection where Element: Subview, Index == Int {}

protocol Subview {
  func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize
  func place(at position: CGPoint, anchor: UnitPoint, proposal: ProposedViewSize)
}

extension LayoutSubviews: Subviews {}
extension LayoutSubview: Subview {}
