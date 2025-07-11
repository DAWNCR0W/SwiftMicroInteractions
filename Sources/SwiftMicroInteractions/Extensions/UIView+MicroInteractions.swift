//
//  UIView+MicroInteractions.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import UIKit

/// Builder pattern for configuring micro-interactions
public class MicroInteractionBuilder {
    private let view: UIView
    private let interaction: MicroInteraction
    private var delay: TimeInterval = 0
    private var intensity: Float = 1.0
    private var condition: (() -> Bool)?
    private var completion: (() -> Void)?
    
    init(view: UIView, interaction: MicroInteraction) {
        self.view = view
        self.interaction = interaction
    }
    
    /// Add a delay before executing the interaction
    @discardableResult
    public func withDelay(_ delay: TimeInterval) -> MicroInteractionBuilder {
        self.delay = delay
        return self
    }
    
    /// Set the intensity of the interaction (0.0 - 1.0)
    @discardableResult
    public func withIntensity(_ intensity: Float) -> MicroInteractionBuilder {
        self.intensity = max(0, min(1, intensity))
        return self
    }
    
    /// Add a condition that must be true for the interaction to execute
    @discardableResult
    public func withCondition(_ condition: @escaping () -> Bool) -> MicroInteractionBuilder {
        self.condition = condition
        return self
    }
    
    /// Add a completion handler
    @discardableResult
    public func withCompletion(_ completion: @escaping () -> Void) -> MicroInteractionBuilder {
        self.completion = completion
        return self
    }
    
    /// Execute the configured interaction
    public func execute() {
        // Check condition if provided
        if let condition = condition, !condition() {
            completion?()
            return
        }
        
        // Apply delay if needed
        if delay > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.performInteraction()
            }
        } else {
            performInteraction()
        }
    }
    
    private func performInteraction() {
        // Track the interaction
        MicroInteractionConfig.shared.trackInteraction(interaction)
        
        // Get adaptive intensity
        let adaptiveIntensity = MicroInteractionConfig.shared.adaptiveIntensity(for: interaction)
        let finalIntensity = adaptiveIntensity * intensity
        
        // Execute feedback based on type
        executeFeedback(interaction.feedbackType, intensity: finalIntensity)
        
        // Show debug indicator if enabled
        if MicroInteractionConfig.shared.isDebugMode {
            showDebugIndicator()
        }
    }
    
    private func executeFeedback(_ feedbackType: FeedbackType, intensity: Float) {
        switch feedbackType {
        case .haptic(let style):
            executeHaptic(style, intensity: intensity)
            completion?()
            
        case .sound(let style):
            SoundEngine.shared.play(style)
            completion?()
            
        case .animation(let style):
            AnimationEngine.shared.animate(view, style: style, completion: completion)
            
        case .combined(let feedbacks):
            var hasAnimation = false
            for feedback in feedbacks {
                if case .animation = feedback {
                    hasAnimation = true
                }
                executeFeedback(feedback, intensity: intensity)
            }
            // If no animation, call completion
            if !hasAnimation {
                completion?()
            }
        }
    }
    
    private func executeHaptic(_ style: HapticStyle, intensity: Float) {
        // Apply intensity modifier to custom haptics
        if case .custom(let baseIntensity, let sharpness) = style {
            HapticEngine.shared.play(.custom(intensity: baseIntensity * intensity, sharpness: sharpness))
        } else {
            HapticEngine.shared.play(style)
        }
    }
    
    private func showDebugIndicator() {
        let debugView = UIView(frame: view.bounds)
        debugView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.3)
        debugView.isUserInteractionEnabled = false
        debugView.layer.borderColor = UIColor.systemBlue.cgColor
        debugView.layer.borderWidth = 2
        
        view.addSubview(debugView)
        
        UIView.animate(withDuration: 0.5, animations: {
            debugView.alpha = 0
        }) { _ in
            debugView.removeFromSuperview()
        }
    }
}

