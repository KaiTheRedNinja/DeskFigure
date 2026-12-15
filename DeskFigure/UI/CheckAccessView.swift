//
//  CheckAccessView.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 15/12/26.
//

import SwiftUI

struct CheckAccessView: View {
    var body: some View {
        VStack(alignment: .leading) {
            Button("Grant Access to DeskFigure") {
                Task {
                    // trigger macOS to show the accessibility permissions modal
                    CGEvent(
                        keyboardEventSource: nil,
                        virtualKey: .max,
                        keyDown: false
                    )?.post(tap: .cghidEventTap)

                    try? await Task.sleep(nanoseconds: 500_000_000)

                    // check if its open
                    let options: CGWindowListOption = [
                        .excludeDesktopElements,
                        .optionOnScreenOnly
                    ]
                    let windowsListInfo = CGWindowListCopyWindowInfo(
                        options,
                        CGWindowID(0)
                    )
                    let infoList = windowsListInfo as! [[String: Any]]
                    let accessRequestWindowVisible = infoList.contains {
                        $0["kCGWindowOwnerName"] as? String == "universalAccessAuthWarn"
                    }

                    // if not open, then open the window directly
                    if !accessRequestWindowVisible {
                        NSWorkspace.shared.open(URL(
                            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
                        )!)
                    }
                }
            }

            Text("""
1. Press the button ⬆️.
2. In System Preferences, navigate to 
- Privacy and Security -> Accessibility (older macOS versions), or 
- Privacy and Security -> Device Control and Data Access (newer macOS versions).
3. Enable the toggle next to DeskFigure in the list of apps. 
4. If DeskFigure isn't in the list, add it using the + button on the bottom-left.
4. Once granted, the stickman will appear in the ↙️ corner of your screen!
""")
        }
        .padding(30)
        .multilineTextAlignment(.leading)
    }
}
