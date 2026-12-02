# Looking Up Details in Online Databases

`ComicInfo.MetadataSource` is how a comic's details are looked up in an online comics database. This package defines it, and each database has its own package that implements it.

## Looking up an issue

```swift
import ComicInfo

func lookUp(_ issue: ComicInfo.Issue, in source: some ComicInfo.MetadataSource) async throws -> ComicInfo.Issue? {
  // Some databases need more than a series and number to search, such as a year.
  if let missing = source.missingDetails(for: issue) {
    print(missing)
    return nil
  }

  // The issues that might be this one, best first.
  let matches = try await source.matches(for: issue)
  guard let chosen = matches.first else { return nil }  // usually a person picks

  // Everything the database knows, added to what the comic already has.
  let found = try await source.issue(for: chosen)
  return issue.fillingBlanks(from: found)
}
```

- `ComicInfo.Match` is one search result: the database's ID for the issue, a `heading` such as "Saga (2012) #1", `details` to tell matches apart, and the issue's page on the database's site.
- `matches.ranked(for: issue)` orders matches best first: a series named exactly as the issue's, then a cover dated in its year. Sources call it themselves.
- `issue.fillingBlanks(from: found)` keeps every field the comic already has and fills the blank ones. Pages are never changed.

## Looking up a pasted URL

A person may have the issue's page on a database's site open already. `issue(at:)` reads the issue straight from that URL, with no search, and is `nil` for a URL that isn't one of the source's issue pages. Given several sources, the first that owns the URL answers:

```swift
let sources: [any ComicInfo.MetadataSource] = [comicVine, metron, grandComicsDatabase]
if let read = try await sources.issue(at: url) {
  let updated = issue.fillingBlanks(from: read.issue)  // credit read.source.name
}
```

## Keeping what's fetched

A source can take a `ComicInfo.ResponseRecorder`, and hands it each response its database answers with, as the database sent it, to keep:

```swift
let metron = Metron(token: token, userAgent: "MyApp/1.0", recorder: recorder)
```

Only responses read without error are handed over, and a URL is handed over without its API key. [ComicInfoLocal.swift](https://github.com/veganstraightedge/ComicInfoLocal.swift) keeps them on disk and is a source itself, read with no network.

## Credit

Every database asks that what is shown from it credits and links to it. Show `source.name`, linked to `source.homeURL`, wherever its data appears.

## Writing a source

Conform to `ComicInfo.MetadataSource`:

- `name` and `homeURL`: for the credit.
- `missingDetails(for:)`: a sentence saying what the issue still needs, or `nil`.
- `matches(for:)`: search, map each result to a `Match`, and return them `ranked(for:)` the issue.
- `issue(for:)`: fetch the match's issue and map everything known onto a `ComicInfo.Issue`. Leave unknown fields `nil`.
- `issue(at:)`, optionally: recognize the database's own issue page URLs and read the issue from one, or return `nil`. Without it, a source reads no URLs.
- A `recorder:` argument, optionally: hand it each response read without error, with its URL as asked for but without any API key.
