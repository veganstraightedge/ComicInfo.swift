import Testing

@testable import ComicInfo

struct SeriesNameTests {
  private func sorted(_ name: String) -> String { ComicInfo.SeriesName(name).sorted }
  private func natural(_ name: String) -> String { ComicInfo.SeriesName(name).natural }

  @Test func testSortedMovesALeadingTheToTheEnd() {
    #expect(sorted("The Sandman") == "Sandman, The")
    #expect(sorted("The Amazing Spider-Man") == "Amazing Spider-Man, The")
  }

  @Test func testSortedMovesTheOnlyInTheMainTitle() {
    #expect(sorted("The Batman - Year One") == "Batman, The - Year One")
    #expect(sorted("The Metabaron - The Bastard") == "Metabaron, The - The Bastard")
    #expect(sorted("Batman - The Long Halloween") == "Batman - The Long Halloween")
    #expect(sorted("The Batman - Year One - Part 2") == "Batman, The - Year One - Part 2")
  }

  @Test func testSortedMatchesTheInAnyCase() {
    #expect(sorted("THE SANDMAN") == "SANDMAN, The")
    #expect(sorted("the Sandman") == "Sandman, The")
  }

  @Test func testSortedLeavesANameWithoutALeadingTheWordAlone() {
    #expect(sorted("Saga") == "Saga")
    #expect(sorted("Theatre Bizarre") == "Theatre Bizarre")
    #expect(sorted("The") == "The")
    #expect(sorted("Sandman, The") == "Sandman, The")
    #expect(sorted("").isEmpty)
  }

  @Test func testNaturalMovesATrailingTheToTheFront() {
    #expect(natural("Sandman, The") == "The Sandman")
    #expect(natural("Amazing Spider-Man, The") == "The Amazing Spider-Man")
  }

  @Test func testNaturalMovesTheOnlyInTheMainTitle() {
    #expect(natural("Batman, The - Year One") == "The Batman - Year One")
    #expect(natural("Metabaron, The - The Bastard") == "The Metabaron - The Bastard")
    #expect(natural("Batman - Long Halloween, The") == "Batman - Long Halloween, The")
  }

  @Test func testNaturalMatchesTheInAnyCase() {
    #expect(natural("Sandman, THE") == "The Sandman")
  }

  @Test func testNaturalDropsSpaceLeftBeforeTheComma() {
    #expect(natural("Sandman , The") == "The Sandman")
  }

  @Test func testNaturalLeavesANameWithoutATrailingTheAlone() {
    #expect(natural("Saga") == "Saga")
    #expect(natural("The Sandman") == "The Sandman")
    #expect(natural(", The") == ", The")
    #expect(natural("").isEmpty)
  }

  @Test func testNaturalUndoesSorted() {
    for name in ["The Sandman", "The Batman - Year One", "Saga"] {
      #expect(natural(sorted(name)) == name)
    }
  }
}
