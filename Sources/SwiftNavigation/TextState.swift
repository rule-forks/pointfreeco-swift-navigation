#if canImport(SwiftUI)
    import Foundation
    public import SwiftUI
#else
    public import Foundation
#endif

public struct TextState: Equatable, Hashable, Sendable {
    let storage: Storage

    #if canImport(SwiftUI)
        var modifiers: [Modifier] = []

        enum Modifier: Equatable, Hashable, Sendable {
            case accessibilityHeading(AccessibilityHeadingLevel)
            case accessibilityLabel(TextState)
            case accessibilityTextContentType(AccessibilityTextContentType)
            case baselineOffset(CGFloat)
            case bold(isActive: Bool)
            case font(Font?)
            case fontDesign(Font.Design?)
            case fontWeight(Font.Weight?)
            case fontWidth(FontWidth?)
            case foregroundColor(Color?)
            case italic(isActive: Bool)
            case kerning(CGFloat)
            case monospacedDigit
            case speechAdjustedPitch(Double)
            case speechAlwaysIncludesPunctuation(Bool)
            case speechAnnouncementsQueued(Bool)
            case speechSpellsOutCharacters(Bool)
            case strikethrough(isActive: Bool, pattern: LineStylePattern?, color: Color?)
            case tracking(CGFloat)
            case underline(isActive: Bool, pattern: LineStylePattern?, color: Color?)
        }

        public enum FontWidth: String, Equatable, Hashable, Sendable {
            case compressed
            case condensed
            case expanded
            case standard

            @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
            var toSwiftUI: SwiftUI.Font.Width {
                switch self {
                case .compressed: return .compressed
                case .condensed: return .condensed
                case .expanded: return .expanded
                case .standard: return .standard
                }
            }
        }

        public enum LineStylePattern: String, Equatable, Hashable, Sendable {
            case dash
            case dashDot
            case dashDotDot
            case dot
            case solid

            @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
            var toSwiftUI: SwiftUI.Text.LineStyle.Pattern {
                switch self {
                case .dash: return .dash
                case .dashDot: return .dashDot
                case .dashDotDot: return .dashDotDot
                case .dot: return .dot
                case .solid: return .solid
                }
            }
        }
    #endif

    enum Storage: Equatable, Hashable, @unchecked Sendable {
        indirect case concatenated(TextState, TextState)
        #if canImport(SwiftUI)
            case localizedStringKey(
                LocalizedStringKey,
                tableName: String?,
                bundle: Bundle?,
                comment: StaticString?
            )
            case localizedStringResource(LocalizedStringResourceBox)
        #endif
        case verbatim(String)

        static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.concatenated(let l1, let l2), .concatenated(let r1, let r2)):
                return l1 == r1 && l2 == r2

            case (.concatenated, .verbatim),
                (.verbatim, .concatenated):
                return false

            case (.verbatim(let lhs), .verbatim(let rhs)):
                return lhs == rhs

            #if canImport(SwiftUI)
                case (.concatenated, .localizedStringResource),
                    (.localizedStringResource, .concatenated):
                    return false

                case (.verbatim(let string), .localizedStringResource(let resource)),
                    (.localizedStringResource(let resource), .verbatim(let string)):
                    return string == resource.asString()

                case (.localizedStringResource(let lhs), .localizedStringResource(let rhs)):
                    return lhs.asString() == rhs.asString()

                case (.concatenated, .localizedStringKey),
                    (.localizedStringKey, .concatenated):
                    return false

                case (
                    .verbatim(let string), .localizedStringKey(let key, let table, let bundle, let comment)
                ),
                    (.localizedStringKey(let key, let table, let bundle, let comment), .verbatim(let string)):
                    return string == key.formatted(tableName: table, bundle: bundle, comment: comment)

