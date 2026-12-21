import ActivityKit
import SwiftUI
import WidgetKit

struct EyesAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var style: String
    }
    var style: String
}

struct EyesLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: EyesAttributes.self) { context in
            HStack(spacing: 12) {
                Text("👀")
                    .font(.largeTitle)
                VStack(alignment: .leading) {
                    Text("Island Eyes")
                        .font(.headline)
                    Text(context.state.style)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("👁️")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("👁️")
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.style)
                }
            } compactLeading: {
                Text("👁️")
            } compactTrailing: {
                Text("👁️")
            } minimal: {
                Text("👀")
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
