import SyscallValue

public extension SyscallUtilities {
  @_alwaysEmitIntoClient
  @inlinable
  static func preallocateSyscall<S: FixedWidthInteger, R: SyscallValue>(bytesCapacity: Int? = nil, _ body: (_ mode: PreAllocateCallMode) throws(Errno) -> S) throws(Errno) -> R {
    let capacity: Int
    if let bytesCapacity {
      capacity = bytesCapacity
    } else {
      capacity = try Int(body(.getSize))
    }
    return try R(bytesCapacity: capacity) { buffer throws(Errno) in
      let realsize = try body(.getValue(buffer))
      return Int(realsize)
    }
  }

  /// fill reusable buffer data by syscall
  /// - Parameters:
  ///   - buffer: reused buffer, maybe resized
  ///   - body: syscall body, returns items written count
  /// - Returns: valid span slice
  @_alwaysEmitIntoClient
  @inlinable
  @_lifetime(&buffer)
  static func preallocateSyscall<Item: BitwiseCopyable>(buffer: inout LibcBuffer, resize: Bool = true, _ body: (_ span: inout MutableSpan<Item>) throws(Errno) -> Int) throws(Errno) -> MutableSpan<Item> {
    let itemNeedCount: Int
    if resize {
      var empty = MutableSpan<Item>()
      itemNeedCount = try body(&empty)
      _ = consume empty
      let bytes = itemNeedCount * MemoryLayout<Item>.stride
      if buffer.byteCount < bytes {
        try buffer.resize(bytes)
      }
    } else {
      itemNeedCount = buffer.byteCount / MemoryLayout<Item>.stride
    }

    var span = buffer.toMutableSpan(as: Item.self, count: itemNeedCount)
    let realCount = try body(&span)

    return buffer.toMutableSpan(as: Item.self, count: realCount)
  }

  @_alwaysEmitIntoClient
  @inlinable
  @_lifetime(&buffer)
  static func preallocateSyscall(buffer: inout LibcBuffer, resize: Bool = true, _ body: (_ span: inout MutableRawSpan) throws(Errno) -> Int) throws(Errno) -> MutableRawSpan {
    if resize {
      var empty = MutableRawSpan()
      let bytes = try body(&empty)
      _ = consume empty
      if buffer.byteCount < bytes {
        try buffer.resize(bytes)
      }
    }
    var span = buffer.mutableBytes
    let realBytes = try body(&span)
    let result = MutableRawSpan(_unsafeBytes: buffer.toSwiftBuffer().prefix(realBytes))
    return _overrideLifetime(result, mutating: &buffer)
  }
}

@export(implementation)
@inline(always)
func countItem<S: FixedWidthInteger & SendableMetatype, Item>(_ type: Item.Type, _ body: () -> Result<S, Errno>) -> Result<Int, Errno> {
  body().map(Int.init).map { bytes in
    precondition(bytes % MemoryLayout<Item>.stride == 0, "Item size wrong?")
    return bytes / MemoryLayout<Item>.stride
  }
}
