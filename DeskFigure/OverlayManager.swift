//
//  OverlayManager.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 7/12/26.
//

import SwiftUI
import Access
import Element

/// Manages overlays over several screens
@Observable
@MainActor
class OverlayManager {
    var access: Access?
    @ObservationIgnored var windows: [OverlayWindow] = []

    init() {
        self.access = nil
        self.windows = []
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

    

    /// Displays rectangles derived from an element node
    func showRects(from report: IntersectionReport) {
        Task { @ElementActor in
            @ElementActor
            func allRects(node: ElementNode) -> [NSRect] {
                var results: [NSRect] = []
                if let frame = node.frame { results.append(frame) }
                for child in node.children {
                    results.append(contentsOf: allRects(node: child))
                }
                return results
            }

            var rects: [NSRect] = []
            print("-----<START>-----")
            for app in report.apps {
                do {
                    let appName = try app.appElement.getAttribute(.title) as? String
                    let isHidden = try app.appElement.getAttribute(.hidden) as? Bool
                    print("App \(appName ?? "UNKNOWN")")
                    if isHidden == true {
                        print("    Skipping, hidden")
                        continue
                    }
                    for window in app.windows {
                        let windowTitle = try window.element.getAttribute(.title) as? String
                        print("    Window \(windowTitle ?? "UNKNOWN")")

                        rects.append(contentsOf: allRects(node: window))
                    }
                } catch {
                    print("Error element details: \(error)")
                }
            }

            // convert back to screen coordinates
            await showRects(rects.map { NSScreen.screenToAccessibility(rect: $0) })
            print("------<END>------")
        }
    }

    /// Shows rectangles on all windows
    func showRects(_ rects: [NSRect]) {
        for window in windows {
            // determine which rects to show
            let renderedRects = rects.filter { $0.intersects(window.frame) }
            // render them
            window.overlayContentView.rects = renderedRects
            window.overlayContentView.setNeedsDisplay(window.frame)
        }
    }
}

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

class OverlayContentView: NSView {
    var rects: [NSRect] = []

    override func draw(_ dirtyRect: NSRect) {
        // redraw all rectangles that intersect the dirty rect, and that are inside the view's bounds
        NSColor.green.setStroke()
        for rect in rects where rect.intersects(dirtyRect) && rect.intersects(bounds) {
            let rectangle = NSBezierPath(rect: rect)
            rectangle.lineWidth = 5
            rectangle.stroke()
        }

        // draw a border rect
        NSColor.red.setStroke()
        let rectangle = NSBezierPath(rect: self.bounds)
        rectangle.lineWidth = 10
        rectangle.stroke()
    }
}