                case (
                    .localizedStringKey(let lk, let lt, let lb, let lc),
                    .localizedStringKey(let rk, let rt, let rb, let rc)
                ):
                    return lk.formatted(tableName: lt, bundle: lb, comment: lc)
                        == rk.formatted(tableName: rt, bundle: rb, comment: rc)

                case (
                    .localizedStringKey(let key, let table, let bundle, let comment),
                    .localizedStringResource(let resource)
                ),
                    (
                        .localizedStringResource(let resource),
                        .localizedStringKey(let key, let table, let bundle, let comment)
                    ):
                    return key.formatted(tableName: table, bundle: bundle, comment: comment)
                        == resource.asString()

            #endif
            }
        }

        func hash(into hasher: inout Hasher) {
            switch self {
            case (.concatenated(let first, let second)):
                hasher.combine(first)
                hasher.combine(second)

            #if canImport(SwiftUI)
                case .localizedStringKey(let key, let tableName, let bundle, let comment):
                    hasher.combine(key.formatted(tableName: tableName, bundle: bundle, comment: comment))

                case .localizedStringResource(let resource):
                    hasher.combine(resource.asString())
            #endif

            case .verbatim(let string):
                hasher.combine(string)
            }
        }
    }
}

#if canImport(SwiftUI)
    struct LocalizedStringResourceBox: @unchecked Sendable {
        let value: Any

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        init(_ resource: LocalizedStringResource) {
            self.value = resource
        }

        func asText() -> Text {
            guard
                #available(iOS 16, macOS 13, tvOS 16, watchOS 9, *),
                let resource = value as? LocalizedStringResource
            else {
                preconditionFailure(
                    "LocalizedStringResourceBox should only be exposed where LocalizedStringResource is available."
                )
            }

            return Text(resource)
        }

        func asString(locale: Locale? = nil) -> String {
            guard
                #available(iOS 16, macOS 13, tvOS 16, watchOS 9, *),
                var resource = value as? LocalizedStringResource
            else {
                preconditionFailure(
                    "LocalizedStringResourceBox should only be exposed where LocalizedStringResource is available."
                )
            }

            if let locale {
                resource.locale = locale
            }

            return String(localized: resource)
        }
    }
#endif

extension TextState {
    public init(verbatim content: String) {
        self.storage = .verbatim(content)
    }

    @_disfavoredOverload
    public init<S: StringProtocol>(_ content: S) {
        self.init(verbatim: String(content))
    }

    #if canImport(SwiftUI)
        public init(
            _ key: LocalizedStringKey,
            tableName: String? = nil,
            bundle: Bundle? = nil,
            comment: StaticString? = nil
        ) {
            self.storage = .localizedStringKey(
                key,
                tableName: tableName,
                bundle: bundle,
                comment: comment
            )
        }

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        public init(
            _ resource: LocalizedStringResource
        ) {
            self.storage = .localizedStringResource(
                LocalizedStringResourceBox(resource)
            )
        }
    #endif

    public static func + (lhs: Self, rhs: Self) -> Self {
        .init(storage: .concatenated(lhs, rhs))
    }

    #if canImport(SwiftUI)
        public func baselineOffset(_ baselineOffset: CGFloat) -> Self {
            var `self` = self
            `self`.modifiers.append(.baselineOffset(baselineOffset))
            return `self`
        }

        public func bold() -> Self {
            var `self` = self
            `self`.modifiers.append(.bold(isActive: true))
            return `self`
        }

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        public func bold(isActive: Bool) -> Self {
            var `self` = self
            `self`.modifiers.append(.bold(isActive: isActive))
            return `self`
        }

        public func font(_ font: Font?) -> Self {
            var `self` = self
            `self`.modifiers.append(.font(font))
            return `self`
        }

        public func fontDesign(_ design: Font.Design?) -> Self {
            var `self` = self
            `self`.modifiers.append(.fontDesign(design))
            return `self`
        }

