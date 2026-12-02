import Foundation
import Testing

@testable import ComicInfo

/// Keeps each response it's handed in a folder, named by the order they came in.
private struct FolderRecorder: ComicInfo.ResponseRecorder {
  let folder: URL

  func record(url: URL, body: Data) throws {
    let count = try FileManager.default.contentsOfDirectory(atPath: folder.path).count
    try body.write(to: folder.appending(path: "\(count + 1).json"))
  }
}

struct ResponseRecorderTests {
  @Test func testARecorderIsHandedEachResponseFromAnyActor() async throws {
    let folder = FileManager.default.temporaryDirectory.appending(path: "ResponseRecorderTests-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let recorder: any ComicInfo.ResponseRecorder = FolderRecorder(folder: folder)

    let url = try #require(URL(string: "https://metron.cloud/api/issue/31660/"))
    try await Task.detached { try recorder.record(url: url, body: Data(#"{"id":31660}"#.utf8)) }.value

    let saved = try String(contentsOf: folder.appending(path: "1.json"), encoding: .utf8)
    #expect(saved == #"{"id":31660}"#)
  }
}
