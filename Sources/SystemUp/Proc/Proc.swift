#if os(macOS)
import SystemLibc
import CUtility
import SyscallValue

// header: /Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/System/Library/Frameworks/Kernel.framework/Versions/A/Headers/sys/proc.h
public enum Proc { }

public extension CStringUtils {
  @export(implementation)
  @inline(always)
  static func createCString(bytesCapacity: Int, termination: DynamicCStringWithLength.TerminationWriteType, _ body: (inout MutableRawSpan) throws(Errno) -> Int) throws(Errno) -> DynamicCStringWithLength {
    try .init(bytesCapacity: bytesCapacity, termination: termination) { span throws(Errno) in
      try span.withUnsafeMutableBytes { bytes, initializedCount throws(Errno) in
        var span = bytes.mutableBytes
        initializedCount = try body(&span)
      }
    }
  }
}

public extension Proc {

  @export(implementation)
  @inline(always)
  static var libVersion: (major: Int32, minor: Int32) {
    var v: (Int32, Int32) = (Memory.undefined(), Memory.undefined())
    SystemLibc.proc_libversion(&v.0, &v.1)
    return v
  }

  /// - Returns: name string truncated to 31 bytes, see pbi_name
  @export(implementation)
  @inline(always)
  static func name(pid: ProcessID) throws(Errno) -> DynamicCStringWithLength {
    try CStringUtils.createCString(bytesCapacity: 32, termination: .written) { span throws(Errno) in
      try Proc.copyName(of: pid, into: &span)
    }
  }

  /// It is always null terminated.
  /// result is c-string length(include \0, always >0)
  @export(implementation)
  @inline(always)
  static func copyName(of pid: ProcessID, into buffer: inout MutableRawSpan) throws(Errno) -> Int {
    assert(buffer.byteCount >= 32)
    let v = try SyscallUtilities.valueOrErrno {
      buffer.withUnsafeMutableBytes { buffer in
        SystemLibc.proc_name(pid.rawValue, buffer.baseAddress, numericCast(buffer.count))
      }
    }.get()
    if v == 0 {
      throw Errno.systemCurrent
    }
    return Int(v) + 1
  }

    // NOTE: macro PROC_PIDPATHINFO_MAXSIZE is unavailable
  @export(implementation)
  @inline(always)
  static var pathInfoMaxSize: Int { Int(4 * MAXPATHLEN) }

  @export(implementation)
  @inline(always)
  static func path(pid: ProcessID) throws(Errno) -> DynamicCStringWithLength {
    try CStringUtils.createCString(bytesCapacity: pathInfoMaxSize, termination: .written) { span throws(Errno) in
      try Proc.copyPath(of: pid, into: &span)
    }
  }

  /// result is c-string length(include \0).
  @export(implementation)
  @inline(always)
  static func copyPath(of pid: ProcessID, into buffer: inout MutableRawSpan) throws(Errno) -> Int {
    assert(buffer.byteCount >= MAXPATHLEN)
    assert(buffer.byteCount <= pathInfoMaxSize)
    let v = try SyscallUtilities.valueOrErrno {
      buffer.withUnsafeMutableBytes { buffer in
        SystemLibc::proc_pidpath(pid.rawValue, buffer.baseAddress, numericCast(buffer.count))
      }
    }.get()
    if v == 0 {
      throw Errno.systemCurrent
    }
    return Int(v) + 1
  }

  struct ListPIDType {
    @_alwaysEmitIntoClient
    internal init(type: UInt32, typeinfo: UInt32) {
      self.type = type
      self.typeinfo = typeinfo
    }
    @usableFromInline
    let type: UInt32
    @usableFromInline
    let typeinfo: UInt32

