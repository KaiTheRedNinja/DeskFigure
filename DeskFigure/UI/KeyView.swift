//
//  KeyView.swift
//  DeskFigure
//
//  Created by Kai Quan Tay on 19/12/26.
//

import Input
import SwiftUI

struct KeyView: View {
    var key: InputKeyCode

    var body: some View {
        VStack {
            if let secondaryGlyph = key.secondaryGlyph {
                secondaryGlyph
            }

            key.primaryGlyph
        }
        .font(.title2)
        .minimumScaleFactor(0.1)
        .padding(4)
        .frame(width: 40, height: 40)
        .overlay(alignment: .topTrailing) {

        }
        .foregroundStyle(.white)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(.black)
                .shadow(radius: 10)
        }
    }
}

#Preview {
    HStack {
        KeyView(key: .keyboardW)
        KeyView(key: .keyboard5AndPercent)
    }
}

extension InputKeyCode {
    var primaryGlyph: Text {
        switch self {
        case .unidentified: Text("")
        case .keyboardCapsLock: Text(Image(systemName: "capslock"))
        case .keyboardA: Text("A")
        case .keyboardB: Text("B")
        case .keyboardC: Text("C")
        case .keyboardD: Text("D")
        case .keyboardE: Text("E")
        case .keyboardF: Text("F")
        case .keyboardG: Text("G")
        case .keyboardH: Text("H")
        case .keyboardI: Text("I")
        case .keyboardJ: Text("J")
        case .keyboardK: Text("K")
        case .keyboardL: Text("L")
        case .keyboardM: Text("M")
        case .keyboardN: Text("N")
        case .keyboardO: Text("O")
        case .keyboardP: Text("P")
        case .keyboardQ: Text("Q")
        case .keyboardR: Text("R")
        case .keyboardS: Text("S")
        case .keyboardT: Text("T")
        case .keyboardU: Text("U")
        case .keyboardV: Text("V")
        case .keyboardW: Text("W")
        case .keyboardX: Text("X")
        case .keyboardY: Text("Y")
        case .keyboardZ: Text("Z")
        case .keyboard1AndExclamation: Text("1")
        case .keyboard2AndAtt: Text("2")
        case .keyboard3AndHash: Text("3")
        case .keyboard4AndDollar: Text("4")
        case .keyboard5AndPercent: Text("5")
        case .keyboard6AndCaret: Text("6")
        case .keyboard7AndAmp: Text("7")
        case .keyboard8AndStar: Text("8")
        case .keyboard9AndLeftParen: Text("9")
        case .keyboard0AndRightParen: Text("0")
        case .keyboardReturn: Text(Image(systemName: "return"))
        case .keyboardEscape: Text("esc")
        case .keyboardBackDelete: Text(Image(systemName: "delete.backward"))
        case .keyboardTab: Text(Image(systemName: "arrow.forward.to.line"))
        case .keyboardSpace: Text(Image(systemName: "space"))
        case .keyboardMinusAndUnderscore: Text("-")
        case .keyboardEqualsAndPlus: Text("=")
        case .keyboardLeftBracketAndBrace: Text("(")
        case .keyboardRightBracketAndBrace: Text(")")
        case .keyboardBackSlashAndVertical: Text("\\")
        case .keyboardSemiColonAndColon: Text(";")
        case .keyboardApostropheAndQuote: Text("'")
        case .keyboardGraveAccentAndTilde: Text("`")
        case .keyboardCommaAndLeftAngle: Text(",")
        case .keyboardPeriodAndRightAngle: Text(".")
        case .keyboardSlashAndQuestion: Text("/")
        case .keyboardF1: Text("F1")
        case .keyboardF2: Text("F2")
        case .keyboardF3: Text("F3")
        case .keyboardF4: Text("F4")
        case .keyboardF5: Text("F5")
        case .keyboardF6: Text("F6")
        case .keyboardF7: Text("F7")
        case .keyboardF8: Text("F8")
        case .keyboardF9: Text("F9")
        case .keyboardF10: Text("F10")
        case .keyboardF11: Text("F11")
        case .keyboardF12: Text("F12")
        case .keyboardHome: Text(Image(systemName: "arrow.up.to.line"))
        case .keyboardPageUp: Text(Image(systemName: "arrow.turn.right.up"))
        case .keyboardDelete: Text(Image(systemName: "delete.right"))
        case .keyboardEnd: Text(Image(systemName: "arrow.down.to.line"))
        case .keyboardPageDown: Text(Image(systemName: "arrow.turn.right.down"))
        case .keyboardLeftArrow: Text(Image(systemName: "arrowtriangle.left"))
        case .keyboardRightArrow: Text(Image(systemName: "arrowtriangle.right"))
        case .keyboardDownArrow: Text(Image(systemName: "arrowtriangle.down"))
        case .keyboardUpArrow: Text(Image(systemName: "arrowtriangle.up"))
        case .keypadNumLock: Text(Image(systemName: "numbers"))
        case .keypadDivide: Text(Image(systemName: "divide"))
        case .keypadMultiply: Text(Image(systemName: "multiply"))
        case .keypadSubtract: Text(Image(systemName: "minus"))
        case .keypadAdd: Text(Image(systemName: "plus"))
        case .keypadEnter: Text(Image(systemName: "return"))
        case .keypad1AndEnd: Text("1")
        case .keypad2AndDownArrow: Text("2")
        case .keypad3AndPageDown: Text("3")
        case .keypad4AndLeftArrow: Text("4")
        case .keypad5: Text("5")
        case .keypad6AndRightArrow: Text("6")
        case .keypad7AndHome: Text("7")
        case .keypad8AndUpArrow: Text("8")
        case .keypad9AndPageUp: Text("9")
        case .keypad0: Text("0")
        case .keypadDecimalAndDelete: Text(".")
        case .keypadEquals: Text(Image(systemName: "equal"))
        case .keyboardF13: Text("F13")
        case .keyboardF14: Text("F14")
        case .keyboardF15: Text("F15")
        case .keyboardF16: Text("F16")
        case .keyboardF17: Text("F17")
        case .keyboardF18: Text("F18")
        case .keyboardF19: Text("F19")
        case .keyboardF20: Text("F20")
        case .keyboardVolumeUp: Text(Image(systemName: "speaker.plus"))
        case .keyboardVolumeDown: Text(Image(systemName: "speaker.minus"))
        case .keyboardVolumeMute: Text(Image(systemName: "speaker.slash"))
        case .keyboardHelp: Text("?")
        }
    }

