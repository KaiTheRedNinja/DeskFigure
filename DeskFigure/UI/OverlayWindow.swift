//
//  OverlayWindow.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 9/12/26.
//

import AppKit

/// An overlay. This window is present on all spaces, above all windows, has no background, and is not interactable
class OverlayWindow: NSPanel {
    var overlayContentView: OverlayContentView! {
        get { self.contentView as? OverlayContentView }
        set { self.contentView = newValue }
    }

    override init(
        contentRect: NSRect,
        styleMask style: NSWindow.StyleMask,
        backing backingStoreType: NSWindow.BackingStoreType,
        defer flag: Bool
    ) {
        super.init(contentRect: contentRect, styleMask: .nonactivatingPanel, backing: backingStoreType, defer: flag)

        // setup properties
        self.isOpaque = false
        self.backgroundColor = .clear
        self.ignoresMouseEvents = true
        self.hasShadow = false
        self.level = .tornOffMenu // on the level of right click menus
        self.collectionBehavior = [
            .canJoinAllSpaces,      // present on all spaces at the same time
            .fullScreenAuxiliary,   // can exist in fullscreen windows
            .stationary             // is not moved by mission control
        ]
        self.isFloatingPanel = true

        let content = OverlayContentView(frame: contentRect)
        self.contentView = content
    }

    override var canBecomeKey: Bool { true } // idk if we should change this to false?
}
