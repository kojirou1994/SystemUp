public enum IOUtility {
  public static func copy<R: Read & ~Copyable & ~Escapable, W: Write & ~Copyable & ~Escapable>
  (from input: inout R, to writer: inout W, buffer: inout MutableRawSpan) throws -> Int {
    var length = 0

    while true {
      let readSize = try input.read(into: &buffer)
      guard readSize > 0 else {
        break
      }
      length += readSize
      try writer.writeAll(buffer.bytes.extracting(first: readSize))
    }

    return length
  }
}
