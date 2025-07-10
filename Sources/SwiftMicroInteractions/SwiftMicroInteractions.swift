//
//  SwiftMicroInteractions.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import Foundation
import UIKit

/// Main entry point for SwiftMicroInteractions library
public struct SwiftMicroInteractions {
    
    /// Library version
    public static let version = "1.0.0"
    
    /// Configure the micro-interactions system
    public static func configure(_ configuration: (MicroInteractionConfig) -> Void) {
        MicroInteractionConfig.configure(configuration)
    }
    
    /// Reset all settings to defaults
    public static func reset() {
        MicroInteractionConfig.shared.resetToDefaults()
    }
    
    /// Apply a predefined theme
    public static func applyTheme(_ theme: MicroInteractionTheme) {
        MicroInteractionConfig.shared.currentTheme = theme
    }
    
    /// Enable debug mode
    public static func enableDebugMode(_ enabled: Bool = true) {
        MicroInteractionConfig.shared.isDebugMode = enabled
    }
    
    /// Set analytics handler
    public static func setAnalyticsHandler(_ handler: ((MicroInteraction) -> Void)?) {
        MicroInteractionConfig.shared.analyticsHandler = handler
    }
    
    /// Preload custom sounds
    public static func preloadSound(fileName: String) {
        SoundEngine.shared.preloadCustomSound(fileName: fileName)
    }
    
    /// Clear sound cache
    public static func clearSoundCache() {
        SoundEngine.shared.clearCache()
    }
    
    /// Check if haptics are supported
    public static var isHapticsSupported: Bool {
        return HapticEngine.shared.isHapticsSupported
    }
    
    /// Quick configuration presets
    public struct Presets {
        
        /// Subtle configuration for minimal feedback
        public static func applySubtle() {
            SwiftMicroInteractions.configure { config in
                config.defaultIntensity = 0.5
                config.soundVolume = 0.3
                config.currentTheme = SubtleTheme()
            }
        }
        
        /// Energetic configuration for strong feedback
        public static func applyEnergetic() {
            SwiftMicroInteractions.configure { config in
                config.defaultIntensity = 0.9
                config.soundVolume = 0.7
                config.currentTheme = EnergeticTheme()
            }
        }
        
        /// Silent configuration (no sounds)
        public static func applySilent() {
            SwiftMicroInteractions.configure { config in
                config.isSoundEnabled = false
            }
        }
        
        /// Accessibility-friendly configuration
        public static func applyAccessible() {
            SwiftMicroInteractions.configure { config in
                config.respectSystemSettings = true
                config.defaultIntensity = 0.8
                config.soundVolume = 0.6
            }
        }
        
        /// Battery-saving configuration
        public static func applyBatterySaving() {
            SwiftMicroInteractions.configure { config in
                config.isBatteryConsciousMode = true
                config.isAdaptiveFeedbackEnabled = true
            }
        }
    }
}
