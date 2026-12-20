//
//  PreferencesView.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 15/12/26.
//

import SwiftUI
import Input

struct PreferencesView: View {
    @State var overlayManager: OverlayManager

    var body: some View {
        VStack {
            Text("Access granted!")
            Text("You can access this screen from the \(Image(systemName: overlayManager.captureInput ? "figure.walk" : "figure.stand")) menu bar item")
            Toggle("Show Hitboxes", isOn: $overlayManager.showHiddenHitboxes)

            HStack {
                ForEach($overlayManager.players) { $playerHolder in
                    VStack {
                        Circle()
                            .fill(Color(nsColor: playerHolder.player.color))
                            .frame(width: 50, height: 50)
                        Toggle("Enabled", isOn: $playerHolder.enabled)
                    }
                }
            }

            Spacer().frame(height: 50)

            Text("Controls")
                .font(.title3)

            GroupBox {
                HStack {
                    VStack {
                        Text("Deactivate")
                        KeyView(key: .keyboardEscape)
                    }

                    Spacer().frame(width: 30)

                    HStack {
                        ForEach(overlayManager.players) { player in
                            VStack {
                                HStack(alignment: .bottom) {
                                    Text("Left")

                                    VStack {
                                        Text("Jump/Climb")
                                        KeyView(key: player.controls.jump)
                                        HStack {
                                            KeyView(key: player.controls.left)
                                            KeyView(key: player.controls.fall)
                                            KeyView(key: player.controls.right)
                                        }
                                    }

                                    Text("Right")
                                }

                                Text("Fall")

                                KeyView(key: player.controls.press)
                                Text("Press")
                            }
                        }
                    }
                }
            }
        }
    }

    func checkScreenPositions() {
        let screens = NSScreen.screens
        for (index, screen) in screens.enumerated() {
            print("Screen \(index): \(screen.frame)")
        }
    }
}

#Preview {
    PreferencesView(overlayManager: .shared)
}
