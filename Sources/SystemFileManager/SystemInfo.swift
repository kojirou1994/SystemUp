import SystemUp
import CUtility
#if os(macOS) && !$Embedded
import SystemConfiguration
#endif

public enum SystemInfo {
  public static func hostname() throws(Errno) -> DynamicCString {
    let buf = try Memory.allocateZeroed(of: CChar.self, capacity: 255)
    do {
      var span = buf.mutableSpan
      try SystemCall.gethostname(into: &span)
    } catch {
      Memory.free(buf.baseAddress)
    }
    return .init(cString: buf.baseAddress!)
  }

  #if os(macOS) && !$Embedded
  public static func computerName() -> String? {
    SCDynamicStoreCopyComputerName(nil, nil) as? String
  }
  #endif
}
