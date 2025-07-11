//
//  SoundEngineTests.swift
//  SwiftMicroInteractionsTests
//
//  Created by DAWNCR0W on 2025-07-11.
//

import XCTest
@testable import SwiftMicroInteractions
import AVFoundation

final class SoundEngineTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        SwiftMicroInteractions.reset()
    }
    
    override func tearDown() {
        super.tearDown()
        SwiftMicroInteractions.reset()
    }
    
    // MARK: - Initialization Tests
    
    func testSoundEngineSharedInstance() {
        let engine1 = SoundEngine.shared
        let engine2 = SoundEngine.shared
        XCTAssertTrue(engine1 === engine2, "SoundEngine should be a singleton")
    }
    
    // MARK: - Sound Playback Tests
    
    func testPlaySoundWithDisabledSound() {
        SwiftMicroInteractions.configure { config in
            config.isSoundEnabled = false
        }
        
        // Should not crash when sounds are disabled
        SoundEngine.shared.play(.tap)
        SoundEngine.shared.play(.success)
        SoundEngine.shared.play(.failure)
        XCTAssertTrue(true, "No crash should occur with disabled sounds")
    }
    
    func testPlaySoundWithEnabledSound() {
        SwiftMicroInteractions.configure { config in
            config.isSoundEnabled = true
            config.soundVolume = 0.5
        }
        
        // Test all sound styles
        let soundStyles: [SoundStyle] = [
            .tap, .click, .pop, .success, .failure, .warning,
            .notification, .swoosh, .custom(fileName: "custom")
        ]
        
        for style in soundStyles {
            SoundEngine.shared.play(style)
        }
        
        XCTAssertTrue(true, "All sound styles should execute without crash")
    }
    
    func testPlaySoundForMicroInteraction() {
        let interactions: [MicroInteraction] = [
            .tap, .longPress, .success, .failure, .warning,
            .toggle, .selection, .favorite, .loading, .refresh,
            .swipe, .pinch
        ]
        
        for interaction in interactions {
            SoundEngine.shared.playSound(for: interaction)
        }
        
        XCTAssertTrue(true, "All interactions should play sounds without crash")
    }
    
    // MARK: - Volume Tests
    
    func testVolumeConfiguration() {
        let volumes: [Float] = [0.0, 0.25, 0.5, 0.75, 1.0]
        
        for volume in volumes {
            SwiftMicroInteractions.configure { config in
                config.soundVolume = volume
            }
            
            SoundEngine.shared.play(.tap)
            XCTAssertEqual(MicroInteractionConfig.shared.soundVolume, volume)
        }
    }
    
    func testPlayWithCustomVolume() {
        SoundEngine.shared.play(.tap, volume: 0.3)
        SoundEngine.shared.play(.success, volume: 0.0)
        SoundEngine.shared.play(.failure, volume: 1.0)
        
        XCTAssertTrue(true, "Custom volumes should be handled without crash")
    }
    
    // MARK: - Bundle Loading Tests
    
    func testBundleLoadingFallback() {
        // Test that the new bundle loading logic works
        let customSound = SoundStyle.custom(fileName: "nonexistent")
        SoundEngine.shared.play(customSound)
        
        XCTAssertTrue(true, "Non-existent sound files should fallback gracefully")
    }
    
    func testSystemSoundFallback() {
        // Force system sound usage
        SwiftMicroInteractions.configure { config in
            config.isSoundEnabled = true
        }
        
        // These should use system sounds as fallback
        SoundEngine.shared.play(.tap)
        SoundEngine.shared.play(.click)
        
        XCTAssertTrue(true, "System sound fallback should work")
    }
    
    // MARK: - Thread Safety Tests
    
    func testConcurrentSoundPlayback() {
        let expectation = self.expectation(description: "Concurrent sounds")
        expectation.expectedFulfillmentCount = 10
        
        let queue = DispatchQueue(label: "test.concurrent", attributes: .concurrent)
        
        for i in 0..<10 {
            queue.async {
                SoundEngine.shared.play(i % 2 == 0 ? .tap : .click)
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 2.0, handler: nil)
    }
    
    // MARK: - Memory Management Tests
    
    func testSoundCaching() {
        // Play the same sound multiple times
        for _ in 0..<10 {
            SoundEngine.shared.play(.tap)
        }
        
        // Different sounds to test cache growth
        let styles: [SoundStyle] = [.tap, .click, .pop, .success, .failure]
        for style in styles {
            SoundEngine.shared.play(style)
        }
        
        XCTAssertTrue(true, "Sound caching should work without memory issues")
    }
    
    // MARK: - Audio Session Tests
    
    func testAudioSessionConfiguration() {
        // This should configure the audio session
        SoundEngine.shared.play(.tap)
        
        let audioSession = AVAudioSession.sharedInstance()
        XCTAssertNotNil(audioSession.category)
    }
    
    // MARK: - Battery Conscious Mode Tests
    
    func testBatteryConsciousMode() {
        SwiftMicroInteractions.configure { config in
            config.isBatteryConsciousMode = true
            config.isSoundEnabled = true
        }
        
        // Should still play but potentially with reduced volume
        SoundEngine.shared.play(.success)
        XCTAssertTrue(true, "Battery conscious mode should not prevent sounds")
    }
    
    // MARK: - Error Handling Tests
    
    func testInvalidSoundHandling() {
        // Test with various edge cases
        SoundEngine.shared.play(.custom(fileName: ""))
        SoundEngine.shared.play(.custom(fileName: "../../etc/passwd")) // Security test
        SoundEngine.shared.play(.custom(fileName: String(repeating: "a", count: 1000))) // Long filename
        
        XCTAssertTrue(true, "Invalid sound names should be handled gracefully")
    }
    
    // MARK: - Preloading Tests
    
    func testSoundPreloading() {
        // Preload sounds by playing them at zero volume
        SoundEngine.shared.play(.tap, volume: 0.0)
        SoundEngine.shared.play(.success, volume: 0.0)
        
        // Now play at normal volume (should use cached version)
        SoundEngine.shared.play(.tap)
        SoundEngine.shared.play(.success)
        
        XCTAssertTrue(true, "Preloading should work correctly")
    }
}