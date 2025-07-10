# Contributing to SwiftMicroInteractions

First off, thank you for considering contributing to SwiftMicroInteractions! It's people like you that make SwiftMicroInteractions such a great tool.


## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check existing issues as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

* **Use a clear and descriptive title** for the issue to identify the problem.
* **Describe the exact steps which reproduce the problem** in as many details as possible.
* **Provide specific examples to demonstrate the steps**.
* **Describe the behavior you observed after following the steps**.
* **Explain which behavior you expected to see instead and why**.
* **Include screenshots and animated GIFs** if possible.
* **Include your environment details** (iOS version, Xcode version, device/simulator).

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

* **Use a clear and descriptive title** for the issue to identify the suggestion.
* **Provide a step-by-step description of the suggested enhancement**.
* **Provide specific examples to demonstrate the steps**.
* **Describe the current behavior** and **explain which behavior you expected to see instead**.
* **Explain why this enhancement would be useful**.

### Pull Requests

* Fill in the required template
* Do not include issue numbers in the PR title
* Follow the Swift style guide
* Include thoughtfully-worded, well-structured tests
* Document new code
* End all files with a newline

## Development Process

1. Fork the repo and create your branch from `main`.
2. If you've added code that should be tested, add tests.
3. If you've changed APIs, update the documentation.
4. Ensure the test suite passes.
5. Make sure your code lints.
6. Issue that pull request!

### Swift Style Guide

* Use 4 spaces for indentation
* Follow Swift API Design Guidelines
* Use meaningful variable and function names
* Add documentation comments for public APIs
* Keep functions focused and small
* Use `// MARK: -` comments to organize code

### Testing

* Write unit tests for new functionality
* Ensure all tests pass before submitting PR
* Test on both simulator and real device if possible
* Include UI tests for visual components when applicable

### Documentation

* Update README.md if needed
* Add inline documentation for public APIs
* Include usage examples for new features
* Update the Example app to demonstrate new functionality

## Project Structure

```
SwiftMicroInteractions/
├── Sources/SwiftMicroInteractions/
│   ├── Core/              # Core functionality
│   ├── Extensions/        # UIKit and SwiftUI extensions
│   ├── Themes/           # Theme system
│   └── Configuration/    # Configuration management
├── Tests/                # Unit tests
└── Example/             # Example app
```

## Running Tests

```bash
swift test
```

Or in Xcode:
1. Open Package.swift
2. Press ⌘+U to run all tests

## Questions?

Feel free to open an issue with your question or reach out to the maintainers directly.

Thank you for contributing! 🎉