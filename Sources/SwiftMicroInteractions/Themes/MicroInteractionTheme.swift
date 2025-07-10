//
//  MicroInteractionTheme.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import UIKit

/// Protocol defining a theme for micro-interactions
public protocol MicroInteractionTheme {
    // Feedback configurations
    var tapFeedback: FeedbackType { get }
    var successFeedback: FeedbackType { get }
    var errorFeedback: FeedbackType { get }
    var warningFeedback: FeedbackType { get }
    
    // Colors
    var successColor: UIColor { get }
    var errorColor: UIColor { get }
    var warningColor: UIColor { get }
    var primaryColor: UIColor { get }
    var flashColor: UIColor { get }
    var rippleColor: UIColor { get }
    
    // Animation parameters
    var animationDuration: TimeInterval { get }
    var animationDamping: CGFloat { get }
    var animationVelocity: CGFloat { get }
    
    // Haptic parameters
    var hapticIntensity: Float { get }
    var hapticSharpness: Float { get }
    
    // Sound parameters
    var soundVolume: Float { get }
    var preferredSoundStyle: SoundStyle { get }
}
