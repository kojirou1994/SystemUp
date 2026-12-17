import SystemLibc
import SyscallValue
import CUtility

public extension SystemCall {

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func realPath(_ path: borrowing some CString) throws(Errno) -> DynamicCString {
    try SyscallUtilities.unwrap {
      path.withUnsafeCString { path in
        SystemLibc::realpath(path, nil)
      }
    }.map(DynamicCString.init).get()
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func realPath(_ path: borrowing some CString, into buffer: inout MutableSpan<CChar>) throws(Errno) {
    try buffer.withUnsafeMutableBufferPointer { buffer throws(Errno) in
      assert(buffer.count >= PATH_MAX)
      let ptr = try SyscallUtilities.unwrap {
        path.withUnsafeCString { path in
          SystemLibc::realpath(path, buffer.baseAddress)
        }
      }.get()
      assert(ptr == buffer.baseAddress)
    }
  }
}
