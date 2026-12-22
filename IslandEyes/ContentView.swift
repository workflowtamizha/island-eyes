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
    @State private var drift = false
    @State private var pulse = false

    let styles = ["Kawaii", "Cat", "Mecha", "Odd Eye", "Rings", "Yuki"]
    let expressions = ["Blink", "Happy", "Sleepy", "Hearts", "Stars"]
    let accessories = ["None", "Medical", "Pirate", "Dark", "Cute"]

    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    /// Original rotating palette so every chip carries its own candy gradient.
    private let chipPalettes: [[Color]] = [
        [.pink, .orange],
        [.cyan, .blue],
        [.purple, .pink],
        [.mint, .teal],
        [.orange, .yellow],
        [.indigo, .cyan]
    ]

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
            VStack(spacing: 22) {
                header
                preview
                sectionCard(title: "Eye Style", icon: "eye.fill",
                            colors: [.cyan, .blue]) {
                    chipGrid(options: styles, selection: $selectedStyle)
                }
                sectionCard(title: "Expression", icon: "face.smiling.fill",
                            colors: [.pink, .orange]) {
                    chipGrid(options: expressions, selection: $selectedExpression)
                    Text("Expressions cycle automatically every 30 seconds while running.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                sectionCard(title: "Eyepatch Accessory", icon: "sparkles",
                            colors: [.purple, .pink]) {
                    chipGrid(options: accessories, selection: $selectedAccessory)
                }
                sleepCard
                actionButtons
                if isRunning {
                    runningBadge
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background { ambientBackground }
        .onAppear {
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                drift = true
            }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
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

    // MARK: - Ambient background

    private var ambientBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.08, blue: 0.24),
                    Color(red: 0.32, green: 0.12, blue: 0.52),
                    Color(red: 0.72, green: 0.20, blue: 0.48)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            orb(colors: [.cyan, .blue], size: 320,
                x: drift ? -110 : -170, y: drift ? -300 : -360, opacity: 0.55)
            orb(colors: [.pink, .orange], size: 300,
                x: drift ? 180 : 120, y: drift ? -140 : -60, opacity: 0.50)
            orb(colors: [.purple, .indigo], size: 340,
                x: drift ? -150 : -90, y: drift ? 300 : 380, opacity: 0.55)
            orb(colors: [.mint, .cyan], size: 220,
                x: drift ? 130 : 190, y: drift ? 430 : 360, opacity: 0.35)
            sparkle(x: -140, y: -300, size: 16)
            sparkle(x: 150, y: -210, size: 12)
            sparkle(x: 120, y: 240, size: 14)
            sparkle(x: -160, y: 120, size: 10)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func orb(colors: [Color], size: CGFloat,
                     x: CGFloat, y: CGFloat, opacity: Double) -> some View {
        Circle()
            .fill(LinearGradient(colors: colors,
                                 startPoint: .topLeading,
                                 endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .opacity(opacity)
            .blur(radius: 55)
            .offset(x: x, y: y)
    }

    private func sparkle(x: CGFloat, y: CGFloat, size: CGFloat) -> some View {
        Image(systemName: "sparkle")
            .font(.system(size: size))
            .foregroundStyle(.white.opacity(pulse ? 0.9 : 0.35))
            .scaleEffect(pulse ? 1.25 : 0.8)
            .offset(x: x, y: y)
    }

    // MARK: - Header & preview

    private var header: some View {
        VStack(spacing: 10) {
            Text("✨👀✨")
                .font(.system(size: 56))
                .shadow(color: .pink.opacity(0.65), radius: 16, y: 6)
            Text("Island Eyes")
                .font(.system(size: 42, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.white, .cyan.opacity(0.9), .pink.opacity(0.95)],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .shadow(color: .purple.opacity(0.55), radius: 14, y: 5)
            Text("Free Dynamic Island anime eyes for iPhone")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white.opacity(0.88))
                .multilineTextAlignment(.center)
            Text("100% FREE  •  NO LOGIN  •  NO PAYMENTS")
                .font(.caption.weight(.heavy))
                .kerning(0.6)
                .foregroundStyle(.yellow)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.14), in: Capsule())
                .overlay(
                    Capsule().stroke(
                        LinearGradient(colors: [.yellow.opacity(0.9), .pink.opacity(0.9)],
                                       startPoint: .leading, endPoint: .trailing),
                        lineWidth: 1.2
                    )
                )
        }
    }

    private var preview: some View {
        VStack(spacing: 14) {
            HStack(spacing: 7) {
                Circle()
                    .fill(isRunning ? Color.green : Color.white.opacity(0.55))
                    .frame(width: 9, height: 9)
                    .scaleEffect(isRunning && pulse ? 1.45 : 1)
                    .shadow(color: isRunning ? .green.opacity(0.9) : .clear, radius: 6)
                Text(isRunning ? "LIVE ON YOUR ISLAND" : "LIVE PREVIEW")
                    .font(.caption.weight(.heavy))
                    .kerning(1.4)
                    .foregroundStyle(.white.opacity(0.85))
            }

            ZStack {
                Capsule()
                    .fill(
                        LinearGradient(colors: [.cyan, .purple, .pink, .orange],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: 252, height: 116)
                    .blur(radius: 26)
                    .opacity(pulse ? 0.85 : 0.55)

                Text(currentState.eyesText)
                    .font(.system(size: 58))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 46)
                    .padding(.vertical, 24)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.05, green: 0.05, blue: 0.14), .black,
                                     Color(red: 0.16, green: 0.06, blue: 0.24)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        in: Capsule()
                    )
                    .overlay(
                        Capsule().stroke(
                            LinearGradient(colors: [.cyan, .purple, .pink, .orange],
                                           startPoint: .leading, endPoint: .trailing),
                            lineWidth: 3.5
                        )
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.28), lineWidth: 1)
                            .padding(5)
                    )
                    .shadow(color: .cyan.opacity(0.55), radius: 20, y: 6)
                    .shadow(color: .pink.opacity(0.55), radius: 26, y: 12)
                    .animation(.spring(response: 0.4, dampingFraction: 0.75),
                               value: currentState.eyesText)
            }

            Text(currentState.summaryText)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(Color.white.opacity(0.16), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
                .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
        }
        .padding(.vertical, 6)
    }

    // MARK: - Glass section cards & chips

    private func sectionCard<Content: View>(
        title: String, icon: String, colors: [Color],
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(
                        LinearGradient(colors: colors,
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: Circle()
                    )
                    .shadow(color: colors.first?.opacity(0.65) ?? .clear, radius: 9, y: 4)
                Text(title)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Spacer()
            }
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .background(Color.white.opacity(0.10),
                    in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(
                    LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.12),
                                            colors.first?.opacity(0.55) ?? .white.opacity(0.2)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1.2
                )
        )
        .shadow(color: .black.opacity(0.28), radius: 18, y: 10)
    }

    @ViewBuilder
    private func chipGrid(options: [String], selection: Binding<String>) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
            ForEach(options.indices, id: \.self) { index in
                chip(option: options[index],
                     palette: chipPalettes[index % chipPalettes.count],
                     isSelected: selection.wrappedValue == options[index]) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                        selection.wrappedValue = options[index]
                    }
                }
            }
        }
    }

    private func chip(option: String, palette: [Color],
                      isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14, weight: .bold))
                    .opacity(isSelected ? 1 : 0.45)
                Text(option)
                    .font(.subheadline.weight(isSelected ? .heavy : .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background {
                if isSelected {
                    Capsule().fill(
                        LinearGradient(colors: palette,
                                       startPoint: .leading, endPoint: .trailing)
                    )
                } else {
                    Capsule().fill(Color.white.opacity(0.14))
                }
            }
            .overlay(
                Capsule().stroke(
                    isSelected ? Color.white.opacity(0.9) : Color.white.opacity(0.30),
                    lineWidth: isSelected ? 1.6 : 1
                )
            )
            .shadow(color: isSelected ? (palette.first?.opacity(0.70) ?? .clear) : .clear,
                    radius: 12, y: 5)
            .scaleEffect(isSelected ? 1.04 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var sleepCard: some View {
        HStack(spacing: 13) {
            Image(systemName: "moon.zzz.fill")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(
                    LinearGradient(colors: [.indigo, .purple],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: Circle()
                )
                .shadow(color: .purple.opacity(0.65), radius: 10, y: 4)
            VStack(alignment: .leading, spacing: 2) {
                Text("💤 Fatigue Sleep Mode")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                Text("Restful sleepy eyes, right on your Island")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
            }
            Spacer()
            Toggle("", isOn: $sleepMode)
                .labelsHidden()
                .tint(.pink)
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .background(Color.white.opacity(0.10),
                    in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(
                    LinearGradient(colors: [.white.opacity(0.55), .purple.opacity(0.55)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1.2
                )
        )
        .shadow(color: .black.opacity(0.28), radius: 18, y: 10)
    }

    // MARK: - Actions

    private var actionButtons: some View {
        HStack(spacing: 14) {
            gradientButton(title: "Start", icon: "play.fill",
                           colors: [.green, .mint, .cyan],
                           isEnabled: !isRunning) {
                startEyes()
            }
            gradientButton(title: "Stop", icon: "stop.fill",
                           colors: [.pink, .red, .orange],
                           isEnabled: isRunning) {
                stopEyes()
            }
        }
    }

    private func gradientButton(title: String, icon: String, colors: [Color],
                                isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .heavy))
                Text(title)
                    .font(.title3.weight(.heavy))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(
                LinearGradient(colors: colors,
                               startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 22, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.65), lineWidth: 1.2)
            )
            .shadow(color: isEnabled ? (colors.first?.opacity(0.65) ?? .clear) : .clear,
                    radius: 16, y: 8)
            .opacity(isEnabled ? 1 : 0.42)
            .saturation(isEnabled ? 1 : 0.35)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }

    private var runningBadge: some View {
        HStack(spacing: 8) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 13, weight: .bold))
            Text("Live Activity running — updating every 30 seconds")
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            LinearGradient(colors: [.teal.opacity(0.85), .blue.opacity(0.85)],
                           startPoint: .leading, endPoint: .trailing),
            in: Capsule()
        )
        .overlay(Capsule().stroke(Color.white.opacity(0.5), lineWidth: 1))
        .shadow(color: .cyan.opacity(0.5), radius: 12, y: 5)
    }

    // MARK: - Live Activity logic (unchanged)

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
