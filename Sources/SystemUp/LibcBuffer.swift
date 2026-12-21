/// raw buffer managed by libc rather than swift runtime
public struct LibcBuffer: ~Copyable {

  internal var baseAddress: UnsafeMutableRawPointer
  /// bytes count
  internal var count: Int

  internal init(count: Int) throws(Errno) {
    self.baseAddress = try Memory.allocate(byteCount: count)
    self.count = count
  }

  deinit {
    Memory.free(baseAddress)
  }

  public mutating func resize(_ newCount: Int) throws(Errno) {
    try Memory.resize(&baseAddress, byteCount: newCount)
    count = newCount
  }
}
