#if Sharing && !canImport(SwiftUI)
    @_spi(References) import Sharing

    extension MutableReference {
        var _wrappedValue: Value {
            get { wrappedValue }
            set { withLock { $0 = newValue } }
        }
    }
#endif
