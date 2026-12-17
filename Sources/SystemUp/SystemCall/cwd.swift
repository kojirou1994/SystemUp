import SystemLibc
import CUtility

public extension SystemCall {

  /// get  working directory path
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func getWorkingDirectory() throws(Errno) -> DynamicCString {
    .init(cString: try SyscallUtilities.unwrap {
      SystemLibc.getcwd(nil, 0)
    }.get())
  }

  /// copies the absolute pathname of the current working directory into the buffer, including the terminating null byte
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func readWorkingDirectory(into buffer: inout MutableSpan<Int8>) throws(Errno) {
    assert(!buffer.isEmpty, "invalid buffer!")
    _ = try SyscallUtilities.unwrap {
      buffer.withUnsafeMutableBufferPointer { buffer in
        SystemLibc::getcwd(buffer.baseAddress, buffer.count)
      }
    }.get()
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func changeWorkingDirectory(_ path: borrowing some CString) throws(Errno) {
    try SyscallUtilities.voidOrErrno {
      path.withUnsafeCString { path in
        SystemLibc.chdir(path)
      }
    }.get()
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func changeWorkingDirectory(_ fd: FileDescriptor) throws(Errno) {
    try SyscallUtilities.voidOrErrno {
      SystemLibc.fchdir(fd.rawValue)
    }.get()
  }
}
