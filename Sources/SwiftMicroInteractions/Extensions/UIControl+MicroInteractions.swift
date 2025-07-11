//
//  UIControl+MicroInteractions.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import UIKit

extension UIControl {
    
    private struct AssociatedKeys {
        static var microInteractionTargets: UInt8 = 0
    }
    
    private var microInteractionTargets: [UInt: MicroInteractionTarget] {
        get {
            assert(Thread.isMainThread, "UI operations must be performed on the main thread")
            return objc_getAssociatedObject(self, &AssociatedKeys.microInteractionTargets) as? [UInt: MicroInteractionTarget] ?? [:]
        }
        set {
            assert(Thread.isMainThread, "UI operations must be performed on the main thread")
            objc_setAssociatedObject(self, &AssociatedKeys.microInteractionTargets, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
    
    /// Add a micro-interaction for a specific control event
    @discardableResult
    public func addMicroInteraction(_ interaction: MicroInteraction, 
                                   for controlEvents: UIControl.Event = .touchUpInside,
                                   completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        
        let builder = MicroInteractionBuilder(view: self, interaction: interaction)
        
        if let completion = completion {
            builder.withCompletion(completion)
        }
        
        // Create target object to handle the event
        let target = MicroInteractionTarget(builder: builder)
        
        // Store the target
        microInteractionTargets[controlEvents.rawValue] = target
        
        // Add target-action
        addTarget(target, action: #selector(MicroInteractionTarget.handleEvent), for: controlEvents)
        
        return builder
    }
    
    /// Remove micro-interaction for specific control events
    public func removeMicroInteraction(for controlEvents: UIControl.Event) {
        if let target = microInteractionTargets[controlEvents.rawValue] {
            removeTarget(target, action: #selector(MicroInteractionTarget.handleEvent), for: controlEvents)
            microInteractionTargets[controlEvents.rawValue] = nil
        }
    }
    
    /// Remove all micro-interactions
    public override func removeAllMicroInteractions() {
        for (eventRawValue, target) in microInteractionTargets {
            let event = UIControl.Event(rawValue: eventRawValue)
            removeTarget(target, action: #selector(MicroInteractionTarget.handleEvent), for: event)
        }
        microInteractionTargets.removeAll()
        
        super.removeAllMicroInteractions()
    }
}

/// Target object to handle control events
private class MicroInteractionTarget: NSObject {
    weak var builder: MicroInteractionBuilder?
    
    init(builder: MicroInteractionBuilder) {
        self.builder = builder
        super.init()
    }
    
    @objc func handleEvent() {
        builder?.execute()
    }
}

// MARK: - Specific Control Extensions

extension UIButton {
    
    /// Convenience method to add tap interaction to button
    @discardableResult
    public func addTapInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.tap, for: .touchUpInside, completion: completion)
    }
    
    /// Add a success interaction (typically after an action completes)
    public func showSuccess(completion: (() -> Void)? = nil) {
        triggerMicroInteraction(.success, completion: completion)
    }
    
    /// Add a failure interaction (typically after an action fails)
    public func showFailure(completion: (() -> Void)? = nil) {
        triggerMicroInteraction(.failure, completion: completion)
    }
}

extension UISwitch {
    
    /// Add toggle interaction that triggers on value change
    @discardableResult
    public func addToggleInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.toggle, for: .valueChanged, completion: completion)
    }
}

extension UISlider {
    
    /// Add interaction for slider value changes
    @discardableResult
    public func addSlideInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.custom(name: "slide", feedback: .haptic(.selection)), 
                                 for: .valueChanged, 
                                 completion: completion)
    }
}

extension UISegmentedControl {
    
    /// Add selection interaction for segment changes
    @discardableResult
    public func addSelectionInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.custom(name: "segmentSelect", feedback: .combined([
            .haptic(.selection),
            .sound(.click)
        ])), for: .valueChanged, completion: completion)
    }
}

extension UITextField {
    
    /// Add interaction for text field editing
    @discardableResult
    public func addEditingInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.custom(name: "textEdit", feedback: .haptic(.selection)), 
                                 for: .editingDidBegin, 
                                 completion: completion)
    }
}

extension UIStepper {
    
    /// Add interaction for stepper value changes
    @discardableResult
    public func addStepInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.custom(name: "step", feedback: .combined([
            .haptic(.light),
            .sound(.click)
        ])), for: .valueChanged, completion: completion)
    }
}

extension UIPageControl {
    
    /// Add interaction for page changes
    @discardableResult
    public func addPageChangeInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.custom(name: "pageChange", feedback: .combined([
            .haptic(.selection),
            .animation(.morph)
        ])), for: .valueChanged, completion: completion)
    }
}

extension UIRefreshControl {
    
    /// Add interaction for pull to refresh
    @discardableResult
    public func addRefreshInteraction(completion: (() -> Void)? = nil) -> MicroInteractionBuilder {
        return addMicroInteraction(.refresh, for: .valueChanged, completion: completion)
    }
}
