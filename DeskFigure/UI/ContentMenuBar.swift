//
//  ContentMenuBar.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 14/12/26.
//

import SwiftUI

struct ContentMenuBar: View {
    var overlayManager: OverlayManager
    @Environment(\.openWindow) var openWindow

    var body: some View {
        if overlayManager.accessGranted {
            Label("Access granted!", systemImage: "checkmark.circle")
                .tint(.green)
        } else {
            Label("Please grant Accessibility permissions", systemImage: "accessibility")
                .tint(.red)
        }

        Divider()

        if overlayManager.captureInput {
            Button("Deactivate") {
                overlayManager.captureInput = false
            }
            .keyboardShortcut(.escape, modifiers: [])
        } else {
            Button("Activate") {
                overlayManager.captureInput = true
            }
        }

        Button("Open Settings") {
            openWindow(id: settingsId)
        }

        Button("Quit DeskFigure") {
            NSApplication.shared.terminate(nil)
        }
    }
}
