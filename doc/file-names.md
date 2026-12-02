# File Names

## Naming a Comic From Its Details

`Issue.filename(template:)` fills in a template. The result has no extension.

```swift
issue.filename(template: "{series} #{number} ({year})")                     // "Saga #1 (2012)"
issue.filename(template: "{series:sort} v{volume:2} {number:3} ({year})")  // "Sandman, The v02 001 (1989)"
```

- `{number:3}` and `{volume:2}` pad with zeros to that many digits.
- `{series:sort}` is the series with a leading "The" moved to the end. `ComicInfo.SeriesName` does this: `sorted` moves it, `natural` moves it back. A subtitle after ` - ` keeps its own "The": `Batman, The - Year One`.
- Missing values are left out along with the decoration around them, and a `v` right before a missing `{volume}` goes too: `Saga 001 (2012)`.

## Cleaning a File Name

`ComicInfo.FilenameCleaner` turns a messy file name into the canonical `Series, The v02 001 (2012)` form. Names are base names, without the extension.

```swift
let cleaner = ComicInfo.FilenameCleaner(
  tags: ["(Digital)", "(Zone-Empire)"],
  exceptions: [],
  publishers: ["Image"],
  publisherAliases: ["DC Comics": ["DC"]]
)

cleaner.clean("The_Sandman_Vol._2_001_(1989-01)_(Digital)")  // "Sandman, The v02 001 (1989)"
cleaner.clean("Batman 001 (2016) (DC) (Zone-Empire)")        // "Batman [DC Comics] 001 (2016)"
```

In order:

1. `(ADULT)`, `(Adult)`, `[ADULT]` and `[Adult]` become `@Adult`.
2. Underscores become spaces, and spaces just inside brackets and before commas go.
3. A publisher in parentheses, `(Image)`, or one of its aliases, `(DC)`, goes in square brackets as its canonical name: `[Image]`, `[DC Comics]`. Case doesn't matter.
4. A month and year, `(08-1986)` or `(1975-12)`, or a range of years, `(1988-1991)`, becomes the start year.
5. `Vol. 2`, `Volume 2` and `(Vol. 2)` become `v02`.
6. The `tags` are removed, in any case, except those that are also `exceptions`.
7. The name is rebuilt as the series, with a leading "The" moved to the end, then the volume (`v02`, `v01.5`), the issue number padded to three digits (`001`, `699.1`; `#1` becomes `001`), and the year (`(2012)`). Anything else stays in the series, in order.

## Reading a File Name

`parse(_:)` reads a cleaned name back into an `Issue`, with only the details the name has. Parse a raw name with `cleaner.parse(cleaner.clean(name))`.

```swift
let issue = cleaner.parse("Sandman, The v02 001 (1989)")
issue.series  // "The Sandman"
issue.volume  // 2
issue.number  // "1"
issue.year    // 1989

cleaner.parse("Batman [DC] 001 (2016)").publisher  // "DC Comics"
```

- The number loses its leading zeros: `000.5` is `0.5`.
- The publisher is the first `[Publisher]`, by its canonical name when it's a known publisher or alias.
- A volume with a decimal, `v01.5`, stays in the series, since an issue's volume is a whole number.
- Filling `{series:sort} v{volume:2} {number:3} ({year})` from a parsed issue gives the name back.

The Ruby gem's `ComicInfo::FilenameCleaner` does the same, with the same results.
