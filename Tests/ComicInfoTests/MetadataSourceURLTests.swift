import Foundation
import Testing

@testable import ComicInfo

/// A source that answers for its own issue pages, `https://example.org/issue/<number>/`.
private struct PageSource: ComicInfo.MetadataSource {
  let name: String
  let homeURL = URL(string: "https://example.org/")!
  let host: String

  func missingDetails(for issue: ComicInfo.Issue) -> String? { nil }
  func matches(for issue: ComicInfo.Issue) async throws -> [ComicInfo.Match] { [] }
  func issue(for match: ComicInfo.Match) async throws -> ComicInfo.Issue { ComicInfo.Issue() }

  func issue(at url: URL) async throws -> ComicInfo.Issue? {
    guard url.host() == host else { return nil }
    return ComicInfo.Issue(number: url.lastPathComponent, series: name)
  }
}

/// A source written before `issue(at:)` existed.
private struct SearchOnlySource: ComicInfo.MetadataSource {
  let name = "Search Only"
  let homeURL = URL(string: "https://example.com/")!

  func missingDetails(for issue: ComicInfo.Issue) -> String? { nil }
  func matches(for issue: ComicInfo.Issue) async throws -> [ComicInfo.Match] { [] }
  func issue(for match: ComicInfo.Match) async throws -> ComicInfo.Issue { ComicInfo.Issue() }
}

struct MetadataSourceURLTests {
  private let sources: [any ComicInfo.MetadataSource] = [
    SearchOnlySource(),
    PageSource(name: "First", host: "first.example.org"),
    PageSource(name: "Second", host: "second.example.org"),
  ]

  @Test func testASourceReadsNoURLUnlessItSaysHow() async throws {
    let url = try #require(URL(string: "https://example.com/issue/1/"))
    #expect(try await SearchOnlySource().issue(at: url) == nil)
  }

  @Test func testTheSourceThatOwnsAURLReadsTheIssue() async throws {
    let url = try #require(URL(string: "https://second.example.org/issue/7"))

    let found = try #require(try await sources.issue(at: url))

    #expect(found.source.name == "Second")
    #expect(found.issue.series == "Second")
    #expect(found.issue.number == "7")
  }

  @Test func testAURLNoSourceOwnsReadsNothing() async throws {
    let url = try #require(URL(string: "https://elsewhere.example.net/issue/7"))
    #expect(try await sources.issue(at: url) == nil)
  }
}
