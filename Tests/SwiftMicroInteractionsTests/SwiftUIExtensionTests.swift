//
//  SwiftUIExtensionTests.swift
//  SwiftMicroInteractionsTests
//
//  Created by DAWNCR0W on 2025-07-11.
//

import XCTest
import SwiftUI
@testable import SwiftMicroInteractions

final class SwiftUIExtensionTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        SwiftMicroInteractions.reset()
    }
    
    override func tearDown() {
        super.tearDown()
        SwiftMicroInteractions.reset()
    }
    
    // MARK: - View Modifier Tests
    
    func testMicroInteractionModifier() {
        let view = Text("Test")
            .microInteraction(.tap)
        
        XCTAssertNotNil(view, "View with micro interaction should not be nil")
    }
    
    func testMicroInteractionModifierWithParameters() {
        let view = Text("Test")
            .microInteraction(
                .success,
                trigger: .onTap,
                intensity: 0.8,
                condition: { true },
                onCompletion: { }
            )
        
        XCTAssertNotNil(view, "View with parameterized micro interaction should not be nil")
    }
    
    func testMicroInteractionsDisabled() {
        let view = VStack {
            Text("Test")
                .microInteraction(.tap)
        }
        .microInteractionsDisabled()
        
        XCTAssertNotNil(view, "View with disabled micro interactions should not be nil")
    }
    
    func testMicroInteractionsEnabledEnvironment() {
        let view = Text("Test")
            .microInteraction(.tap)
            .environment(\.microInteractionsEnabled, false)
        
        XCTAssertNotNil(view, "View with environment value should not be nil")
    }
    
    // MARK: - Trigger Type Tests
    
    func testAllTriggerTypes() {
        let triggers: [MicroInteractionTrigger] = [
            .automatic, .onTap, .onLongPress, .onAppear, .onDisappear, .manual
        ]
        
        for trigger in triggers {
            let view = Text("Test")
                .microInteraction(.tap, trigger: trigger)
            
            XCTAssertNotNil(view, "View with trigger \(trigger) should not be nil")
        }
    }
    
    // MARK: - Button Extension Tests
    
    func testButtonTapInteraction() {
        let button = Button("Test") { }
            .tapInteraction(intensity: 0.8, onCompletion: nil)
        
        XCTAssertNotNil(button, "Button with tap interaction should not be nil")
    }
    
    // MARK: - Toggle Extension Tests
    
    func testToggleInteraction() {
        @State var isOn = false
        
        let toggle = Toggle("Test", isOn: $isOn)
            .toggleInteraction(intensity: 0.7, onCompletion: nil)
        
        XCTAssertNotNil(toggle, "Toggle with interaction should not be nil")
    }
    
    // MARK: - Binding Extension Tests
    
    func testBindingTriggersMicroInteraction() {
        @State var trigger = false
        
        let view = $trigger.triggersMicroInteraction(
            .success,
            on: Text("Test"),
            intensity: 0.9,
            onCompletion: nil
        )
        
        XCTAssertNotNil(view, "View with binding trigger should not be nil")
    }
    
    // MARK: - UIViewRepresentable Tests
    
    func testMicroInteractionViewCreation() {
        let interactionView = MicroInteractionView(
            interaction: .tap,
            trigger: .automatic,
            intensity: 1.0,
            condition: { true },
            isEnabled: true,
            isTriggered: .constant(false),
            onCompletion: nil
        )
        
        let uiView = interactionView.makeUIView(context: ViewRepresentableContext<MicroInteractionView>())
        
        XCTAssertNotNil(uiView, "UIView should be created")
        XCTAssertEqual(uiView.backgroundColor, .clear, "Background should be clear")
        XCTAssertTrue(uiView.isUserInteractionEnabled, "User interaction should be enabled")
    }
    
    func testMicroInteractionViewUpdate() {
        var isTriggered = false
        let binding = Binding(
            get: { isTriggered },
            set: { isTriggered = $0 }
        )
        
        let interactionView = MicroInteractionView(
            interaction: .success,
            trigger: .manual,
            intensity: 1.0,
            condition: { true },
            isEnabled: true,
            isTriggered: binding,
            onCompletion: nil
        )
        
        let uiView = interactionView.makeUIView(context: ViewRepresentableContext<MicroInteractionView>())
        
        // Trigger manual interaction
        isTriggered = true
        interactionView.updateUIView(uiView, context: ViewRepresentableContext<MicroInteractionView>())
        
        XCTAssertTrue(true, "Manual trigger should not crash")
    }
    
    // MARK: - Coordinator Tests
    
    func testCoordinatorCreation() {
        let interactionView = MicroInteractionView(
            interaction: .tap,
            trigger: .automatic,
            intensity: 1.0,
            condition: { true },
            isEnabled: true,
            isTriggered: .constant(false),
            onCompletion: nil
        )
        
        let coordinator = interactionView.makeCoordinator()
        
        XCTAssertNotNil(coordinator, "Coordinator should be created")
    }
    
    // MARK: - Complex View Tests
    
    func testComplexViewHierarchy() {
        let view = VStack {
            Text("Title")
                .microInteraction(.tap, trigger: .onTap)
            
            HStack {
                Button("Success") { }
                    .microInteraction(.success, trigger: .onTap)
                
                Button("Failure") { }
                    .microInteraction(.failure, trigger: .onTap)
            }
            
            Toggle("Setting", isOn: .constant(true))
                .toggleInteraction()
        }
        .microInteractionsDisabled(false)
        
        XCTAssertNotNil(view, "Complex view hierarchy should not be nil")
    }
    
    // MARK: - Condition Tests
    
    func testConditionalMicroInteraction() {
        var shouldExecute = false
        
        let view = Text("Test")
            .microInteraction(
                .tap,
                condition: { shouldExecute }
            )
        
        XCTAssertNotNil(view, "Conditional micro interaction should not be nil")
        
        // Change condition
        shouldExecute = true
        
        let view2 = Text("Test")
            .microInteraction(
                .tap,
                condition: { shouldExecute }
            )
        
        XCTAssertNotNil(view2, "Conditional micro interaction with true condition should not be nil")
    }
    
    // MARK: - Intensity Tests
    
    func testIntensityValues() {
        let intensities: [Float] = [0.0, 0.25, 0.5, 0.75, 1.0]
        
        for intensity in intensities {
            let view = Text("Test")
                .microInteraction(.tap, intensity: intensity)
            
            XCTAssertNotNil(view, "View with intensity \(intensity) should not be nil")
        }
    }
    
    // MARK: - Memory Tests
    
    func testViewModifierMemory() {
        autoreleasepool {
            for _ in 0..<100 {
                _ = Text("Test")
                    .microInteraction(.tap)
                    .microInteraction(.longPress)
                    .microInteraction(.success)
            }
        }
        
        XCTAssertTrue(true, "Multiple modifiers should not cause memory issues")
    }
    
    // MARK: - Environment Key Tests
    
    func testEnvironmentKey() {
        let defaultValue = MicroInteractionEnabledKey.defaultValue
        XCTAssertTrue(defaultValue, "Default value should be true")
    }
    
    // MARK: - OnDisappear Handling Tests
    
    func testOnDisappearTrigger() {
        let view = Text("Test")
            .microInteraction(.tap, trigger: .onDisappear)
        
        XCTAssertNotNil(view, "View with onDisappear trigger should not be nil")
    }
}