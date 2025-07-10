//
//  ContentView.swift
//  SwiftMicroInteractions Example
//
//  Created by DAWNCR0W on 2025-07-10.
//

import SwiftUI
import SwiftMicroInteractions

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            UIKitDemoView()
                .tabItem {
                    Label("UIKit", systemImage: "square.stack.3d.up")
                }
                .tag(0)
            
            SwiftUIDemoView()
                .tabItem {
                    Label("SwiftUI", systemImage: "swift")
                }
                .tag(1)
            
            ThemesView()
                .tabItem {
                    Label("Themes", systemImage: "paintbrush")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(3)
        }
        .microInteraction(.tap, trigger: .onTap)
    }
}

// MARK: - SwiftUI Demo View

struct SwiftUIDemoView: View {
    @State private var isToggled = false
    @State private var sliderValue: Double = 0.5
    @State private var showSuccess = false
    @State private var showFailure = false
    @State private var favoriteItems: Set<Int> = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Basic Interactions
                    GroupBox("Basic Interactions") {
                        VStack(spacing: 15) {
                            Button("Tap Me") {
                                print("Button tapped")
                            }
                            .buttonStyle(.borderedProminent)
                            .microInteraction(.tap)
                            
                            Text("Long Press Me")
                                .padding()
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                                .microInteraction(.longPress, trigger: .onLongPress)
                            
                            HStack {
                                Text("Swipe Me")
                                    .padding()
                                    .background(Color.purple.opacity(0.1))
                                    .cornerRadius(8)
                                    .microInteraction(.swipe)
                                
                                Spacer()
                            }
                        }
                    }
                    
                    // State Feedback
                    GroupBox("State Feedback") {
                        HStack(spacing: 15) {
                            Button("Success") {
                                showSuccess = true
                            }
                            .buttonStyle(.bordered)
                            .tint(.green)
                            .microInteraction(.success, trigger: .manual)
                            .onChange(of: showSuccess) { _ in
                                if showSuccess {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        showSuccess = false
                                    }
                                }
                            }
                            
                            Button("Failure") {
                                showFailure = true
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                            .microInteraction(.failure, trigger: .manual)
                            .onChange(of: showFailure) { _ in
                                if showFailure {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        showFailure = false
                                    }
                                }
                            }
                            
                            Button("Warning") {
                                // Action
                            }
                            .buttonStyle(.bordered)
                            .tint(.orange)
                            .microInteraction(.warning, trigger: .onTap)
                        }
                    }
                    
                    // Controls
                    GroupBox("Controls") {
                        VStack(spacing: 15) {
                            Toggle("Enable Feature", isOn: $isToggled)
                                .microInteraction(.toggle)
                            
                            HStack {
                                Text("Volume")
                                Slider(value: $sliderValue)
                                    .microInteraction(
                                        .custom(name: "slider", feedback: .haptic(.selection)),
                                        trigger: .automatic
                                    )
                            }
                        }
                    }
                    
                    // Grid of Items
                    GroupBox("Interactive Grid") {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) {
                            ForEach(0..<6) { index in
                                ItemView(
                                    index: index,
                                    isFavorite: favoriteItems.contains(index),
                                    onToggleFavorite: {
                                        if favoriteItems.contains(index) {
                                            favoriteItems.remove(index)
                                        } else {
                                            favoriteItems.insert(index)
                                        }
                                    }
                                )
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("SwiftUI Demo")
        }
    }
}

struct ItemView: View {
    let index: Int
    let isFavorite: Bool
    let onToggleFavorite: () -> Void
    
    var body: some View {
        VStack {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.title2)
                .foregroundColor(isFavorite ? .red : .gray)
            
            Text("Item \(index + 1)")
                .font(.caption)
        }
        .frame(width: 80, height: 80)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .onTapGesture {
            onToggleFavorite()
        }
        .microInteraction(.favorite, trigger: .onTap)
    }
}

// MARK: - UIKit Demo View

struct UIKitDemoView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIKitDemoViewController {
        return UIKitDemoViewController()
    }
    
    func updateUIViewController(_ uiViewController: UIKitDemoViewController, context: Context) {}
}

class UIKitDemoViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }
    
    private func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
        
        // Title
        let titleLabel = UILabel()
        titleLabel.text = "UIKit Demo"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        stackView.addArrangedSubview(titleLabel)
        
        // Buttons Section
        stackView.addArrangedSubview(createSectionLabel("Buttons"))
        
        let buttonStack = UIStackView()
        buttonStack.axis = .horizontal
        buttonStack.spacing = 10
        buttonStack.distribution = .fillEqually
        
        let tapButton = UIButton(type: .system)
        tapButton.setTitle("Tap", for: .normal)
        tapButton.backgroundColor = .systemBlue
        tapButton.setTitleColor(.white, for: .normal)
        tapButton.layer.cornerRadius = 8
        tapButton.addTapInteraction()
        buttonStack.addArrangedSubview(tapButton)
        
        let successButton = UIButton(type: .system)
        successButton.setTitle("Success", for: .normal)
        successButton.backgroundColor = .systemGreen
        successButton.setTitleColor(.white, for: .normal)
        successButton.layer.cornerRadius = 8
        successButton.addTarget(self, action: #selector(showSuccess), for: .touchUpInside)
        buttonStack.addArrangedSubview(successButton)
        
        let failureButton = UIButton(type: .system)
        failureButton.setTitle("Failure", for: .normal)
        failureButton.backgroundColor = .systemRed
        failureButton.setTitleColor(.white, for: .normal)
        failureButton.layer.cornerRadius = 8
        failureButton.addTarget(self, action: #selector(showFailure), for: .touchUpInside)
        buttonStack.addArrangedSubview(failureButton)
        
        stackView.addArrangedSubview(buttonStack)
        
        // Controls Section
        stackView.addArrangedSubview(createSectionLabel("Controls"))
        
        let toggle = UISwitch()
        toggle.addToggleInteraction()
        stackView.addArrangedSubview(toggle)
        
        let slider = UISlider()
        slider.addSlideInteraction()
        stackView.addArrangedSubview(slider)
        
        let segmentedControl = UISegmentedControl(items: ["One", "Two", "Three"])
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addSelectionInteraction()
        stackView.addArrangedSubview(segmentedControl)
        
        // Interactive Views Section
        stackView.addArrangedSubview(createSectionLabel("Interactive Views"))
        
        let tapView = UIView()
        tapView.backgroundColor = .systemPurple.withAlphaComponent(0.2)
        tapView.layer.cornerRadius = 12
        tapView.heightAnchor.constraint(equalToConstant: 80).isActive = true
        tapView.addMicroInteraction(.tap)
        
        let tapLabel = UILabel()
        tapLabel.text = "Tap Me"
        tapLabel.textAlignment = .center
        tapLabel.translatesAutoresizingMaskIntoConstraints = false
        tapView.addSubview(tapLabel)
        NSLayoutConstraint.activate([
            tapLabel.centerXAnchor.constraint(equalTo: tapView.centerXAnchor),
            tapLabel.centerYAnchor.constraint(equalTo: tapView.centerYAnchor)
        ])
        
        stackView.addArrangedSubview(tapView)
        
        // Long Press View
        let longPressView = UIView()
        longPressView.backgroundColor = .systemOrange.withAlphaComponent(0.2)
        longPressView.layer.cornerRadius = 12
        longPressView.heightAnchor.constraint(equalToConstant: 80).isActive = true
        longPressView.addMicroInteraction(.longPress)
        
        let longPressLabel = UILabel()
        longPressLabel.text = "Long Press Me"
        longPressLabel.textAlignment = .center
        longPressLabel.translatesAutoresizingMaskIntoConstraints = false
        longPressView.addSubview(longPressLabel)
        NSLayoutConstraint.activate([
            longPressLabel.centerXAnchor.constraint(equalTo: longPressView.centerXAnchor),
            longPressLabel.centerYAnchor.constraint(equalTo: longPressView.centerYAnchor)
        ])
        
        stackView.addArrangedSubview(longPressView)
    }
    
    private func createSectionLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 20, weight: .semibold)
        return label
    }
    
    @objc private func showSuccess(_ sender: UIButton) {
        sender.showSuccess()
    }
    
    @objc private func showFailure(_ sender: UIButton) {
        sender.showFailure()
    }
}

// MARK: - Themes View

struct ThemesView: View {
    @State private var selectedTheme = "Default"
    