        public func fontWeight(_ weight: Font.Weight?) -> Self {
            var `self` = self
            `self`.modifiers.append(.fontWeight(weight))
            return `self`
        }

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        public func fontWidth(_ width: FontWidth?) -> Self {
            var `self` = self
            `self`.modifiers.append(.fontWidth(width))
            return `self`
        }

        public func foregroundColor(_ color: Color?) -> Self {
            var `self` = self
            `self`.modifiers.append(.foregroundColor(color))
            return `self`
        }

        public func italic() -> Self {
            var `self` = self
            `self`.modifiers.append(.italic(isActive: true))
            return `self`
        }

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        public func italic(isActive: Bool) -> Self {
            var `self` = self
            `self`.modifiers.append(.italic(isActive: isActive))
            return `self`
        }

        public func kerning(_ kerning: CGFloat) -> Self {
            var `self` = self
            `self`.modifiers.append(.kerning(kerning))
            return `self`
        }

        @available(iOS 15, macOS 12, tvOS 15, watchOS 8, *)
        public func monospacedDigit() -> Self {
            var `self` = self
            `self`.modifiers.append(.monospacedDigit)
            return `self`
        }

        public func strikethrough(_ isActive: Bool = true, color: Color? = nil) -> Self {
            var `self` = self
            `self`.modifiers.append(.strikethrough(isActive: isActive, pattern: .solid, color: color))
            return `self`
        }

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        public func strikethrough(
            _ isActive: Bool = true,
            pattern: LineStylePattern,
            color: Color? = nil
        ) -> Self {
            var `self` = self
            `self`.modifiers.append(.strikethrough(isActive: isActive, pattern: pattern, color: color))
            return `self`
        }

        public func tracking(_ tracking: CGFloat) -> Self {
            var `self` = self
            `self`.modifiers.append(.tracking(tracking))
            return `self`
        }

        public func underline(_ isActive: Bool = true, color: Color? = nil) -> Self {
            var `self` = self
            `self`.modifiers.append(.underline(isActive: isActive, pattern: .solid, color: color))
            return `self`
        }

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        public func underline(
            _ isActive: Bool = true,
            pattern: LineStylePattern,
            color: Color? = nil
        ) -> Self {
            var `self` = self
            `self`.modifiers.append(.underline(isActive: isActive, pattern: pattern, color: color))
            return `self`
        }
    #endif
}

