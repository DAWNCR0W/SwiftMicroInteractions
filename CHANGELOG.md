# Changelog

All notable changes to SwiftMicroInteractions will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.1] - 2025-07-11

### Fixed
- 🐛 Bundle.module compatibility issue for non-SPM integrations (CocoaPods, Carthage)
  - Now checks multiple bundle locations in fallback order
  - Supports Bundle.module (SPM), Bundle(for:), and Bundle.main
- 🔒 Thread safety issues in UIKit extensions
  - Added main thread assertions to prevent race conditions
  - All UI operations now verify thread safety
- 🛡️ Associated object key safety improvements
  - Replaced force-unwrapped UnsafeRawPointer with safer UInt8 approach
  - Eliminates potential crashes from pointer operations
- 🎭 SwiftUI onDisappear animation implementation
  - Fixed issue where animations weren't visible during view removal
  - Now properly handles haptic and sound feedback on disappear

### Added
- 🧪 Comprehensive test coverage
  - HapticEngineTests: Thread safety, edge cases, and memory management
  - SoundEngineTests: Bundle loading, caching, and concurrent playback
  - AnimationEngineTests: All animation styles and theme integration
  - UIKitExtensionTests: Complete coverage of all UIView and UIControl extensions
  - SwiftUIExtensionTests: View modifiers, bindings, and environment values
  - EdgeCaseTests: Extreme values, race conditions, and memory pressure scenarios
- 📝 Improved documentation
  - Added changelog section to README
  - Updated version references to 1.0.1

### Changed
- 📦 Better support for various integration methods beyond SPM
- 🔧 Enhanced error handling and fallback mechanisms

## [1.0.0] - 2025-07-10

### Added
- 🎉 Initial release
- 🎯 Easy integration with simple API
- 📱 Full haptic feedback support for all iOS haptic types
- 🔊 Built-in sound effects with system sound fallback
- ✨ Beautiful animations (bounce, shake, pulse, flash, elastic, morph, ripple)
- 🎨 Theme system with pre-built themes (Default, Subtle, Energetic)
- ♿️ Accessibility support with system settings respect
- 🔋 Battery conscious mode and adaptive feedback
- 📊 Analytics handler integration
- 🐛 Debug mode with visual indicators
- 📱 Full UIKit support with extensions for all common controls
- 🎯 Complete SwiftUI support with view modifiers
- 📚 Comprehensive documentation and example app
- ✅ Unit tests for core functionality

[1.0.1]: https://github.com/dawncr0w/SwiftMicroInteractions/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/dawncr0w/SwiftMicroInteractions/releases/tag/v1.0.0