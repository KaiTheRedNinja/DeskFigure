//
//  OverlayManager.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 7/12/26.
//

import SwiftUI
import Access
import Element
import Input

/// Manages overlays over several screens
@Observable
@MainActor
class OverlayManager {
    var access: Access?
    var showHitboxes: Bool = true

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

    @ObservationIgnored var timeSinceLastAccessibilityUpdate: TimeInterval = 1_000
    @ObservationIgnored var timeSinceLastFullAccessibilityUpdate: TimeInterval = 1_000

    init() {
        self.access = nil
        self.windows = []
        self.obstacles = []
        self.pressedKeys = []
        self.player = .init(frame: .init(origin: .zero, size: .init(width: 30, height: 50)), velocity: .zero, pose: .zero)
    }

    func teardown() {
        for window in windows {
            window.close()
        }
        windows = []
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
