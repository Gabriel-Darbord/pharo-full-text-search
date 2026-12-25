# Search in the code of the image

`CodeSearch` finds classes and methods by the words in their names, comments and
sources.

## The window

Open it from the menu *Tools*, *Full-Text Search*, or with

```smalltalk
CodeSearchPresenter open
```

Type a question. The list shows the best answers, and the code of the selected
one is below, with the words in bold. A double click opens the browser.

The list has the best 200 answers. The window also says how many there are in
all.

The first time, the image reads all its code in the background. The window
shows how much is done, and answers from what is read so far.

## In a program

```smalltalk
| search |
search := CodeSearch onPackages: #( 'Collections-Unordered' ).
search readAll.
(search search: 'class:bag name:occurrences') first object. "Bag>>occurrencesOf:"
```

When a program needs only the first ten hits of a common word,
`bestHits: 10 for: 'collection'` is faster. For most questions with several
words, it takes about as long as `search:`. The window does not use it, because
it saves no time for 200 hits, and the number of answers would be lost. See
[Only the best hits](best-hits.md).

`CodeSearch current` is the search over the whole image. `CodeSearch reset`
forgets it and gives back its memory. It is saved with the image.

The questions are [the usual ones](questions.md), but a wrong question is read
as plain words. The fields are:

| Field | Text | Weight |
| --- | --- | --- |
| `name` | the name of the class, or the selector | 3 |
| `class` | the name of the class | 1.5 |
| `comment` | the comment of the class | 1 |
| `source` | the source of the method, or the definition of the class | 1 |
| `package` | the name of the package | 0.5 |

Names are cut into words, so `reading streams` finds `readStreamDo:`. A name in
a question is a phrase: `readStreamDo:` finds the words *read*, *stream* and
*do* one after the other.

## When the code changes

The search listens to the changes of the system. It only notes what has changed,
so a change costs almost nothing. It reads the changed code before the next
question.

## The inspector

An index in the inspector has two more tabs. *Search* asks it a question.
*Words* shows its words, with the number of objects that have each word. A hit
has the tabs *Text* and *Score*.
