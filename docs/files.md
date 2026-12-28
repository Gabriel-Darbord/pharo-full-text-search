# Files

An index in memory can be saved to a file and opened again. No text is read
again. `saveTo:` always writes the whole index, and `openFrom:` reads all of it.
When this takes too long, or when the index is too large for the memory, take
[the index on disk](disk-index.md). It can also be made from such a file.

```smalltalk
| newIndex index file |
newIndex := [ (TextIndex keyOf: [ :page | page key ] objectOf: [ :key | nil ])
	field: #text of: [ :page | page value ] language: 'english';
	yourself ].
index := newIndex value.
index add: 'fonts' -> 'About old letters'.
file := FileSystem memory root / 'pages.index'.
index saveTo: file.
((newIndex value openFrom: file) search: 'letter') first key. "'fonts'"
```

## What is in the file

The file has the keys of the objects, the words, and their places. It does not
have:

- the texts. But their words and places are there, so keep the file as private
  as the texts;
- the blocks of the fields. Make an index with the same fields, and then send it
  `openFrom:`. The names and the analyzers are compared, and a file that was
  made with others is refused. For a
  [language without spaces](words.md#languages-without-spaces), the dictionary is
  a part of the analyzer. When it is not in the image, a `TextDictionaryError`
  names the group of the baseline to load;
- the weights, the ranking and the settings of the parser.

An index can be saved when its keys are strings, symbols, integers, or arrays of
them. So an index of other objects needs `TextIndex keyOf:objectOf:`. An index
from `identity` or `weak` cannot be saved.

A `TextBlockStep` is compared by the name that you give it. Change the name when
the block changes.

## When something goes wrong

- `saveTo:` writes a new file beside the old one, and then puts it in its place.
  When the image stops in between, one of the two is whole, and `openFrom:`
  finds it.
- The end of the file has a checksum. A file that was cut or changed gives a
  `TextIndexFileError`, and the index stays as it was.
- The checksum finds accidents, not attacks. Somebody who writes a file by
  intent can make an index that answers wrong. No code is run from a file.
- A file from a newer version of the format is refused with an error.

Another process can search while the file is written.

## After a restart

The index does not know what changed while it was in the file. Compare the time
of each document with the time of the file, add what is newer, and send
`removeKey:` for what is gone.

An index that is part of an image is also saved with the image, without any
file.
