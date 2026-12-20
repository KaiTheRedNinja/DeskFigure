//
//  OverlayManager+setup.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 12/12/26.
//

import SwiftUI
import Combine
import Element
import Input

extension OverlayManager {
    func checkAccess(openPrefsIfFailed: Bool = false) {
        guard accessGranted == false else {
            checkTimer?.invalidate()
            checkTimer = nil
            return
        }
        Task {
            print("Checking status...")
            let access = await Element.confirmProcessTrustedStatus(askIfNotGranted: openPrefsIfFailed)
            print("Status: \(access)")
            self.accessGranted = access
            if access {
                self.onAccessGranted()
            }

            if openPrefsIfFailed {
                openWindow?(id: settingsId)
//                if access == false {
//                    print("Check failed, opening preferences")
//                    openWindow?(id: settingsId)
//                } else {
//                    print("Check succeeded, no need to open preferences")
//                }
            }
        }
    }
}

internal extension OverlayManager {
    func startAccessChecking() {
        checkTimer?.invalidate()
        checkTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(checkAccessObjc), userInfo: nil, repeats: true)

        print("Check timer started!")
    }

    @objc func checkAccessObjc() {
        checkAccess(openPrefsIfFailed: false)
    }

    func startGameTimer() {
        gameTimer?.invalidate()
        gameTimer = Timer.scheduledTimer(timeInterval: 1/60, target: self, selector: #selector(tick), userInfo: nil, repeats: true)

        print("Game timer started!")
    }

    @objc func tick() {
        let now = Date.now
        let dt = if let lastFrame { now.timeIntervalSince(lastFrame) } else { 1.0/60 }
        lastFrame = now

        for (index, playerHolder) in self.players.enumerated() where playerHolder.enabled {
            var copy = playerHolder
            updatePlayerMovement(dt: dt, playerHolder: &copy)
            players[index] = copy

            updateAccessibilityObstacles(dt: dt)
        }
    }

    func startKeyboardListener() {
        if let keyEventTap { CGEvent.tapEnable(tap: keyEventTap, enable: false) }
        let eventMask: CGEventMask = (1 << CGEventType.keyDown.rawValue) + (1 << CGEventType.keyUp.rawValue)
        let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: {
                // NOTE: because this is a c callback, we need to use this.
                // its better than passing via userInfo anyway.
                OverlayManager.shared.handleKeyPress(proxy: $0, type: $1, cgEvent: $2, userInfo: $3)
            },
            userInfo: nil
        )
        guard let tap else {
            print("Could not activate tap")
            return
        }
        self.keyEventTap = tap
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        print("Tap activated")
    }

    func startMouseListener() {
        if let mouseEventTap { CGEvent.tapEnable(tap: mouseEventTap, enable: false) }
        let eventMask: CGEventMask = (1 << CGEventType.leftMouseDown.rawValue) + (1 << CGEventType.leftMouseUp.rawValue) + (1 << CGEventType.leftMouseDragged.rawValue)
        let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: {
                OverlayManager.shared.handleMouse(proxy: $0, type: $1, cgEvent: $2, userInfo: $3)
            },
            userInfo: nil
        )
        guard let tap else {
            print("Could not activate tap")
            return
        }
        self.mouseEventTap = tap
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        print("Tap activated")
    }

    func handleKeyPress(
        proxy: CGEventTapProxy,
        type: CGEventType,
        cgEvent: CGEvent,
        userInfo: UnsafeMutableRawPointer?
    ) -> Unmanaged<CGEvent>? {
        guard captureInput, let event = NSEvent(cgEvent: cgEvent) else { return Unmanaged.passUnretained(cgEvent) }

        if let keyCode = InputKeyCode(rawValue: cgEvent.getIntegerValueField(.keyboardEventKeycode)) {
            if keyCode == .keyboardEscape {
                // esc = exit hijack mode
                captureInput = false
            }
            if event.type == .keyDown {
                OverlayManager.shared.keys.keyDown(keyCode, modifiers: event.modifierFlags)
            } else {
                OverlayManager.shared.keys.keyUp(keyCode, modifiers: event.modifierFlags)
            }
        }
        return nil
    }

    func handleMouse(
        proxy: CGEventTapProxy,
        type: CGEventType,
        cgEvent: CGEvent,
        userInfo: UnsafeMutableRawPointer?
    ) -> Unmanaged<CGEvent>? {
        guard captureInput, let event = NSEvent(cgEvent: cgEvent) else { return Unmanaged.passUnretained(cgEvent) }

        if event.type == .leftMouseDragged || event.type == .leftMouseDown {
            let dx = event.deltaX
            let dy = event.deltaY
            let delta = NSPoint(x: dx, y: -dy)
            let speed = NSSize(width: delta.x * 20, height: delta.y * 20)
            let currMouseLocation = NSEvent.mouseLocation
            let prevMouseLocation = currMouseLocation - delta
            // the mouse's previous location must intersect a player's current location
            var grabbed = false
            for (index, playerHolder) in self.players.enumerated() {
                var player = playerHolder.player
                if player.frame.contains(prevMouseLocation) {
                    print("GRABBED!")
                    player.isGrabbed = true
                    player.frame.origin += delta
                    player.velocity = speed
                    grabbed = true
                } else {
                    print("TRIED BUT FAILED TO GRAB!")
                    player.isGrabbed = false
                }
                players[index].player = player
            }
            if grabbed { return nil } // eat the signal
        } else {
            print("NOT GRABBED!")
            for index in self.players.indices {
                players[index].player.isGrabbed = false
            }
        }

        return Unmanaged.passUnretained(cgEvent)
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
