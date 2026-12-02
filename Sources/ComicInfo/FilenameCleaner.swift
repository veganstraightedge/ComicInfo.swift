//
// FilenameCleaner.swift
// ComicInfo
//

import Foundation

extension ComicInfo {
  /// Cleans up a comic's file name into the canonical `Series, The v02 001 (2012)` form.
  ///
  /// ```swift
  /// let cleaner = ComicInfo.FilenameCleaner()
  /// cleaner.clean("The Sandman 001 v2 (1989)")  // "Sandman, The v02 001 (1989)"
  /// ```
  ///
  /// Names are base names, without a file extension.
  public struct FilenameCleaner: Sendable {
    /// Text to remove from names, in any case, such as `(Digital)`.
    public let tags: [String]

    /// Tags never to remove, in any case, such as an entry of a shared tags list.
    public let exceptions: [String]

    /// Publisher names. `(Image)` in a name, in any case, becomes `[Image]`.
    public let publishers: [String]

    /// Other names for publishers, by canonical name, such as `["DC Comics": ["DC"]]`.
    /// `(DC)` becomes `[DC Comics]`.
    public let publisherAliases: [String: [String]]

    /// A cleaner with these rules.
    ///
    /// Space around tags and exceptions is ignored, and blank ones are left out.
    public init(
      tags: [String] = [], exceptions: [String] = [], publishers: [String] = [],
      publisherAliases: [String: [String]] = [:]
    ) {
      self.tags = Self.trimmed(tags)
      self.exceptions = Self.trimmed(exceptions)
      self.publishers = publishers
      self.publisherAliases = publisherAliases
    }