// MARK: - UIView Extension

extension UIView {
    
    private struct AssociatedKeys {
        static var microInteractionHandlers: UInt8 = 0
    }
    
    private var microInteractionHandlers: [String: Any] {
        get {
            assert(Thread.isMainThread, "UI operations must be performed on the main thread")
            return objc_getAssociatedObject(self, &AssociatedKeys.microInteractionHandlers) as? [String: Any] ?? [:]
        }
        set {
            assert(Thread.isMainThread, "UI operations must be performed on the main thread")
            objc_setAssociatedObject(self, &AssociatedKeys.microInteractionHandlers, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
    
    /// Add a micro-interaction to the view
    @discardableResult
    public func addMicroInteraction(_ interaction: MicroInteraction, completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        assert(Thread.isMainThread, "UI operations must be performed on the main thread")
        let builder = MicroInteractionBuilder(view: self, interaction: interaction)
        
        if let completion = completion {
            builder.withCompletion(completion)
        }
        
        // For immediate execution interactions
        switch interaction {
        case .success, .failure, .warning, .loading:
            builder.execute()
        default:
            // Store for gesture-based interactions
            setupGestureIfNeeded(for: interaction, builder: builder)
        }
        
        return builder
    }
    
    /// Trigger a micro-interaction programmatically
    public func triggerMicroInteraction(_ interaction: MicroInteraction, completion: (() -> Void)? = nil) {
        let builder = MicroInteractionBuilder(view: self, interaction: interaction)
        if let completion = completion {
            builder.withCompletion(completion)
        }
        builder.execute()
    }
    
    private func setupGestureIfNeeded(for interaction: MicroInteraction, builder: MicroInteractionBuilder) {
        switch interaction {
        case .tap:
            setupTapGesture(builder: builder)
        case .longPress:
            setupLongPressGesture(builder: builder)
        case .swipe:
            setupSwipeGesture(builder: builder)
        default:
            break
        }
    }
    
    private func setupTapGesture(builder: MicroInteractionBuilder) {
        let gesture = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture(_:)))
        addGestureRecognizer(gesture)
        microInteractionHandlers["tap"] = builder
        isUserInteractionEnabled = true
    }
    
    private func setupLongPressGesture(builder: MicroInteractionBuilder) {
        let gesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPressGesture(_:)))
        addGestureRecognizer(gesture)
        microInteractionHandlers["longPress"] = builder
        isUserInteractionEnabled = true
    }
    
    private func setupSwipeGesture(builder: MicroInteractionBuilder) {
        let directions: [UISwipeGestureRecognizer.Direction] = [.left, .right, .up, .down]
        for direction in directions {
            let gesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeGesture(_:)))
            gesture.direction = direction
            addGestureRecognizer(gesture)
        }
        microInteractionHandlers["swipe"] = builder
        isUserInteractionEnabled = true
    }
    
    @objc private func handleTapGesture(_ gesture: UITapGestureRecognizer) {
        if let builder = microInteractionHandlers["tap"] as? MicroInteractionBuilder {
            builder.execute()
        }
    }
    
    @objc private func handleLongPressGesture(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        if let builder = microInteractionHandlers["longPress"] as? MicroInteractionBuilder {
            builder.execute()
        }
    }
    
    @objc private func handleSwipeGesture(_ gesture: UISwipeGestureRecognizer) {
        if let builder = microInteractionHandlers["swipe"] as? MicroInteractionBuilder {
            builder.execute()
        }
    }
    
    /// Remove all micro-interactions from the view
    @objc public func removeAllMicroInteractions() {
        microInteractionHandlers.removeAll()
        
        // Remove gesture recognizers added by micro-interactions
        gestureRecognizers?.forEach { gesture in
            if gesture is UITapGestureRecognizer ||
               gesture is UILongPressGestureRecognizer ||
               gesture is UISwipeGestureRecognizer {
                removeGestureRecognizer(gesture)
            }
        }
    }
}
