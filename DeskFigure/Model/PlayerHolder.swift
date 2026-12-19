//
//  PlayerHolder.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 19/12/26.
//

import SwiftUI
import Input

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
        case orange
        case yellow
        case green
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

    static let orange: PlayerHolder = .init(
        id: .orange,
        player: .init(
            frame: .init(origin: .init(x: 30, y: 0), size: .init(width: 30, height: 50)),
            velocity: .zero,
            pose: .zero,
            color: .orange
        ),
        controls: .init(left: .keyboardE, right: .keyboardT, jump: .keyboard5AndPercent, fall: .keyboardR, press: .keyboardF),
        enabled: true
    )

    static let yellow: PlayerHolder = .init(
        id: .yellow,
        player: .init(
            frame: .init(origin: .init(x: 60, y: 0), size: .init(width: 30, height: 50)),
            velocity: .zero,
            pose: .zero,
            color: .yellow
        ),
        controls: .init(left: .keyboardG, right: .keyboardJ, jump: .keyboardY, fall: .keyboardH, press: .keyboardN),
        enabled: true
    )

    static let green: PlayerHolder = .init(
        id: .green,
        player: .init(
            frame: .init(origin: .init(x: 90, y: 0), size: .init(width: 30, height: 50)),
            velocity: .zero,
            pose: .zero,
            color: .green
        ),
        controls: .init(left: .keyboardU, right: .keyboardO, jump: .keyboard8AndStar, fall: .keyboardI, press: .keyboardK),
        enabled: true
    )

    static let blue: PlayerHolder = .init(
        id: .blue,
        player: .init(
            frame: .init(origin: .init(x: 120, y: 0), size: .init(width: 30, height: 50)),
            velocity: .zero,
            pose: .zero,
            color: .blue
        ),
        controls: .init(left: .keyboardL, right: .keyboardApostropheAndQuote, jump: .keyboardP, fall: .keyboardSemiColonAndColon, press: .keyboardSlashAndQuestion),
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
