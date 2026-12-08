/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */

@testable import QuickLayoutBridgeTestUsage
import UIKit
// The view must be in a shown window for its layer to have a presentation layer, and the Swift Testing host process crashes when a test shows a window.
// ast-grep-ignore: swift-testing/swift/no-new-xctest
import XCTest

@MainActor
final class BodyAppearanceTests: XCTestCase {

  /// A view that appears during an animated layout pass fades in, and the fade ends and leaves the layer, so the alpha set after it appeared shows.
  func testViewAppearingInAnAnimatedPass_showsItsLaterAlphaOnceTheFadeEnds() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let view = AppearanceTestView(frame: window.bounds)
    window.addSubview(view)
    window.isHidden = false
    defer { window.isHidden = true }
    view.layoutIfNeeded()
    // Moving to a window turns appearance animations off until the next main-queue turn.
    RunLoop.main.run(until: Date().addingTimeInterval(0.05))

    view.child.alpha = 0.4
    view.showsChild = true
    UIView.animate(withDuration: 0.1) {
      view.layoutIfNeeded()
    }
    let fadedIn = view.child.layer.animationKeys()?.isEmpty == false
    view.child.alpha = 1
    let fadeEnded = Self.waitUntilAnimationsEnd(on: view.child, timeout: 2)

    XCTAssertTrue(fadedIn)
    XCTAssertTrue(fadeEnded)
    XCTAssertEqual(view.child.superview, view)
    XCTAssertEqual(view.child.layer.presentation()?.opacity ?? 0, 1, accuracy: 0.01)
  }

  /// Runs the main run loop until `view`'s layer has no animations left, or `timeout` seconds pass. Returns whether the animations ended.
  private static func waitUntilAnimationsEnd(on view: UIView, timeout: TimeInterval) -> Bool {
    let deadline = Date().addingTimeInterval(timeout)
    while view.layer.animationKeys()?.isEmpty == false {
      guard Date() < deadline else { return false }
      RunLoop.main.run(until: Date().addingTimeInterval(0.02))
      // Core Animation drops a finished animation from the layer lazily, the next time something touches the layer's animations, and this loop reads nothing that does. Removing a key the layer doesn't have does; an animation held at its end stays.
      view.layer.removeAnimation(forKey: "BodyAppearanceTests-none")
    }
    return true
  }
}
