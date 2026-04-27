// Replaced Xcode-generated bundle with the plugin's AlarmKit live-activity
// bundle. The `@main` widget bundle entry point now registers the
// AlarmkitLiveActivity (defined in AlarmkitWidgetControl.swift).

import WidgetKit
import SwiftUI

@available(iOS 26.0, *)
@main
struct AlarmLiveActivityBundle: WidgetBundle {
    @WidgetBundleBuilder
    var body: some Widget {
        AlarmkitLiveActivity()
    }
}
