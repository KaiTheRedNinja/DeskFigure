//
//  OverlayManager+setup.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 12/12/26.
//

import SwiftUI
import Combine
import Access
import Input

internal extension OverlayManager {
    func startAccessChecking() {
        checkTimer?.cancel()
        checkTimer = Timer.publish(every: 1, on: .main, in: .default).sink { [weak self] _ in
            guard let self else { return }
            checkAccess()
        }
    }

    func checkAccess(openPrefsIfFailed: Bool = false) {
        guard access == nil else {
            checkTimer?.cancel()
            checkTimer = nil
            return
        }
        Task {
            print("Checking status...")
            let access = await Access()
            print("Status: \(access == nil)")
            self.access = access
            self.onAccessGranted()

            if openPrefsIfFailed {
                if access == nil {
                    print("Check failed, opening preferences")
                    openWindow?(id: settingsId)
                } else {
                    print("Check succeeded, no need to open preferences")
                }
            }
        }
    }

    func startGameTimer() {
        gameTimer?.invalidate()
        gameTimer = Timer.scheduledTimer(timeInterval: 1/60, target: self, selector: #selector(tick), userInfo: nil, repeats: true)

        print("Game timer started!")
    }

    @objc func tick() {
        updatePlayerMovement(dt: 1/60)
    }

    func startKeyboardListener() {
        NSEvent.addGlobalMonitorForEvents(matching: [.keyDown, .keyUp]) { [weak self] event in
            guard let self else { return }
            if let cgEvent = event.cgEvent,
               let keyCode = InputKeyCode(rawValue: cgEvent.getIntegerValueField(.keyboardEventKeycode)) {
                if event.type == .keyDown {
                    pressedKeys.insert(keyCode)
                } else {
                    pressedKeys.remove(keyCode)
                }
            }
        }
        NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp]) { [weak self] event in
            guard let self else { return nil }
            if let cgEvent = event.cgEvent,
               let keyCode = InputKeyCode(rawValue: cgEvent.getIntegerValueField(.keyboardEventKeycode)) {
                if event.type == .keyDown {
                    pressedKeys.insert(keyCode)
                } else {
                    pressedKeys.remove(keyCode)
                }
            }
            return nil
        }
    }

    /// Creates one overlay per screen. We need one per screen because a window can only be in one screen at a time.
    func createOverlays() {
        teardown()

        for screen in NSScreen.screens {
            let frame = screen.frame
            let overlay = OverlayWindow()
            overlay.setFrame(frame, display: true)
            overlay.makeKeyAndOrderFront(nil)
            windows.append(overlay)
        }
    }

    func teardown() {
        for window in windows {
            window.close()
        }
        windows = []
    }
}

