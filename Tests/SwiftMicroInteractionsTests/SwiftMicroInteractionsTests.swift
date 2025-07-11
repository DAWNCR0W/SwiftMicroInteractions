//
//  SwiftMicroInteractionsTests.swift
//  SwiftMicroInteractionsTests
//
//  Created by DAWNCR0W on 2025-07-10.
//

import XCTest
@testable import SwiftMicroInteractions
import UIKit

final class SwiftMicroInteractionsTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Reset to defaults before each test
        SwiftMicroInteractions.reset()
        // Clear any analytics handler
        SwiftMicroInteractions.setAnalyticsHandler(nil)
    }
    
    override func tearDown() {
        super.tearDown()
        SwiftMicroInteractions.reset()
        SwiftMicroInteractions.setAnalyticsHandler(nil)
    }
    
    // MARK: - Configuration Tests
    
    func testDefaultConfiguration() {
        let config = MicroInteractionConfig.shared
        XCTAssertTrue(config.isHapticEnabled)
        XCTAssertTrue(config.isSoundEnabled)
        XCTAssertTrue(config.isAnimationEnabled)
        XCTAssertEqual(config.defaultIntensity, 0.7)
        XCTAssertEqual(config.soundVolume, 0.5)
    }
    
    func testConfigurationChanges() {
        SwiftMicroInteractions.configure { config in
            config.isHapticEnabled = false
            config.isSoundEnabled = false
            config.defaultIntensity = 0.3
        }
        
        let config = MicroInteractionConfig.shared
        XCTAssertFalse(config.isHapticEnabled)
        XCTAssertFalse(config.isSoundEnabled)
        XCTAssertEqual(config.defaultIntensity, 0.3)
    }
    
    func testThemeApplication() {
        let subtleTheme = SubtleTheme()
        SwiftMicroInteractions.applyTheme(subtleTheme)
        
        XCTAssertTrue(MicroInteractionConfig.shared.currentTheme is SubtleTheme)
    }
    
    // MARK: - FeedbackType Tests
    
    func testFeedbackTypeCreation() {
        let haptic = FeedbackType.haptic(.light)
        let sound = FeedbackType.sound(.tap)
        let animation = FeedbackType.animation(.bounce)
        let combined = FeedbackType.combined([haptic, sound, animation])
        
        XCTAssertNotNil(haptic)
        XCTAssertNotNil(sound)
        XCTAssertNotNil(animation)
        XCTAssertNotNil(combined)
    }
    
    // MARK: - MicroInteraction Tests
    
    func testMicroInteractionNames() {
        XCTAssertEqual(MicroInteraction.tap.name, "tap")
        XCTAssertEqual(MicroInteraction.success.name, "success")
        XCTAssertEqual(MicroInteraction.custom(name: "test", feedback: .haptic(.light)).name, "test")
    }
    
    func testMicroInteractionFeedbackTypes() {
        let tap = MicroInteraction.tap
        if case .combined(let feedbacks) = tap.feedbackType {
            XCTAssertEqual(feedbacks.count, 2)
        } else {
            XCTFail("Tap should have combined feedback")
        }
    }
    
    // MARK: - UIView Extension Tests
    
    func testUIViewMicroInteraction() {
        let view = UIView()
        let expectation = self.expectation(description: "Completion called")
        var completionCalled = false
        
        // Use .success which executes immediately instead of .tap which requires gesture
        view.addMicroInteraction(.success) {
            if !completionCalled {
                completionCalled = true
                expectation.fulfill()
            }
        }.execute()
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testUIViewMicroInteractionBuilder() {
        let view = UIView()
        let builder = view.addMicroInteraction(.success)
            .withDelay(0.1)
            .withIntensity(0.5)
            .withCondition { true }
        
        XCTAssertNotNil(builder)
    }
    
    // MARK: - UIControl Extension Tests
    
    func testButtonMicroInteraction() {
        let button = UIButton()
        let builder = button.addTapInteraction()
        XCTAssertNotNil(builder)
    }
    
    func testSwitchMicroInteraction() {
        let toggle = UISwitch()
        let builder = toggle.addToggleInteraction()
        XCTAssertNotNil(builder)
    }
    
    // MARK: - Theme Tests
    
    func testDefaultTheme() {
        let theme = DefaultTheme()
        XCTAssertEqual(theme.animationDuration, 0.3)
        XCTAssertEqual(theme.hapticIntensity, 0.7)
        XCTAssertEqual(theme.soundVolume, 0.5)
    }
    
    func testSubtleTheme() {
        let theme = SubtleTheme()
        XCTAssertEqual(theme.animationDuration, 0.25)
        XCTAssertEqual(theme.hapticIntensity, 0.5)
        XCTAssertEqual(theme.soundVolume, 0.3)
    }
    
    func testEnergeticTheme() {
        let theme = EnergeticTheme()
        XCTAssertEqual(theme.animationDuration, 0.4)
        XCTAssertEqual(theme.hapticIntensity, 0.9)
        XCTAssertEqual(theme.soundVolume, 0.7)
    }
    
    // MARK: - Preset Tests
    
    func testSubtlePreset() {
        SwiftMicroInteractions.Presets.applySubtle()
        let config = MicroInteractionConfig.shared
        XCTAssertEqual(config.defaultIntensity, 0.5)
        XCTAssertEqual(config.soundVolume, 0.3)
    }
    
    func testSilentPreset() {
        SwiftMicroInteractions.Presets.applySilent()
        XCTAssertFalse(MicroInteractionConfig.shared.isSoundEnabled)
    }
    
    func testBatterySavingPreset() {
        SwiftMicroInteractions.Presets.applyBatterySaving()
        let config = MicroInteractionConfig.shared
        XCTAssertTrue(config.isBatteryConsciousMode)
        XCTAssertTrue(config.isAdaptiveFeedbackEnabled)
    }
    
    // MARK: - Adaptive Feedback Tests
    
    func testAdaptiveFeedback() {
        let config = MicroInteractionConfig.shared
        config.isAdaptiveFeedbackEnabled = true
        
        // Track multiple interactions
        for _ in 0..<100 {
            config.trackInteraction(.tap)
        }
        
        // Check if adaptive intensity is reduced
        let adaptiveIntensity = config.adaptiveIntensity(for: .tap)
        XCTAssertLessThan(adaptiveIntensity, config.defaultIntensity)
    }
    
    // MARK: - Animation Style Tests
    
    func testAnimationStyleProperties() {
        XCTAssertEqual(AnimationStyle.bounce.duration, 0.4)
        XCTAssertEqual(AnimationStyle.bounce.springDamping, 0.3)
        
        XCTAssertEqual(AnimationStyle.shake.duration, 0.5)
        XCTAssertEqual(AnimationStyle.pulse.duration, 0.3)
        
        let custom = AnimationStyle.custom(duration: 1.0, springDamping: 0.5, initialVelocity: 0.2)
        XCTAssertEqual(custom.duration, 1.0)
        XCTAssertEqual(custom.springDamping, 0.5)
        XCTAssertEqual(custom.initialVelocity, 0.2)
    }
    
    // MARK: - Sound Style Tests
    
    func testSoundStyleFileNames() {
        XCTAssertEqual(SoundStyle.tap.fileName, "tap")
        XCTAssertEqual(SoundStyle.success.fileName, "success")
        XCTAssertEqual(SoundStyle.failure.fileName, "error")
        XCTAssertEqual(SoundStyle.custom(fileName: "custom").fileName, "custom")
    }
    
    // MARK: - Debug Mode Tests
    
    func testDebugMode() {
        SwiftMicroInteractions.enableDebugMode(true)
        XCTAssertTrue(MicroInteractionConfig.shared.isDebugMode)
        
        SwiftMicroInteractions.enableDebugMode(false)
        XCTAssertFalse(MicroInteractionConfig.shared.isDebugMode)
    }
    
    // MARK: - Analytics Tests
    
    func testAnalyticsHandler() {
        let expectation = self.expectation(description: "Analytics called")
        var capturedInteraction: MicroInteraction?
        
        SwiftMicroInteractions.setAnalyticsHandler { interaction in
            capturedInteraction = interaction
            expectation.fulfill()
        }
        
        let view = UIView()
        view.triggerMicroInteraction(.success)
        
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(capturedInteraction?.name, "success")
        }
    }
    
    func testAnalyticsHandlerRemoval() {
        var called = false
        
        SwiftMicroInteractions.setAnalyticsHandler { _ in
            called = true
        }
        
        // Remove handler
        SwiftMicroInteractions.setAnalyticsHandler(nil)
        
        let view = UIView()
        view.triggerMicroInteraction(.success)
        
        // Give some time for potential async execution
        RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        
        XCTAssertFalse(called, "Analytics should not be called after removal")
    }
    
    // MARK: - Haptic Support Tests
    
    func testHapticSupport() {
        // This will vary by device, but the property should exist
        let isSupported = SwiftMicroInteractions.isHapticsSupported
        XCTAssertNotNil(isSupported)
    }
    
    // MARK: - Sound Engine Tests
    
    func testSystemSoundFallback() {
        // Test that sound engine can play system sounds
        let config = MicroInteractionConfig.shared
        config.isSoundEnabled = true
        
        // This should not crash even without custom sound files
        SoundEngine.shared.play(.tap)
        SoundEngine.shared.play(.success)
        SoundEngine.shared.play(.failure)
        
        // Test passes if no crash occurs
        XCTAssertTrue(true)
    }
    
    // MARK: - Builder Pattern Tests
    
    func testMicroInteractionBuilderChaining() {
        let view = UIView()
        let builder = view.addMicroInteraction(.tap)
            .withDelay(0.5)
            .withIntensity(0.8)
            .withCondition { true }
            .withCompletion { }
        
        XCTAssertNotNil(builder)
    }
    
    // MARK: - UIControl Event Tests
    
    func testControlEventMapping() {
        let button = UIButton()
        button.addMicroInteraction(.tap, for: .touchUpInside)
        button.addMicroInteraction(.longPress, for: .touchDown)
        
        // Test removal
        button.removeMicroInteraction(for: .touchUpInside)
        button.removeAllMicroInteractions()
        
        XCTAssertTrue(true) // Test passes if no crash
    }
}
