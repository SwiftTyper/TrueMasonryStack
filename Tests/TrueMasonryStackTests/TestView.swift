//
//  TestView.swift
//  TrueMasonryStack
//
//  Created by Wit Owczarek on 29/11/2024.
//

import Foundation
import SwiftUI
@testable import TrueMasonryStack

public class TestSubview: TrueMasonryStack.Subview {
  var placement: CGRect?
  var size: CGSize

  init(size: CGSize) {
    self.size = size
  }

  public func sizeThatFits(_: ProposedViewSize) -> CGSize {
    size
  }

  public func place(at position: CGPoint, anchor _: UnitPoint, proposal: ProposedViewSize) {
    let size = sizeThatFits(proposal)
    placement = CGRect(origin: position, size: size)
  }
}

extension [TestSubview]: TrueMasonryStack.Subviews {}
