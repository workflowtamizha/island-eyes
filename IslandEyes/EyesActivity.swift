import ActivityKit
import SwiftUI
import WidgetKit

struct EyesAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var style: String = "Kawaii"
        var expression: String = "Blink"
        var accessory: String = "None"
        var isSleeping: Bool = false
    }
    var style: String = "Kawaii"
}

extension EyesAttributes.ContentState {
    var styleLeftEye: String {
        switch style {
        case "Cat": return "◉"
        case "Mecha": return "⬢"
        case "Odd Eye": return "🔵"
        case "Rings": return "◎"
        case "Yuki": return "❄️"
        default: return "◕"
        }
    }

    var styleRightEye: String {
        switch style {
        case "Cat": return "◉"
        case "Mecha": return "⬢"
        case "Odd Eye": return "🟣"
        case "Rings": return "◎"
        case "Yuki": return "❄️"
        default: return "◕"
        }
    }

    var accessoryEmoji: String {
        switch accessory {
        case "Medical": return "🩹"
        case "Pirate": return "🏴‍☠️"
        case "Dark": return "🖤"
        case "Cute": return "🎀"
        default: return ""
        }
    }

    var leftEye: String {
        if isSleeping || expression == "Sleepy" || expression == "Blink" {
            return "－"
        }
        switch expression {
        case "Happy": return "^"
        case "Hearts": return "❤️"
        case "Stars": return "⭐"
        default: return styleLeftEye
        }
    }

    var rightEye: String {
        if accessory != "None" {
            return accessoryEmoji
        }
        if isSleeping || expression == "Sleepy" {
            return "－"
        }
        return styleRightEye
    }

    var eyesText: String {
        isSleeping ? "\(leftEye) \(rightEye) 💤" : "\(leftEye) \(rightEye)"
    }

    var summaryText: String {
        var parts = [style, expression]
        if accessory != "None" {
            parts.append("\(accessory) eyepatch")
        }
        if isSleeping {
            parts.append("Sleep mode")
        }
        return parts.joined(separator: " • ")
    }
}

struct EyesLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: EyesAttributes.self) { context in
            // Lock Screen / banner presentation
            HStack(spacing: 12) {
                Text(context.state.eyesText)
                    .font(.largeTitle)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Island Eyes")
                        .font(.headline)
                    Text(context.state.summaryText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if context.state.accessory != "None" {
                    Text(context.state.accessoryEmoji)
                        .font(.title2)
                }
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.leftEye)
                        .font(.title2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.rightEye)
                        .font(.title2)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.style)
                        .font(.headline)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.summaryText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } compactLeading: {
                Text(context.state.leftEye)
            } compactTrailing: {
                Text(context.state.rightEye)
            } minimal: {
                Text(context.state.eyesText)
                    .font(.caption2)
            }
        }
    }
}

#if WIDGET_EXTENSION
@main
struct EyesWidgetBundle: WidgetBundle {
    var body: some Widget {
        EyesLiveActivity()
    }
}
#endif
