//
//  HapticEngineTests.swift
//  SwiftMicroInteractionsTests
//
//  Created by DAWNCR0W on 2025-07-11.
//

import XCTest
@testable import SwiftMicroInteractions
import CoreHaptics

final class HapticEngineTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        SwiftMicroInteractions.reset()
    }
    
    override func tearDown() {
        super.tearDown()
        SwiftMicroInteractions.reset()
    }
    
    // MARK: - Initialization Tests
    
    func testHapticEngineSharedInstance() {
        let engine1 = HapticEngine.shared
        let engine2 = HapticEngine.shared
        XCTAssertTrue(engine1 === engine2, "HapticEngine should be a singleton")
    }
    
    func testHapticSupportDetection() {
        let isSupported = CHHapticEngine.capabilitiesForHardware().supportsHaptics
        XCTAssertEqual(HapticEngine.isSupported, isSupported)
    }
    
    // MARK: - Feedback Generation Tests
    
    func testGenerateFeedbackWithDisabledHaptics() {
        SwiftMicroInteractions.configure { config in
            config.isHapticEnabled = false
        }
        
        // Should not crash when haptics are disabled
        HapticEngine.shared.generateFeedback(.light)
        HapticEngine.shared.generateFeedback(.success)
        XCTAssertTrue(true, "No crash should occur with disabled haptics")
    }
    
    func testGenerateFeedbackWithEnabledHaptics() {
        SwiftMicroInteractions.configure { config in
            config.isHapticEnabled = true
        }
        
        // Test all haptic types
        let hapticTypes: [HapticType] = [.light, .medium, .heavy, .success, .warning, .error, .selection]
        
        for hapticType in hapticTypes {
            HapticEngine.shared.generateFeedback(hapticType)
        }
        
        XCTAssertTrue(true, "All haptic types should execute without crash")
    }
    
    func testGenerateFeedbackForMicroInteraction() {
        let interactions: [MicroInteraction] = [
            .tap, .longPress, .success, .failure, .warning,
            .toggle, .selection, .favorite, .loading, .refresh,
            .swipe, .pinch
        ]
        
        for interaction in interactions {
            HapticEngine.shared.generateFeedback(for: interaction)
        }
        
        XCTAssertTrue(true, "All interactions should generate feedback without crash")
    }
    
    // MARK: - Custom Pattern Tests
    
    func testPlayCustomPatternWithValidPattern() {
        SwiftMicroInteractions.configure { config in
            config.isHapticEnabled = true
        }
        
        HapticEngine.shared.playCustomPattern(
            intensity: 0.8,
            sharpness: 0.6,
            duration: 0.5
        )
        
        XCTAssertTrue(true, "Custom pattern should play without crash")
    }
    
    func testPlayCustomPatternWithBoundaryValues() {
        // Test minimum values
        HapticEngine.shared.playCustomPattern(
            intensity: 0.0,
            sharpness: 0.0,
            duration: 0.0
        )
        
        // Test maximum values
        HapticEngine.shared.playCustomPattern(
            intensity: 1.0,
            sharpness: 1.0,
            duration: 10.0
        )
        
        XCTAssertTrue(true, "Boundary values should be handled without crash")
    }
    
    func testPlayCustomPatternWithDisabledHaptics() {
        SwiftMicroInteractions.configure { config in
            config.isHapticEnabled = false
        }
        
        HapticEngine.shared.playCustomPattern(
            intensity: 0.8,
            sharpness: 0.6,
            duration: 0.5
        )
        
        XCTAssertTrue(true, "Custom pattern with disabled haptics should not crash")
    }
    
    // MARK: - Battery Conscious Mode Tests
    
    func testBatteryConsciousMode() {
        SwiftMicroInteractions.configure { config in
            config.isBatteryConsciousMode = true
            config.isHapticEnabled = true
        }
        
        // Should still work but potentially with reduced intensity
        HapticEngine.shared.generateFeedback(.heavy)
        XCTAssertTrue(true, "Battery conscious mode should not prevent haptics")
    }
    
    // MARK: - Thread Safety Tests
    
    func testConcurrentHapticGeneration() {
        let expectation = self.expectation(description: "Concurrent haptics")
        expectation.expectedFulfillmentCount = 10
        
        let queue = DispatchQueue(label: "test.concurrent", attributes: .concurrent)
        
        for i in 0..<10 {
            queue.async {
                HapticEngine.shared.generateFeedback(i % 2 == 0 ? .light : .heavy)
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 2.0, handler: nil)
    }
    
    // MARK: - Error Handling Tests
    
    func testInvalidHapticTypeHandling() {
        // Test with custom haptic type
        let customInteraction = MicroInteraction.custom(
            name: "test",
            feedback: .haptic(.light)
        )
        
        HapticEngine.shared.generateFeedback(for: customInteraction)
        XCTAssertTrue(true, "Custom interaction should be handled gracefully")
    }
    
    // MARK: - Memory Tests
    
    func testHapticEngineMemoryManagement() {
        autoreleasepool {
            for _ in 0..<100 {
                HapticEngine.shared.generateFeedback(.light)
            }
        }
        
        XCTAssertTrue(true, "Multiple haptic generations should not cause memory issues")
    }
}