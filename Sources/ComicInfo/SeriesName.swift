//
// SeriesName.swift
// ComicInfo
//

import Foundation

extension ComicInfo {
  /// A series name, written to read (`The Batman - Year One`) or to sort (`Batman, The - Year One`).
  ///
  /// Only the main title, before the first ` - `, is changed, so a subtitle keeps its own "The".
  public struct SeriesName: Sendable, Equatable {
    /// The name as given.
    public let name: String

    public init(_ name: String) {
      self.name = name
    }

    /// The name with a leading "The" moved to the end of the main title: `Batman, The - Year One`.
    public var sorted: String {
      withMainTitle { mainTitle in
        let leadingThe = /The\s+(.+)/.ignoresCase().asciiOnlyWhitespace()
        guard let match = mainTitle.wholeMatch(of: leadingThe) else { return mainTitle }
        return "\(match.1), The"
      }
    }

    /// The name with a trailing ", The" moved to the front of the main title: `The Batman - Year One`.
    ///
    /// It undoes `sorted`.
    public var natural: String {
      withMainTitle { mainTitle in
        let trailingThe = /(.+), The/.ignoresCase()
        guard let match = mainTitle.wholeMatch(of: trailingThe) else { return mainTitle }
        return "The \(match.1.trimmingCharacters(in: .whitespaces))"
      }
    }

    private func withMainTitle(_ change: (String) -> String) -> String {
      guard let separator = name.range(of: " - ") else { return change(name) }

      let mainTitle = String(name[..<separator.lowerBound])
      let subtitle = name[separator.upperBound...]
      return "\(change(mainTitle)) - \(subtitle)"
    }
  }
}
