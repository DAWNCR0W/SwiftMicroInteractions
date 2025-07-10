//
//  MicroInteraction.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import Foundation
import UIKit

/// Predefined micro-interaction types for common UI scenarios
public enum MicroInteraction {
    // Basic interactions
    /// Standard tap interaction
    case tap
    /// Long press interaction
    case longPress
    /// Swipe gesture interaction
    case swipe
    
    // State changes
    /// Success state feedback
    case success
    /// Failure state feedback
    case failure
    /// Warning state feedback
    case warning
    /// Loading state feedback
    case loading
    
    // UI actions
    /// Toggle switch interaction
    case toggle
    /// Pull to refresh interaction
    case refresh
    /// Delete action interaction
    case delete
    /// Favorite/like action interaction
    case favorite
    /// Share action interaction
    case share
    
    // Custom
    /// Custom interaction with specified feedback
    case custom(name: String, feedback: FeedbackType)
    
    /// The feedback type associated with this interaction
    public var feedbackType: FeedbackType {
        switch self {
        case .tap:
            return .combined([
                .haptic(.light),
                .sound(.tap)
            ])
        case .longPress:
            return .combined([
                .haptic(.medium),
                .animation(.pulse)
            ])
        case .swipe:
            return .combined([
                .haptic(.light),
                .sound(.whoosh)
            ])
        case .success:
            return .combined([
                .haptic(.success),
                .sound(.success),
                .animation(.bounce)
            ])
        case .failure:
            return .combined([
                .haptic(.error),
                .sound(.failure),
                .animation(.shake)
            ])
        case .warning:
            return .combined([
                .haptic(.warning),
                .sound(.warning),
                .animation(.flash)
            ])
        case .loading:
            return .animation(.pulse)
        case .toggle:
            return .combined([
                .haptic(.selection),
                .sound(.click),
                .animation(.morph)
            ])
        case .refresh:
            return .combined([
                .haptic(.light),
                .animation(.elastic)
            ])
        case .delete:
            return .combined([
                .haptic(.medium),
                .sound(.pop),
                .animation(.shake)
            ])
        case .favorite:
            return .combined([
                .haptic(.light),
                .sound(.pop),
                .animation(.bounce)
            ])
        case .share:
            return .combined([
                .haptic(.light),
                .sound(.whoosh),
                .animation(.ripple)
            ])
        case .custom(_, let feedback):
            return feedback
        }
    }
    
    /// The name of the interaction for analytics/debugging
    public var name: String {
        switch self {
        case .tap:
            return "tap"
        case .longPress:
            return "longPress"
        case .swipe:
            return "swipe"
        case .success:
            return "success"
        case .failure:
            return "failure"
        case .warning:
            return "warning"
        case .loading:
            return "loading"
        case .toggle:
            return "toggle"
        case .refresh:
            return "refresh"
        case .delete:
            return "delete"
        case .favorite:
            return "favorite"
        case .share:
            return "share"
        case .custom(let name, _):
            return name
        }
    }
}
