//
//  DefaultTheme.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import UIKit

/// Default theme implementation for micro-interactions
public struct DefaultTheme: MicroInteractionTheme {
    
    // MARK: - Feedback configurations
    
    public var tapFeedback: FeedbackType {
        .combined([
            .haptic(.light),
            .sound(.tap)
        ])
    }
    
    public var successFeedback: FeedbackType {
        .combined([
            .haptic(.success),
            .sound(.success),
            .animation(.bounce)
        ])
    }
    
    public var errorFeedback: FeedbackType {
        .combined([
            .haptic(.error),
            .sound(.failure),
            .animation(.shake)
        ])
    }
    
    public var warningFeedback: FeedbackType {
        .combined([
            .haptic(.warning),
            .sound(.warning),
            .animation(.flash)
        ])
    }
    
    // MARK: - Colors
    
    public var successColor: UIColor {
        UIColor.systemGreen
    }
    
    public var errorColor: UIColor {
        UIColor.systemRed
    }
    
    public var warningColor: UIColor {
        UIColor.systemOrange
    }
    
    public var primaryColor: UIColor {
        UIColor.systemBlue
    }
    
    public var flashColor: UIColor {
        UIColor.white.withAlphaComponent(0.8)
    }
    
    public var rippleColor: UIColor {
        UIColor.systemBlue.withAlphaComponent(0.3)
    }
    
    // MARK: - Animation parameters
    
    public var animationDuration: TimeInterval {
        0.3
    }
    
    public var animationDamping: CGFloat {
        0.7
    }
    
    public var animationVelocity: CGFloat {
        0.0
    }
    
    // MARK: - Haptic parameters
    
    public var hapticIntensity: Float {
        0.7
    }
    
    public var hapticSharpness: Float {
        0.5
    }
    
    // MARK: - Sound parameters
    
    public var soundVolume: Float {
        0.5
    }
    
    public var preferredSoundStyle: SoundStyle {
        .tap
    }
    
    public init() {}
}

/// A subtle theme with lighter feedback
public struct SubtleTheme: MicroInteractionTheme {
    
    public var tapFeedback: FeedbackType {
        .haptic(.light)
    }
    
    public var successFeedback: FeedbackType {
        .combined([
            .haptic(.light),
            .animation(.pulse)
        ])
    }
    
    public var errorFeedback: FeedbackType {
        .combined([
            .haptic(.medium),
            .animation(.shake)
        ])
    }
    
    public var warningFeedback: FeedbackType {
        .animation(.flash)
    }
    
    public var successColor: UIColor {
        UIColor.systemGreen.withAlphaComponent(0.8)
    }
    
    public var errorColor: UIColor {
        UIColor.systemRed.withAlphaComponent(0.8)
    }
    
    public var warningColor: UIColor {
        UIColor.systemOrange.withAlphaComponent(0.8)
    }
    
    public var primaryColor: UIColor {
        UIColor.systemBlue.withAlphaComponent(0.8)
    }
    
    public var flashColor: UIColor {
        UIColor.white.withAlphaComponent(0.5)
    }
    
    public var rippleColor: UIColor {
        UIColor.systemGray.withAlphaComponent(0.2)
    }
    
    public var animationDuration: TimeInterval {
        0.25
    }
    
    public var animationDamping: CGFloat {
        0.8
    }
    
    public var animationVelocity: CGFloat {
        0.0
    }
    
    public var hapticIntensity: Float {
        0.5
    }
    
    public var hapticSharpness: Float {
        0.3
    }
    
    public var soundVolume: Float {
        0.3
    }
    
    public var preferredSoundStyle: SoundStyle {
        .click
    }
    
    public init() {}
}

/// An energetic theme with stronger feedback
public struct EnergeticTheme: MicroInteractionTheme {
    
    public var tapFeedback: FeedbackType {
        .combined([
            .haptic(.medium),
            .sound(.pop),
            .animation(.bounce)
        ])
    }
    
    public var successFeedback: FeedbackType {
        .combined([
            .haptic(.heavy),
            .sound(.success),
            .animation(.elastic)
        ])
    }
    
    public var errorFeedback: FeedbackType {
        .combined([
            .haptic(.error),
            .sound(.failure),
            .animation(.shake)
        ])
    }
    
    public var warningFeedback: FeedbackType {
        .combined([
            .haptic(.warning),
            .sound(.warning),
            .animation(.pulse)
        ])
    }
    
    public var successColor: UIColor {
        UIColor.systemGreen
    }
    
    public var errorColor: UIColor {
        UIColor.systemRed
    }
    
    public var warningColor: UIColor {
        UIColor.systemOrange
    }
    
    public var primaryColor: UIColor {
        UIColor.systemPurple
    }
    
    public var flashColor: UIColor {
        UIColor.yellow.withAlphaComponent(0.9)
    }
    
    public var rippleColor: UIColor {
        UIColor.systemPurple.withAlphaComponent(0.4)
    }
    
    public var animationDuration: TimeInterval {
        0.4
    }
    
    public var animationDamping: CGFloat {
        0.5
    }
    
    public var animationVelocity: CGFloat {
        0.5
    }
    
    public var hapticIntensity: Float {
        0.9
    }
    
    public var hapticSharpness: Float {
        0.7
    }
    
    public var soundVolume: Float {
        0.7
    }
    
    public var preferredSoundStyle: SoundStyle {
        .pop
    }
    
    public init() {}
}