#if canImport(SwiftUI)
    extension TextState {
        public enum AccessibilityTextContentType: String, Equatable, Hashable, Sendable {
            case console, fileSystem, messaging, narrative, plain, sourceCode, spreadsheet, wordProcessing

            @available(iOS 15, macOS 12, tvOS 15, watchOS 8, *)
            var toSwiftUI: SwiftUI.AccessibilityTextContentType {
                switch self {
                case .console: return .console
                case .fileSystem: return .fileSystem
                case .messaging: return .messaging
                case .narrative: return .narrative
                case .plain: return .plain
                case .sourceCode: return .sourceCode
                case .spreadsheet: return .spreadsheet
                case .wordProcessing: return .wordProcessing
                }
            }
        }

        public enum AccessibilityHeadingLevel: String, Equatable, Hashable, Sendable {
            case h1, h2, h3, h4, h5, h6, unspecified

            @available(iOS 15, macOS 12, tvOS 15, watchOS 8, *)
            var toSwiftUI: SwiftUI.AccessibilityHeadingLevel {
                switch self {
                case .h1: return .h1
                case .h2: return .h2
                case .h3: return .h3
                case .h4: return .h4
                case .h5: return .h5
                case .h6: return .h6
                case .unspecified: return .unspecified
                }
            }
        }
    }

    @available(iOS 15, macOS 12, tvOS 15, watchOS 8, *)
    extension TextState {
        public func accessibilityHeading(_ headingLevel: AccessibilityHeadingLevel) -> Self {
            var `self` = self
            `self`.modifiers.append(.accessibilityHeading(headingLevel))
            return `self`
        }

        public func accessibilityLabel(_ label: Self) -> Self {
            var `self` = self
            `self`.modifiers.append(.accessibilityLabel(label))
            return `self`
        }

        public func accessibilityLabel(_ string: String) -> Self {
            var `self` = self
            `self`.modifiers.append(.accessibilityLabel(.init(string)))
            return `self`
        }

        public func accessibilityLabel<S: StringProtocol>(_ string: S) -> Self {
            var `self` = self
            `self`.modifiers.append(.accessibilityLabel(.init(string)))
            return `self`
        }

        @available(iOS 16, macOS 13, tvOS 16, watchOS 9, *)
        public func accessibilityLabel(
            _ resource: LocalizedStringResource
        ) -> Self {
            var `self` = self
            `self`.modifiers.append(
                .accessibilityLabel(.init(verbatim: String(localized: resource)))
            )
            return `self`
        }

        public func accessibilityLabel(
            _ key: LocalizedStringKey,
            tableName: String? = nil,
            bundle: Bundle? = nil,
            comment: StaticString? = nil
        ) -> Self {
            var `self` = self
            `self`.modifiers.append(
                .accessibilityLabel(.init(key, tableName: tableName, bundle: bundle, comment: comment))
            )
            return `self`
        }

        public var accessibilityLabel: TextState? {
            for modifier in self.modifiers.reversed() {
                if case .accessibilityLabel(let accessibilityLabel) = modifier {
                    return accessibilityLabel
                }
            }
            return nil
        }

        public func accessibilityTextContentType(_ type: AccessibilityTextContentType) -> Self {
            var `self` = self
            `self`.modifiers.append(.accessibilityTextContentType(type))
            return `self`
        }

        public func speechAdjustedPitch(_ value: Double) -> Self {
            var `self` = self
            `self`.modifiers.append(.speechAdjustedPitch(value))
            return `self`
        }

        public func speechAlwaysIncludesPunctuation(_ value: Bool = true) -> Self {
            var `self` = self
            `self`.modifiers.append(.speechAlwaysIncludesPunctuation(value))
            return `self`
        }

        public func speechAnnouncementsQueued(_ value: Bool = true) -> Self {
            var `self` = self
            `self`.modifiers.append(.speechAnnouncementsQueued(value))
            return `self`
        }

        public func speechSpellsOutCharacters(_ value: Bool = true) -> Self {
            var `self` = self
            `self`.modifiers.append(.speechSpellsOutCharacters(value))
            return `self`
        }
    }

    extension Text {
        public init(_ state: TextState) {
            let text: Text
            switch state.storage {
            case .concatenated(let first, let second):
                text = Text(first) + Text(second)

            case .localizedStringKey(let content, let tableName, let bundle, let comment):
                text = .init(content, tableName: tableName, bundle: bundle, comment: comment)

            case .localizedStringResource(let resourceBox):
                text = resourceBox.asText()

            case .verbatim(let content):
                text = .init(verbatim: content)
            }
            self = state.modifiers.reduce(text) { text, modifier in
                switch modifier {
                case .accessibilityHeading(let level):
                    return text.accessibilityHeading(level.toSwiftUI)

                case .accessibilityLabel(let value):
                    switch value.storage {
                    case .verbatim(let string):
                        return text.accessibilityLabel(string)

                    case .localizedStringKey(let key, let tableName, let bundle, let comment):
                        return text.accessibilityLabel(
                            Text(key, tableName: tableName, bundle: bundle, comment: comment)
                        )

                    case .localizedStringResource(let resourceBox):
                        return text.accessibilityLabel(
                            resourceBox.asText()
                        )

                    case .concatenated:
                        assertionFailure("`.accessibilityLabel` does not support concatenated `TextState`")
                        return text
                    }

                case .accessibilityTextContentType(let type):
                    return text.accessibilityTextContentType(type.toSwiftUI)

                case .baselineOffset(let baselineOffset):
                    return text.baselineOffset(baselineOffset)

                case .bold(let isActive):
                    return text.bold(isActive)

                case .font(let font):
                    return text.font(font)

                case .fontDesign(let design):
                    return text.fontDesign(design)

                case .fontWeight(let weight):
                    return text.fontWeight(weight)

                case .fontWidth(let width):
                    return text.fontWidth(width?.toSwiftUI)

                case .foregroundColor(let color):
                    return text.foregroundColor(color)

                case .italic(let isActive):
                    return text.italic(isActive)

                case .kerning(let kerning):
                    return text.kerning(kerning)

                case .monospacedDigit:
                    return text.monospacedDigit()

                case .speechAdjustedPitch(let value):
                    return text.speechAdjustedPitch(value)

                case .speechAlwaysIncludesPunctuation(let value):
                    return text.speechAlwaysIncludesPunctuation(value)

                case .speechAnnouncementsQueued(let value):
                    return text.speechAnnouncementsQueued(value)

                case .speechSpellsOutCharacters(let value):
                    return text.speechSpellsOutCharacters(value)

                case .strikethrough(let isActive, let pattern, let color):
                    guard let pattern else {
                        return text.strikethrough(isActive, color: color)
                    }
                    return text.strikethrough(isActive, pattern: pattern.toSwiftUI, color: color)

                case .tracking(let tracking):
                    return text.tracking(tracking)

                case .underline(let isActive, let pattern, let color):
                    guard let pattern else {
                        return text.underline(isActive, color: color)
                    }
                    return text.underline(isActive, pattern: pattern.toSwiftUI, color: color)
                }
            }
        }
    }
