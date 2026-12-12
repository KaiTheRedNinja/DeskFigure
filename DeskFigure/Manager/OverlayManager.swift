//
//  OverlayManager.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 7/12/26.
//

import SwiftUI
import Combine
import Access
import Element
import Input

/// Manages overlays over several screens
@Observable
@MainActor
class OverlayManager {
    var access: Access?
    var showHitboxes: Bool {
        didSet {
            UserDefaults.standard.set(showHitboxes, forKey: "showHitboxes")
        }
    }

    @ObservationIgnored var obstacles: [Obstacle] = []
    @ObservationIgnored var player: Player = .zero
    @ObservationIgnored var playerAnimator: ProceduralStickmanAnimator = .init(
        upperArmLength: 8.0,
        lowerArmLength: 8.0,
        upperLegLength: 10.0,
        lowerLegLength: 10.0
    )
    @ObservationIgnored var pressedKeys: Set<InputKeyCode> = []
    @ObservationIgnored var windows: [OverlayWindow] = []

    @ObservationIgnored var checkTimer: AnyCancellable?
    @ObservationIgnored var gameTimer: Timer?
    @ObservationIgnored var openWindow: OpenWindowAction?
    @ObservationIgnored var timeSinceLastAccessibilityUpdate: TimeInterval = 1_000
    @ObservationIgnored var timeSinceLastFullAccessibilityUpdate: TimeInterval = 1_000

    static let shared: OverlayManager = .init()

    private init() {
        self.access = nil
        self.windows = []
        self.obstacles = []
        self.pressedKeys = []
        self.player = .init(frame: .init(origin: .zero, size: .init(width: 30, height: 50)), velocity: .zero, pose: .zero)

        self.showHitboxes = UserDefaults.standard.bool(forKey: "showHitboxes")
    }

    func setup() {
        startAccessChecking()
        checkAccess(openPrefsIfFailed: true)
    }

    func onAccessGranted() {
        print("Access granted! Starting everything up...")
        startGameTimer()
        startKeyboardListener()
        createOverlays()
    }

    /// Shows rectangles on all windows
    func updateRects() {
        for window in windows {
            // determine which rects to show
            var renderedRects: [any Renderable] = []
            if showHitboxes {
                renderedRects += obstacles
            }

            if player.frame.intersects(window.frame) {
                renderedRects.append(player)
                if showHitboxes {
                    renderedRects.append(ArbitraryRect(frame: player.searchRegion, renderColor: .purple))
                }
            }

            // map to the overlay's coordinate space by subtracting the origin
            let offset = CGSize(width: -window.frame.minX, height: -window.frame.minY)
            renderedRects = renderedRects.map { rect in
                rect.offsettingPosition(by: offset)
            }

            // render them
            window.overlayContentView.renderables = renderedRects
            window.overlayContentView.drawBorder = false
            window.overlayContentView.setNeedsDisplay(window.overlayContentView.bounds)
        }
    }
}

private extension OverlayManager {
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
