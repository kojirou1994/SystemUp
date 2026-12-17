import SystemLibc

public struct UserID: Sendable, BitwiseCopyable {
  public let rawValue: SystemLibc::uid_t
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  public init(rawValue: SystemLibc::uid_t) {
    self.rawValue = rawValue
  }
}

public extension UserID {
  /// the real user ID of the calling process.
  /// The real user ID is that of the user who has invoked the program.
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static var process: Self {
    get {
      .init(rawValue: SystemLibc::getuid())
    }
    set {
      assertNoFailure {
        SyscallUtilities.valueOrErrno {
          SystemLibc::setuid(newValue.rawValue)
        }
      }
    }
  }
  
  /// the effective user ID gives the process additional permissions during execution of “set-user-ID” mode processes
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static var effective: Self {
    get {
      .init(rawValue: SystemLibc::geteuid())
    }
    set {
      assertNoFailure {
        SyscallUtilities.valueOrErrno {
          SystemLibc::seteuid(newValue.rawValue)
        }
      }
    }
  }
}

public struct GroupProcessID: Sendable, BitwiseCopyable {
  public let rawValue: SystemLibc::gid_t
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  public init(rawValue: SystemLibc::gid_t) {
    self.rawValue = rawValue
  }
}

public extension GroupProcessID {
  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static var process: Self {
    get {
      .init(rawValue: SystemLibc::getgid())
    }
    set {
      assertNoFailure {
        SyscallUtilities.valueOrErrno {
          SystemLibc::setgid(newValue.rawValue)
        }
      }
    }
  }

  @_alwaysEmitIntoClient @inlinable @inline(__always)
  static var effective: Self {
    get {
      .init(rawValue: SystemLibc::getegid())
    }
    set {
      assertNoFailure {
        SyscallUtilities.valueOrErrno {
          SystemLibc::setegid(newValue.rawValue)
        }
      }
    }
  }
}
