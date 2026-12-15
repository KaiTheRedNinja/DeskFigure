import SwiftUI
import Combine
import Element
import Input

struct ContentView: View {
    var overlayManager: OverlayManager

    var body: some View {
        if overlayManager.accessGranted {
            PreferencesView(overlayManager: overlayManager)
        } else {
            CheckAccessView()
        }
    }
}
