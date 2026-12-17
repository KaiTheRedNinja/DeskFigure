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
    var showHitboxes: Bool {
        didSet { UserDefaults.standard.set(showHitboxes, forKey: "showHitboxes") }
    }
    var captureInput: Bool = false

    var showBorder: Bool {
        // capturing input, but pressing an unrelated key
        captureInput && !keys.pressedKeys.isSubset(of: [.keyboardW, .keyboardA, .keyboardS, .keyboardD, .keyboardSpace])
    }

    var obstacles: [Obstacle] = []
    var players: [PlayerHolder] = []
    var keys: KeyHolder = .init()
    @ObservationIgnored var windows: [OverlayWindow] = []

    @ObservationIgnored var checkTimer: Timer?
    @ObservationIgnored var gameTimer: Timer?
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
        self.players = [.red, .blue]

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
            // determine which rects to show
            var renderedRects: [any Renderable] = []
            if showHitboxes {
                renderedRects += obstacles
            }

            for playerHolder in players where playerHolder.enabled {
                if playerHolder.player.frame.intersects(window.frame) {
                    renderedRects.append(playerHolder.player)
                    if showHitboxes {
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
            window.overlayContentView.drawBorder = showHitboxes || showBorder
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

struct PlayerHolder: Identifiable, Hashable {
    var id: ID
    var player: Player
    var controls: ControlSet
    var enabled: Bool
    var animator: ProceduralStickmanAnimator = .init(
        upperArmLength: 8.0,
        lowerArmLength: 8.0,
        upperLegLength: 10.0,
        lowerLegLength: 10.0
    )

    enum ID: String {
        case red
        case blue
    }

    struct ControlSet: Hashable {
        var left: InputKeyCode
        var right: InputKeyCode
        var jump: InputKeyCode
        var fall: InputKeyCode
        var press: InputKeyCode

        var keys: Set<InputKeyCode> {
            [left, right, jump, fall, press]
        }
    }

    init(id: ID, player: Player, controls: ControlSet, enabled: Bool) {
        self.id = id
        self.player = player
        self.controls = controls
        self.enabled = enabled
    }

    static let red: PlayerHolder = .init(
        id: .red,
        player: .init(
            frame: .init(origin: .init(x: 0, y: 0), size: .init(width: 30, height: 50)),
            velocity: .zero,
            pose: .zero,
            color: .red
        ),
        controls: .init(left: .keyboardA, right: .keyboardD, jump: .keyboardW, fall: .keyboardS, press: .keyboardX),
        enabled: true
    )

    static let blue: PlayerHolder = .init(
        id: .blue,
        player: .init(
            frame: .init(origin: .init(x: 40, y: 0), size: .init(width: 30, height: 50)),
            velocity: .zero,
            pose: .zero,
            color: .blue
        ),
        controls: .init(left: .keyboardK, right: .keyboardSemiColonAndColon, jump: .keyboardO, fall: .keyboardL, press: .keyboardPeriodAndRightAngle),
        enabled: true
    )

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(player)
        hasher.combine(controls)
        hasher.combine(enabled)
    }

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id &&
        lhs.player == rhs.player &&
        lhs.controls == rhs.controls &&
        lhs.enabled == rhs.enabled &&
        lhs.animator === rhs.animator
    }
}
