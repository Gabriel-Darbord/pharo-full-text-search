# Answers

`search:` answers a `TextAnswer`. It is a collection of hits, the best first.

```smalltalk
| index answer |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' 'fonts' ).
answer := index search: 'fonts' limit: 2.
answer size. "2"
answer total. "3"
answer first object. "'fonts'"
```

`total` says how many documents were found, also those after the limit. Two
hits with the same score are in the order in which the index read them.

An answer keeps what was found at the time of the question. It does not change
when the index changes.

## Pages

```smalltalk
| index answer |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' 'fonts' ).
answer := index search: 'fonts'.
(answer page: 2 size: 2) collect: [ :hit | hit object ]. "#('new fonts')"
```

A page after the last one is empty.

## A hit

- `object` is the object that was found. In an index with keys, it is nil when
  the object of the key is gone.
- `key` is what the index keeps for the object.
- `score` and `explain` are about [the order](ranking.md).
- `places` answers each place where the question is found, with the name of the
  field and the first and last character.
- `excerpt` answers a short piece of the text around these places.

The index does not keep the texts, so `places` and `excerpt` read the text of
the object again. When the places take longer than the time limit of the
index, both end with a `TextSearchTimeout`, as
[a search does](questions.md#questions-of-strangers).

```smalltalk
| index hit place |
index := TextIndex of: [ :text | text ].
index add: 'Letters & fonts, old and new.'.
hit := (index search: 'font* new') first.
place := hit places first.
place string. "'fonts'"
place start -> place stop. "11->15"
(hit excerpt markedFrom: '[' to: ']'). "'Letters & [fonts], old and [new].'"
```

`excerptOfSize:` takes a number of characters, and `excerptOf:ofSize:` also the
name of a field. `asText` of an excerpt has the words in bold, for a window.

For a web page, replace the special characters of each piece:

```smalltalk
| index excerpt |
index := TextIndex of: [ :text | text ].
index add: 'Letters & fonts'.
excerpt := (index search: 'fonts') first excerpt.
String streamContents: [ :stream |
	excerpt do: [ :piece :isFound |
		isFound ifTrue: [ stream << '<b>' ].
		stream << ((piece copyReplaceAll: '&' with: '&amp;') copyReplaceAll: '<' with: '&lt;').
		isFound ifTrue: [ stream << '</b>' ] ] ]. "'Letters &amp; <b>fonts</b>'"
```

## Counts, a part, another order

These messages look at all the documents that were found, not only at the first
page:

```smalltalk
| index answer |
index := TextIndex of: [ :text | text ].
index addAll: #( 'old fonts' 'new fonts' 'fonts' ).
answer := index search: 'fonts'.
(answer countsBy: [ :text | text size ]). "{9->2. 5->1}"
((answer sortedBy: [ :text | text ]) collect: [ :hit | hit object ]). "#('fonts' 'new fonts' 'old fonts')"
((answer where: [ :text | text beginsWith: 'new' ]) collect: [ :hit | hit object ]). "#('new fonts')"
```

- `countsBy:` counts the objects for each value of a property. Search programs
  call these counts *facets*.
- `sortedBy:` takes a block or a sort function, such as
  `[ :each | each size ] descending`.
- `where:` keeps the objects for which a block answers true.

They ask the index for each object. This takes time when an object is a file or
a record that must be read.

## What needs all the documents that were found

| Message | What it needs |
| --- | --- |
| `total`, `page:size:`, `at:` for any rank | all of them, with their scores |
| `countsBy:`, `where:`, `sortedBy:` | all of them, with their objects |
| `do:`, `first`, `size`, `isEmpty` after `search:limit:` | the first ones only |
| `excerpt`, `places`, `explain` of a hit | the hit only |

`search:` makes all of these possible, so it gives a score to each document that
it finds. When you need only the first few hits, [`bestHits:for:`](best-hits.md)
answers the same ones. It can take much less time when the question has a common
word. [Which questions win](best-hits.md#which-questions-win) says when.
