public extension Write where Self: ~Copyable & ~Escapable {

  /// retry when interruptted
  mutating func writeAll(_ buffer: RawSpan) throws {
    var written = 0
    while written < buffer.byteCount {
      let numBytes = try write(from: buffer.extracting(droppingFirst: written))
      written += numBytes
    }
    assert(written == buffer.byteCount)
  }

}
