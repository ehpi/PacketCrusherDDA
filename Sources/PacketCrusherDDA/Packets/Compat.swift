public struct Compat<T: Sendable>: Sendable {
    public let inner: T

    public init(inner: T) {
        self.inner = inner
    }
}
