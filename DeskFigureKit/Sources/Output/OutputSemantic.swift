import AVFAudio

/// Semantic Accessibility descriptions.
public enum OutputSemantic {
    case application(String)
    case window(String)
    case boundary
    case selectedChildrenCount(Int)
    case rowCount(Int)
    case columnCount(Int)
    case label(String)
    case role(String)
    case boolValue(Bool)
    case intValue(Int64)
    case floatValue(Double)
    case stringValue(String)
    case urlValue(String)
    case placeholderValue(String)
    case selectedText(String)
    case selectedTextGrew(String)
    case selectedTextShrank(String)
    case insertedText(String)
    case removedText(String)
    case help(String)
    case updatedLabel(String)
    case edited
    case selected
    case disabled
    case entering
    case exiting
    case next
    case previous
    case noFocus
    case capsLockStatusChanged(Bool)
    case apiDisabled
    case notAccessible
    case timeout

    var description: String? {
        switch self {
        case .apiDisabled: return "Accessibility interface disabled"
        case let .application(label): return label
        case let .boolValue(bool): return bool ? "On" : "Off"
        case .boundary: return nil
        case let .capsLockStatusChanged(status): return "CapsLock \(status ? "On" : "Off")"
        case let .columnCount(count): return "\(count) columns"
        case .disabled: return "Disabled"
        case .edited: return "Edited"
        case .entering: return "Entering"
        case .exiting: return "Exiting"
        case let .floatValue(float): return String(format: "%.01.02f", arguments: [float])
        case let .help(help): return help
        case let .insertedText(text): return text
        case let .intValue(int): return String(int)
        case let .label(label): return label
        case .next: return nil
        case .noFocus: return "Nothing in focus"
        case .notAccessible: return "Application not accessible"
        case let .placeholderValue(value): return value
        case .previous: return nil
        case let .removedText(text): return text
        case let .role(role): return role
        case let .rowCount(count): return "\(count) rows"
        case .selected: return "Selected"
        case let .selectedChildrenCount(count): return "\(count) selected \(count == 1 ? "child" : "children")"
        case let .selectedText(text): return text
        case let .selectedTextGrew(text): return text
        case let .selectedTextShrank(text): return text
        case let .stringValue(string): return string
        case .timeout: return "Application is not responding"
        case let .updatedLabel(label): return label
        case let .urlValue(url): return url
        case let .window(label): return label
        }
    }

    /// Conveys this semantic information through the provided speech synthesizer.
    /// - Parameter synthesizer: Speech synthesizer to produce the generated utterances.
    func convey(on synthesizer: AVSpeechSynthesizer) {
        guard let description else { return }
        let utterance = AVSpeechUtterance(string: description)
        synthesizer.speak(utterance)
    }
}
