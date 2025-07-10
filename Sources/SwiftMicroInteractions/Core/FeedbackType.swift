//
//  FeedbackType.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import Foundation
import UIKit

/// The type of feedback to provide to the user
public enum FeedbackType {
    /// Haptic feedback only
    case haptic(HapticStyle)
    /// Sound feedback only
    case sound(SoundStyle)
    /// Animation feedback only
    case animation(AnimationStyle)
    /// Combined feedback types
    case combined([FeedbackType])
}

/// Haptic feedback styles
public enum HapticStyle {
    /// Light impact feedback
    case light
    /// Medium impact feedback
    case medium
    /// Heavy impact feedback
    case heavy
    /// Success notification feedback
    case success
    /// Warning notification feedback
    case warning
    /// Error notification feedback
    case error
    /// Selection changed feedback
    case selection
    /// Custom haptic feedback with intensity and sharpness
    case custom(intensity: Float, sharpness: Float)
}

/// Sound feedback styles
public enum SoundStyle {
    /// Tap sound
    case tap
    /// Click sound
    case click
    /// Pop sound
    case pop
    /// Whoosh sound
    case whoosh
    /// Success sound
    case success
    /// Failure sound
    case failure
    /// Warning sound
    case warning
    /// Custom sound from file
    case custom(fileName: String)
    
    /// Returns the filename for the sound
    var fileName: String {
        switch self {
        case .tap:
            return "tap"
        case .click:
            return "click"
        case .pop:
            return "pop"
        case .whoosh:
            return "whoosh"
        case .success:
            return "success"
        case .failure:
            return "error"
        case .warning:
            return "warning"
        case .custom(let fileName):
            return fileName
        }
    }
}

/// Animation feedback styles
public enum AnimationStyle {
    /// Bounce animation
    case bounce
    /// Shake animation
    case shake
    /// Pulse animation
    case pulse
    /// Flash animation
    case flash
    /// Ripple animation
    case ripple
    /// Morph animation
    case morph
    /// Elastic animation
    case elastic
    /// Custom animation with parameters
    case custom(duration: TimeInterval, springDamping: CGFloat, initialVelocity: CGFloat)
    
    /// Animation duration
    var duration: TimeInterval {
        switch self {
        case .bounce, .elastic:
            return 0.4
        case .shake:
            return 0.5
        case .pulse:
            return 0.3
        case .flash:
            return 0.2
        case .ripple:
            return 0.6
        case .morph:
            return 0.35
        case .custom(let duration, _, _):
            return duration
        }
    }
    
    /// Spring damping for animations
    var springDamping: CGFloat {
        switch self {
        case .bounce:
            return 0.3
        case .elastic:
            return 0.4
        case .shake, .pulse, .flash, .ripple, .morph:
            return 0.7
        case .custom(_, let damping, _):
            return damping
        }
    }
    
    /// Initial velocity for animations
    var initialVelocity: CGFloat {
        switch self {
        case .bounce, .elastic:
            return 0.5
        case .shake, .pulse, .flash, .ripple, .morph:
            return 0.0
        case .custom(_, _, let velocity):
            return velocity
        }
    }
}
