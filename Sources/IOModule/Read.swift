public protocol Read: ~Copyable, ~Escapable {
  /// returns byte count written into buffer
  mutating func read(into buffer: inout MutableRawSpan) throws -> Int
}

public protocol RandomRead: Read, ~Copyable, ~Escapable {
  /// this method leaves the stream's existing offset unchanged.
  mutating func read(into buffer: inout MutableRawSpan, atOffset offset: SeekOffset) throws -> Int
}

extension RandomRead where Self: ~Copyable & ~Escapable & Seek {
  public mutating func read(into buffer: inout MutableRawSpan, atOffset offset: SeekOffset) throws -> Int {
    try withOffsetUnchanged { read in
      try read.seek(toOffset: offset, from: .start)
      return try read.read(into: &buffer)
    }
  }
}
