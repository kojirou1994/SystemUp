import SystemLibc
import SyscallValue
import CUtility

public extension SystemCall {
  
  /// The gethostname() function returns the standard host name for the current processor, as previously set by sethostname().  The
  /// namelen argument specifies the size of the name array.  The returned name is null-terminated, unless insufficient space is provided.
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func gethostname(into buffer: inout MutableSpan<Int8>) throws(Errno) {
    assert(buffer.count > sysconf(numericCast(_SC_HOST_NAME_MAX)), "Host names are limited in length to {sysconf(_SC_HOST_NAME_MAX)} characters, not including the trailing null, currently 255.")
    let code = try SyscallUtilities.valueOrErrno {
      buffer.withUnsafeMutableBufferPointer { buffer in
        SystemLibc.gethostname(buffer.baseAddress.unsafelyUnwrapped, buffer.count)
      }
    }.get()
    assert(code == 0, "Upon successful completion, the value 0 is returned")
  }

  /// The sethostname() function sets the name of the host machine to be name, which has length namelen.  This call is restricted to the
  /// super-user and is normally used only when the system is bootstrapped.
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static func sethostname(_ buffer: RawSpan) throws(Errno) {
    assert(!buffer.isEmpty)
    let code = try SyscallUtilities.valueOrErrno {
      buffer.withUnsafeBytes { buffer in
        assert(!buffer.contains(0))
        return SystemLibc.sethostname(buffer.baseAddress!, numericCast(buffer.count))
      }
    }.get()
    assert(code == 0, "Upon successful completion, the value 0 is returned")
  }
}
