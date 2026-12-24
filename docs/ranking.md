# The order of the answers

The best answers come first. How good an answer is, is a number: its score.

## The formula

The score is that of BM25, which most search programs use. Three ideas are in
it:

- a word that few documents have says more than one that is everywhere;
- a document that has the word often is better, but each further time counts
  less;
- in a short text, a word counts more than in a long one.

The class comment of `TextBM25` has the formula. It is the same as in Lucene and
Tantivy. With one field, the scores are also the same as those of the Python
library bm25s with the method `lucene`. A [check](checks.md) compares them.

The score of a question is the sum of the scores of its words. A word that has a
`*` or a `~` counts as one word, whatever number of words it finds.

A score has no unit. Compare it only with the other scores of the same question.

To find only the best hits, not all the documents need a score. See
[Only the best hits](best-hits.md).

## Weights

A word in a title often says more than a word in a long text:

```smalltalk
| index |
index := TextIndex new
	field: #title of: [ :page | page key ] weight: 3;
	field: #text of: [ :page | page value ];
	yourself.
index add: 'Paper' -> 'fonts on paper'; add: 'Fonts' -> 'letters on paper'.
(index search: 'fonts') first object key. "'Fonts'"
```

The weight can change at any time, and the next question uses it:

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
(index fieldNamed: #text) weight: 2
```

When a word is in several fields, its numbers are added before the formula looks
at them. This way is called BM25F. A word that is in the title and in the text
is so still one word, and not two good signs.

## Two parameters

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index ranking: (TextBM25 k1: 0.9 b: 0.4)
```

- `k1` says how much it helps when a word comes again. With 0, once is as good
  as many times. It is 1.2 in a new index.
- `b` says how much the length of the text matters, from 0 to 1. It is 0.75 in
  a new index.

## Why is this hit here?

`explain` shows how the score came to be:

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'fonts and more fonts' 'letters' ).
(index search: 'fonts old') first explain
```

prints

```
0.700 the sum for fonts OR old
  0.227 for fonts
    0.470 as 2 of 3 objects have it
    1.120 as the field text, of weight 1, has it 1 times in 2 words, where the mean is 2.3 words
  0.474 for old
    0.981 as 1 of 3 objects have it
    1.120 as the field text, of weight 1, has it 1 times in 2 words, where the mean is 2.3 words
```

The number for a field is how many times the word is there, multiplied by the
weight, and divided by a factor for the length of the text. An explanation has
`value`, `text` and `parts`, for a program that shows it in another way. It
uses what the index knows now, which can be more than when the answer was made.
