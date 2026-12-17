//
//  PreferencesView.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 15/12/26.
//

import SwiftUI

struct PreferencesView: View {
    @State var overlayManager: OverlayManager

    var body: some View {
        VStack {
            Text("Access granted!")
            Text("You can access this screen from the \(Image(systemName: overlayManager.captureInput ? "figure.walk" : "figure.stand")) menu bar item")
            Toggle("Show Hitboxes", isOn: $overlayManager.showHitboxes)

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
                        keyView(letter: "esc")
                    }

                    Spacer().frame(width: 30)

                    VStack {
                        HStack(alignment: .bottom) {
                            Text("Left")

                            VStack {
                                Text("Jump/Climb")
                                keyView(letter: "W")
                                HStack {
                                    keyView(letter: "A")
                                    keyView(letter: "S")
                                    keyView(letter: "D")
                                }
                            }

                            Text("Right")
                        }

                        Text("Fall")
                    }
                }
            }
        }
    }

    func keyView(letter: String) -> some View {
        Text(letter)
            .font(.title2)
            .minimumScaleFactor(0.1)
            .frame(width: 30, height: 30)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.gray)
                    .shadow(radius: 10)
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
