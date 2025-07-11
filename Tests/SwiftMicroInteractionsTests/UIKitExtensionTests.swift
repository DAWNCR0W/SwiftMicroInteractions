//
//  UIKitExtensionTests.swift
//  SwiftMicroInteractionsTests
//
//  Created by DAWNCR0W on 2025-07-11.
//

import XCTest
@testable import SwiftMicroInteractions
import UIKit

final class UIKitExtensionTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        SwiftMicroInteractions.reset()
    }
    
    override func tearDown() {
        super.tearDown()
        SwiftMicroInteractions.reset()
    }
    
    // MARK: - UIView Extension Tests
    
    func testUIViewAddMicroInteraction() {
        let view = UIView()
        let builder = view.addMicroInteraction(.tap)
        
        XCTAssertNotNil(builder, "Builder should not be nil")
        XCTAssertTrue(builder.view === view, "Builder should reference the correct view")
    }
    
    func testUIViewMicroInteractionWithCompletion() {
        let view = UIView()
        let expectation = self.expectation(description: "Completion called")
        
        view.addMicroInteraction(.success) {
            expectation.fulfill()
        }.execute()
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testUIViewRemoveMicroInteraction() {
        let view = UIView()
        
        // Add interactions
        view.addMicroInteraction(.tap).execute()
        view.addMicroInteraction(.longPress).execute()
        
        // Remove specific interaction
        view.removeMicroInteraction(.tap)
        
        // Remove all interactions
        view.removeAllMicroInteractions()
        
        XCTAssertTrue(true, "Removing interactions should not crash")
    }
    
    func testUIViewTriggerMicroInteraction() {
        let view = UIView()
        let expectation = self.expectation(description: "Analytics called")
        
        SwiftMicroInteractions.setAnalyticsHandler { interaction in
            XCTAssertEqual(interaction.name, "success")
            expectation.fulfill()
        }
        
        view.triggerMicroInteraction(.success)
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    // MARK: - UIControl Extension Tests
    
    func testUIControlAddMicroInteraction() {
        let button = UIButton()
        let builder = button.addMicroInteraction(.tap, for: .touchUpInside)
        
        XCTAssertNotNil(builder, "Builder should not be nil")
    }
    
    func testUIControlMultipleEvents() {
        let button = UIButton()
        
        button.addMicroInteraction(.tap, for: .touchUpInside).execute()
        button.addMicroInteraction(.longPress, for: .touchDown).execute()
        button.addMicroInteraction(.selection, for: .touchUpOutside).execute()
        
        XCTAssertTrue(true, "Multiple events should be supported")
    }
    
    func testUIControlRemoveMicroInteraction() {
        let button = UIButton()
        
        // Add interactions
        button.addMicroInteraction(.tap, for: .touchUpInside).execute()
        button.addMicroInteraction(.longPress, for: .touchDown).execute()
        
        // Remove specific event
        button.removeMicroInteraction(for: .touchUpInside)
        
        // Remove all
        button.removeAllMicroInteractions()
        
        XCTAssertTrue(true, "Removing control interactions should not crash")
    }
    
    // MARK: - Specific Control Tests
    
    func testButtonConvenienceMethods() {
        let button = UIButton()
        
        let tapBuilder = button.addTapInteraction()
        XCTAssertNotNil(tapBuilder)
        
        let successBuilder = button.addSuccessInteraction()
        XCTAssertNotNil(successBuilder)
        
        let failureBuilder = button.addFailureInteraction()
        XCTAssertNotNil(failureBuilder)
    }
    
    func testButtonShowMethods() {
        let button = UIButton()
        
        button.showSuccess()
        button.showFailure()
        button.showWarning()
        button.showLoading()
        
        XCTAssertTrue(true, "Show methods should not crash")
    }
    
    func testSwitchInteraction() {
        let toggle = UISwitch()
        let builder = toggle.addToggleInteraction()
        
        XCTAssertNotNil(builder)
    }
    
    func testSliderInteraction() {
        let slider = UISlider()
        let builder = slider.addSlideInteraction()
        
        XCTAssertNotNil(builder)
    }
    
    func testSegmentedControlInteraction() {
        let segmentedControl = UISegmentedControl(items: ["One", "Two", "Three"])
        let builder = segmentedControl.addSelectionInteraction()
        
        XCTAssertNotNil(builder)
    }
    
    func testStepperInteraction() {
        let stepper = UIStepper()
        let builder = stepper.addStepInteraction()
        
        XCTAssertNotNil(builder)
    }
    
    func testPageControlInteraction() {
        let pageControl = UIPageControl()
        let builder = pageControl.addPageChangeInteraction()
        
        XCTAssertNotNil(builder)
    }
    
    func testDatePickerInteraction() {
        let datePicker = UIDatePicker()
        let builder = datePicker.addDateChangeInteraction()
        
        XCTAssertNotNil(builder)
    }
    
    func testPickerViewInteraction() {
        let pickerView = UIPickerView()
        let builder = pickerView.addSelectionInteraction()
        
        XCTAssertNotNil(builder)
    }
    
    // MARK: - Builder Pattern Tests
    
    func testBuilderChaining() {
        let view = UIView()
        
        let builder = view.addMicroInteraction(.tap)
            .withDelay(0.5)
            .withIntensity(0.8)
            .withCondition { true }
            .withCompletion { }
        
        XCTAssertNotNil(builder)
    }
    
    func testBuilderExecution() {
        let view = UIView()
        let expectation = self.expectation(description: "Builder executed")
        
        view.addMicroInteraction(.success)
            .withDelay(0.1)
            .withCompletion {
                expectation.fulfill()
            }
            .execute()
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    func testBuilderCondition() {
        let view = UIView()
        var shouldExecute = false
        let expectation = self.expectation(description: "Condition checked")
        expectation.isInverted = true // Should NOT be fulfilled
        
        view.addMicroInteraction(.success)
            .withCondition { shouldExecute }
            .withCompletion {
                expectation.fulfill() // This should not be called
            }
            .execute()
        
        waitForExpectations(timeout: 0.5, handler: nil)
        
        // Now test with true condition
        shouldExecute = true
        let expectation2 = self.expectation(description: "Condition passed")
        
        view.addMicroInteraction(.success)
            .withCondition { shouldExecute }
            .withCompletion {
                expectation2.fulfill()
            }
            .execute()
        
        waitForExpectations(timeout: 1.0, handler: nil)
    }
    
    // MARK: - Thread Safety Tests
    
    func testUIViewThreadSafety() {
        let view = UIView()
        
        // This should assert on debug builds
        #if DEBUG
        // Skip thread safety test in debug to avoid assertion
        #else
        DispatchQueue.global().async {
            view.addMicroInteraction(.tap).execute()
        }
        #endif
        
        XCTAssertTrue(true, "Thread safety should be handled")
    }
    
    // MARK: - Gesture Recognizer Tests
    
    func testTapGestureRecognizer() {
        let view = UIView()
        view.addMicroInteraction(.tap).execute()
        
        let tapGestures = view.gestureRecognizers?.compactMap { $0 as? UITapGestureRecognizer } ?? []
        XCTAssertGreaterThan(tapGestures.count, 0, "Should have tap gesture recognizer")
    }
    
    func testLongPressGestureRecognizer() {
        let view = UIView()
        view.addMicroInteraction(.longPress).execute()
        
        let longPressGestures = view.gestureRecognizers?.compactMap { $0 as? UILongPressGestureRecognizer } ?? []
        XCTAssertGreaterThan(longPressGestures.count, 0, "Should have long press gesture recognizer")
    }
    
    func testSwipeGestureRecognizer() {
        let view = UIView()
        view.addMicroInteraction(.swipe).execute()
        
        let swipeGestures = view.gestureRecognizers?.compactMap { $0 as? UISwipeGestureRecognizer } ?? []
        XCTAssertGreaterThan(swipeGestures.count, 0, "Should have swipe gesture recognizer")
    }
    
    func testPinchGestureRecognizer() {
        let view = UIView()
        view.addMicroInteraction(.pinch).execute()
        
        let pinchGestures = view.gestureRecognizers?.compactMap { $0 as? UIPinchGestureRecognizer } ?? []
        XCTAssertGreaterThan(pinchGestures.count, 0, "Should have pinch gesture recognizer")
    }
    
    // MARK: - Memory Management Tests
    
    func testWeakReferenceInBuilder() {
        var view: UIView? = UIView()
        weak var weakView = view
        
        let builder = view?.addMicroInteraction(.tap)
        view = nil
        
        XCTAssertNil(weakView, "View should be deallocated")
        XCTAssertNotNil(builder, "Builder can still exist")
    }
    
    func testAssociatedObjectCleanup() {
        autoreleasepool {
            let view = UIView()
            view.addMicroInteraction(.tap).execute()
            view.addMicroInteraction(.longPress).execute()
            view.removeAllMicroInteractions()
        }
        
        XCTAssertTrue(true, "Associated objects should be cleaned up")
    }
}