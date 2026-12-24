import SystemUp
import IOModule

public struct FDStream: RandomRead, Seek, RandomWrite, ~Copyable {

  @usableFromInline
  internal let fd: FileDescriptor

  /// fd is auto closed
  @inlinable
  public init(fd: FileDescriptor) {
    self.fd = fd
  }

  @inlinable
  deinit {
    try! fd.close()
  }

  @inlinable
  public func read(into buffer: inout MutableRawSpan) throws -> Int {
    try SyscallUtilities.retryWhileInterrupted { () throws(Errno) in
      try SystemCall.read(fd, into: &buffer)
    }
  }

  @inlinable
  public func write(from buffer: RawSpan) throws -> Int {
    try SyscallUtilities.retryWhileInterrupted { () throws(Errno) in
      try SystemCall.write(fd, buffer: buffer)
    }
  }

  @inlinable
  public func seek(toOffset offset: SeekOffset, from origin: SeekOrigin) throws -> IOModule.SeekOffset {
    let origin: SystemCall.SeekOrigin = switch origin {
    case .current: .current
    case .start: .start
    case .end: .end
    }
    return SeekOffset(try SystemCall.seek(fd, offset: Int64(offset), from: origin))
  }

  @inlinable
  public func read(into buffer: inout MutableRawSpan, atOffset offset: SeekOffset) throws -> Int {
    try SyscallUtilities.retryWhileInterrupted { () throws(Errno) in
      try SystemCall.read(fd, offset: offset, into: &buffer)
    }
  }

  @inlinable
  public func write(from buffer: RawSpan, atOffset offset: SeekOffset) throws -> Int {
    try SyscallUtilities.retryWhileInterrupted { () throws(Errno) in
      try SystemCall.write(fd, offset: offset, buffer: buffer)
    }
  }

}
