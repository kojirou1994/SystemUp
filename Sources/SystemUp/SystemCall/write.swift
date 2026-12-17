import CUtility
import SystemLibc

public extension SystemCall {

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func write(_ fd: FileDescriptor, buffer: RawSpan) throws(Errno) -> Int {
    try SyscallUtilities.valueOrErrno {
      buffer.withUnsafeBytes { buffer in
        SystemLibc::write(fd.rawValue, buffer.baseAddress, buffer.count)
      }
    }.get()
  }

}
