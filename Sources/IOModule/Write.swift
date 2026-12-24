public protocol Write: ~Copyable, ~Escapable {
  /// After writing, this method increments the file’s offset by the number of bytes written.
  mutating func write(from buffer: RawSpan) throws -> Int
}

public protocol RandomWrite: Write, ~Copyable, ~Escapable {
  mutating func write(from buffer: RawSpan, atOffset offset: SeekOffset) throws -> Int
}

extension RandomWrite where Self: ~Copyable & Seek {
  public mutating func write(from buffer: RawSpan, atOffset offset: SeekOffset) throws -> Int {
    try withOffsetUnchanged { write in
      try write.seek(toOffset: offset, from: .start)
      return try write.write(from: buffer)
    }
  }
}
