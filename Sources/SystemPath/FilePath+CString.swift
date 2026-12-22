import CStringInterop
#if $Embedded
public typealias FilePath = String
#elseif APPLE
import System
@_exported import CUtilityDarwin
public typealias FilePath = System.FilePath
#elseif SwiftSystem
import SystemPackage
public typealias FilePath = SystemPackage.FilePath
#else
public typealias FilePath = String
#endif

#if os(Linux) && SwiftSystem
import SystemPackage
import SwiftFix

extension FilePath: @retroactive CStringConvertible {
  @_alwaysEmitIntoClient
  @inlinable @inline(__always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    var v: R!
    try toTypedThrows(E.self) {
      try withCString { cString in
        v = try body(cString)
      }
    }
    return v
  }
}

extension FilePath: @retroactive ContiguousUTF8Bytes {
  @_alwaysEmitIntoClient
  @inlinable @inline(__always)
  public func withContiguousUTF8Bytes<R, E>(_ body: (UnsafeRawBufferPointer) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    var v: R!
    try toTypedThrows(E.self) {
      try withCString { cString in
        v = try body(.init(start: cString, count: self.length))
      }
    }
    return v
  }
}

extension FilePath.Component: @retroactive CStringConvertible {
  @_alwaysEmitIntoClient
  @inlinable @inline(__always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    var v: R!
    try toTypedThrows(E.self) {
      try withPlatformString { cString in
        v = try body(cString)
      }
    }
    return v
  }
}
#endif

#if !$Embedded && (APPLE || SwiftSystem)
public extension FilePath {
  @_alwaysEmitIntoClient
  @inlinable @inline(__always)
  init(_ cString: borrowing some CString) {
    self = cString.withUnsafeCString(Self.init(platformString:))
  }
}
#endif
