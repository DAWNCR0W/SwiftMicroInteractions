//
//  View+MicroInteractions.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import SwiftUI
import UIKit
import Combine

/// Environment key for micro-interaction configuration
struct MicroInteractionEnabledKey: EnvironmentKey {
    static let defaultValue: Bool = true
}

extension EnvironmentValues {
    /// Whether micro-interactions are enabled in this environment
    public var microInteractionsEnabled: Bool {
        get { self[MicroInteractionEnabledKey.self] }
        set { self[MicroInteractionEnabledKey.self] = newValue }
    }
}

/// SwiftUI view modifier for micro-interactions
public struct MicroInteractionModifier: ViewModifier {
    let interaction: MicroInteraction
    let trigger: MicroInteractionTrigger
    let intensity: Float
    let condition: () -> Bool
    let onCompletion: (() -> Void)?
    
    @State private var isTriggered = false
    @Environment(\.microInteractionsEnabled) private var isEnabled
    
    public init(
        interaction: MicroInteraction,
        trigger: MicroInteractionTrigger = .automatic,
        intensity: Float = 1.0,
        condition: @escaping () -> Bool = { true },
        onCompletion: (() -> Void)? = nil
    ) {
        self.interaction = interaction
        self.trigger = trigger
        self.intensity = intensity
        self.condition = condition
        self.onCompletion = onCompletion
    }
    
    public func body(content: Content) -> some View {
        content
            .background(
                MicroInteractionView(
                    interaction: interaction,
                    trigger: trigger,
                    intensity: intensity,
                    condition: condition,
                    isEnabled: isEnabled,
                    isTriggered: $isTriggered,
                    onCompletion: onCompletion
                )
            )
            .onReceive(Just(isTriggered)) { newValue in
                if newValue && trigger == .manual {
                    // Reset for next trigger
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        isTriggered = false
                    }
                }
            }
            .onDisappear {
                if trigger == .onDisappear && isEnabled && condition() {
                    // For onDisappear, we can trigger haptic and sound feedback
                    // but animations won't be visible as the view is being removed
                    playFeedback(for: interaction.feedbackType)
                    onCompletion?()
                }
            }
    }

    private func playFeedback(for feedbackType: FeedbackType) {
        switch feedbackType {
        case .haptic(let style):
            HapticEngine.shared.play(style)
        case .sound(let style):
            SoundEngine.shared.play(style)
        case .animation:
            break // Animations not possible on disappear
        case .combined(let types):
            for type in types {
                playFeedback(for: type)
            }
        }
    }
}

/// Trigger types for SwiftUI micro-interactions
public enum MicroInteractionTrigger {
    /// Triggers automatically based on the interaction type
    case automatic
    /// Triggers on tap
    case onTap
    /// Triggers on long press
    case onLongPress
    /// Triggers on appear
    case onAppear
    /// Triggers on disappear
    case onDisappear
    /// Manual trigger through binding
    case manual
}

/// UIViewRepresentable for SwiftUI micro-interactions
struct MicroInteractionView: UIViewRepresentable {
    let interaction: MicroInteraction
    let trigger: MicroInteractionTrigger
    let intensity: Float
    let condition: () -> Bool
    let isEnabled: Bool
    @Binding var isTriggered: Bool
    let onCompletion: (() -> Void)?
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        view.isUserInteractionEnabled = true
        
        setupTrigger(on: view, context: context)
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        if isTriggered && trigger == .manual {
            executeInteraction(on: uiView)
        }
    }
    
    private func setupTrigger(on view: UIView, context: Context) {
        switch trigger {
        case .automatic:
            setupAutomaticTrigger(on: view)
        case .onTap:
            let gesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap))
            view.addGestureRecognizer(gesture)
        case .onLongPress:
            let gesture = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLongPress))
            view.addGestureRecognizer(gesture)
        case .onAppear:
            DispatchQueue.main.async {
                self.executeInteraction(on: view)
            }
        case .onDisappear:
            // Handled in coordinator
            break
        case .manual:
            // Handled in updateUIView
            break
        }
    }
    
    private func setupAutomaticTrigger(on view: UIView) {
        switch interaction {
        case .tap:
            let gesture = UITapGestureRecognizer(target: self, action: #selector(Coordinator.handleTap))
            view.addGestureRecognizer(gesture)
        case .longPress:
            let gesture = UILongPressGestureRecognizer(target: self, action: #selector(Coordinator.handleLongPress))
            view.addGestureRecognizer(gesture)
        case .success, .failure, .warning, .loading:
            // These are typically triggered programmatically
            DispatchQueue.main.async {
                self.executeInteraction(on: view)
            }
        default:
            break
        }
    }
    
    private func executeInteraction(on view: UIView) {
        guard isEnabled && condition() else {
            onCompletion?()
            return
        }
        
        view.addMicroInteraction(interaction, completion: onCompletion)
            .withIntensity(intensity)
            .execute()
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        let parent: MicroInteractionView
        
        init(_ parent: MicroInteractionView) {
            self.parent = parent
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view else { return }
            parent.executeInteraction(on: view)
        }
        
        @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began, let view = gesture.view else { return }
            parent.executeInteraction(on: view)
        }
        
        deinit {
            // Note: onDisappear animations are challenging in SwiftUI due to view lifecycle.
            // The animation would not be visible as the view is already being removed.
            // Consider using onDisappear modifier with manual trigger instead.
        }
    }
}

// MARK: - View Extension

extension View {
    
    /// Add a micro-interaction to the view
    public func microInteraction(
        _ interaction: MicroInteraction,
        trigger: MicroInteractionTrigger = .automatic,
        intensity: Float = 1.0,
        condition: @escaping () -> Bool = { true },
        onCompletion: (() -> Void)? = nil
    ) -> some View {
        self.modifier(
            MicroInteractionModifier(
                interaction: interaction,
                trigger: trigger,
                intensity: intensity,
                condition: condition,
                onCompletion: onCompletion
            )
        )
    }
    
    /// Disable micro-interactions for this view hierarchy
    public func microInteractionsDisabled(_ disabled: Bool = true) -> some View {
        self.environment(\.microInteractionsEnabled, !disabled)
    }
}

// MARK: - Convenience modifiers for common controls

extension Button {
    
    /// Add tap interaction to button
    public func tapInteraction(
        intensity: Float = 1.0,
        onCompletion: (() -> Void)? = nil
    ) -> some View {
        self.microInteraction(
            .tap,
            trigger: .onTap,
            intensity: intensity,
            onCompletion: onCompletion
        )
    }
}

extension Toggle {
    
    /// Add toggle interaction
    public func toggleInteraction(
        intensity: Float = 1.0,
        onCompletion: (() -> Void)? = nil
    ) -> some View {
        self.microInteraction(
            .toggle,
            trigger: .automatic,
            intensity: intensity,
            onCompletion: onCompletion
        )
    }
}

// MARK: - Binding extension for manual triggering

extension Binding where Value == Bool {
    
    /// Trigger a micro-interaction when the binding becomes true
    public func triggersMicroInteraction(
        _ interaction: MicroInteraction,
        on view: some View,
        intensity: Float = 1.0,
        onCompletion: (() -> Void)? = nil
    ) -> some View {
        view.microInteraction(
            interaction,
            trigger: .manual,
            intensity: intensity,
            condition: { self.wrappedValue },
            onCompletion: {
                self.wrappedValue = false
                onCompletion?()
            }
        )
    }
}
