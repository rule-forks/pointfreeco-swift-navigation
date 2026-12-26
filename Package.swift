// swift-tools-version: 6.4

import CompilerPluginSupport
import PackageDescription

let package = Package(
    name: "pointfreeco-swift-navigation",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "SwiftNavigation", targets: ["SwiftNavigation"]),
        .library(name: "SwiftUINavigation", targets: ["SwiftUINavigation"]),
        .library(name: "UIKitNavigation", targets: ["UIKitNavigation"]),
        .library(name: "AppKitNavigation", targets: ["AppKitNavigation"]),
    ],
    traits: [
        .default(enabledTraits: ["CasePaths", "CustomDump", "IssueReporting", "Perception"]),
        .trait(
            name: "CasePaths",
            description: "Drive enum navigation and form data with CasePaths"
        ),
        .trait(
            name: "CustomDump",
            description: "Pretty-print and diff SwiftNavigation's data types using CustomDump"
        ),
        .trait(
            name: "IssueReporting",
            description: "Surface logical issues as unobtrusive runtime warnings"
        ),
        .trait(
            name: "Perception",
            description: "Back-port Swift Observation to older platforms"
        ),
        .trait(
            name: "Sharing",
            description: "Derive bindings from '@Shared' state"
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-case-paths", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-custom-dump", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-issue-reporting", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-macro-testing", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-perception", branch: "main"),
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-sharing", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0"..<"605.0.0"),
    ],
    targets: [
        .target(
            name: "SwiftNavigation",
            dependencies: [
                .target(name: "SwiftNavigationMacros"),
                .product(
                    name: "CasePaths",
                    package: "pointfreeco-swift-case-paths",
                    condition: .when(traits: ["CasePaths"])
                ),
                .product(
                    name: "CustomDump",
                    package: "pointfreeco-swift-custom-dump",
                    condition: .when(traits: ["CustomDump"])
                ),
                .product(
                    name: "IssueReporting",
                    package: "pointfreeco-swift-issue-reporting",
                    condition: .when(traits: ["IssueReporting"])
                ),
                .product(name: "Lock", package: "lock"),
                .product(
                    name: "Perception",
                    package: "pointfreeco-swift-perception",
                    condition: .when(traits: ["Perception"])
                ),
                .product(
                    name: "PerceptionCore",
                    package: "pointfreeco-swift-perception",
                    condition: .when(traits: ["Perception"])
                ),
                .product(
                    name: "Sharing",
                    package: "pointfreeco-swift-sharing",
                    condition: .when(traits: ["Sharing"])
                ),
            ]
        ),
        .testTarget(
            name: "SwiftNavigationTests",
            dependencies: [
                .target(name: "SwiftNavigation"),
                .product(name: "IssueReportingTestSupport", package: "pointfreeco-swift-issue-reporting"),
            ]
        ),
        .macro(
            name: "SwiftNavigationMacros",
            dependencies: [
                .product(
                    name: "CasePathsMacrosSupport",
                    package: "pointfreeco-swift-case-paths",
                    condition: .when(traits: ["CasePaths"])
                ),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
                .product(name: "SwiftDiagnostics", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "SwiftNavigationMacrosTests",
            dependencies: [
                .target(name: "SwiftNavigationMacros"),
                .product(name: "MacroTesting", package: "pointfreeco-swift-macro-testing"),
            ]
        ),
        .target(
            name: "SwiftUINavigation",
            dependencies: [
                .target(name: "SwiftNavigation"),
                .product(
                    name: "CasePaths",
                    package: "pointfreeco-swift-case-paths",
                    condition: .when(traits: ["CasePaths"])
                ),
                .product(
                    name: "IssueReporting",
                    package: "pointfreeco-swift-issue-reporting",
                    condition: .when(traits: ["IssueReporting"])
                ),
            ]
        ),
        .testTarget(
            name: "SwiftUINavigationTests",
            dependencies: [
                .target(name: "SwiftUINavigation"),
                .product(name: "IssueReportingTestSupport", package: "pointfreeco-swift-issue-reporting"),
            ]
        ),
        .target(
            name: "UIKitNavigation",
            dependencies: [
                .target(name: "SwiftNavigation"),
                .target(name: "UIKitNavigationShim"),
            ],
            linkerSettings: [
                .unsafeFlags(
                    ["-Xlinker", "-ObjC"],
                    .when(platforms: [.macOS, .iOS, .macCatalyst, .tvOS, .watchOS, .visionOS])
                )
            ]
        ),
        .target(
            name: "UIKitNavigationShim"
        ),
        .testTarget(
            name: "UIKitNavigationTests",
            dependencies: [
                .target(name: "UIKitNavigation"),
                .product(name: "IssueReportingTestSupport", package: "pointfreeco-swift-issue-reporting"),
            ]
        ),
        .target(
            name: "AppKitNavigation",
            dependencies: [
                .target(name: "SwiftNavigation")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets {
    target.swiftSettings = target.swiftSettings ?? []
    target.swiftSettings?.append(contentsOf: [
        .enableExperimentalFeature("CheckImplementationOnly"),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("ImmutableWeakCaptures"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    ])
}
