import Testing

@testable import ComicInfo

struct FilenameCleanerTests {
  private let cleaner = ComicInfo.FilenameCleaner()

  private let publishing = ComicInfo.FilenameCleaner(
    publishers: ["Bad Bug Midnight", "Fantagraphics", "Image", "Topps"],
    publisherAliases: ["DC Comics": ["DC"], "Fantagraphics": ["Fantagraphics Books"]]
  )

  private let tagging = ComicInfo.FilenameCleaner(
    tags: ["(Digital)", "(Zone-Empire)", "GetComics.INFO", "(Maybe)", "(of 04)", "(F)"],
    exceptions: ["(maybe)"]
  )

  // MARK: - clean

  @Test func testKeepsANameThatIsAlreadyClean() {
    #expect(cleaner.clean("Saga 001 (2012)") == "Saga 001 (2012)")
    #expect(cleaner.clean("Sandman, The v02 001 (1989)") == "Sandman, The v02 001 (1989)")
    #expect(cleaner.clean("Art of Moebius, The") == "Art of Moebius, The")
  }

  @Test func testMovesALeadingTheToTheEndOfTheSeries() {
    #expect(cleaner.clean("The Sandman v02 001 (1989)") == "Sandman, The v02 001 (1989)")
    #expect(cleaner.clean("THE WALKING DEAD 001 (2003)") == "WALKING DEAD, The 001 (2003)")
    #expect(cleaner.clean("The Art of Moebius (1989)") == "Art of Moebius, The (1989)")
    #expect(cleaner.clean("The Hood (David M. Willis)") == "Hood (David M. Willis), The")
  }

