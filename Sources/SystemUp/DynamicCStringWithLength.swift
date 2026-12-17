import CStringInterop

/// DynamicCString with cached length
public struct DynamicCStringWithLength: ~Copyable, @unchecked Sendable {

  @export(implementation)
  @inline(always)
  public init(cString: consuming DynamicCString, forceLength: Int? = nil, fixTerminationNull: Bool = false) {
    if let forceLength {
      precondition(forceLength >= 0)
      if fixTerminationNull {
        cString.cString[forceLength] = 0
      }
      self._length = forceLength
    } else {
      self._length = cString.length
    }
    self.cString = cString
  }

  @export(implementation)
  @inline(always)
  public var cString: DynamicCString {
    didSet {
      // update length
      _length = cString.length
    }
  }

  /// cached length, auto-updated when cString changed
  @usableFromInline
  internal var _length: Int

  @export(implementation)
  @inline(always)
  public var length: Int {
    _length
  }

  /// copy a new string
  @export(implementation)
  @inline(always)
  public var string: String {
    withContiguousUTF8Bytes { String(decoding: $0, as: UTF8.self) }
  }
}

extension DynamicCStringWithLength {

  @export(implementation)
  @inline(always)
  public mutating func withMutableCString<Result: ~Copyable, E: Error>(_ body: (UnsafeMutablePointer<CChar>) throws(E) -> Result) throws(E) -> Result {
    try cString.withMutableCString(body)
  }

}

extension DynamicCStringWithLength: ContiguousUTF8Bytes {
  public func withContiguousUTF8Bytes<R, E>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try body(.init(start: cString.cString, count: length))
  }
}


extension DynamicCStringWithLength {
  public enum TerminationWriteType {
    case notWritten
    case written
    case unknown
  }

  @export(implementation)
  @inline(always)
  public init(bytesCapacity: Int, termination: TerminationWriteType, initializingWith initializer: (inout OutputRawSpan) throws(Errno) -> Void) throws(Errno) {
    precondition(bytesCapacity > 0)
    let buf = try Memory.allocate(byteCount: bytesCapacity)
    let full = UnsafeMutableRawBufferPointer(start: buf, count: bytesCapacity)
    full.initializeMemory(as: UInt8.self, repeating: 1)
    var span = OutputRawSpan(buffer: full, initializedCount: 0)
    do {
      try initializer(&span)
    } catch {
      Memory.free(buf)
      throw error
    }
    var length = span.byteCount
    switch termination {
    case .notWritten:
      precondition(!span.isFull)
      span.append(0)
    case .written:
      // don't need termination, so \0 must be written, check it
      precondition(length > 0, "No data written!")
      precondition(span[length-1] == 0, "\0 not set!")
      length -= 1
    case .unknown:
      // unknown, append \0 if not 0
      if length == 0 || span[length-1] != 0 {
        #if DEBUG
        print(#function, "unkonwn result: no 0")
        #endif
        precondition(!span.isFull)
        span.append(0)
      } else {
        #if DEBUG
        print(#function, "unkonwn result: have 0")
        #endif
        length -= 1
      }
    }
    self.init(cString: .init(cString: buf.assumingMemoryBound(to: CChar.self)), forceLength: length)
  }
}