    @_alwaysEmitIntoClient
    public static var all: Self { .init(type: UInt32(PROC_ALL_PIDS), typeinfo: 0) }
    @_alwaysEmitIntoClient
    public static func processGroup(_ v: UInt32) -> Self { .init(type: UInt32(PROC_PGRP_ONLY), typeinfo: v) }
    @_alwaysEmitIntoClient
    public static func tty(_ v: UInt32) -> Self { .init(type: UInt32(PROC_TTY_ONLY), typeinfo: v) }
    @_alwaysEmitIntoClient
    public static func uid(_ v: UserID) -> Self { .init(type: UInt32(PROC_UID_ONLY), typeinfo: v.rawValue) }
    @_alwaysEmitIntoClient
    public static func ruid(_ v: UserID) -> Self { .init(type: UInt32(PROC_RUID_ONLY), typeinfo: v.rawValue) }
    @_alwaysEmitIntoClient
    public static func parentProcessID(_ v: ProcessID) -> Self { .init(type: UInt32(PROC_PPID_ONLY), typeinfo: UInt32(v.rawValue)) }
    @_alwaysEmitIntoClient
    public static func kdbg(_ v: UInt32) -> Self { .init(type: UInt32(PROC_KDBG_ONLY), typeinfo: v) }
  }

  @_alwaysEmitIntoClient
  static func listPIDs(_ type: ListPIDType) throws(Errno) -> [ProcessID] {
    try SyscallUtilities.preallocateSyscall { mode throws(Errno) in
      try Proc.listPIDs(type, mode: mode)
    }
  }

  /// return buffer size
  @_alwaysEmitIntoClient
  static func listPIDs(_ type: ListPIDType, mode: SyscallUtilities.PreAllocateCallMode) throws(Errno) -> Int32 {
    let buffer = mode.toC
    return try SyscallUtilities.valueOrErrno {
      proc_listpids(type.type, type.typeinfo, buffer.baseAddress, Int32(buffer.count))
    }.get()
  }

  struct PIDFDInfoType: RawRepresentable {
    public var rawValue: Int32
    @_alwaysEmitIntoClient
    public init(rawValue: Int32) {
      self.rawValue = rawValue
    }

    @_alwaysEmitIntoClient
    public static var vnodeInfo: Self { .init(rawValue: PROC_PIDFDVNODEINFO) }
    @_alwaysEmitIntoClient
    public static var vnodePathInfo: Self { .init(rawValue: PROC_PIDFDVNODEPATHINFO) }
    @_alwaysEmitIntoClient
    public static var fdSocketInfo: Self { .init(rawValue: PROC_PIDFDSOCKETINFO) }
    @_alwaysEmitIntoClient
    public static var fdPsemInfo: Self { .init(rawValue: PROC_PIDFDPSEMINFO) }
    @_alwaysEmitIntoClient
    public static var fdPshmInfo: Self { .init(rawValue: PROC_PIDFDPSHMINFO) }
    @_alwaysEmitIntoClient
    public static var fdPipeInfo: Self { .init(rawValue: PROC_PIDFDPIPEINFO) }
    @_alwaysEmitIntoClient
    public static var fdKqueueInfo: Self { .init(rawValue: PROC_PIDFDKQUEUEINFO) }
    @_alwaysEmitIntoClient
    public static var fdChannelInfo: Self { .init(rawValue: PROC_PIDFDCHANNELINFO) }
  }

  /// success when value >= 0
  @_alwaysEmitIntoClient
  private static func bufferSizeOrErrno(_ body: () -> Int32) -> Result<Int32, Errno> {
    let v = body()
    if _fastPath(v >= 0) {
      return .success(v)
    } else {
      assert(v == -1, "why!")
      return .failure(.systemCurrent)
    }
  }

  @_alwaysEmitIntoClient
  static func fdInfo<R: BitwiseCopyable>(pid: ProcessID, fd: FileDescriptor, type: PIDFDInfoType, into info: inout R) throws(Errno) {
    let bytes = try bufferSizeOrErrno {
      withUnsafeMutableBytes(of: &info) { buffer in
        SystemLibc::proc_pidfdinfo(pid.rawValue, fd.rawValue, type.rawValue, buffer.baseAddress, Int32(buffer.count))
      }
    }.get()
    if bytes != MemoryLayout<R>.size {
      assertionFailure("size mismatch! \(bytes) vs \(MemoryLayout<R>.size) \(Errno.systemCurrent)")
      throw Errno.systemCurrent
    }
  }