  @Test func testMovesTheOnlyInTheMainTitle() {
    #expect(
      cleaner.clean("The Metabaron 008 - The Proto-Guardianess (2023)")
        == "Metabaron, The - The Proto-Guardianess 008 (2023)"
    )
  }

  @Test func testMovesTheVolumeNumberAndYearToTheEndInThatOrder() {
    #expect(
      cleaner.clean("Zoot Comics 013b (1948) - Rulah Jungle Goddess [Fox Comics]")
        == "Zoot Comics 013b - Rulah Jungle Goddess [Fox Comics] (1948)"
    )
    #expect(cleaner.clean("Barb Wire - Ace of Spades (1996) 001 v01.5") == "Barb Wire - Ace of Spades v01.5 001 (1996)")
    #expect(
      cleaner.clean("Blacksad v05.1 - Special Edition - What's News (2021)")
        == "Blacksad - Special Edition - What's News v05.1 (2021)"
    )
  }

  @Test func testPadsTheVolumeToTwoDigits() {
    #expect(cleaner.clean("Saga v2 001") == "Saga v02 001")
    #expect(cleaner.clean("Saga V002 001") == "Saga v02 001")
    #expect(cleaner.clean("Saga v1.5 001") == "Saga v01.5 001")
  }

  @Test func testPadsTheIssueNumberToThreeDigits() {
    #expect(cleaner.clean("World-Class Comics #1") == "World-Class Comics 001")
    #expect(cleaner.clean("Saga #12 (2013)") == "Saga 012 (2013)")
    #expect(cleaner.clean("2dartist - #066 (2011) June") == "2dartist - # June 066 (2011)")
  }

  @Test func testKeepsANumberWithADecimalTogether() {
    #expect(cleaner.clean("Amazing Spider-Man 699.1 (2013)") == "Amazing Spider-Man 699.1 (2013)")
    #expect(cleaner.clean("Epic Graphic Novel - Moebius 000.5 (1963)") == "Epic Graphic Novel - Moebius 000.5 (1963)")
    #expect(cleaner.clean("Saga #1.5") == "Saga 001.5")
  }

  @Test func testCollapsesWhitespaceAndDropsEmptyParentheses() {
    #expect(cleaner.clean("  Saga \t 001   (2012) ") == "Saga 001 (2012)")
    #expect(cleaner.clean("Saga (v02) 001") == "Saga v02 001")
  }

  @Test func testMarksAnAdultComicWithAtAdult() {
    #expect(cleaner.clean("Saga [ADULT] 001 (2012)") == "Saga @Adult 001 (2012)")
    #expect(cleaner.clean("Saga (Adult) 001 (2012)") == "Saga @Adult 001 (2012)")
    #expect(
      cleaner.clean("Babes, Gore and Dinosaurs 001 (2021) (ADULT) (The Sloppy Bear-QuantumDeep)")
        == "Babes, Gore and Dinosaurs @Adult (The Sloppy Bear-QuantumDeep) 001 (2021)"
    )
  }

  @Test func testTurnsUnderscoresIntoSpaces() {
    #expect(cleaner.clean("Spider-Man-Fantastic_Four_001_(2010)") == "Spider-Man-Fantastic Four 001 (2010)")
    #expect(
      cleaner.clean("Uncanny X-Men - From the Ashes... (1983) (TPB) (I_Like_to_Draw)")
        == "Uncanny X-Men - From the Ashes... (TPB) (I Like to Draw) (1983)"
    )
  }

  @Test func testClosesUpSpacedBracketsParenthesesAndCommas() {
    #expect(cleaner.clean("Last Mundane , The v01 (2023)") == "Last Mundane, The v01 (2023)")
    #expect(cleaner.clean("Muppets Noir , The 001 (2026)") == "Muppets Noir, The 001 (2026)")
    #expect(cleaner.clean("Saga [ Image ] 001 (2012)") == "Saga [Image] 001 (2012)")
    #expect(
      cleaner.clean("X-Men - Regenesis 01 (2011) ( NYCC 2011 Variant) (ScanDog)")
        == "X-Men - Regenesis 01 (NYCC 2011 Variant) (ScanDog) (2011)"
    )
  }

  @Test func testKeepsOnlyTheYearOfAMonthAndYear() {
    #expect(cleaner.clean("Angel Love 001 (08-1986)") == "Angel Love 001 (1986)")
    #expect(cleaner.clean("Valley of the Dinosaurs 005 (1975-12)") == "Valley of the Dinosaurs 005 (1975)")
    #expect(cleaner.clean("63 Protectors 013 (1993 - 09)") == "63 Protectors 013 (1993)")
  }

  @Test func testKeepsOnlyTheFirstYearOfARange() {
    #expect(cleaner.clean("Jughead's Time Police (1988-1991)") == "Jughead's Time Police (1988)")
    #expect(
      cleaner.clean("AIRTIGHT GARAGE (1976-80) (Heavy Metal collection)")
        == "AIRTIGHT GARAGE (Heavy Metal collection) (1976)"
    )
  }

  @Test func testWritesAVolumeAsVAndTwoDigits() {
    #expect(cleaner.clean("The Metabarons Vol. 1 Othon (2011)") == "Metabarons Othon, The v01 (2011)")
    #expect(cleaner.clean("Scholastic X-Men Encyclopedia Volume 2") == "Scholastic X-Men Encyclopedia v02")
    #expect(cleaner.clean("Modern Masters VOLUME 25 Jeff Smith") == "Modern Masters Jeff Smith v25")
    #expect(cleaner.clean("Saga vol.3 001") == "Saga v03 001")
    #expect(cleaner.clean("Saga (Vol. 3) 001") == "Saga v03 001")
    #expect(cleaner.clean("Young Romance (1940-1950) Vol. 1 Part 1 (2012)") == "Young Romance Part 1 v01 (1940)")
  }

  @Test func testPutsAPublisherInSquareBrackets() {
    #expect(publishing.clean("Jack Kirby's Bombast 001 (1993) (Topps)") == "Jack Kirby's Bombast [Topps] 001 (1993)")
    #expect(publishing.clean("Bug Wars 001 (2026) (image)") == "Bug Wars [Image] 001 (2026)")
    #expect(
      publishing.clean("Danger Jane 01 (2026) (ADULT) (Bad Bug Midnight)")
        == "Danger Jane 01 @Adult [Bad Bug Midnight] (2026)"
    )
  }

  @Test func testPutsAPublisherAliasInSquareBracketsAsItsCanonicalName() {
    #expect(publishing.clean("Batman 001 (2016) (DC)") == "Batman [DC Comics] 001 (2016)")
    #expect(
      publishing.clean("Love and Rockets 001 (1982) (Fantagraphics Books)") == "Love and Rockets [Fantagraphics] 001 (1982)"
    )
  }

  @Test func testLeavesOtherParenthesesAlone() {
    #expect(publishing.clean("Batman 001 (2016) (DC Black Label)") == "Batman (DC Black Label) 001 (2016)")
  }

  @Test func testRemovesTheTagsInAnyCase() {
    #expect(tagging.clean("Batman 001 (2016) (Digital) (Zone-Empire)") == "Batman 001 (2016)")
    #expect(tagging.clean("Fantastic Four 005AU (2013) (digital)") == "Fantastic Four 005AU (2013)")
    #expect(tagging.clean("Jughead's Time Police (1988-1991) GetComics.INFO") == "Jughead's Time Police (1988)")
    #expect(tagging.clean("Danger Jane 01 (of 04) (2026) (ADULT) (Digital)") == "Danger Jane 01 @Adult (2026)")
    #expect(tagging.clean("Harley Quinn 001 (2021) (Digital) (F)") == "Harley Quinn 001 (2021)")
  }

  @Test func testKeepsTheExceptionsInAnyCase() {
    #expect(tagging.clean("Dumbing of Age (Maybe) 001 (2020) (Digital)") == "Dumbing of Age (Maybe) 001 (2020)")
  }

  @Test func testIgnoresBlankTagsAndExceptionsAndSpaceAroundThem() {
    let cleaner = ComicInfo.FilenameCleaner(tags: [" (Digital) ", "", " "], exceptions: [""])
    #expect(cleaner.clean("Batman 001 (2016) (Digital)") == "Batman 001 (2016)")
  }

  @Test func testGivesOnlyThePartsThereAre() {
    #expect(cleaner.clean("001 (2012)") == "001 (2012)")
    #expect(cleaner.clean("").isEmpty)
  }

  // MARK: - parse

  @Test func testParseReadsTheSeriesVolumeNumberAndYear() {
    let issue = cleaner.parse("Sandman, The v02 001 (1989)")
    #expect(issue.series == "The Sandman")
    #expect(issue.volume == 2)
    #expect(issue.number == "1")
    #expect(issue.year == 1989)
  }

  @Test func testParseReadsAVolumePaddedWithZeros() {
    #expect(cleaner.parse("Saga v08 001").volume == 8)
    #expect(cleaner.parse("Saga v09 001").volume == 9)
  }

  @Test func testParseLeavesOutWhatTheNameLacks() {
    let issue = cleaner.parse("Art of Moebius, The")
    #expect(issue.series == "The Art of Moebius")
    #expect(issue.volume == nil)
    #expect(issue.number == nil)
    #expect(issue.year == nil)
    #expect(issue.publisher == nil)
  }

  @Test func testParseMovesTheBackOnlyInTheMainTitle() {
    let issue = cleaner.parse("Metabaron, The - The Proto-Guardianess 008 (2023)")
    #expect(issue.series == "The Metabaron - The Proto-Guardianess")
    #expect(issue.number == "8")
  }

  @Test func testParseReadsANumberWithoutItsLeadingZerosKeepingADecimal() {
    #expect(cleaner.parse("Saga 012 (2013)").number == "12")
    #expect(cleaner.parse("Saga 000 (2012)").number == "0")
    #expect(cleaner.parse("Amazing Spider-Man 699.1 (2013)").number == "699.1")
    #expect(cleaner.parse("Epic Graphic Novel - Moebius 000.5 (1963)").number == "0.5")
    #expect(cleaner.parse("World-Class Comics #1").number == "1")
    #expect(cleaner.parse("2dartist - #066 (2011)").number == "66")
  }

  @Test func testParseKeepsANumberWithLettersInTheSeries() {
    let issue = cleaner.parse("Fantastic Four 005AU (2013)")
    #expect(issue.series == "Fantastic Four 005AU")
    #expect(issue.number == nil)
  }

  @Test func testParseKeepsAVolumeWithADecimalInTheSeries() {
    let issue = cleaner.parse("Barb Wire - Ace of Spades v01.5 001 (1996)")
    #expect(issue.series == "Barb Wire - Ace of Spades v01.5")
    #expect(issue.volume == nil)
    #expect(issue.number == "1")
  }

  @Test func testParseReadsThePublisherFromSquareBrackets() {
    let issue = cleaner.parse("Bug Wars - The Coming of the Wardoom [Image] 001 (2026)")
    #expect(issue.series == "Bug Wars - The Coming of the Wardoom")
    #expect(issue.publisher == "Image")
  }

  @Test func testParseKeepsTheRestOfTheNameInTheSeries() {
    #expect(cleaner.parse("Saga @Adult 001 (2012)").series == "Saga @Adult")
    #expect(cleaner.parse("Hood (David M. Willis), The").series == "The Hood (David M. Willis)")
    #expect(cleaner.parse("Saga [Image] [Digital] 001 (2012)").series == "Saga [Digital]")
    #expect(cleaner.parse("Danger Jane 01 @Adult [Bad Bug Midnight]").series == "Danger Jane 01 @Adult")
  }

  @Test func testParseGivesAnIssueWithNothingSetForAnEmptyName() {
    let issue = cleaner.parse("")
    #expect(issue.series == nil)
    #expect(issue.number == nil)
  }

  @Test func testParseReadsAPublisherAsItsCanonicalName() {
    let cleaner = ComicInfo.FilenameCleaner(publishers: ["Image"], publisherAliases: ["DC Comics": ["DC"]])
    #expect(cleaner.parse("Saga [image] 001 (2012)").publisher == "Image")
    #expect(cleaner.parse("Batman [dc] 001 (2016)").publisher == "DC Comics")
    #expect(cleaner.parse("Spawn [Todd] 001 (1992)").publisher == "Todd")
  }

  @Test func testParseReadsANameCleanedFirst() {
    let cleaner = ComicInfo.FilenameCleaner(publishers: ["Image"], publisherAliases: ["DC Comics": ["DC"]])
    let issue = cleaner.parse(cleaner.clean("The Metabarons Vol. 1 Othon (2011) (Image)"))
    #expect(issue.series == "The Metabarons Othon")
    #expect(issue.volume == 1)
    #expect(issue.year == 2011)
    #expect(issue.publisher == "Image")
  }

  @Test func testParseReadsBackWhatAFilenameTemplateWrites() {
    let template = "{series:sort} v{volume:2} {number:3} ({year})"
    let names = [
      "Sandman, The v02 001 (1989)",
      "Saga 001 (2012)",
      "Amazing Spider-Man 699.1 (2013)",
      "Barb Wire - Ace of Spades v01.5 001 (1996)",
      "Art of Moebius, The",
    ]

    for name in names {
      #expect(cleaner.parse(name).filename(template: template) == name)
    }
  }
}
