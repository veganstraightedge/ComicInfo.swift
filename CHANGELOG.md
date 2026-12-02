# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.13.0] - 2026-12-02

### Added

- **`{volume:2}` in `Issue.filename(template:)`**: pads the volume with zeros to that many digits, as `{number:3}` does the issue number (`v02`).
- **`{series:sort}` in `Issue.filename(template:)`**: the series to sort by, with a leading "The" moved to the end, so `{series:sort} v{volume:2} {number:3} ({year})` gives `Sandman, The v02 001 (1989)`.
- **`ComicInfo.FilenameCleaner`**: `clean(_:)` turns a comic's file base name into the canonical form `Series, The v02 001 (2012)`: the series with a leading "The" moved to the end, then the volume, issue number and year, each only when the name has one. On the way, `(ADULT)` becomes `@Adult`, underscores become spaces, spaces inside brackets and before commas go, a publisher in parentheses or one of its aliases goes in square brackets as its canonical name, a month and year or a range of years becomes the start year, `Vol. 2` or `Volume 2` becomes `v02`, and the `tags` are removed, in any case, except the `exceptions`. A number with a decimal, such as `699.1`, is kept together. It's the counterpart of the Ruby gem's `ComicInfo::FilenameCleaner`.
- **`FilenameCleaner.parse(_:)`**: the `Issue` a cleaned file name describes, with its series (`Sandman, The` read as `The Sandman`), volume, number without leading zeros (`001` is `1`, `000.5` is `0.5`), year, and the publisher in its first `[Publisher]`, by canonical name. Filling `{series:sort} v{volume:2} {number:3} ({year})` from the issue gives the name back.
- **`ComicInfo.SeriesName`**: a series name to sort by, with a leading "The" moved to the end (`sorted`, `Batman, The - Year One`), and back (`natural`, `The Batman - Year One`). A subtitle after ` - ` keeps its own "The".

### Changed

- **`Issue.filename(template:)` leaves out a `v` written right before `{volume}`** when the issue has no volume, as it does empty decoration: `{series} v{volume:2} {number:3} ({year})` gives `Saga 001 (2012)`. A `v` inside a value, as in "Batman v Superman", is kept.

## [1.12.0] - 2026-12-02

### Added

- **`ComicInfo.ResponseRecorder`**: what a `MetadataSource` hands each response its database answers with, to keep, such as on disk to read again with no network. Only responses read without error are handed over, and URLs without their API keys. It's the Swift counterpart of the Ruby adapters' `recorder:`.

## [1.11.0] - 2026-11-28

### Added

- **`MetadataSource.issue(at:)`**: the issue whose page on the database's site is a URL, such as one a person pasted, read with no search. It's `nil` for a URL that isn't one of the source's issue pages, and for sources that don't implement it.
- **`[any MetadataSource].issue(at:)`**: the issue at a URL, read by the first source that owns it, with that source.

## [1.10.1] - 2026-11-26

### Fixed

- **`Issue`, `Page`, the enums and `ComicInfoError` are `Sendable`**, so an issue can be passed to a `MetadataSource`'s async methods from the main actor under Swift 6's strict concurrency checking.

## [1.10.0] - 2026-11-26

### Added

- **`ComicInfo.MetadataSource`**: what an online comics database implements to have a comic's details looked up in it. `missingDetails(for:)` says what an issue needs before it can be searched for, `matches(for:)` searches, and `issue(for:)` fetches what the database knows about one match. Each database has its own package built on this one. See [doc/metadata-sources.md](doc/metadata-sources.md).
- **`ComicInfo.Match`**: one search result, with the database's ID for the issue, a heading and details to pick it by, and its page on the database's site.
- **`[Match].ranked(for:)`**: matches ordered best first for an issue: a series named exactly as the issue's, then a cover dated in its year.
- **`Issue.fillingBlanks(from:)`**: a copy of the issue with its blank fields filled from another, such as one a database found. Fields already set, and the pages, are kept.

## [1.9.1] - 2026-11-26

### Fixed

