import Testing
import SwiftUI
@testable import TrueMasonryStack

@Suite("MStack Layout Tests")
struct MStackTests {
  
    func framesOverlap(_ frame1: CGRect, _ frame2: CGRect) -> Bool {
        frame1.intersects(frame2)
    }
    
    func verifyNoOverlaps(in frames: [CGRect]) -> (hasOverlap: Bool, overlappingPair: (CGRect, CGRect)?) {
        for i in 0..<frames.count {
            for j in (i + 1)..<frames.count {
                if framesOverlap(frames[i], frames[j]) {
                    return (true, (frames[i], frames[j]))
                }
            }
        }
        return (false, nil)
    }
    
    func createSubviews() -> [TestSubview] {
        var subviews: [TestSubview] = []
        for _ in 0..<100 {
            let size = CGSize(
                width: CGFloat.random(in: 50...250),
                height: CGFloat.random(in: 50...250)
            )
            subviews.append(.init(size: size))
        }
        return subviews
    }
    
    @MainActor
    @Test("Subviews shouldn't overlap")
    func testLayoutSubviewsOverlap() throws {
        for _ in 0..<100 {
            let mstack = MStack()
            let proposal = ProposedViewSize(width: 393, height: 852)
            let subviews = createSubviews()
            var cache = MStack.Cache()
            let size = mstack.sizeThatFits(proposal: proposal, subviews: subviews, cache: &cache)
            
            mstack.placeSubviews(
                in: CGRect(origin: .zero, size: size),
                proposal: proposal,
                subviews: subviews,
                cache: &cache
            )
            
            let frames = subviews.map { $0.placement ?? .zero }
            let (hasOverlap, overlappingPair) = verifyNoOverlaps(in: frames)
            #expect(!hasOverlap, "Found overlapping views: \(String(describing: overlappingPair))")
        }
    }

    func layout(_ sizes: [CGSize], width: CGFloat?, spacing: CGFloat) -> (size: CGSize, frames: [CGRect]) {
        let mstack = MStack(horizontalSpacing: spacing, verticalSpacing: spacing)
        let proposal = ProposedViewSize(width: width, height: nil)
        let subviews = sizes.map { TestSubview(size: $0) }
        var cache = MStack.Cache()
        let size = mstack.sizeThatFits(proposal: proposal, subviews: subviews, cache: &cache)
        mstack.placeSubviews(
            in: CGRect(origin: .zero, size: size),
            proposal: proposal,
            subviews: subviews,
            cache: &cache
        )
        return (size, subviews.map { $0.placement ?? .null })
    }

    @Test("Subviews keep the full spacing and stay in bounds")
    func testSpacing() {
        for _ in 0..<100 {
            let (size, frames) = layout(createSubviews().map(\.size), width: 400, spacing: 20)
            // Slightly less than the spacing, to allow for floating point error.
            let expanded = frames.map { $0.insetBy(dx: -9.9, dy: -9.9) }
            #expect(!verifyNoOverlaps(in: expanded).hasOverlap)
            #expect(frames.allSatisfy { $0.maxX <= size.width + 0.1 && $0.maxY <= size.height + 0.1 })
        }
    }

    @Test("Small items fill the gap next to a large one", arguments: [353, 704, 780, 794, 984.3])
    func testFillsGapNextToLargeItem(width: CGFloat) {
        let spacing: CGFloat = 22
        let cell = (width - 3 * spacing) / 4
        let small = CGSize(width: cell, height: cell)
        let large = CGSize(width: 2 * cell + spacing, height: 2 * cell + spacing)
        let (size, frames) = layout([large, small, small, small, small], width: width, spacing: spacing)

        #expect(abs(size.height - large.height) < 0.1)
        #expect(!verifyNoOverlaps(in: frames.map { $0.insetBy(dx: 0.1, dy: 0.1) }).hasOverlap)
    }

    @Test("Without a proposed width the content determines the size")
    func testUnspecifiedWidth() {
        let item = CGSize(width: 50, height: 40)
        let (size, frames) = layout([item, item], width: nil, spacing: 10)
        #expect(size == CGSize(width: 110, height: 40))
        #expect(frames.map(\.minX) == [0, 60])
    }
}
