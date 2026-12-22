/// raw buffer managed by libc rather than swift runtime
public struct LibcBuffer: ~Copyable {
  @usableFromInline
  internal var baseAddress: UnsafeMutableRawPointer
  /// bytes count
  @usableFromInline
  internal var count: Int

  internal init(count: Int) throws(Errno) {
    self.baseAddress = try Memory.allocate(byteCount: count)
    self.count = count
  }

  deinit {
    Memory.free(baseAddress)
  }

  public mutating func resize(_ newCount: Int) throws(Errno) {
    assert(newCount > 0, "fuck GNU")
    try Memory.resize(&baseAddress, byteCount: newCount)
    count = newCount
  }

  /// don't free the result!
  @unsafe
  @usableFromInline
  internal func toSwiftBuffer() -> UnsafeMutableRawBufferPointer {
    .init(start: baseAddress, count: count)
  }

  public var bytes: RawSpan {
    @_lifetime(borrow self)
    borrowing get {
      let span = RawSpan(_unsafeBytes: toSwiftBuffer())
      return _overrideLifetime(span, borrowing: self)
    }
  }

  public var mutableBytes: MutableRawSpan {
    @_lifetime(&self)
    mutating get {
      let span = MutableRawSpan(_unsafeBytes: toSwiftBuffer())
      return _overrideLifetime(span, mutating: &self)
    }
  }

  @usableFromInline
  @_lifetime(borrow self)
  internal func toSpan<Item>(as type: Item.Type, count: Int) -> Span<Item> {
    precondition(count * MemoryLayout<Item>.stride <= self.count)
    let span = Span(_unsafeStart: baseAddress.assumingMemoryBound(to: Item.self), count: count)
    return _overrideLifetime(span, borrowing: self)
  }

  @usableFromInline
  @_lifetime(&self)
  internal mutating func toMutableSpan<Item>(as type: Item.Type, count: Int) -> MutableSpan<Item> {
    precondition(count * MemoryLayout<Item>.stride <= self.count)
    let span = MutableSpan(_unsafeStart: baseAddress.assumingMemoryBound(to: Item.self), count: count)
    return _overrideLifetime(span, mutating: &self)
  }

  /// use when pass to C
  @unsafe
  @export(interface)
  internal consuming func take() -> UnsafeMutableRawBufferPointer {
    let buf = toSwiftBuffer()
    discard self
    return buf
  }
}
