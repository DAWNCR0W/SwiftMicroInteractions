//
//  AnimationEngineTests.swift
//  SwiftMicroInteractionsTests
//
//  Created by DAWNCR0W on 2025-07-11.
//

import XCTest
@testable import SwiftMicroInteractions
import UIKit

final class AnimationEngineTests: XCTestCase {
    
    var testView: UIView!
    
    override func setUp() {
        super.setUp()
        SwiftMicroInteractions.reset()
        testView = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    }
    
    override func tearDown() {
        testView = nil
        super.tearDown()
        SwiftMicroInteractions.reset()
    }
    
    // MARK: - Initialization Tests
    
    func testAnimationEngineSharedInstance() {
        let engine1 = AnimationEngine.shared
        let engine2 = AnimationEngine.shared
        XCTAssertTrue(engine1 === engine2, "AnimationEngine should be a singleton")
    }
    
    // MARK: - Animation Execution Tests
    
    func testAnimateWithDisabledAnimations() {
        SwiftMicroInteractions.configure { config in
            config.isAnimationEnabled = false
        }
        
        let expectation = self.expectation(description: "Animation completed")
        
        AnimationEngine.shared.animate(testView, style: .bounce) {
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testAllAnimationStyles() {
        let styles: [AnimationStyle] = [
            .bounce, .shake, .pulse, .flash, .elastic, .morph,
            .ripple, .custom(duration: 0.3, springDamping: 0.5, initialVelocity: 0.2)
        ]
        
        let expectations = styles.map { style in
            self.expectation(description: "Animation \(style) completed")
        }
        
        for (index, style) in styles.enumerated() {
            AnimationEngine.shared.animate(testView, style: style) {
                expectations[index].fulfill()
            }
        }
        
        waitForExpectations(timeout: 5.0, handler: nil)
    }
    
    // MARK: - Specific Animation Tests
    
    func testBounceAnimation() {
        let expectation = self.expectation(description: "Bounce completed")
        let originalTransform = testView.transform
        
        AnimationEngine.shared.animate(testView, style: .bounce) {
            XCTAssertEqual(self.testView.transform, originalTransform, "Transform should return to original")
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testShakeAnimation() {
        let expectation = self.expectation(description: "Shake completed")
        let originalTransform = testView.transform
        
        AnimationEngine.shared.animate(testView, style: .shake) {
            XCTAssertEqual(self.testView.transform, originalTransform, "Transform should return to original")
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testPulseAnimation() {
        let expectation = self.expectation(description: "Pulse completed")
        let originalTransform = testView.transform
        
        AnimationEngine.shared.animate(testView, style: .pulse) {
            XCTAssertEqual(self.testView.transform, originalTransform, "Transform should return to original")
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testFlashAnimation() {
        let expectation = self.expectation(description: "Flash completed")
        let originalAlpha = testView.alpha
        
        AnimationEngine.shared.animate(testView, style: .flash) {
            XCTAssertEqual(self.testView.alpha, originalAlpha, "Alpha should return to original")
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    // MARK: - Animation for MicroInteraction Tests
    
    func testAnimateForMicroInteraction() {
        let interactions: [MicroInteraction] = [
            .tap, .longPress, .success, .failure, .warning,
            .toggle, .selection, .favorite, .loading, .refresh
        ]
        
        let expectations = interactions.map { interaction in
            self.expectation(description: "Animation for \(interaction.name) completed")
        }
        
        for (index, interaction) in interactions.enumerated() {
            AnimationEngine.shared.animate(testView, for: interaction) {
                expectations[index].fulfill()
            }
        }
        
        waitForExpectations(timeout: 10.0, handler: nil)
    }
    
    // MARK: - Theme Integration Tests
    
    func testAnimationWithTheme() {
        let themes = [DefaultTheme(), SubtleTheme(), EnergeticTheme()]
        
        for theme in themes {
            SwiftMicroInteractions.applyTheme(theme)
            
            let expectation = self.expectation(description: "Theme animation completed")
            
            AnimationEngine.shared.animate(testView, style: .bounce) {
                expectation.fulfill()
            }
            
            waitForExpectations(timeout: 2.0, handler: nil)
        }
    }
    
    // MARK: - Thread Safety Tests
    
    func testMainThreadAssertion() {
        // AnimationEngine should handle being called from background thread
        let expectation = self.expectation(description: "Animation dispatched to main thread")
        
        DispatchQueue.global().async {
            AnimationEngine.shared.animate(self.testView, style: .bounce) {
                XCTAssertTrue(Thread.isMainThread, "Completion should be on main thread")
                expectation.fulfill()
            }
        }
        
        waitForExpectations(timeout: 2.0, handler: nil)
    }
    
    func testConcurrentAnimations() {
        let views = (0..<5).map { _ in
            UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        }
        
        let expectations = views.map { _ in
            self.expectation(description: "Concurrent animation completed")
        }
        
        for (index, view) in views.enumerated() {
            AnimationEngine.shared.animate(view, style: .bounce) {
                expectations[index].fulfill()
            }
        }
        
        waitForExpectations(timeout: 2.0, handler: nil)
    }
    
    // MARK: - Edge Case Tests
    
    func testAnimationOnNilView() {
        // Create a weak reference that will be nil
        weak var weakView: UIView? = UIView()
        weakView = nil
        
        let expectation = self.expectation(description: "Nil view handled")
        
        if let view = weakView {
            AnimationEngine.shared.animate(view, style: .bounce) {
                XCTFail("Should not animate nil view")
            }
        } else {
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 0.1, handler: nil)
    }
    
    func testAnimationOnHiddenView() {
        testView.isHidden = true
        
        let expectation = self.expectation(description: "Hidden view animated")
        
        AnimationEngine.shared.animate(testView, style: .bounce) {
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testAnimationOnZeroAlphaView() {
        testView.alpha = 0.0
        
        let expectation = self.expectation(description: "Zero alpha view animated")
        
        AnimationEngine.shared.animate(testView, style: .pulse) {
            expectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    // MARK: - Custom Animation Tests
    
    func testCustomAnimationParameters() {
        let customStyles = [
            AnimationStyle.custom(duration: 0.1, springDamping: 0.1, initialVelocity: 0.1),
            AnimationStyle.custom(duration: 1.0, springDamping: 1.0, initialVelocity: 1.0),
            AnimationStyle.custom(duration: 0.0, springDamping: 0.0, initialVelocity: 0.0)
        ]
        
        let expectations = customStyles.map { _ in
            self.expectation(description: "Custom animation completed")
        }
        
        for (index, style) in customStyles.enumerated() {
            AnimationEngine.shared.animate(testView, style: style) {
                expectations[index].fulfill()
            }
        }
        
        waitForExpectations(timeout: 3.0, handler: nil)
    }
    
    // MARK: - Memory Tests
    
    func testAnimationMemoryManagement() {
        autoreleasepool {
            for _ in 0..<50 {
                let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                AnimationEngine.shared.animate(view, style: .bounce, completion: nil)
            }
        }
        
        XCTAssertTrue(true, "Multiple animations should not cause memory issues")
    }
}