    var secondaryGlyph: Text? {
        switch self {
        case .keyboard1AndExclamation: Text("!")
        case .keyboard2AndAtt: Text("@")
        case .keyboard3AndHash: Text("#")
        case .keyboard4AndDollar: Text("$")
        case .keyboard5AndPercent: Text("%")
        case .keyboard6AndCaret: Text("^")
        case .keyboard7AndAmp: Text("&")
        case .keyboard8AndStar: Text("*")
        case .keyboard9AndLeftParen: Text("(")
        case .keyboard0AndRightParen: Text(")")
        case .keyboardMinusAndUnderscore: Text("_")
        case .keyboardEqualsAndPlus: Text("+")
        case .keyboardLeftBracketAndBrace: Text("{")
        case .keyboardRightBracketAndBrace: Text("}")
        case .keyboardBackSlashAndVertical: Text("|")
        case .keyboardSemiColonAndColon: Text(":")
        case .keyboardApostropheAndQuote: Text("\"")
        case .keyboardGraveAccentAndTilde: Text("~")
        case .keyboardCommaAndLeftAngle: Text("<")
        case .keyboardPeriodAndRightAngle: Text(">")
        case .keyboardSlashAndQuestion: Text("?")
        case .keypad1AndEnd: InputKeyCode.keyboardEnd.primaryGlyph
        case .keypad2AndDownArrow: InputKeyCode.keyboardDownArrow.primaryGlyph
        case .keypad3AndPageDown: InputKeyCode.keyboardPageDown.primaryGlyph
        case .keypad4AndLeftArrow: InputKeyCode.keyboardLeftArrow.primaryGlyph
        case .keypad6AndRightArrow: InputKeyCode.keyboardRightArrow.primaryGlyph
        case .keypad7AndHome: InputKeyCode.keyboardHome.primaryGlyph
        case .keypad8AndUpArrow: InputKeyCode.keyboardUpArrow.primaryGlyph
        case .keypad9AndPageUp: InputKeyCode.keyboardPageUp.primaryGlyph
        case .keypadDecimalAndDelete: InputKeyCode.keyboardDelete.primaryGlyph
        case .unidentified, .keyboardCapsLock, .keyboardA, .keyboardB, .keyboardC, .keyboardD,
             .keyboardE, .keyboardF, .keyboardG, .keyboardH, .keyboardI, .keyboardJ, .keyboardK,
             .keyboardL, .keyboardM, .keyboardN, .keyboardO, .keyboardP, .keyboardQ, .keyboardR,
             .keyboardS, .keyboardT, .keyboardU, .keyboardV, .keyboardW, .keyboardX, .keyboardY,
             .keyboardZ, .keyboardReturn, .keyboardEscape, .keyboardBackDelete, .keyboardTab,
             .keyboardSpace, .keyboardF1, .keyboardF2, .keyboardF3, .keyboardF4, .keyboardF5,
             .keyboardF6, .keyboardF7, .keyboardF8, .keyboardF9, .keyboardF10, .keyboardF11,
             .keyboardF12, .keyboardHome, .keyboardPageUp, .keyboardDelete, .keyboardEnd,
             .keyboardPageDown, .keyboardLeftArrow, .keyboardRightArrow, .keyboardDownArrow,
             .keyboardUpArrow, .keypadNumLock, .keypadDivide, .keypadMultiply, .keypadSubtract,
             .keypadAdd, .keypadEnter, .keypad5, .keypad0, .keypadEquals, .keyboardF13, .keyboardF14,
             .keyboardF15, .keyboardF16, .keyboardF17, .keyboardF18, .keyboardF19, .keyboardF20,
             .keyboardVolumeUp, .keyboardVolumeDown, .keyboardVolumeMute, .keyboardHelp: nil
        }
    }
}
