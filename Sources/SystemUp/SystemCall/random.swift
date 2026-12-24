import SystemLibc

public extension SystemCall {

  @export(implementation)
  @inline(always)
  static func getEntropy(into buffer: inout MutableRawSpan) throws(Errno) {
    assert(buffer.byteCount <= 256)
    try SyscallUtilities.voidOrErrno {
      buffer.withUnsafeMutableBytes { buffer in
        SystemLibc::getentropy(buffer.baseAddress, buffer.count)
      }
    }.get()
  }

}

// MARK: arc4random series
public enum ARC4Random {

  @export(implementation)
  @inline(always)
  public static func generate(upperBound: UInt32? = nil) -> UInt32 {
    if let upperBound {
      SystemLibc::arc4random_uniform(upperBound)
    } else {
      SystemLibc::arc4random()
    }
  }

  @export(implementation)
  @inline(always)
  public static func fill(buffer: inout MutableRawSpan) throws(Errno) {
    precondition(!buffer.isEmpty)
    buffer.withUnsafeMutableBytes { buffer in
      SystemLibc::arc4random_buf(buffer.baseAddress!, buffer.count)
    }
  }
}
