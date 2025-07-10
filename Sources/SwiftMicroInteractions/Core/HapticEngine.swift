//
//  HapticEngine.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import UIKit
import CoreHaptics

/// Engine responsible for providing haptic feedback
public final class HapticEngine {
    
    /// Shared instance of the haptic engine
    public static let shared = HapticEngine()
    
    /// Core Haptics engine for custom haptics
    private var engine: CHHapticEngine?
    
    /// Feedback generators
    private let lightImpactGenerator = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpactGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let selectionGenerator = UISelectionFeedbackGenerator()
    private let notificationGenerator = UINotificationFeedbackGenerator()
    
    /// Whether haptics are supported on the current device
    public var isHapticsSupported: Bool {
        return CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }
    
    private init() {
        setupHapticEngine()
        prepareGenerators()
    }
    
    /// Setup the Core Haptics engine
    private func setupHapticEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        
        do {
            engine = try CHHapticEngine()
            try engine?.start()
            
            // Add handlers for engine lifecycle
            engine?.stoppedHandler = { [weak self] reason in
                print("Haptic engine stopped: \(reason.rawValue)")
                self?.restartEngine()
            }
            
            engine?.resetHandler = { [weak self] in
                self?.restartEngine()
            }
            
        } catch {
            print("Failed to create haptic engine: \(error)")
        }
    }
    
    /// Restart the haptic engine
    private func restartEngine() {
        do {
            try engine?.start()
        } catch {
            print("Failed to restart haptic engine: \(error)")
        }
    }
    
    /// Prepare feedback generators to minimize latency
    private func prepareGenerators() {
        lightImpactGenerator.prepare()
        mediumImpactGenerator.prepare()
        heavyImpactGenerator.prepare()
        selectionGenerator.prepare()
        notificationGenerator.prepare()
    }
    
    /// Play haptic feedback for the given style
    public func play(_ style: HapticStyle) {
        guard MicroInteractionConfig.shared.isHapticEnabled else { return }
        
        switch style {
        case .light:
            lightImpactGenerator.impactOccurred()
            lightImpactGenerator.prepare()
            
        case .medium:
            mediumImpactGenerator.impactOccurred()
            mediumImpactGenerator.prepare()
            
        case .heavy:
            heavyImpactGenerator.impactOccurred()
            heavyImpactGenerator.prepare()
            
        case .selection:
            selectionGenerator.selectionChanged()
            selectionGenerator.prepare()
            
        case .success:
            notificationGenerator.notificationOccurred(.success)
            notificationGenerator.prepare()
            
        case .warning:
            notificationGenerator.notificationOccurred(.warning)
            notificationGenerator.prepare()
            
        case .error:
            notificationGenerator.notificationOccurred(.error)
            notificationGenerator.prepare()
            
        case .custom(let intensity, let sharpness):
            playCustomHaptic(intensity: intensity, sharpness: sharpness)
        }
    }
    
    /// Play custom haptic with specified parameters
    private func playCustomHaptic(intensity: Float, sharpness: Float) {
        guard let engine = engine else {
            // Fallback to standard haptic if custom engine unavailable
            let fallbackIntensity = intensity
            if fallbackIntensity < 0.33 {
                lightImpactGenerator.impactOccurred()
            } else if fallbackIntensity < 0.66 {
                mediumImpactGenerator.impactOccurred()
            } else {
                heavyImpactGenerator.impactOccurred()
            }
            return
        }
        
        do {
            let clampedIntensity = max(0, min(1, intensity))
            let clampedSharpness = max(0, min(1, sharpness))
            
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: clampedIntensity),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: clampedSharpness)
                ],
                relativeTime: 0
            )
            
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            print("Failed to play custom haptic: \(error)")
        }
    }
}