- **`Issue.webUrls` opens links typed without a scheme**: an entry such as `example.org` became a URL with no scheme, which can't be opened. It is now taken to be `https://example.org`. The entries are also split on any whitespace, not only spaces, as `webLinks` does. The stored `Web` text is unchanged.

## [1.9.0] - 2026-11-26

### Added

- **`Issue.settingCharacters(_:)`, `settingGenres(_:)`, `settingLocations(_:)`, `settingTeams(_:)`**: a copy of the issue with that list changed, the counterparts of `characters`, `genres`, `locations` and `teams`. Each value is trimmed, and empty values and repeats are dropped. A comma inside a value becomes a space, so it reads back as one entry. An empty list removes the field.
- **`Issue.webLinks`**: every entry of `Web` as text, split on whitespace. Unlike `webUrls`, it keeps entries that aren't valid URLs, so an editor can show and keep them.
- **`Issue.settingWebLinks(_:)`**: a copy of the issue with those web links, space-separated.

## [1.8.0] - 2026-11-19

### Added

- **`Issue.pageFilename(template:page:of:)`**: a file name for one page image, from a template such as `page_{page:3}` or `{series}_{number:3}_{page:4}`. It takes the tokens of `Issue.filename(template:)` plus `{page}`. The page number is always at least as wide as the page count, and a template without one gets it appended, so the names keep pages apart and in order.
- **`Issue.pageFilenameTokens`**: the tokens that template can use.

## [1.7.0] - 2026-11-18

### Added

- **`Issue.pageType(at:)`** and **`Issue.settingPageType(_:at:)`**: read and set the type of a page image by its index. A page with no `<Page>` entry is a story page; setting another type on it adds an entry, and an existing entry keeps its other details.

## [1.6.0] - 2026-11-17

### Added

- **Zero-padded issue numbers in `Issue.filename(template:)`**: `{number:3}` pads the issue number to three digits ("Saga #001"). Only the leading whole number is padded, so `1.5` becomes `001.5` and `12AU` becomes `012AU`.

## [1.5.0] - 2026-11-16

### Added

- **`Issue.filename(template:)`**: a file name for the issue from a template such as `{series} #{number} ({year})` ("Saga #1 (2012)"). Missing values are left out along with the decoration around them, and `/` and `:` in values become `-`. `Issue.filenameTokens` lists the token names.
- **`Issue.rearrangingPages(_:)`**: a copy of the issue with its `<Page>` entries and `PageCount` brought up to date after page images were reordered, deleted, or added. Entries follow their image to its new index, deleted pages lose theirs, and new pages get a default entry when the issue has page entries.

## [1.4.0] - 2026-11-16

### Added

- **`ComicInfo.NumericField`**: the numeric fields and their rules (Year 1000–9999, Month 1–12, Day 1–31, Community Rating 0–5, whole numbers for the counts) as public API. `validate(_:)` checks text, `int(from:)` / `double(from:)` return the number. Use it to check a value before building an `Issue`, for example text typed into a form.
- **`Issue.validate()`**: throws `ComicInfoError.rangeError` when Year, Month, Day or Community Rating holds a value that loading would reject.

### Changed

- **`toXMLString()` and `save(to:)` now refuse an `Issue` that could not be loaded back.** They call `validate()` first, so an issue built with, say, `year: 86` throws instead of writing a ComicInfo.xml that fails to load. JSON and YAML export are unchanged.
- Loading uses `NumericField` for Year, Month, Day and Community Rating. A blank `<Year>` or `<CommunityRating>` element, or a Year with surrounding whitespace, now loads (as nil / the number) instead of throwing, matching Month and Day.

## [1.3.0] - 2026-11-16

### Fixed
- **The package now builds for iOS.** It declared iOS but read and wrote XML with `XMLDocument` / `XMLElement`, which Foundation only has on macOS. CI now builds the library for iOS.

