internal import Lock

package final class LockIsolated<Value>: Sendable {
    // SAFETY: Point-Free's synchronous API reads and cancels a token from any thread, where an actor would make it async.
    private let lock: Lock<Value>

    package init(_ value: consuming sending Value) {
        lock = Lock(value)
    }
}

extension LockIsolated {

    package func withLock<Result, Failure: Swift.Error>(
        _ operation: (inout sending Value) throws(Failure) -> sending Result
    ) throws(Failure) -> sending Result {
        try lock.withLock(operation)
    }
}
