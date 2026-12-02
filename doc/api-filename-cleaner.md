# ComicInfo.FilenameCleaner

Cleans a comic's file base name into the canonical `Series, The v02 001 (2012)` form, and reads one back into an `Issue`. See [File Names](file-names.md).

## Initializer

- `init(tags: [String] = [], exceptions: [String] = [], publishers: [String] = [], publisherAliases: [String: [String]] = [:])` - The rules; space around tags and exceptions is ignored, and blank ones are left out

## Properties

- `tags: [String]` - Text to remove from names, in any case
- `exceptions: [String]` - Tags never to remove, in any case
- `publishers: [String]` - Publisher names; `(Image)` becomes `[Image]`
- `publisherAliases: [String: [String]]` - Other names for publishers, by canonical name; `(DC)` becomes `[DC Comics]`

## Methods

- `clean(_: String) -> String` - The name in canonical form
- `parse(_: String) -> Issue` - The issue a cleaned name describes: series, volume, number, year and publisher, each only when the name has one
