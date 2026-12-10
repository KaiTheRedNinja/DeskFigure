//
//  Player.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import SwiftUI

struct Player: Hashable {
    var frame: NSRect
    var velocity: NSSize
    var isGrounded: Bool = true

    static let zero = Player(frame: .zero, velocity: .zero)
}