  @_alwaysEmitIntoClient
  static func vnodeInfo(pid: ProcessID, fd: FileDescriptor, into info: inout VnodeFDInfo) throws(Errno) {
    try fdInfo(pid: pid, fd: fd, type: .vnodeInfo, into: &info)
  }

  @_alwaysEmitIntoClient
  static func vnodeInfoWithPath(pid: ProcessID, fd: FileDescriptor, into info: inout VnodeFDInfoWithPath) throws(Errno) {
    try fdInfo(pid: pid, fd: fd, type: .vnodePathInfo, into: &info)
  }

  struct PIDInfoType: RawRepresentable {
    public var rawValue: Int32
    @_alwaysEmitIntoClient
    public init(rawValue: Int32) {
      self.rawValue = rawValue
    }
    /*

     public var PROC_PIDTASKALLINFO: Int32 { get }

     public var PROC_PIDTBSDINFO: Int32 { get }

     public var PROC_PIDTASKINFO: Int32 { get }

     public var PROC_PIDTHREADINFO: Int32 { get }

     public var PROC_PIDLISTTHREADS: Int32 { get }

     public var PROC_PIDREGIONINFO: Int32 { get }

     public var PROC_PIDREGIONPATHINFO: Int32 { get }

     public var PROC_PIDVNODEPATHINFO: Int32 { get }

     public var PROC_PIDTHREADPATHINFO: Int32 { get }

     public var PROC_PIDPATHINFO: Int32 { get }
     public var PROC_PIDPATHINFO_SIZE: Int32 { get }

     public var PROC_PIDWORKQUEUEINFO: Int32 { get }

     public var PROC_PIDT_SHORTBSDINFO: Int32 { get }

     public var PROC_PIDLISTFILEPORTS: Int32 { get }

     public var PROC_PIDTHREADID64INFO: Int32 { get }

     public var PROC_PID_RUSAGE: Int32 { get }
     public var PROC_PID_RUSAGE_SIZE: Int32 { get }
     */

    @_alwaysEmitIntoClient
    public static var listFDs: Self { .init(rawValue: PROC_PIDLISTFDS) }
    @_alwaysEmitIntoClient
    public static var taskAllInfo: Self { .init(rawValue: PROC_PIDTASKALLINFO) }
    @_alwaysEmitIntoClient
    public static var bsdInfo: Self { .init(rawValue: PROC_PIDTBSDINFO) }
    @_alwaysEmitIntoClient
    public static var taskInfo: Self { .init(rawValue: PROC_PIDTASKINFO) }
    @_alwaysEmitIntoClient
    public static var bsdShortInfo: Self { .init(rawValue: PROC_PIDT_SHORTBSDINFO) }
    @_alwaysEmitIntoClient
    public static var vnodePathInfo: Self { .init(rawValue: PROC_PIDVNODEPATHINFO) }
  }

  @_alwaysEmitIntoClient
  static func listFDs(pid: ProcessID) throws(Errno) -> [FDInfo] {
    try SyscallUtilities.preallocateSyscall { mode throws(Errno) in
      let buffer = mode.toC
      return try SyscallUtilities.valueOrErrno {
        SystemLibc::proc_pidinfo(pid.rawValue, PIDInfoType.listFDs.rawValue, 0, buffer.baseAddress, Int32(buffer.count))
      }.get()
    }
  }

  @_alwaysEmitIntoClient
  static func listFDs(pid: ProcessID, mode: SyscallUtilities.PreAllocateCallMode) -> Result<Int32, Errno> {
    let buffer = mode.toC
    return SyscallUtilities.valueOrErrno {
      SystemLibc::proc_pidinfo(pid.rawValue, PIDInfoType.listFDs.rawValue, 0, buffer.baseAddress, Int32(buffer.count))
    }
  }

  @_alwaysEmitIntoClient
  static func taskAllInfo(pid: ProcessID, into info: inout TaskAllInfo) throws(Errno) {
    try pidInfo(pid: pid, type: .taskAllInfo, arg: 0, value: &info)
  }

