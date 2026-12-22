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
  ///   - body: syscall body
  /// - Returns: buffer slice bounded to Item
  @_alwaysEmitIntoClient
  @inlinable
  @_lifetime(&buffer)
  static func preallocateSyscall<S: FixedWidthInteger, Item: BitwiseCopyable>(buffer: inout LibcBuffer, as type: Item.Type, _ body: (_ mode: PreAllocateCallMode) throws(Errno) -> S) throws(Errno) -> MutableSpan<Item> {
    let byteCount = try Int(body(.getSize))
    if buffer.byteCount < byteCount {
      try buffer.resize(byteCount)
    }

    let validBytes = try Int(body(.getValue(buffer.toSwiftBuffer())))

    precondition(validBytes % MemoryLayout<Item>.stride == 0, "Item size wrong?")

    return buffer.toMutableSpan(as: Item.self, count: validBytes / MemoryLayout<Item>.stride)
  }
}
