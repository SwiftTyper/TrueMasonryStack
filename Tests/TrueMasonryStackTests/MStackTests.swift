import SwiftUI
import Testing
@testable import TrueMasonryStack

@Suite("MStack Layout Tests")
struct MStackTests {
  @Test("Subviews shouldn't overlap")
  func subviewsDoNotOverlap() throws {
    for _ in 0 ..< 100 {
      let (_, frames) = try layout(randomSizes(), in: MStack(), width: 393)
      expectNoOverlaps(in: frames)
    }
  }

  @Test("Subviews keep the full spacing and stay in bounds")
  func spacingAndBounds() throws {
    for _ in 0 ..< 100 {
      let (size, frames) = try layout(randomSizes(), spacing: 20, width: 400)
      // Slightly less than half the spacing, to allow for floating point error.
      expectNoOverlaps(in: frames.map { $0.insetBy(dx: -9.9, dy: -9.9) })
      #expect(frames.allSatisfy { $0.maxX <= size.width + 0.1 && $0.maxY <= size.height + 0.1 })
    }
  }

  @Test("Small items fill the gap next to a large one", arguments: [353, 704, 780, 794, 984.3])
  func smallItemsFillGap(width: CGFloat) throws {
    let spacing: CGFloat = 22
    let cell = (width - 3 * spacing) / 4
    let small = CGSize(width: cell, height: cell)
    let large = CGSize(width: 2 * cell + spacing, height: 2 * cell + spacing)
    let (size, frames) = try layout([large, small, small, small, small], spacing: spacing, width: width)

    #expect(abs(size.height - large.height) < 0.1)
    expectNoOverlaps(in: frames.map { $0.insetBy(dx: 0.1, dy: 0.1) })
  }

  @Test("Without a proposed width the content determines the size")
  func unspecifiedWidth() throws {
    let item = CGSize(width: 50, height: 40)
    let (size, frames) = try layout([item, item], spacing: 10, width: nil)
    #expect(size == CGSize(width: 110, height: 40))
    #expect(frames.map(\.minX) == [0, 60])
  }
}

private func randomSizes() -> [CGSize] {
  (0 ..< 100).map { _ in
    CGSize(width: .random(in: 50 ... 250), height: .random(in: 50 ... 250))
  }
}

private func layout(
  _ sizes: [CGSize],
  spacing: CGFloat,
  width: CGFloat?
) throws -> (size: CGSize, frames: [CGRect]) {
  try layout(sizes, in: MStack(horizontalSpacing: spacing, verticalSpacing: spacing), width: width)
}

private func layout(
  _ sizes: [CGSize],
  in mstack: MStack,
  width: CGFloat?
) throws -> (size: CGSize, frames: [CGRect]) {
  let proposal = ProposedViewSize(width: width, height: nil)
  let subviews = sizes.map(TestSubview.init)
  var cache = MStack.Cache()
  let size = mstack.computeSize(proposal: proposal, subviews: subviews, cache: &cache)
  mstack.place(subviews, in: CGRect(origin: .zero, size: size), proposal: proposal, cache: &cache)
  return try (size, subviews.map { try #require($0.placement) })
}

private func expectNoOverlaps(in frames: [CGRect], sourceLocation: SourceLocation = #_sourceLocation) {
  for (index, frame) in frames.enumerated() {
    if let other = frames[(index + 1)...].first(where: frame.intersects) {
      Issue.record("Found overlapping views: \(frame) and \(other)", sourceLocation: sourceLocation)
      return
    }
  }
}
