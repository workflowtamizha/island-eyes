import SwiftUI
import ActivityKit
import Combine

struct ContentView: View {
    @State private var selectedStyle = "Kawaii"
    @State private var selectedExpression = "Blink"
    @State private var selectedAccessory = "None"
    @State private var sleepMode = false
    @State private var isRunning = false
    @State private var activityID: String?

    let styles = ["Kawaii", "Cat", "Mecha", "Odd Eye", "Rings", "Yuki"]
    let expressions = ["Blink", "Happy", "Sleepy", "Hearts", "Stars"]
    let accessories = ["None", "Medical", "Pirate", "Dark", "Cute"]

    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    private var currentState: EyesAttributes.ContentState {
        EyesAttributes.ContentState(
            style: selectedStyle,
            expression: sleepMode ? "Sleepy" : selectedExpression,
            accessory: selectedAccessory,
            isSleeping: sleepMode
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("✨👀✨")
                    .font(.system(size: 64))
                Text("Island Eyes")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("Free Dynamic Island anime eyes for iPhone")
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                Text("100% free • No login • No payments")
                    .font(.subheadline.bold())
                    .foregroundStyle(.yellow)

                Text(currentState.eyesText)
                    .font(.system(size: 64))
                    .padding(.horizontal, 44).padding(.vertical, 22)
                    .background(Color.black, in: Capsule())
                    .overlay(Capsule().stroke(LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .leading, endPoint: .trailing), lineWidth: 3))
                    .shadow(color: .purple.opacity(0.5), radius: 18, y: 8)
                Text(currentState.summaryText)
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.85))

                sectionTitle("Eye Style")
                chipGrid(options: styles, selection: $selectedStyle)

                sectionTitle("Expression")
                chipGrid(options: expressions, selection: $selectedExpression)
                Text("Expressions cycle automatically every 30 seconds while running.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))

                sectionTitle("Eyepatch Accessory")
                chipGrid(options: accessories, selection: $selectedAccessory)

                Toggle("💤 Fatigue Sleep Mode", isOn: $sleepMode)
                    .foregroundStyle(.white)
                    .tint(.pink)
                    .font(.headline)
                    .padding(.vertical, 4)

                HStack(spacing: 16) {
                    Button("Start") { startEyes() }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(isRunning)
                    Button("Stop") { stopEyes() }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                        .disabled(!isRunning)
                }

                if isRunning {
                    Text("Live Activity running — updating every 30 seconds")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            .padding()
        }
        .background(LinearGradient(colors: [Color(red: 0.11, green: 0.12, blue: 0.30), Color.purple, Color.pink.opacity(0.85)], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea())
        .onReceive(timer) { _ in
            guard isRunning else { return }
            advanceExpression()
            updateEyes()
        }
        .onChange(of: selectedStyle) { _, _ in updateEyes() }
        .onChange(of: selectedExpression) { _, _ in updateEyes() }
        .onChange(of: selectedAccessory) { _, _ in updateEyes() }
        .onChange(of: sleepMode) { _, isOn in
            if isOn { selectedExpression = "Sleepy" }
            updateEyes()
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func chipGrid(options: [String], selection: Binding<String>) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 8)], spacing: 8) {
            ForEach(options, id: \.self) { option in
                Button(option) {
                    selection.wrappedValue = option
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .foregroundStyle(.white)
                .background(
                    selection.wrappedValue == option
                        ? Color.pink.opacity(0.85)
                        : Color.white.opacity(0.18)
                )
                .clipShape(Capsule())
            }
        }
    }

    private func advanceExpression() {
        if sleepMode {
            selectedExpression = "Sleepy"
            return
        }
        let index = expressions.firstIndex(of: selectedExpression) ?? 0
        selectedExpression = expressions[(index + 1) % expressions.count]
    }

    private func startEyes() {
        let attributes = EyesAttributes(style: selectedStyle)
        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: currentState, staleDate: Date().addingTimeInterval(90)),
                pushType: nil
            )
            activityID = activity.id
            isRunning = true
        } catch {
            print("Failed to start Live Activity: \(error)")
        }
    }

    private func updateEyes() {
        guard isRunning else { return }
        let state = currentState
        let id = activityID
        Task {
            for activity in Activity<EyesAttributes>.activities where id == nil || activity.id == id {
                await activity.update(
                    ActivityContent(state: state, staleDate: Date().addingTimeInterval(90))
                )
            }
        }
    }

    private func stopEyes() {
        let id = activityID
        isRunning = false
        activityID = nil
        Task {
            for activity in Activity<EyesAttributes>.activities where id == nil || activity.id == id {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}

#Preview {
    ContentView()
}
