extension RawRepresentable {
  func unknownDescription(type: String) -> String {
    "\(type)(unknownRawValue: \(rawValue))"
  }
}