  @_alwaysEmitIntoClient
  static func bsdInfo(pid: ProcessID, into info: inout BSDInfo) throws(Errno) {
    try pidInfo(pid: pid, type: .bsdInfo, arg: 0, value: &info)
  }

  @_alwaysEmitIntoClient
  static func taskInfo(pid: ProcessID, into info: inout TaskInfo) throws(Errno) {
    try pidInfo(pid: pid, type: .taskInfo, arg: 0, value: &info)
  }

  @_alwaysEmitIntoClient
  static func bsdShortInfo(pid: ProcessID, into info: inout BSDShortInfo) throws(Errno) {
    try pidInfo(pid: pid, type: .bsdShortInfo, arg: 0, value: &info)
  }

  @_alwaysEmitIntoClient
  static func vnodePathInfo(pid: ProcessID, into info: inout VnodePathInfo) throws(Errno) {
    try pidInfo(pid: pid, type: .vnodePathInfo, arg: 0, value: &info)
  }

  @_alwaysEmitIntoClient
  static func pidInfo<R: BitwiseCopyable>(pid: ProcessID, type: PIDInfoType, arg: UInt64, value: inout R) throws(Errno) {
    let bytes = try bufferSizeOrErrno {
      withUnsafeMutableBytes(of: &value) { buffer in
        // -1 or bytes written
        SystemLibc::proc_pidinfo(pid.rawValue, type.rawValue, arg, buffer.baseAddress, Int32(buffer.count))
      }
    }.get()
    if bytes != MemoryLayout<R>.size {
      assertionFailure("size mismatch! \(bytes) vs \(MemoryLayout<R>.size) \(Errno.systemCurrent)")
      throw Errno.systemCurrent
    }
  }

  struct RusageInfoType: RawRepresentable, Equatable {
    public var rawValue: Int32
    @_alwaysEmitIntoClient
    public init(rawValue: Int32) {
      self.rawValue = rawValue
    }

    @_alwaysEmitIntoClient
    public static var v0: Self { .init(rawValue: RUSAGE_INFO_V0) }
    @_alwaysEmitIntoClient
    public static var v1: Self { .init(rawValue: RUSAGE_INFO_V1) }
    @_alwaysEmitIntoClient
    public static var v2: Self { .init(rawValue: RUSAGE_INFO_V2) }
    @_alwaysEmitIntoClient
    public static var v3: Self { .init(rawValue: RUSAGE_INFO_V3) }
    @_alwaysEmitIntoClient
    public static var v4: Self { .init(rawValue: RUSAGE_INFO_V4) }
    @_alwaysEmitIntoClient
    public static var v5: Self { .init(rawValue: RUSAGE_INFO_V5) }
    @_alwaysEmitIntoClient
    public static var v6: Self { .init(rawValue: RUSAGE_INFO_V6) }
    @_alwaysEmitIntoClient
    public static var current: Self { .init(rawValue: RUSAGE_INFO_CURRENT) }
  }

  static func ruage<R: BitwiseCopyable>(pid: ProcessID, type: RusageInfoType, into info: inout R) throws(Errno) {
    switch type {
    case .v0:
      precondition(R.self == Proc.RusageInfo.V0.self)
    case .v1:
      precondition(R.self == Proc.RusageInfo.V1.self)
    case .v2:
      precondition(R.self == Proc.RusageInfo.V2.self)
    case .v3:
      precondition(R.self == Proc.RusageInfo.V3.self)
    case .v4:
      precondition(R.self == Proc.RusageInfo.V4.self)
    case .v5:
      precondition(R.self == Proc.RusageInfo.V5.self)
    case .v6:
      precondition(R.self == Proc.RusageInfo.V6.self)
    case .current:
      precondition(R.self == Proc.RusageInfo.Current.self)
    default:
      fatalError("whatever")
    }
    try SyscallUtilities.voidOrErrno {
      withUnsafeMutableBytes(of: &info) { buffer in
        SystemLibc::proc_pid_rusage(pid.rawValue, type.rawValue, buffer.baseAddress!.assumingMemoryBound(to: rusage_info_t?.self))
      }
    }.get()
  }

}

#endif
