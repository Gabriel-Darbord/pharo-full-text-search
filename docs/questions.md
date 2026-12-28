# Questions

`search:` takes a text that a person types, or a `TextQuery` that a program
makes.

## What a person can type

| Question | Finds |
| --- | --- |
| `old font` | documents with one of the words. Those with both come first in most cases |
| `"old font"` | the words one after the other |
| `font*` | words that start with *font* |
| `"old fon"*` | a phrase whose last word starts with *fon* |
| `font~` | words that are nearly *font* |
| `font~1`, `font~2` | at most one or two letters are wrong |
| `title:font` | the word in one field. A phrase or brackets can follow too |
| `old AND font` | both |
| `old OR font` | one or both |
| `NOT font`, `-font` | documents without the word |
| `(old OR new) AND font` | brackets work as in arithmetic |

`AND`, `OR` and `NOT` have capital letters. In small letters they are words.

Words side by side belong together first. Then comes `NOT`, then `AND`, then
`OR`. `asString` of a question shows how it was read:

```smalltalk
(TextQuery parse: 'old font AND big -letter OR image') asString. "'(old OR font) AND (big AND NOT letter) OR image'"
```

A wrong letter is a letter that is missing, that is too much, that is another
one, or two neighbours that changed places. Without a number, a word of one or
two letters must be right, a word of three to five letters can have one wrong
letter, and a longer word can have two. A word that is nearly right counts less
than the right word.

In a language without spaces, a person types several words as one. The field cuts
them as its text is cut, and searches each word:

```smalltalk
| index |
index := TextIndex new
	field: #text of: [ :text | text ] language: 'chinese';
	yourself.
index addAll: #( '北京大学是一所中国的大学' '我在上海学习中文' ).
(index search: '中国大学') size. "1"
(index search: '"中国大学"') size. "0"
```

Quotes, `*`, `-` and the name of a field work too. `~` looks at single words, so
it helps little there. [From text to words](words.md#languages-without-spaces)
says which languages these are, and what to load.

## The same as messages

```smalltalk
| query |
query := ((TextQuery word: 'font') | (TextQuery prefix: 'typo')) & (TextQuery word: 'draft') not.
query asString. "'(font OR typo*) AND NOT draft'"
((TextQuery word: 'font') inField: #title) asString. "'title:font'"
(TextQuery fuzzy: 'lettre' distance: 1) asString. "'lettre~1'"
```

`TextQuery any:` and `TextQuery all:` take a collection of questions.
`TextQuery wordsIn:` takes a text without spaces, and each field cuts it.

## Settings

The parser of an index can be changed:

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index parser
	requireAll;
	beLenient;
	readUnknownFieldsAsWords.
index addAll: #( 'old font' 'old letters' ).
(index search: 'old font') size. "1"
(index search: '(old font') size. "1"
```

- `requireAll`: words side by side must all be there. `requireAny` is how a new
  index works.
- `beLenient`: a wrong question is read as plain words. `beStrict` is how a new
  index works.
- `readUnknownFieldsAsWords`: `http:` or `at:` in a question is a word when no
  field has that name.

## Wrong questions

A strict parser signals a `TextQueryError`, which knows the place:

```smalltalk
[ TextQuery parse: 'old AND (font' ] on: TextQueryError do: [ :error | error place ]. "9"
```

This is the place of the bracket that is still open.

## Questions of strangers

A question on a web page can come from anyone, so its cost has limits:

- the parser refuses a question that is too long, has too many words, or has
  too many brackets inside each other. `maximumSize:`, `maximumWords:` and
  `maximumDepth:` change these limits.
- a search that takes too long ends with a `TextSearchTimeout`. `timeLimit:` of
  the index changes how long this is, and nil removes the limit.
- the same limit holds for `places` and `excerpt` of a hit, each time they look
  for the places. So a page that shows excerpts must expect a
  `TextSearchTimeout` there too. Reading the text of the object is not part of
  this time, as it does not depend on the question.

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index timeLimit: 2 seconds.
index parser maximumWords: 20.
[ index search: (String new: 1000000 withAll: $a) ] on: TextQueryError do: [ :error | error class ]. "TextQueryError"
```

A lenient parser never refuses a question. It uses the first part of one that is
too long.
