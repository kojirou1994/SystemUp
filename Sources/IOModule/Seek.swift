public protocol Seek: ~Copyable, ~Escapable {
  @discardableResult
  mutating func seek(toOffset offset: SeekOffset, from origin: SeekOrigin) throws -> SeekOffset
}

public enum SeekOrigin {
  case start
  case current
  case end
}

public typealias SeekOffset = Int