    var body: some View {
        NavigationView {
            List {
                Section("Built-in Themes") {
                    ThemeRow(name: "Default", isSelected: selectedTheme == "Default") {
                        selectedTheme = "Default"
                        SwiftMicroInteractions.applyTheme(DefaultTheme())
                    }
                    
                    ThemeRow(name: "Subtle", isSelected: selectedTheme == "Subtle") {
                        selectedTheme = "Subtle"
                        SwiftMicroInteractions.applyTheme(SubtleTheme())
                    }
                    
                    ThemeRow(name: "Energetic", isSelected: selectedTheme == "Energetic") {
                        selectedTheme = "Energetic"
                        SwiftMicroInteractions.applyTheme(EnergeticTheme())
                    }
                }
                
                Section("Presets") {
                    Button("Apply Silent Mode") {
                        SwiftMicroInteractions.Presets.applySilent()
                    }
                    
                    Button("Apply Accessible Mode") {
                        SwiftMicroInteractions.Presets.applyAccessible()
                    }
                    
                    Button("Apply Battery Saving") {
                        SwiftMicroInteractions.Presets.applyBatterySaving()
                    }
                }
            }
            .navigationTitle("Themes")
        }
    }
}

struct ThemeRow: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        HStack {
            Text(name)
            Spacer()
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            action()
        }
        .microInteraction(.selection, trigger: .onTap)
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @AppStorage("hapticEnabled") private var isHapticEnabled = true
    @AppStorage("soundEnabled") private var isSoundEnabled = true
    @AppStorage("animationEnabled") private var isAnimationEnabled = true
    @AppStorage("debugMode") private var isDebugMode = false
    @AppStorage("adaptiveFeedback") private var isAdaptiveFeedback = true
    
    @State private var intensity: Double = 0.7
    @State private var volume: Double = 0.5
    
    var body: some View {
        NavigationView {
            Form {
                Section("Feedback Types") {
                    Toggle("Haptic Feedback", isOn: $isHapticEnabled)
                        .onChange(of: isHapticEnabled) { value in
                            SwiftMicroInteractions.configure { config in
                                config.isHapticEnabled = value
                            }
                        }
                    
                    Toggle("Sound Effects", isOn: $isSoundEnabled)
                        .onChange(of: isSoundEnabled) { value in
                            SwiftMicroInteractions.configure { config in
                                config.isSoundEnabled = value
                            }
                        }
                    
                    Toggle("Animations", isOn: $isAnimationEnabled)
                        .onChange(of: isAnimationEnabled) { value in
                            SwiftMicroInteractions.configure { config in
                                config.isAnimationEnabled = value
                            }
                        }
                }
                
                Section("Intensity") {
                    VStack {
                        HStack {
                            Text("Haptic Intensity")
                            Spacer()
                            Text("\(Int(intensity * 100))%")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $intensity, in: 0...1)
                            .onChange(of: intensity) { value in
                                SwiftMicroInteractions.configure { config in
                                    config.defaultIntensity = Float(value)
                                }
                            }
                    }
                    
                    VStack {
                        HStack {
                            Text("Sound Volume")
                            Spacer()
                            Text("\(Int(volume * 100))%")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $volume, in: 0...1)
                            .onChange(of: volume) { value in
                                SwiftMicroInteractions.configure { config in
                                    config.soundVolume = Float(value)
                                }
                            }
                    }
                }
                
                Section("Advanced") {
                    Toggle("Debug Mode", isOn: $isDebugMode)
                        .onChange(of: isDebugMode) { value in
                            SwiftMicroInteractions.enableDebugMode(value)
                        }
                    
                    Toggle("Adaptive Feedback", isOn: $isAdaptiveFeedback)
                        .onChange(of: isAdaptiveFeedback) { value in
                            SwiftMicroInteractions.configure { config in
                                config.isAdaptiveFeedbackEnabled = value
                            }
                        }
                }
                
                Section {
                    Button("Reset to Defaults") {
                        SwiftMicroInteractions.reset()
                        isHapticEnabled = true
                        isSoundEnabled = true
                        isAnimationEnabled = true
                        isDebugMode = false
                        isAdaptiveFeedback = true
                        intensity = 0.7
                        volume = 0.5
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// MARK: - App Entry Point

@main
struct ExampleApp: App {
    init() {
        // Initial configuration
        SwiftMicroInteractions.configure { config in
            config.respectSystemSettings = true
            config.analyticsHandler = { interaction in
                print("[Analytics] Interaction: \(interaction.name)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
