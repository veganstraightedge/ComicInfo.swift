# ComicInfo.SeriesName

A series name, written to read (`The Batman - Year One`) or to sort (`Batman, The - Year One`). Only the main title, before the first ` - `, is changed.

## Initializer

- `init(_: String)` - The name

## Properties

- `name: String` - The name as given
- `sorted: String` - A leading "The" moved to the end of the main title: `Batman, The - Year One`
- `natural: String` - A trailing ", The" moved to the front of the main title: `The Batman - Year One`; undoes `sorted`
