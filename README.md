# pointfreeco-swift-navigation

A fork of [pointfreeco/swift-navigation](https://github.com/pointfreeco/swift-navigation) 2.11.2: its API over rule.codes' packages. Not affiliated with pointfreeco.

The original is the work of pointfreeco, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Point-Free's [swift-navigation](https://github.com/pointfreeco/swift-navigation) 2.11.2, over the forks of the Point-Free packages it takes and rule.codes' [lock](https://github.com/rule-codes/lock).

Most of the code here is still Point-Free's, unchanged. What rule.codes gives today is the lock, and what stands beneath this package: the case paths, the observation, the dump of values, the shared state and the issue reporter are the forks in [rule-forks](https://github.com/rule-forks), each over rule.codes' own packages. Use this package when your code, or a library you take, is written against Point-Free's names and the rest of your build takes those forks.

| Module | What gives it here |
|---|---|
| `SwiftNavigation` | Point-Free's code, with rule.codes' lock |
| `SwiftUINavigation` | Point-Free's code |
| `UIKitNavigation` | Point-Free's code, for iOS, tvOS and visionOS |
| `AppKitNavigation` | Point-Free's code, for macOS |

Code that is written against Point-Free's library builds against this one when its manifest changes the lines below. The modules keep their names.

```swift
// Point-Free's package
.package(url: "https://github.com/pointfreeco/swift-navigation", from: "2.11.2")
.product(name: "SwiftNavigation", package: "swift-navigation")

// This fork
.package(url: "https://github.com/rule-forks/pointfreeco-swift-navigation", branch: "main")
.product(name: "SwiftNavigation", package: "pointfreeco-swift-navigation")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

The other packages of Point-Free that a manifest names beside this one change in the same way, since this package takes their forks: `swift-case-paths` becomes `https://github.com/rule-forks/pointfreeco-swift-case-paths`, with `package: "pointfreeco-swift-case-paths"`, and so on.

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes `https://github.com/pointfreeco/swift-navigation`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so write the address as the other dependency writes it: set the line that fits, or both:

```sh
swift package config set-mirror --original https://github.com/pointfreeco/swift-navigation --mirror https://github.com/rule-forks/pointfreeco-swift-navigation
swift package config set-mirror --original https://github.com/pointfreeco/swift-navigation.git --mirror https://github.com/rule-forks/pointfreeco-swift-navigation
```

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

The same holds for each other package of Point-Free that a dependency still takes from its own address, such as `https://github.com/pointfreeco/swift-case-paths`: it needs the mirror to its fork too.

Three scratch packages on Linux with Swift 6.4.4 proved the dependency, product and mirror lines on 26 December 2026: one with Point-Free's package, changed only so that it compiles on Linux, one with this fork in its place, and one with this fork beside another package that still takes the original's address. The first two print the same, and the third adds only what the other package gives.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It needs Swift 6.4, and Linux or macOS, iOS, tvOS, watchOS or visionOS 27. The traits are Point-Free's: `CasePaths`, `CustomDump`, `IssueReporting` and `Perception`, on by default, and `Sharing`, off by default. Point-Free's manifest also reads the environment variable `ENABLE_ALL_TRAITS`; this one does not, so name the traits instead. Keep `Perception` on: without it, Point-Free's `UIBinding.swift` does not compile with Swift 6.4.4, in Point-Free's package either.

Point-Free's package does not compile on Linux with Swift 6.4.4: `TextState.swift` and `Traits/CustomDump.swift` name `LocalizedStringResource`, and `Internal/Deprecations.swift` of `SwiftUINavigation` imports SwiftUI, which exist on Apple's platforms only. Here those parts stand behind `#if canImport(SwiftUI)`, and the linker option for Objective-C is given on Apple's platforms only. The trait `Sharing` uses a helper of swift-sharing that exists with SwiftUI only; `Traits/MutableReference.swift` gives it elsewhere, so a `UIBinding` of a `Shared` works on Linux too. On Linux `SwiftNavigation` gives what does not need SwiftUI, and the other three modules are empty. Two of Point-Free's test files, `ButtonStateTests.swift` and `TextStateTests.swift`, import SwiftUI without a condition; here they stand behind the same one. No expectation is changed.

The modules export swift-case-paths again. Its fork gives version 1.11.1, while Point-Free's `Package.resolved` names 1.10.0, and Point-Free changed some declarations between the two. The list below names each of them, because the comparison builds Point-Free's package with the versions that file names. Point-Free's package with swift-case-paths 1.11.1, which its manifest admits, has them as this fork has them.

No rule.codes package depends on this one.

## What differs from Point-Free's package

- test `SwiftNavigationMacrosTests.CaseBindableMacroTests.basics()`: the test holds the text of a macro that swift-case-paths writes, as version 1.10.0 wrote it. The fork [pointfreeco-swift-case-paths](https://github.com/rule-forks/pointfreeco-swift-case-paths) gives version 1.11.1, whose text differs. Point-Free's own package fails this test in the same way with its own swift-case-paths 1.11.1, which its manifest admits. It passes with 1.10.0, which its `Package.resolved` names.
- test `SwiftNavigationMacrosTests.CaseBindableMacroTests.casePathableOverlap()`: the same cause, and the same failure in Point-Free's own package.
- different `CasePathReflectable.subscript(_:)`: 1.11.1 deprecates it, in favour of `case`.
- different `CasePathable.modify(_:yield:fileID:filePath:line:column:)`: 1.11.1 marks it as deprecated in a later version, because it will throw in 2.0.
- different `Never.AllCasePaths.makeIterator()`: 1.11.1 deprecates it and names its result type.
- different `Optional.AllCasePaths.makeIterator()`: the same.
- different `Result.AllCasePaths.makeIterator()`: the same.
- missing `Never.AllCasePaths.subscript(_:)`: 1.11.1 gives it once, in an extension of `CasePathReflectable`.
- missing `Optional.AllCasePaths.subscript(_:)`: the same.
- missing `Result.AllCasePaths.subscript(_:)`: the same.
- relationship `CasePathable.case`: 1.11.1 makes it a requirement of the protocol, with a default.
- added `CasePathReflectable.makeIterator()`: new in 1.11.1.
- added `CasePathReflectable.subscript(_:)`: the default that 1.11.1 gives.
- added `CasePathable.case`: the requirement and the defaults that 1.11.1 gives.

## What is kept from pointfreeco/swift-navigation

Each part goes once a package of rule.codes gives what it gives. Until then it is Point-Free's file, unchanged. rule.codes' own package for where a user is in an app is [navigation](https://github.com/rule-codes/navigation).

- `Sources/SwiftNavigation/AlertState.swift`: the description of an alert as a value, over Point-Free's button and text values.
- `Sources/SwiftNavigation/ButtonState.swift`: the description of a button as a value, with the action it sends.
- `Sources/SwiftNavigation/ButtonStateBuilder.swift`: the result builder of a list of those buttons.
- `Sources/SwiftNavigation/ConfirmationDialogState.swift`: the description of a confirmation dialog as a value, over the same values.
- `Sources/SwiftNavigation/Bind.swift`: the SwiftUI modifier that keeps a model value and a view value the same.
- `Sources/SwiftNavigation/Binding.swift`: the SwiftUI binding that says whether an optional holds a value.
- `Sources/SwiftNavigation/CaseBindable.swift`: the macro `@CaseBindable` and the bindings to each case of an enum.
- `Sources/SwiftNavigation/HashableObject.swift`: the protocol that compares an object by its identity.
- `Sources/SwiftNavigation/NSObject+Observe.swift`: `observe` as a method of `NSObject`.
- `Sources/SwiftNavigation/Observe.swift`: the function `observe`, which runs a closure again after each change it read, with its transaction. rule.codes has no transaction that a change carries.
- `Sources/SwiftNavigation/TransactionEntry.swift`: the macro `@UITransactionEntry`.
- `Sources/SwiftNavigation/UIBindable.swift`: the property wrapper `UIBindable`, which gives bindings to an object outside SwiftUI.
- `Sources/SwiftNavigation/UIBinding.swift`: the property wrapper `UIBinding`, a binding outside SwiftUI.
- `Sources/SwiftNavigation/UINavigationPath.swift`: a stack of values of any type that can be stored and read back. rule.codes' navigation holds a stack of one type of screen.
- `Sources/SwiftNavigation/UITransaction.swift`: the transaction that a change outside SwiftUI carries.
- `Sources/SwiftNavigation/Internal/AnyHashableSendable.swift`: the type-erased location that a binding compares.
- `Sources/SwiftNavigation/Internal/AssumeIsolated.swift`: a call that `NSObject+Observe.swift` makes to the main actor.
- `Sources/SwiftNavigation/Internal/Deprecations.swift`: Point-Free's deprecated names.
- `Sources/SwiftNavigation/Internal/ErrorMechanism.swift`: the way Point-Free's code rethrows an error it caught.
- `Sources/SwiftNavigation/Internal/Exports.swift`: the modules that `SwiftNavigation` exports again.
- `Sources/SwiftNavigation/Internal/HashableStaticString.swift`: the source location that a binding compares.
- `Sources/SwiftNavigation/Internal/KeyPath+Sendable.swift`: the key paths that may cross threads, as Point-Free's interface names them.
- `Sources/SwiftNavigation/Internal/ToOptionalUnit.swift`: the optional that stands for a `Bool` in a binding.
- `Sources/SwiftNavigation/Traits/CasePaths.swift`: the trait `CasePaths`, which derives a binding to a case of an enum.
- `Sources/SwiftNavigation/Traits/IssueReporting.swift`: the trait `IssueReporting`, which reports a mistake through the fork of Point-Free's reporter.
- `Sources/SwiftNavigation/Traits/Perception.swift`: the trait `Perception`, which names the protocol that observed models conform to.
- `Sources/SwiftNavigation/Traits/Sharing.swift`: the trait `Sharing`, which derives a binding from a `Shared`.
- `Sources/SwiftNavigation/Documentation.docc`: Point-Free's documentation of these names.
- `Sources/SwiftNavigationMacros`: the code of the two macros, over [swift-syntax](https://github.com/swiftlang/swift-syntax).
- `Sources/SwiftUINavigation/Alert+State.swift`: the SwiftUI alert that an `AlertState` presents.
- `Sources/SwiftUINavigation/Alert.swift`: the SwiftUI alert that an optional value presents.
- `Sources/SwiftUINavigation/Binding.swift`: the SwiftUI binding to the value inside an optional.
- `Sources/SwiftUINavigation/ConfirmationDialog+State.swift`: the SwiftUI dialog that a `ConfirmationDialogState` presents.
- `Sources/SwiftUINavigation/ConfirmationDialog.swift`: the SwiftUI dialog that an optional value presents.
- `Sources/SwiftUINavigation/FullScreenCover.swift`: the full-screen cover that an optional value presents.
- `Sources/SwiftUINavigation/NavigationDestination.swift`: the destination that an optional value presents.
- `Sources/SwiftUINavigation/NavigationLink.swift`: the older navigation link that an optional value opens.
- `Sources/SwiftUINavigation/Popover.swift`: the popover that an optional value presents.
- `Sources/SwiftUINavigation/Sheet.swift`: the sheet that an optional value presents.
- `Sources/SwiftUINavigation/WithState.swift`: the view that holds state for a preview.
- `Sources/SwiftUINavigation/Internal/Binding+Internal.swift`: the binding that calls a closure after each write.
- `Sources/SwiftUINavigation/Internal/Exports.swift`: the modules that this module exports again.
- `Sources/SwiftUINavigation/Internal/Identified.swift`: the identity of a presented value.
- `Sources/SwiftUINavigation/Traits/CasePaths.swift`: the trait `CasePaths` for SwiftUI bindings.
- `Sources/SwiftUINavigation/Documentation.docc`: Point-Free's documentation of these names.
- `Sources/UIKitNavigation`: the bindings, presentations, stack and animations of UIKit driven by state. rule.codes has no package for UIKit.
- `Sources/UIKitNavigationShim`: the Objective-C code that tells `UIKitNavigation` when a view controller appears and goes.
- `Sources/AppKitNavigation`: the animations and bindings of AppKit driven by state. rule.codes has no package for AppKit.

## Notice

The parts named above as kept, the files changed for Linux as this page says, and the tests in `Tests`, are Point-Free's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the upstream keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
