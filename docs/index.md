# The index

A `TextIndex` holds objects. It reads the texts of an object with blocks, and
keeps the words and their places. It does not keep the texts. All of it is in
memory. [The index on disk](disk-index.md) has the same messages, and its words
are in files.

## Fields

```smalltalk
| index |
index := TextIndex new
	field: #title of: [ :page | page key ] weight: 3 language: 'english';
	field: #text of: [ :page | page value ] language: 'english';
	yourself.
index add: 'Fonts' -> 'About old letters'.
index size. "1"
```

- The block answers a string, or nil when the object has no such text.
- `weight:` says how much a word in this field counts. It is 1 when you do not
  give it. See [The order of the answers](ranking.md).
- `language:` or `analyzer:` says how the text becomes words. See
  [From text to words](words.md).

All the fields must be there before the first object. When there is only one
text, `TextIndex of:` is shorter:

```smalltalk
| index |
index := TextIndex of: [ :string | string ].
index addAll: #( 'old fonts' 'new fonts' ).
(index search: 'old') first object. "'old fonts'"
```

## Add, change and remove

- `add:` reads an object. Send it again after the object has changed: the old
  words are forgotten.
- `remove:` forgets an object. It is an error when the object is not there, and
  `remove:ifAbsent:` takes a block for this.
- `removeKey:` forgets an object by its key.

```smalltalk
| index page |
index := TextIndex of: [ :each | each value ].
page := 'Fonts' -> 'old'.
index add: page.
index remove: page.
page value: 'new'.
index add: page.
(index search: 'old') size -> (index search: 'new') size. "0->1"
```

This example removes the page first, because an association that has another
value is no longer equal to the old one. Use `TextIndex identity` or a key when
your objects change in this way.

`addAll:` reads many objects, and is quicker than `add:` for each one. It reads
some objects, then writes them into the index together. The index is the same in
the end: the same words, positions and order. There are two differences on the
way:

- Another process finds the new objects a group at a time, a little later than
  with `add:`. It never finds a part of an object.
- When an object cannot be read, the error comes as with `add:`, and the objects
  before it are in the index. They are there when the error has been handled.

```smalltalk
| index |
index := TextIndex of: [ :number | (10 / (number - 3)) printString ].
[ index addAll: (1 to: 5) ] on: ZeroDivide do: [ :error | error return ].
index size. "2"
```

The memory of removed objects is given back from time to time. `compact` does
it at once.

## How the objects are held

| Message | Two equal objects are | The index keeps |
| --- | --- | --- |
| `TextIndex new` | one document | the objects |
| `TextIndex identity` | two documents | the objects |
| `TextIndex weak` | two documents | nothing: the garbage collector can take the objects |
| `TextIndex keyOf: … objectOf: …` | one document, when they have the same key | the keys |

With keys, the index asks for the object only when you want it. This is the
choice for files, for records of a database, and for an index that you
[save](files.md):

```smalltalk
| folder index |
folder := FileSystem memory root / 'notes'.
folder ensureCreateDirectory.
(folder / 'fonts.txt') writeStreamDo: [ :stream | stream nextPutAll: 'About old letters' ].
index := TextIndex
	keyOf: [ :file | file basename ]
	objectOf: [ :name | folder / name ].
index field: #text of: [ :file | file contents ] language: 'english'.
index addAll: folder files.
(index search: 'letter') first key. "'fonts.txt'"
(index search: 'letter') first object contents size. "17"
```

## Several processes

One process can search while another one adds. A search and the change of the
index wait for each other, but the texts are read and cut into words outside of
this wait. So a long text does not stop the searches.

An answer does not change when the index changes later.
