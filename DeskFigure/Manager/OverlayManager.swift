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
    var captureInput: Bool = false

    var showBorder: Bool {
        // capturing input, but pressing an unrelated key
        captureInput && !pressedKeys.isSubset(of: [.keyboardW, .keyboardA, .keyboardS, .keyboardD])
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

    @ObservationIgnored var checkTimer: Timer?
    @ObservationIgnored var gameTimer: Timer?
    @ObservationIgnored var keyEventTap: CFMachPort?
    @ObservationIgnored var timeSinceLastAccessibilityUpdate: TimeInterval = 1_000
    @ObservationIgnored var timeSinceLastFullAccessibilityUpdate: TimeInterval = 1_000

    @ObservationIgnored var openWindow: OpenWindowAction?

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
        captureInput = true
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
            window.overlayContentView.drawBorder = showHitboxes || showBorder
            window.overlayContentView.setNeedsDisplay(window.overlayContentView.bounds)
        }
    }
}
