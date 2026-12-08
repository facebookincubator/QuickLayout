/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */

import QuickLayoutBridge

@QuickLayout
final class AppearanceTestView: UIView {

  let child = UIView()

  @Invalidating(.layout)
  var showsChild = false

  var body: any Layout {
    VStack {
      if showsChild {
        child
          .frame(width: 20, height: 20)
      }
    }
  }
}
