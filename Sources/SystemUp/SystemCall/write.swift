import CUtility
import SystemLibc

public extension SystemCall {

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func write(_ fd: FileDescriptor, offset: Int? = nil, buffer: RawSpan) throws(Errno) -> Int {
    try SyscallUtilities.valueOrErrno {
      buffer.withUnsafeBytes { buffer in
        if let offset {
          SystemLibc::pwrite(fd.rawValue, buffer.baseAddress, buffer.count, numericCast(offset))
        } else {
          SystemLibc::write(fd.rawValue, buffer.baseAddress, buffer.count)
        }
      }
    }.get()
  }

}