#endif

extension String {
    public init(state: TextState, locale: Locale? = nil) {
        switch state.storage {
        case .concatenated(let lhs, let rhs):
            self = String(state: lhs, locale: locale) + String(state: rhs, locale: locale)

        #if canImport(SwiftUI)
            case .localizedStringKey(let key, let tableName, let bundle, let comment):
                self = key.formatted(
                    locale: locale,
                    tableName: tableName,
                    bundle: bundle,
                    comment: comment
                )

            case .localizedStringResource(let resourceBox):
                self = resourceBox.asString(locale: locale)
        #endif

        case .verbatim(let string):
            self = string
        }
    }
}

#if canImport(SwiftUI)
    extension LocalizedStringKey {
        func formatted(
            locale: Locale? = nil,
            tableName: String? = nil,
            bundle: Bundle? = nil,
            comment: StaticString? = nil
        ) -> String {
            let children = Array(Mirror(reflecting: self).children)
            guard let key = children[0].value as? String else {
                preconditionFailure("SwiftUI's LocalizedStringKey no longer stores its key first.")
            }
            let arguments: [any CVarArg] = Array(Mirror(reflecting: children[2].value).children)
                .compactMap {
                    let children = Array(Mirror(reflecting: $0.value).children)
                    let value: Any
                    let formatter: Formatter?
                    if children[0].label == "storage" {
                        guard
                            let stored = Array(Mirror(reflecting: children[0].value).children)[0].value
                                as? (Any, Formatter?)
                        else {
                            preconditionFailure("SwiftUI's LocalizedStringKey stores an argument in an unknown form.")
                        }
                        (value, formatter) = stored
                    } else {
                        value = children[0].value
                        formatter = children[1].value as? Formatter
                    }
                    if let formatted = formatter?.string(for: value) {
                        return formatted
                    }
                    guard let argument = value as? any CVarArg else {
                        preconditionFailure("SwiftUI's LocalizedStringKey holds an argument that cannot be formatted.")
                    }
                    return argument
                }

            let format = NSLocalizedString(
                key,
                tableName: tableName,
                bundle: bundle ?? .main,
                value: "",
                comment: comment.map(String.init) ?? ""
            )
            return String(format: format, locale: locale, arguments: arguments)
        }
    }
#endif
