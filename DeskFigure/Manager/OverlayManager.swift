//
//  OverlayManager.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 7/12/26.
//

import SwiftUI
import Combine
import Element
import Input

/// Manages overlays over several screens
@Observable
@MainActor
class OverlayManager {
    var accessGranted: Bool = false
    var showHiddenHitboxes: Bool {
        didSet { UserDefaults.standard.set(showHiddenHitboxes, forKey: "showHitboxes") }
    }
    var captureInput: Bool = false

    var showControlAlert: Bool {
        // capturing input, but pressing an unrelated key
        captureInput && !keys.pressedKeys.isSubset(of: players.flatMap { $0.controls.keys })
    }

    var obstacles: [Obstacle] = []
    var players: [PlayerHolder] = []
    var keys: KeyHolder = .init()
    @ObservationIgnored var windows: [OverlayWindow] = []

    @ObservationIgnored var checkTimer: Timer?
    @ObservationIgnored var gameTimer: Timer?
    @ObservationIgnored var lastFrame: Date?
    @ObservationIgnored var accessibilityTask: Task<Void, Never>?
    @ObservationIgnored var keyEventTap: CFMachPort?
    @ObservationIgnored var mouseEventTap: CFMachPort?

    @ObservationIgnored var lastAccessibilityUpdates: [Date] = [] // the dates that the last 10 accessibility updates started
    @ObservationIgnored var totalAccessibilityUpdates: Int = 0

    @ObservationIgnored var openWindow: OpenWindowAction?

    static let shared: OverlayManager = .init()

    private init() {
        self.accessGranted = false
        self.windows = []
        self.obstacles = []
        self.players = [.red, .orange, .yellow, .green, .blue]

        self.showHiddenHitboxes = UserDefaults.standard.bool(forKey: "showHitboxes")
    }

    func setup() {
        startAccessChecking()
        checkAccess(openPrefsIfFailed: true)
    }

    func onAccessGranted() {
        print("Access granted! Starting everything up...")
        startGameTimer()
        startKeyboardListener()
        startMouseListener()
        createOverlays()
        captureInput = true
    }

    /// Shows rectangles on all windows
    func updateRects() {
        let updatesPerSecond: CGFloat? = if let latestDate = lastAccessibilityUpdates.max(), let earliestDate = lastAccessibilityUpdates.min() {
            CGFloat(lastAccessibilityUpdates.count - 1)/latestDate.timeIntervalSince(earliestDate)
        } else { nil }

        for window in windows {
            var renderedRects: [any Renderable] = []
            // show renderable obstacles
            for obstacle in obstacles {
                guard let renderableObstacle = obstacle as? Renderable else { continue }
                renderedRects.append(renderableObstacle)
            }

            // show hitboxes if needed
            if showHiddenHitboxes {
                renderedRects += obstacles.map {
                    ArbitraryRect(frame: $0.frame, renderColor: $0.hitboxColor)
                }
            }

            for playerHolder in players where playerHolder.enabled {
                if playerHolder.player.frame.intersects(window.frame) {
                    renderedRects.append(playerHolder.player)
                    if showHiddenHitboxes {
                        renderedRects.append(ArbitraryRect(frame: playerHolder.player.frame, renderColor: .blue))
                        renderedRects.append(ArbitraryRect(frame: playerHolder.player.searchRegion, renderColor: .purple))
                    }
                }
            }

            // map to the overlay's coordinate space by subtracting the origin
            let offset = CGSize(width: -window.frame.minX, height: -window.frame.minY)
            renderedRects = renderedRects.map { rect in
                rect.offsettingPosition(by: offset)
            }

            // render them
            window.overlayContentView.renderables = renderedRects
            window.overlayContentView.overlayString = "\(updatesPerSecond, default: "Unknown") updates per second"
            window.overlayContentView.drawBorder = showHiddenHitboxes || showControlAlert
            window.overlayContentView.setNeedsDisplay(window.overlayContentView.bounds)
        }
    }
}

struct KeyHolder: Hashable {
    var pressedKeys: Set<InputKeyCode> = []
    var modifiers: NSEvent.ModifierFlags = []
    var handledKeys: Set<InputKeyCode> = []

    init() {}

    mutating func keyDown(_ code: InputKeyCode, modifiers: NSEvent.ModifierFlags) {
        self.pressedKeys.insert(code)
        self.handledKeys.remove(code)
        self.modifiers = modifiers
    }

    mutating func keyUp(_ code: InputKeyCode, modifiers: NSEvent.ModifierFlags) {
        self.pressedKeys.remove(code)
        self.handledKeys.remove(code)
        self.modifiers = modifiers
    }

    /// Returns whether a given key is down
    func isKeyDown(_ code: InputKeyCode) -> Bool {
        pressedKeys.contains(code)
    }

    /// Returns whether a given key is down and has not yet been handled.
    ///
    /// If `true`, this function will mark the key as handled.
    mutating func wasKeyJustPressed(_ code: InputKeyCode) -> Bool {
        guard isKeyDown(code) else { return false }
        return handledKeys.insert(code).inserted
    }

    /// Marks a given key as handled. Does nothing if the key is not currently pressed.
    mutating func markKeyAsHandled(_ code: InputKeyCode) {
        guard isKeyDown(code) else { return }
        handledKeys.insert(code)
    }
}
