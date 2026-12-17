import SystemLibc
import CUtility

public struct DeviceID {
  public let rawValue: SystemLibc::dev_t

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  public init(rawValue: SystemLibc::dev_t) {
    self.rawValue = rawValue
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  public init(major: UInt32, minor: UInt32) {
    self.rawValue = SystemLibc::swift_makedev(major, minor)
  }
}

public extension DeviceID {
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  var major: UInt32 {
    SystemLibc::swift_major(rawValue)
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  var minor: UInt32 {
    SystemLibc::swift_minor(rawValue)
  }

  #if UNIX_BSD
  /// The devname() function uses a static buffer, which will be overwritten on subsequent calls.
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  func getName(of type: FileStatus.FileType) -> StaticCString? {
    SystemLibc::devname(rawValue, type.rawValue)
      .map { StaticCString(cString: $0) }
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  func copyName(of type: FileStatus.FileType, to buffer: inout MutableSpan<CChar>) -> Bool {
    buffer.withUnsafeMutableBufferPointer { buffer in
      SystemLibc::devname_r(rawValue, type.rawValue, buffer.baseAddress, numericCast(buffer.count)) != nil
    }
  }
  #endif
}

extension DeviceID: CustomStringConvertible {
  public var description: String {
    "DeviceID(major: \(major), minor: \(minor))"
  }
}
