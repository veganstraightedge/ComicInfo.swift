//
// ResponseRecorder.swift
// ComicInfo
//

import Foundation

extension ComicInfo {
  /// Keeps what a `MetadataSource` fetches, such as to read it again later with no network.
  ///
  /// A source that takes one hands it each response its database answers with, after the response
  /// is read without error. Responses the database refuses aren't handed over, and neither are
  /// secrets: a URL is handed over without its API key.
  ///
  /// ```swift
  /// let metron = Metron(token: token, userAgent: "MyApp/1.0", recorder: recorder)
  /// ```
  public protocol ResponseRecorder: Sendable {
    /// Keep `body`, the response from `url`, exactly as the database sent it.
    func record(url: URL, body: Data) throws
  }
}
