public extension Read where Self: ~Copyable & ~Escapable {
  /// read untile end, use buffer, call body with buffer slice
  @inlinable
  mutating func readAll(buffer: inout MutableRawSpan, _ body: (RawSpan) throws -> Void) throws {
    while case let count = try read(into: &buffer),
          count > 0 {
      try body(buffer.bytes.extracting(first: count))
    }
  }
}
