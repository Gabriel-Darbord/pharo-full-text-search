# Full-text search

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-full-text-search/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-full-text-search/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

Full-text search for Pharo: find objects and documents by the words in their
texts, with the best answers first.

It is written in Pharo only. The index lives in the image, beside your objects,
and there is no server and no library to install. You can add, change and
remove an object at any time, and save the index to a file.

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
- `Tests`: `Tools`, `Snowball` and the tests;
- `Checks`: `Tests`, and the comparisons with other programs;
- `default`: `Tools`.

## Search in the code of the image

The menu *Tools* has an entry *Full-Text Search*. It opens a window that finds
classes and methods by the words in their names, comments and sources. The same
search works without the window:

```smalltalk
CodeSearch current search: 'comment:"hash table" OR name:grow'
```

## What it does not cover

- The whole index is in memory. An index that is larger than the memory needs
  another program.
- It finds words, not meanings: `car` does not find `automobile`.
- It has no dictionary. Chinese, Japanese and Thai, which have no spaces
  between words, are cut into very small or very large pieces.
- It does not read PDF or HTML files. You give it the text.
- It works in one image. Two images cannot change one index file together.

[Choosing a search program](docs/choosing.md) says when SQLite, a search server
or a search by meaning is the better choice.

## Documentation

- [From text to words](docs/words.md): the chain of steps, and how to change it
- [Stems](docs/stemming.md): the languages, and where the algorithms come from
- [The index](docs/index.md): fields, objects, changes, processes
- [Questions](docs/questions.md): what a person can type, and the same as
  messages
- [The order of the answers](docs/ranking.md): BM25, weights, `explain`
- [Answers](docs/answers.md): pages, excerpts, counts, another order
- [Only the best hits](docs/best-hits.md): faster answers for common words, and
  why they are exact
- [Files](docs/files.md): save an index and open it again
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