### Changed
- **XML is read and written with [AEXML](https://github.com/tadija/AEXML)** (new dependency) instead of Foundation's `XMLDocument`. The public API is unchanged and the same documents load to the same values. The text of `toXMLString()` / `save(to:)` differs in formatting only: attributes are written in alphabetical order, `"` and `'` in text are escaped as `&quot;` / `&apos;`, newlines and tabs in text are written as `&#10;` / `&#9;`, empty elements self-close (`<Page ... />`), and the XML declaration carries `standalone="no"`.
- **Raised the minimum Swift toolchain to 6.4** (was 6.3) **and the minimum platforms to macOS / iOS 27** (was 26); `swift-tools-version`, `platforms`, and the documented requirements bumped to match. Building needs Xcode 27+.
- `platforms` now declares only macOS and iOS; the other Apple platforms are no longer declared or documented.
- CI runs on GitHub's `xcode-27` runner (macOS 27, in preview); there is no `macos-27` label yet.
- Corrected the `doc/` guides and API reference: examples that did not compile (argument order, a mismatched variable name, tuple unpacking), and properties and methods that were missing (`types`, `includesType`, the alternate-series fields, `toYAMLString()`, `save(to:)`).

## [1.2.0] - 2026-06-16

### Changed
- **`communityRating` now serializes as a string in JSON and YAML** (e.g. `"4.25"`), not a bare number. It remains a `Double?` in memory (validated 0–5) and round-trips symmetrically. This removes the YAML `4.25e+0` scientific-notation artifact (a Yams `Double` rendering quirk) and keeps the JSON and YAML representations uniform. Implemented via explicit `Issue.init(from:)` / `encode(to:)`.
- **Raised the minimum Swift toolchain to 6.3** (was 6.2); `swift-tools-version` and the documented requirement bumped to match.
- **Lint warnings now gate builds**: `script/lint` and CI run `swift format lint --strict` (any finding fails). Cleared the outstanding doc-comment warnings to go green.
- Repo housekeeping (no library/CLI behavior change): removed `scripts/install.sh` (no `curl | sh` installs) and the stale `scripts/` directory; rewrote `script/*` (`build` / `test` / `lint` / `format` / `run`) as thin Swift Package Manager wrappers, replacing the old Longbox/`xcodebuild` leftovers; trimmed the Makefile to build-from-source install helpers (dev now goes through `script/*`); extracted the README `## Usage` examples and `## API Reference` into `doc/*.md` files, each linked from a table of contents.

## [1.1.0] - 2026-06-15

### Added
- **YAML export**: `Issue.toYAMLString()` for Ruby `to_yaml` parity, via the Yams library (first package dependency).
- **Multi-value page `Type`**: `Page.includesType(_:)`, matching Ruby's `include_type?`.
- **`Issue.save(to:)`**: write the ComicInfo XML to a file path or URL (creates intermediate directories), matching Ruby's `Issue#save`.
- **CLI v1.1 (rebuilt on swift-argument-parser)**: subcommands `read` / `validate` / `convert` (+ auto `--help` / `--version`). `convert` is unified (any → any across XML / JSON / YAML) and subsumes the old `write`. Output format is inferred from the output file's extension or set with `--format` / `--xml` / `--json` / `--yaml` / `--yml`; omit the output file to write to stdout. Inputs accept file paths, URLs (`http(s)://`, `file://`), and XML strings.

### Changed
- Internal: split the single-file `Sources/ComicInfo/ComicInfo.swift` into per-type files (`Errors`, `Enums`, `Page`, `Issue`, `Version`) mirroring the Ruby gem layout. No API or behavior change.
- **Page `Type` is now multi-value** (the XSD `ComicPageType` is an `xs:list`): `Page.types: [PageType]` replaces the single `Page.type`, which is now a convenience getter (first type). A space-separated `Type="FrontCover Story"` parses to and serializes from multiple types. The Codable (JSON/YAML) key changes `type` → `types` (an array).

### Security
- **XXE hardening**: XML parsing no longer resolves external entities (`.nodeLoadExternalEntitiesNever`), preventing local-file disclosure and SSRF via a crafted ComicInfo.xml.

---

## [1.0.2] - 2026-06-14

### Added
- **ComicInfoCLI**: restored the `comicinfo` command-line tool (commands: read, validate, convert, write, version, help), recovered from orphaned source. Exposed as the `comicinfo` executable target.

### Fixed
- CLI now builds against the nested `ComicInfo.Version.current` introduced in 1.0.1.

---

## [1.0.1] - 2025-11-11

### Changed
- **Version enum nesting**: Moved `Version` enum inside `ComicInfo` namespace to prevent naming conflicts with other packages
- **API change**: `Version.current` is now `ComicInfo.Version.current`

### Technical Details
- Follows same nested pattern as `ComicInfo.Issue` and other types
- Prevents potential namespace collisions with other Swift packages
- Maintains consistency across the library's type organization

---

## [1.0.0] - 2025-11-11

### Added

#### Core Library
- **Complete ComicInfo.xml parsing**: Full support for ComicInfo v2.0 schema specification
- **Multi-format loading**: Load from file paths, URLs, or XML strings with smart detection
- **Async/await support**: Modern Swift concurrency with `async` loading methods
- **Swift 6.2+ compatibility**: Built with latest Swift features and strict concurrency

#### Data Types
- **ComicInfo.Issue struct**: Complete issue metadata with 35+ properties
- **ComicInfo.Page struct**: Page information with type, dimensions, and metadata
- **Comprehensive enums**: AgeRating, Manga, BlackAndWhite, PageType with validation
- **Multi-value fields**: Arrays for characters, teams, locations, genres with raw data access

#### Smart Features
- **Type coercion**: Automatic string-to-int/double conversion with validation
- **Multi-value parsing**: Comma-separated strings automatically parsed to arrays
- **Boolean helpers**: Convenience properties like `isManga`, `isRightToLeft`, `isBlackAndWhite`
- **Page filtering**: `coverPages` and `storyPages` computed properties
- **Publication dates**: Smart date construction from year/month/day fields

#### Export Capabilities
- **JSON serialization**: Full Codable support with pretty-printed output
- **XML generation**: Round-trip XML export maintaining schema compliance
- **Data formats**: Export to Data, String, or write directly to files

#### Error Handling
- **Detailed error types**: ComicInfoError enum with specific error cases
- **Validation errors**: Clear messages for enum validation and range checking
- **Localized descriptions**: User-friendly error messages with context

#### Developer Experience
- **Comprehensive test suite**: 94 tests covering all functionality
- **Swift format integration**: Consistent code formatting with 2-space indentation
- **Complete documentation**: Extensive README with usage examples
- **CI/CD pipeline**: GitHub Actions for multi-platform testing

### Technical Details

#### Architecture
- **Nested types pattern**: `ComicInfo.Issue` and `ComicInfo.Page` avoiding name collisions
- **Protocol conformance**: Codable, Equatable, Hashable support throughout
- **Memory efficient**: Lazy computed properties and optional fields
- **Thread safe**: No mutable shared state, safe for concurrent access

#### Platform Support
- macOS 26+ (Tahoe)
- iOS 26+

#### Performance
- **Fast XML parsing**: Foundation XMLDocument-based parsing
- **Minimal allocations**: Efficient string handling and array operations
- **Lazy evaluation**: Computed properties only calculated when accessed

### Files Added
- `Sources/ComicInfo/ComicInfo.swift` (1,338 lines) - Main library implementation
- `Sources/ComicInfo/Version.swift` - Version information
- `Tests/ComicInfoTests/` - Complete test suite (1,259 lines total)
- `Tests/ComicInfoTests/Fixtures/` - XML test fixtures
- `Package.swift` - Swift Package Manager configuration
- `README.md` - Comprehensive documentation
- `.swift-format` - Code formatting configuration
- `.github/workflows/` - CI/CD pipeline

### Dependencies
- Foundation (XMLDocument, JSONEncoder, FileManager)
- Swift Testing framework for tests
- No external dependencies

---

## [0.1.0] - 2025-10-05

### Added
- Initial project structure
- Basic package skeleton
- Development dependencies setup
