//
//  TestSubview.swift
//  TrueMasonryStack
//
//  Created by Wit Owczarek on 29/11/2024.
//

import SwiftUI
@testable import TrueMasonryStack

final class TestSubview: TrueMasonryStack.Subview {
  let size: CGSize
  private(set) var placement: CGRect?

  init(size: CGSize) {
    self.size = size
  }

  func sizeThatFits(_: ProposedViewSize) -> CGSize {
    size
  }

  func place(at position: CGPoint, anchor _: UnitPoint, proposal _: ProposedViewSize) {
    placement = CGRect(origin: position, size: size)
  }
}

extension [TestSubview]: TrueMasonryStack.Subviews {}
