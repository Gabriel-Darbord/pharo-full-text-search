# Only the best hits

`bestHits:for:` answers the first hits of a question in an array, the best
first:

```smalltalk
| index |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' 'fonts' ).
(index bestHits: 2 for: 'fonts') collect: [ :hit | hit object ]. "#('fonts' 'old fonts')"
```

They are the first hits of `search:`, with the same scores, in the same order.
Two hits with the same score are in the order in which the index read them.

It does not say how many documents there are in all, because it does not look at
all of them. When you need this number, more pages, counts by a property or
another order, use `search:`. See
[what needs all the documents](answers.md#what-needs-all-the-documents-that-were-found).

When the time limit of the index is over, `bestHits:for:` ends with a
`TextSearchTimeout`. It never answers a list that can be wrong.

## How documents are left out

The documents are cut into ranges of 64. In an index with more than 4,096
ranges, a range is larger.

For each common word, the index knows blocks of the documents that have it. For
a block it keeps pairs of two numbers: how many times the word is in a text, and
how long the text is. It keeps only the pairs that no other pair of the block
beats in both. The best document of the block has one of these pairs.

A question is then answered in this way:

1. The pairs say for each word and each range the highest score that a document
   there can have. This number is the *bound*.
2. The ranges with the highest bounds are read first.
3. When there are as many hits as wanted, the score of the last one is the
   score to beat. A range with a lower bound is not read.
4. Inside a range, the words with low bounds may not be enough together for
   the score to beat. Then a document needs one of the other words. The common
   words are looked up only for the documents that are left.

The names of these ideas are *block-max* indexes and *MaxScore*. The algorithm
WAND goes through the postings of all the words together instead, one document
after the other. Each step of it chooses the next word again. In Pharo a short
loop over a range costs less than these choices, and the ranges can be read in
the order of their bounds.

## Why the answers are exact

A bound must never be lower than a score, not even in the last digit.

- **Rounding.** A bound is made by the same operations as a score, in the same
  order, from numbers that are at least as large. Each operation is monotone:
  with a larger number, its result is never smaller, and rounding keeps this.
  So no margin is added. This is why `TextBM25` divides the rarity by
  `1 + k1 / n`, and does not multiply it by `n / (n + k1)`. In the second form
  `n` is there twice, and the last digit can go down when `n` goes up.
- **Sums.** The scores of the words are added in the order of the question, and
  so are the bounds. What is known of a document is added to the bounds of what
  is not known, in the same order.
- **Equal scores.** Of two equal documents the first one in the index wins. A
  range whose bound is equal to the score to beat is read when it has a document
  before the last hit. It is left out when it comes after it.
- **Changes.** The mean length of the texts, the number of documents with a
  word, the weights and the ranking all change the scores. So no score is kept,
  only the pairs. The bounds are made again for each question. A document that is
  removed keeps its pair until the index is compacted. The bound can then be too
  high, which costs time, but never too low.
- **Another ranking.** A subclass of `TextBM25` can have any formula. It is not
  trusted before it answers true to `isMonotone`. Read the comment of this
  method first.

The [checks](checks.md) compare the answers with those of a search in all the
documents and with those of bm25s. They also do this with bounds that are too
low on purpose, and must then find wrong answers.

## Which questions win

| Question | What is done |
| --- | --- |
| a word, also in several fields | documents are left out |
| words with `AND`, `OR`, `NOT` or a minus | documents are left out |
| a start of a word or a word that is nearly right, with up to 16 words in the index | documents are left out |
| the same with more words | this part is searched in full, as the bounds of many words say little |
| a phrase of several words | this part is searched in full, as nobody knows before how many documents have it, and the scores need this number |
| only words that few documents have | the search is that of `search:`, which is fast enough |
| more than 1,000 hits, or more than one of 20 documents | the search is that of `search:` |
| a ranking that is not monotone | the search is that of `search:` |

A part that is searched in full still saves something: the hits are not put in
order, and the other parts can leave out documents.

The win is large when a few documents are much better than the others. Nothing
can be left out when all of them are about as good. Then the bounds are work for
nothing, and `bestHits:for:` can take longer than `search:`. The texts
`TextSpeed evenTexts` are made for this case.

`TextBestSearch` does the work, and says how:

```smalltalk
| index search |
index := TextIndex of: [ :number | 'fonts ' repeat: number \\ 50 + 1 ].
index addAll: (1 to: 5000).
search := TextBestSearch best: 10 for: (TextQuery word: 'fonts') in: index newSearch.
search path. "#ranges"
search readRangeCount < search rangeCount. "true"
search scorer scoreCount < search scorer allScoreCount. "true"
```

## What it costs

- **Memory.** The blocks of a word are made when a question needs them for the
  first time. This question takes about as long as `search:`. The blocks stay in
  memory, and take much less than the index itself. `TextSpeed reportLeftOut`
  [measures](checks.md#speed) them. Rare words have none.
- **Files.** The blocks are not in the file of an index. So the format has not
  changed, and older files can be opened.
- **Changes.** A new object changes only the last block of each of its words.
  The next question reads this block again.

## Your own questions

A subclass of `TextQuery` needs nothing for this. Its documents are then all
searched, and the best hits are right. It can leave out documents when it
answers a `TextScorer` to `scorerIn:`.
