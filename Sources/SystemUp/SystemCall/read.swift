import CUtility
import SystemLibc

public extension SystemCall {

  /// - Returns: the number of bytes actually read is returned.  Upon reading end-of-file, zero is returned.
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func read(_ fd: FileDescriptor, offset: Int? = nil, into buffer: inout MutableRawSpan) throws(Errno) -> Int {
    try SyscallUtilities.valueOrErrno {
      buffer.withUnsafeMutableBytes { buffer in
        if let offset {
          SystemLibc::pread(fd.rawValue, buffer.baseAddress, buffer.count, numericCast(offset))
        } else {
          SystemLibc::read(fd.rawValue, buffer.baseAddress, buffer.count)
        }
      }
    }.get()
  }

}
