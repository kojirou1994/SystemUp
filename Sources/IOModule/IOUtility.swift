public enum IOUtility {
  @discardableResult
  public static func copy<R: Read & ~Copyable & ~Escapable, W: Write & ~Copyable & ~Escapable>
  (from input: inout R, to writer: inout W, buffer: inout MutableRawSpan) throws -> Int {
    var length = 0

    try input.readAll(buffer: &buffer) { bytes in
      length += bytes.byteCount
      try writer.writeAll(bytes)
    }

    return length
  }
}
