import SwiftUI
import ActivityKit

struct ContentView: View {
    @State private var selectedStyle = "Kawaii"
    @State private var isRunning = false
    let styles = ["Kawaii", "Cat", "Mecha", "Odd Eye"]

    var body: some View {
        VStack(spacing: 24) {
            Text("👀")
                .font(.system(size: 80))
            Text("Island Eyes")
                .font(.largeTitle.bold())
            Text("Free Dynamic Island anime eyes for iPhone")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Picker("Eye Style", selection: $selectedStyle) {
                ForEach(styles, id: \.self) { style in
                    Text(style).tag(style)
                }
            }
            .pickerStyle(.segmented)
            Button(isRunning ? "Stop" : "Start") {
                isRunning ? stopEyes() : startEyes()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }

    private func startEyes() {
        let attributes = EyesAttributes(style: selectedStyle)
        let state = EyesAttributes.ContentState(style: selectedStyle)
        do {
            _ = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
            isRunning = true
        } catch {
            print("Failed to start Live Activity: \(error)")
        }
    }

    private func stopEyes() {
        Task {
            for activity in Activity<EyesAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            isRunning = false
        }
    }
}

#Preview {
    ContentView()
}