    /// The name in canonical form.
    ///
    /// The series comes first, with a leading "The" moved to the end, then the volume as `v02`, the
    /// issue number as `001` and the year as `(2012)`, each only when the name has one.
    ///
    /// First `(ADULT)` and `[Adult]` become `@Adult`, underscores become spaces, spaces just
    /// inside brackets and before commas go, publishers in parentheses go in square brackets, a
    /// month and year or a range of years becomes the start year, `Vol. 2` and `Volume 2` become
    /// `v02`, and the tags are removed. Then:
    /// - The year is the first `(yyyy)`.
    /// - The volume is the first `v2` or `v1.5`, padded to two digits.
    /// - The issue number is the first three digits standing alone, such as `001` or `699.1`, or
    ///   else a number after `#`, padded to three digits.
    /// - Everything else is the series, kept in order.
    public func clean(_ name: String) -> String {
      let text = Self.collapsed(withoutTags(Self.collapsed(normalized(name))))
        .trimmingCharacters(in: .whitespacesAndNewlines)
      let year = text.firstMatch(of: Self.year)?.1
      let volume = text.firstMatch(of: Self.volume)?.1
      let number = text.firstMatch(of: Self.number)?.1 ?? text.firstMatch(of: Self.hashNumber)?.1
      let series = Self.series(
        in: text, removingVolume: volume != nil, removingNumber: number != nil, removingYear: year != nil)

      var parts = [ComicInfo.SeriesName(series).sorted]
      if let volume { parts.append("v" + Self.padded(String(volume), width: 2)) }
      if let number { parts.append(Self.padded(String(number), width: 3)) }
      if let year { parts.append("(\(year))") }

      return parts.filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// The issue a name in canonical form describes, with only the details the name has: series,
    /// volume, number, year and publisher.
    ///
    /// Clean a name first to read one that isn't: `cleaner.parse(cleaner.clean(name))`.
    /// - The series is the name without the parts below, with ", The" moved back to the front:
    ///   `Sandman, The` is `The Sandman`. Anything else in the name, such as `@Adult`, stays in it.
    /// - The volume is the first whole `v02`. One with a decimal, `v01.5`, stays in the series.
    /// - The number is read as `clean(_:)` finds it, without leading zeros: `001` is `1`, `000.5`
    ///   is `0.5`.
    /// - The year is the first `(yyyy)`.
    /// - The publisher is the first `[Publisher]`, by its canonical name when it is one of the
    ///   `publishers` or their aliases.
    ///
    /// Filling `{series:sort} v{volume:2} {number:3} ({year})` from the issue gives the name back.
    public func parse(_ name: String) -> Issue {
      let text = Self.collapsed(name).trimmingCharacters(in: .whitespacesAndNewlines)
      let year = text.firstMatch(of: Self.year)?.1
      let volume = text.firstMatch(of: Self.wholeVolume)?.1
      let number = text.firstMatch(of: Self.number)?.1 ?? text.firstMatch(of: Self.hashNumber)?.1
      let bracketed = text.firstMatch(of: Self.publisher)

      var withoutPublisher = text
      if let bracketed { withoutPublisher.removeSubrange(bracketed.range) }
      let series = Self.series(
        in: withoutPublisher, removingVolume: volume != nil, removingNumber: number != nil, removingYear: year != nil,
        volumePattern: Self.wholeVolume)
      let naturalSeries = ComicInfo.SeriesName(series).natural
      let publisher = bracketed.map { String($0.1).trimmingCharacters(in: .whitespaces) } ?? ""

      return Issue(
        number: number.map { Self.unpadded(String($0)) },
        publisher: publisher.isEmpty ? nil : canonicalPublisher(publisher),
        series: naturalSeries.isEmpty ? nil : naturalSeries,
        volume: volume.flatMap { Int($0) },
        year: year.flatMap { Int($0) }
      )
    }

    // MARK: - Patterns

    private static var year: Regex<(Substring, Substring)> { ascii(/\((\d{4})\)/) }
    private static var volume: Regex<(Substring, Substring)> { ascii(/\bv(\d+(?:\.\d+)?)\b/.ignoresCase()) }
    private static var number: Regex<(Substring, Substring)> { ascii(/\b(\d{3}(?:\.\d+)?)\b/) }
    private static var hashNumber: Regex<(Substring, Substring)> { ascii(/#(\d+(?:\.\d+)?)\b/) }

    /// A volume without a decimal, for `parse(_:)`: an issue's volume is a whole number.
    private static var wholeVolume: Regex<(Substring, Substring)> { ascii(/\bv(\d+)\b(?!\.\d)/.ignoresCase()) }
    private static var publisher: Regex<(Substring, Substring)> { ascii(/\[([^\]]+)\]/) }

    /// A pattern read the way Ruby reads it: `\d` and `\s` are ASCII, and `\b` is between a word
    /// character and anything else.
    private static func ascii<Output>(_ regex: Regex<Output>) -> Regex<Output> {
      regex.wordBoundaryKind(.simple).asciiOnlyDigits().asciiOnlyWhitespace()
    }

    // MARK: - Cleaning

    /// The name with its markings written one way: `@Adult`, spaces for underscores, no space
    /// inside brackets or before a comma, publishers in square brackets, a start year only, and
    /// volumes as `v02`.
    private func normalized(_ name: String) -> String {
      var text = name
      for adult in ["(ADULT)", "(Adult)", "[ADULT]", "[Adult]"] {
        text = text.replacingOccurrences(of: adult, with: "@Adult")
      }
      text = text.replacingOccurrences(of: "_", with: " ")
      for (spaced, closed) in [(" [ ", " ["), (" ] ", "] "), (" ( ", " ("), (" ) ", ") "), (" , ", ", ")] {
        text = text.replacingOccurrences(of: spaced, with: closed)
      }

      return Self.withVolumes(Self.withStartYears(withBracketedPublishers(text)))
    }

    /// `(Image)` becomes `[Image]`, and `(DC)`, an alias, `[DC Comics]`.
    private func withBracketedPublishers(_ name: String) -> String {
      var text = name
      for publisher in publishers {
        text = text.replacingOccurrences(of: "(\(publisher))", with: "[\(publisher)]", options: .caseInsensitive)
      }
      for canonicalName in publisherAliases.keys.sorted() {
        for alias in publisherAliases[canonicalName] ?? [] {
          text = text.replacingOccurrences(of: "(\(alias))", with: "[\(canonicalName)]", options: .caseInsensitive)
        }
      }
      return text
    }

    /// `(02-2000)`, `(2000-02)` and `(2001-2006)` become `(2000)` and `(2001)`.
    private static func withStartYears(_ text: String) -> String {
      text
        .replacing(ascii(/\((\d{2})\s*-\s*(\d{4})\)/)) { "(\($0.2))" }
        .replacing(ascii(/\((\d{4})\s*-\s*(\d{2})\)/)) { "(\($0.1))" }
        .replacing(ascii(/\((\d{4})\s*-\s*\d{4}\)/)) { "(\($0.1))" }
    }

    /// `Vol. 2`, `Volume 2`, `(Volume 2)` and `(Vol. 2)` become `v02`.
    private static func withVolumes(_ text: String) -> String {
      text
        .replacing(ascii(/Vol\.\s*(\d+)/.ignoresCase())) { "v" + leftPadded(String($0.1), width: 2) }
        .replacing(ascii(/Volume\s+(\d+)/.ignoresCase())) { "v" + leftPadded(String($0.1), width: 2) }
        .replacing(ascii(/\(Volume\s+(\d+)\)/.ignoresCase())) { "v" + leftPadded(String($0.1), width: 2) }
        .replacing(ascii(/\(Vol\.\s*(\d+)\)/.ignoresCase())) { "v" + leftPadded(String($0.1), width: 2) }
    }

    /// The text without any tag that isn't also an exception.
    private func withoutTags(_ name: String) -> String {
      let removed = tags.filter { tag in
        !exceptions.contains { $0.caseInsensitiveCompare(tag) == .orderedSame }
      }

      var text = name
      for tag in removed {
        text = text.replacingOccurrences(of: tag, with: "", options: .caseInsensitive)
      }
      return text
    }

    /// What's left of the name once its volume, number and year are taken out.
    private static func series(
      in text: String, removingVolume: Bool, removingNumber: Bool, removingYear: Bool,
      volumePattern: Regex<(Substring, Substring)> = volume
    ) -> String {
      var series = text
      if removingVolume { series = series.replacing(volumePattern, with: "") }
      if removingNumber { series = series.replacing(number, with: "").replacing(hashNumber, with: "") }
      if removingYear { series = series.replacing(year, with: "") }
      series = series.replacingOccurrences(of: " () - ", with: " ").replacingOccurrences(of: " () ", with: " ")

      return collapsed(series).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The publisher by its canonical name, when it's one of the publishers or an alias of one.
    private func canonicalPublisher(_ publisher: String) -> String {
      func same(_ name: String) -> Bool { name.caseInsensitiveCompare(publisher) == .orderedSame }

      if let known = publishers.first(where: same) { return known }
      let canonicalName = publisherAliases.keys.sorted().first { publisherAliases[$0, default: []].contains(where: same) }
      return canonicalName ?? publisher
    }

    // MARK: - Text

    /// A number without the zeros its whole number starts with: `001` to `1`, `000.5` to `0.5`.
    private static func unpadded(_ number: String) -> String {
      let parts = number.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
      let whole = wholeNumber(parts[0])
      return parts.count > 1 ? "\(whole).\(parts[1])" : whole
    }

    private static func trimmed(_ values: [String]) -> [String] {
      values.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// Every run of whitespace as one space.
    private static func collapsed(_ text: String) -> String {
      text.replacing(/\s+/, with: " ")
    }

    /// The whole number a number starts with, without its leading zeros: `001` is `1`.
    static func wholeNumber(_ digits: Substring) -> String {
      let unpadded = digits.drop { $0 == "0" }
      return unpadded.isEmpty ? "0" : String(unpadded)
    }

    /// A number with the whole number it starts with padded with zeros: `1.5` to `001.5` for 3.
    private static func padded(_ number: String, width: Int) -> String {
      let parts = number.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
      let whole = leftPadded(wholeNumber(parts[0]), width: width)
      return parts.count > 1 ? "\(whole).\(parts[1])" : whole
    }

    private static func leftPadded(_ text: String, width: Int) -> String {
      String(repeating: "0", count: max(0, width - text.count)) + text
    }
  }
}
