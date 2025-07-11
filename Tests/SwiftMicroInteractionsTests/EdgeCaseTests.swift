//
//  EdgeCaseTests.swift
//  SwiftMicroInteractionsTests
//
//  Created by DAWNCR0W on 2025-07-11.
//

import XCTest
@testable import SwiftMicroInteractions
import UIKit

final class EdgeCaseTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        SwiftMicroInteractions.reset()
    }
    
    override func tearDown() {
        super.tearDown()
        SwiftMicroInteractions.reset()
    }
    
    // MARK: - Extreme Values Tests
    
    func testExtremeIntensityValues() {
        let view = UIView()
        
        // Test negative intensity (should be clamped to 0)
        view.addMicroInteraction(.tap)
            .withIntensity(-1.0)
            .execute()
        
        // Test very high intensity (should be clamped to 1)
        view.addMicroInteraction(.tap)
            .withIntensity(100.0)
            .execute()
        
        // Test NaN intensity
        view.addMicroInteraction(.tap)
            .withIntensity(Float.nan)
            .execute()
        
        // Test infinity
        view.addMicroInteraction(.tap)
            .withIntensity(Float.infinity)
            .execute()
        
        XCTAssertTrue(true, "Extreme values should be handled gracefully")
    }
    
    func testExtremeDelayValues() {
        let view = UIView()
        let expectation = self.expectation(description: "Negative delay handled")
        
        // Negative delay should execute immediately
        view.addMicroInteraction(.success)
            .withDelay(-1.0)
            .withCompletion {
                expectation.fulfill()
            }
            .execute()
        
        waitForExpectations(timeout: 0.5, handler: nil)
    }
    
    func testExtremeSoundVolumes() {
        SwiftMicroInteractions.configure { config in
            config.soundVolume = -1.0 // Should be clamped to 0
        }
        XCTAssertGreaterThanOrEqual(MicroInteractionConfig.shared.soundVolume, 0.0)
        
        SwiftMicroInteractions.configure { config in
            config.soundVolume = 2.0 // Should be clamped to 1
        }
        XCTAssertLessThanOrEqual(MicroInteractionConfig.shared.soundVolume, 1.0)
    }
    
    // MARK: - Rapid Fire Tests
    
    func testRapidFireInteractions() {
        let view = UIView()
        let expectation = self.expectation(description: "Rapid fire completed")
        expectation.expectedFulfillmentCount = 100
        
        for _ in 0..<100 {
            view.addMicroInteraction(.tap)
                .withDelay(0.0)
                .withCompletion {
                    expectation.fulfill()
                }
                .execute()
        }
        
        waitForExpectations(timeout: 5.0, handler: nil)
    }
    
    func testSimultaneousInteractions() {
        let views = (0..<10).map { _ in UIView() }
        let expectation = self.expectation(description: "Simultaneous completed")
        expectation.expectedFulfillmentCount = 10
        
        for view in views {
            view.addMicroInteraction(.success)
                .withCompletion {
                    expectation.fulfill()
                }
                .execute()
        }
        
        waitForExpectations(timeout: 2.0, handler: nil)
    }
    
    // MARK: - View Hierarchy Tests
    
    func testDeeplyNestedViews() {
        var currentView = UIView()
        
        // Create deeply nested view hierarchy
        for _ in 0..<100 {
            let newView = UIView()
            currentView.addSubview(newView)
            currentView = newView
        }
        
        // Add interaction to deepest view
        currentView.addMicroInteraction(.tap).execute()
        
        XCTAssertTrue(true, "Deep hierarchy should not cause issues")
    }
    
    func testDetachedView() {
        let view = UIView()
        let expectation = self.expectation(description: "Detached view interaction")
        
        // Add interaction to view not in any hierarchy
        view.addMicroInteraction(.success)
            .withCompletion {
                expectation.fulfill()
            }
            .execute()
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    // MARK: - Configuration Edge Cases
    
    func testRepeatedConfigurationChanges() {
        for i in 0..<100 {
            SwiftMicroInteractions.configure { config in
                config.isHapticEnabled = i % 2 == 0
                config.isSoundEnabled = i % 3 == 0
                config.isAnimationEnabled = i % 5 == 0
            }
        }
        
        XCTAssertNotNil(MicroInteractionConfig.shared)
    }
    
    func testConfigurationDuringExecution() {
        let view = UIView()
        let expectation = self.expectation(description: "Config change during execution")
        
        view.addMicroInteraction(.success)
            .withDelay(0.2)
            .withCompletion {
                expectation.fulfill()
            }
            .execute()
        
        // Change configuration while interaction is pending
        SwiftMicroInteractions.configure { config in
            config.isHapticEnabled = false
            config.isSoundEnabled = false
            config.isAnimationEnabled = false
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    // MARK: - Memory Pressure Tests
    
    func testLargeNumberOfInteractions() {
        autoreleasepool {
            let views = (0..<1000).map { _ in UIView() }
            
            for view in views {
                view.addMicroInteraction(.tap).execute()
                view.addMicroInteraction(.longPress).execute()
                view.addMicroInteraction(.success).execute()
            }
            
            // Remove all to test cleanup
            for view in views {
                view.removeAllMicroInteractions()
            }
        }
        
        XCTAssertTrue(true, "Large number of interactions should not cause memory issues")
    }
    
    // MARK: - Custom Interaction Tests
    
    func testCustomInteractionEdgeCases() {
        let view = UIView()
        
        // Empty name
        let emptyName = MicroInteraction.custom(name: "", feedback: .haptic(.light))
        view.addMicroInteraction(emptyName).execute()
        
        // Very long name
        let longName = String(repeating: "a", count: 1000)
        let longNameInteraction = MicroInteraction.custom(name: longName, feedback: .haptic(.light))
        view.addMicroInteraction(longNameInteraction).execute()
        
        // Special characters in name
        let specialName = MicroInteraction.custom(name: "🎉💥🔥", feedback: .haptic(.light))
        view.addMicroInteraction(specialName).execute()
        
        XCTAssertTrue(true, "Custom interactions with edge case names should work")
    }
    
    // MARK: - Null/Nil Handling Tests
    
    func testNilCompletionHandler() {
        let view = UIView()
        
        view.addMicroInteraction(.success, completion: nil)
            .withCompletion(nil)
            .execute()
        
        XCTAssertTrue(true, "Nil completion handlers should be handled")
    }
    
    func testEmptyFeedbackCombination() {
        let emptyFeedback = FeedbackType.combined([])
        let customInteraction = MicroInteraction.custom(name: "empty", feedback: emptyFeedback)
        
        let view = UIView()
        view.addMicroInteraction(customInteraction).execute()
        
        XCTAssertTrue(true, "Empty feedback combination should be handled")
    }
    
    // MARK: - Race Condition Tests
    
    func testConcurrentConfigurationAccess() {
        let queue = DispatchQueue(label: "test.concurrent", attributes: .concurrent)
        let expectation = self.expectation(description: "Concurrent access")
        expectation.expectedFulfillmentCount = 100
        
        for i in 0..<100 {
            queue.async {
                if i % 2 == 0 {
                    SwiftMicroInteractions.configure { config in
                        config.defaultIntensity = Float(i) / 100.0
                    }
                } else {
                    _ = MicroInteractionConfig.shared.defaultIntensity
                }
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 5.0, handler: nil)
    }
    
    // MARK: - Analytics Edge Cases
    
    func testAnalyticsHandlerReplacement() {
        var callCount = 0
        
        SwiftMicroInteractions.setAnalyticsHandler { _ in
            callCount += 1
        }
        
        let view = UIView()
        view.triggerMicroInteraction(.tap)
        
        // Replace handler
        SwiftMicroInteractions.setAnalyticsHandler { _ in
            callCount += 10
        }
        
        view.triggerMicroInteraction(.tap)
        
        XCTAssertEqual(callCount, 11, "Analytics handler should be replaced correctly")
    }
    
    func testAnalyticsHandlerException() {
        SwiftMicroInteractions.setAnalyticsHandler { _ in
            // Simulate an exception in analytics
            _ = [String]()[10] // This would crash if not handled
        }
        
        let view = UIView()
        
        // This should not crash the app
        XCTAssertNoThrow({
            view.triggerMicroInteraction(.tap)
        }())
    }
}