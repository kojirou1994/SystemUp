import SystemLibc

public struct Locale: ~Copyable {
  @usableFromInline
  internal let rawValue: SystemLibc::locale_t

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  internal init(rawValue: SystemLibc::locale_t) {
    self.rawValue = rawValue
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  deinit {
    SystemLibc::freelocale(rawValue)
  }
}
