# Stems

A stem is what is left of a word without its ending. With stems, a question
about *connection* also finds *connected*. A stem does not have to be a real
word.

```smalltalk
((SnowballStemmer forLanguage: 'english') stem: 'connections'). "'connect'"
((SnowballStemmer forLanguage: 'french') stem: 'continuellement'). "'continuel'"
((SnowballStemmer forLanguage: 'de') stem: 'häuser'). "'haus'"
SnowballStemmer snowballVersion. "'3.2.1'"
```

A language has its name in English, or its ISO 639 code. The names are in
`SnowballStemmer languageNames`. The stemmer wants small letters. An index makes
them itself.

## The algorithms

The algorithms are those of [Snowball](https://snowballstem.org) 3.2.1. That
version has 39 of them. Some languages have two: `dutch` and `dutch_porter`,
and `english`, `porter` and `lovins`. `earlymodernenglish` is for English texts
from about 1500 to 1700.

Snowball has its own small programming language. Its programs are in
`data/snowball`, without any change. `SnowballTranslator` translates a program
to Pharo methods, and `SnowballInstaller` makes a class for each one:

```smalltalk
(SnowballInstaller on: 'data' asFileReference) install
```

The classes are in the package `FullTextSearch-Stemmers`. Do not change them by
hand. A test translates all the programs again and compares the methods.

To move to a new version of Snowball, replace the files in `data/snowball`,
write the new version in `data/README.md` and in
`SnowballStemmer class>>snowballVersion`, run the installer, and export the
package. The group `Snowball` of the baseline has the translator. An image that
only searches does not need it.

## Common words

`TextAnalyzer language:` leaves out the words that say little about a text. The
lists come from the project
[snowball-stopwords](https://github.com/snowballstem/snowball-stopwords). Some
languages have no list there, for example Greek, Polish and Turkish. Then no
word is left out.

```smalltalk
(SnowballStemmer classForLanguage: 'polish') stopWords isEmpty. "true"
```

You can give your own list:

```smalltalk
TextStopWordStep words: #( 'todo' 'fixme' )
```

## How the stems are checked

The Snowball project publishes a list of words with their stems for each
algorithm. A [check](checks.md) compares every word of every list.

Two points about these lists:

- **Azerbaijani** has a list, but no algorithm in Snowball 3.2.1. So this
  project has no stems for it.
- **Persian** has a newer list, which was made for a change that came after
  version 3.2.1. With that list, some words differ, and the same words differ
  with the stemmer that Snowball itself published as 3.2.1. The check uses the
  last list before the change.
