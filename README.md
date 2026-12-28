# Full-text search

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-full-text-search/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-full-text-search/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Full-text search for Pharo: find objects and documents by the words in their
texts, with the best answers first.

It is written in Pharo only, and there is no server and no library to install.
You can add, change and remove an object at any time. The index lives in the
image, beside your objects, or in a folder on the disk when it is too large for
the memory.

## Example

```smalltalk
| index hit |
index := TextIndex new
	field: #title of: [ :page | page key ] weight: 3 language: 'english';
	field: #text of: [ :page | page value ] language: 'english';
	yourself.
index
	add: 'Fonts' -> 'A TrueType font is a file with many tables. Reading it starts with a list of these tables.';
	add: 'Letters' -> 'Each letter is drawn from its outline. Old fonts can have pictures of the letters.';
	add: 'Images' -> 'A picture is read line by line.'.
hit := (index search: 'reading "truetype font" table*' limit: 10) first.
hit object key. "'Fonts'"
hit excerpt markedFrom: '[' to: ']'. "'A [TrueType font] is a file with many [tables]. [Reading] it starts with a list of these [tables].'"
((index search: 'title:fonts OR pictures') collect: [ :each | each object key ]). "#('Fonts' 'Images' 'Letters')"
((index search: 'pictures -letter') collect: [ :each | each object key ]). "#('Images')"
((index search: 'pictrues~') collect: [ :each | each object key ]). "#('Images' 'Letters')"
```

`Reading`, `read` and `reads` count as one word, because the index keeps their
stem. `hit explain` says how the score of a hit came to be.

A question in a language without spaces between the words finds them too. The
dictionary for it is in a group that you load by its name, here `Thai`:

```smalltalk
| index |
index := TextIndex new
	field: #text of: [ :text | text ] language: 'thai';
	yourself.
index add: 'อาหารทะเลสดที่ตลาดเช้า'.
((index search: 'ตลาดอาหาร') first excerpt markedFrom: '[' to: ']'). "'[อาหาร]ทะเลสดที่[ตลาด]เช้า'"
```

For an index on disk, put `TextDiskIndex` in the place of `TextIndex`, open it
in a folder with `openOn:`, and send `commit` after the changes.
[The index on disk](docs/disk-index.md) has examples, and says when to take
which.

## Load

```smalltalk
Metacello new
	baseline: 'FullTextSearch';
	repository: 'github://Gabriel-Darbord/pharo-full-text-search:main/src';
	load
```

This also loads [UnicodeSegmentation](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation)
and [Collation](https://github.com/Gabriel-Darbord/pharo-collation). The groups
of the baseline are:

- `Core`: the index, the questions, and the stems of all the languages;
- `Tools`: `Core`, the search in the code of the image with its window, and the
  panes of the inspector;
- `Snowball`: `Core`, and the translator that makes the stemming classes;
- `Thai`, `Lao`, `Khmer`, `Burmese`, `ChineseJapanese`: `Core`, and the
  dictionary for these languages. `Dictionaries` has all five;
- `Tests`: `Tools`, `Snowball`, `Dictionaries` and the tests;
- `Checks`: `Tests`, and the comparisons with other programs;
- `default`: `Tools`, without a dictionary.

## Search in the code of the image

The menu *Tools* has an entry *Full-Text Search*. It opens a window that finds
classes and methods by the words in their names, comments and sources. The same
search works without the window:

```smalltalk
CodeSearch current search: 'comment:"hash table" OR name:grow'
```

## What it does not cover

- It finds words, not meanings: `car` does not find `automobile`.
- The dictionaries for Chinese and Thai are lists of words. They do not know the
  grammar, and a name that is not in them can be cut in the middle. Japanese is
  searched by its single characters.
  [Languages without spaces](docs/words.md#languages-without-spaces) has the
  measures.
- It does not read PDF or HTML files. You give it the text.
- One image at a time can change an index on disk. Others can search in it
  meanwhile. An index cannot be spread over several machines.

[Choosing a search program](docs/choosing.md) says when SQLite, a search server
or a search by meaning is the better choice.

## Documentation

- [From text to words](docs/words.md): the chain of steps, how to change it, and
  the languages without spaces
- [Stems](docs/stemming.md): the languages, and where the algorithms come from
- [The index](docs/index.md): fields, objects, changes, processes
- [Questions](docs/questions.md): what a person can type, and the same as
  messages
- [The order of the answers](docs/ranking.md): BM25, weights, `explain`
- [Answers](docs/answers.md): pages, excerpts, counts, another order
- [Only the best hits](docs/best-hits.md): when this is faster, and why the
  answers are exact
- [Files](docs/files.md): save an index and open it again
- [The index on disk](docs/disk-index.md): which index to choose, commits and
  merges, several images, limits
- [The files of the index on disk](docs/disk-format.md): the format
- [Search in the code](docs/code-search.md): the window, and the inspector
- [Choosing a search program](docs/choosing.md)
- [Checks](docs/checks.md): the tests, and the comparisons with other programs
- [Changelog](CHANGELOG.md)

## Licence

The code is under the [MIT licence](LICENSE). The stemming classes are
translated from the algorithms of [Snowball](https://snowballstem.org), and
some have a list of common words from
[snowball-stopwords](https://github.com/snowballstem/snowball-stopwords). Both
are under the 3-clause BSD licence. The files, their versions and their licences
are in [data](data/README.md).

The dictionaries are not in this repository. They are those of ICU, and the
optional groups load them from UnicodeSegmentation, which has
[their notices](https://github.com/Gabriel-Darbord/pharo-unicode-segmentation/blob/main/data/icu-79.1/LICENSE.txt).
