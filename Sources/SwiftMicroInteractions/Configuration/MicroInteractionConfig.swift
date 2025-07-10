//
//  MicroInteractionConfig.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import Foundation
import UIKit

/// Global configuration for micro-interactions
public final class MicroInteractionConfig {
    
    /// Shared configuration instance
    public static let shared = MicroInteractionConfig()
    
    /// Whether haptic feedback is enabled
    public var isHapticEnabled: Bool = true
    
    /// Whether sound feedback is enabled
    public var isSoundEnabled: Bool = true
    
    /// Whether animations are enabled
    public var isAnimationEnabled: Bool = true
    
    /// Default haptic intensity (0.0 - 1.0)
    public var defaultIntensity: Float = 0.7
    
    /// Sound volume (0.0 - 1.0)
    public var soundVolume: Float = 0.5
    
    /// Whether to respect system accessibility settings
    public var respectSystemSettings: Bool = true {
        didSet {
            if respectSystemSettings {
                updateFromSystemSettings()
            }
        }
    }
    
    /// Current theme
    public var currentTheme: MicroInteractionTheme = DefaultTheme()
    
    /// Analytics handler for tracking interactions
    public var analyticsHandler: ((MicroInteraction) -> Void)?
    
    /// Debug mode shows visual indicators for all interactions
    public var isDebugMode: Bool = false
    
    /// Battery-conscious mode reduces feedback intensity
    public var isBatteryConsciousMode: Bool = false {
        didSet {
            if isBatteryConsciousMode {
                applyBatteryConsciousSettings()
            }
        }
    }
    
    /// Adaptive feedback based on usage patterns
    public var isAdaptiveFeedbackEnabled: Bool = true
    
    /// Storage for adaptive feedback data
    private let adaptiveStorage = UserDefaults.standard
    private let adaptiveStorageKey = "com.swiftmicrointeractions.adaptiveData"
    
    /// Interaction frequency tracking
    private var interactionFrequency: [String: Int] = [:]
    
    private init() {
        loadAdaptiveData()
        updateFromSystemSettings()
        observeSystemSettings()
    }
    
    /// Configure the micro-interactions system
    public static func configure(_ configuration: (MicroInteractionConfig) -> Void) {
        configuration(shared)
    }
    
    /// Update settings from system accessibility preferences
    private func updateFromSystemSettings() {
        guard respectSystemSettings else { return }
        
        // Check reduce motion setting
        if UIAccessibility.isReduceMotionEnabled {
            isAnimationEnabled = false
        }
        
        // Check audio settings
        if UIAccessibility.isVoiceOverRunning {
            // Increase haptic feedback when VoiceOver is active
            defaultIntensity = 0.9
        }
    }
    
    /// Apply battery-conscious settings
    private func applyBatteryConsciousSettings() {
        defaultIntensity = 0.5
        soundVolume = 0.3
        // Reduce animation complexity is handled in AnimationEngine
    }
    
    /// Observe system setting changes
    private func observeSystemSettings() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(accessibilitySettingsChanged),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(accessibilitySettingsChanged),
            name: UIAccessibility.voiceOverStatusDidChangeNotification,
            object: nil
        )
    }
    
    @objc private func accessibilitySettingsChanged() {
        updateFromSystemSettings()
    }
    
    /// Track interaction for adaptive feedback
    public func trackInteraction(_ interaction: MicroInteraction) {
        guard isAdaptiveFeedbackEnabled else { return }
        
        let key = interaction.name
        interactionFrequency[key] = (interactionFrequency[key] ?? 0) + 1
        
        // Call analytics handler if set
        analyticsHandler?(interaction)
        
        // Save adaptive data periodically
        if interactionFrequency.values.reduce(0, +) % 10 == 0 {
            saveAdaptiveData()
        }
    }
    
    /// Get adaptive intensity for an interaction
    public func adaptiveIntensity(for interaction: MicroInteraction) -> Float {
        guard isAdaptiveFeedbackEnabled else { return defaultIntensity }
        
        let frequency = interactionFrequency[interaction.name] ?? 0
        
        // Reduce intensity for frequently used interactions
        if frequency > 100 {
            return defaultIntensity * 0.7
        } else if frequency > 50 {
            return defaultIntensity * 0.85
        }
        
        return defaultIntensity
    }
    
    /// Save adaptive data to UserDefaults
    private func saveAdaptiveData() {
        adaptiveStorage.set(interactionFrequency, forKey: adaptiveStorageKey)
    }
    
    /// Load adaptive data from UserDefaults
    private func loadAdaptiveData() {
        if let data = adaptiveStorage.dictionary(forKey: adaptiveStorageKey) as? [String: Int] {
            interactionFrequency = data
        }
    }
    
    /// Reset all settings to defaults
    public func resetToDefaults() {
        isHapticEnabled = true
        isSoundEnabled = true
        isAnimationEnabled = true
        defaultIntensity = 0.7
        soundVolume = 0.5
        respectSystemSettings = true
        currentTheme = DefaultTheme()
        isDebugMode = false
        isBatteryConsciousMode = false
        isAdaptiveFeedbackEnabled = true
        interactionFrequency.removeAll()
        saveAdaptiveData()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
