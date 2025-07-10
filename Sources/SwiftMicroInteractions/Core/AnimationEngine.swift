//
//  AnimationEngine.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import UIKit
import QuartzCore

/// Engine responsible for performing animations
public final class AnimationEngine {
    
    /// Shared instance of the animation engine
    public static let shared = AnimationEngine()
    
    private init() {}
    
    /// Perform animation on the given view
    public func animate(_ view: UIView, style: AnimationStyle, completion: (() -> Void)? = nil) {
        guard MicroInteractionConfig.shared.isAnimationEnabled else {
            completion?()
            return
        }
        
        switch style {
        case .bounce:
            bounceAnimation(view: view, completion: completion)
        case .shake:
            shakeAnimation(view: view, completion: completion)
        case .pulse:
            pulseAnimation(view: view, completion: completion)
        case .flash:
            flashAnimation(view: view, completion: completion)
        case .ripple:
            rippleAnimation(view: view, completion: completion)
        case .morph:
            morphAnimation(view: view, completion: completion)
        case .elastic:
            elasticAnimation(view: view, completion: completion)
        case .custom:
            customAnimation(view: view, style: style, completion: completion)
        }
    }
    
    /// Bounce animation
    private func bounceAnimation(view: UIView, completion: (() -> Void)?) {
        let originalTransform = view.transform
        
        UIView.animate(
            withDuration: 0.1,
            delay: 0,
            options: [.curveEaseOut],
            animations: {
                view.transform = originalTransform.scaledBy(x: 1.1, y: 1.1)
            },
            completion: { _ in
                UIView.animate(
                    withDuration: 0.3,
                    delay: 0,
                    usingSpringWithDamping: 0.3,
                    initialSpringVelocity: 0.5,
                    options: [.curveEaseInOut],
                    animations: {
                        view.transform = originalTransform
                    },
                    completion: { _ in
                        completion?()
                    }
                )
            }
        )
    }
    
    /// Shake animation
    private func shakeAnimation(view: UIView, completion: (() -> Void)?) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        animation.duration = 0.5
        animation.values = [-10.0, 10.0, -10.0, 10.0, -5.0, 5.0, -2.5, 2.5, 0.0]
        
        CATransaction.begin()
        CATransaction.setCompletionBlock {
            completion?()
        }
        
        view.layer.add(animation, forKey: "shake")
        CATransaction.commit()
    }
    
    /// Pulse animation
    private func pulseAnimation(view: UIView, completion: (() -> Void)?) {
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.duration = 0.3
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.05
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = 1
        
        CATransaction.begin()
        CATransaction.setCompletionBlock {
            completion?()
        }
        
        view.layer.add(pulseAnimation, forKey: "pulse")
        CATransaction.commit()
    }
    
    /// Flash animation
    private func flashAnimation(view: UIView, completion: (() -> Void)?) {
        let flashView = UIView(frame: view.bounds)
        flashView.backgroundColor = MicroInteractionConfig.shared.currentTheme.flashColor
        flashView.alpha = 0
        flashView.isUserInteractionEnabled = false
        view.addSubview(flashView)
        
        UIView.animate(
            withDuration: 0.1,
            animations: {
                flashView.alpha = 0.5
            },
            completion: { _ in
                UIView.animate(
                    withDuration: 0.1,
                    animations: {
                        flashView.alpha = 0
                    },
                    completion: { _ in
                        flashView.removeFromSuperview()
                        completion?()
                    }
                )
            }
        )
    }
    
    /// Ripple animation
    private func rippleAnimation(view: UIView, completion: (() -> Void)?) {
        let rippleView = UIView()
        rippleView.backgroundColor = MicroInteractionConfig.shared.currentTheme.rippleColor
        rippleView.layer.cornerRadius = min(view.bounds.width, view.bounds.height) / 2
        rippleView.frame = CGRect(x: view.bounds.midX - 5, y: view.bounds.midY - 5, width: 10, height: 10)
        rippleView.alpha = 0.5
        rippleView.isUserInteractionEnabled = false
        
        view.addSubview(rippleView)
        
        UIView.animate(
            withDuration: 0.6,
            delay: 0,
            options: [.curveEaseOut],
            animations: {
                let scale = max(view.bounds.width, view.bounds.height) / 10
                rippleView.transform = CGAffineTransform(scaleX: scale, y: scale)
                rippleView.alpha = 0
            },
            completion: { _ in
                rippleView.removeFromSuperview()
                completion?()
            }
        )
    }
    
    /// Morph animation
    private func morphAnimation(view: UIView, completion: (() -> Void)?) {
        let originalBounds = view.bounds
        let originalCornerRadius = view.layer.cornerRadius
        
        UIView.animate(
            withDuration: 0.35,
            delay: 0,
            usingSpringWithDamping: 0.7,
            initialSpringVelocity: 0,
            options: [.curveEaseInOut],
            animations: {
                view.bounds = CGRect(
                    x: originalBounds.origin.x,
                    y: originalBounds.origin.y,
                    width: originalBounds.width * 1.2,
                    height: originalBounds.height * 0.8
                )
                view.layer.cornerRadius = originalCornerRadius * 1.5
            },
            completion: { _ in
                UIView.animate(
                    withDuration: 0.35,
                    delay: 0,
                    usingSpringWithDamping: 0.7,
                    initialSpringVelocity: 0,
                    options: [.curveEaseInOut],
                    animations: {
                        view.bounds = originalBounds
                        view.layer.cornerRadius = originalCornerRadius
                    },
                    completion: { _ in
                        completion?()
                    }
                )
            }
        )
    }
    
    /// Elastic animation
    private func elasticAnimation(view: UIView, completion: (() -> Void)?) {
        let originalTransform = view.transform
        
        view.transform = originalTransform.scaledBy(x: 0.8, y: 0.8)
        
        UIView.animate(
            withDuration: 0.4,
            delay: 0,
            usingSpringWithDamping: 0.4,
            initialSpringVelocity: 0.5,
            options: [.curveEaseOut],
            animations: {
                view.transform = originalTransform
            },
            completion: { _ in
                completion?()
            }
        )
    }
    
    /// Custom animation with specified parameters
    private func customAnimation(view: UIView, style: AnimationStyle, completion: (() -> Void)?) {
        guard case .custom(let duration, let springDamping, let initialVelocity) = style else {
            completion?()
            return
        }
        
        UIView.animate(
            withDuration: duration,
            delay: 0,
            usingSpringWithDamping: springDamping,
            initialSpringVelocity: initialVelocity,
            options: [.curveEaseInOut],
            animations: {
                // Apply a generic scale animation for custom
                view.transform = view.transform.scaledBy(x: 1.1, y: 1.1)
            },
            completion: { _ in
                UIView.animate(
                    withDuration: duration / 2,
                    animations: {
                        view.transform = .identity
                    },
                    completion: { _ in
                        completion?()
                    }
                )
            }
        )
    }
}
