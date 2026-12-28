# The index on disk

A `TextDiskIndex` keeps its words in the files of a folder. It has the same
fields, the same questions, the same answers and the same scores as a
[`TextIndex`](index.md), which keeps them in memory.

```smalltalk
| folder newIndex index |
folder := FileSystem memory root / 'notes'.
newIndex := [ (TextDiskIndex keyOf: [ :page | page key ] objectOf: [ :key | nil ])
	field: #text of: [ :page | page value ] language: 'english';
	yourself ].
index := newIndex value.
index openOn: folder.
index
	add: 'fonts' -> 'About old letters';
	add: 'images' -> 'About old pictures';
	commit;
	close.
index := newIndex value.
index openOn: folder.
(index search: 'letter') first key. "'fonts'"
index close.
```

A folder is a file reference or a path. The example has one in memory, so it
leaves nothing on your disk.

## Which index to choose

| | `TextIndex` | `TextDiskIndex` |
| --- | --- | --- |
| Size | the index must fit in memory | the index can be larger than the memory |
| Open | the whole file is read | nearly nothing is read |
| Save a change | `saveTo:` writes the whole index | `commit` writes what is new |
| The image dies | what came after the last `saveTo:` is lost | what came after the last `commit` is lost |
| Several images | each has its own | one writes, and others search |
| Objects | any objects, also weakly | objects with a key: a string, a symbol, an integer, or an array of them |
| A change is found | at once | after `commit` |

Take the index in memory when it fits there and is quick enough to save. It
answers faster, most of all with `bestHits:for:`. See
[the measures](#how-long-it-takes).

## Change it

`add:`, `addAll:`, `remove:`, `removeKey:` and `removeAll` are the messages of
the index in memory. An object whose key is there already takes the place of the
old one. Nobody finds a change before `commit`, and `size` and `includes:` do
not count it either:

```smalltalk
| index |
index := TextDiskIndex of: [ :text | text ].
index openOn: FileSystem memory root / 'notes'.
index addAll: #( 'old fonts' 'new fonts' ).
index size. "0"
index commit.
index size. "2"
index remove: 'old fonts'.
(index search: 'fonts') size. "2"
index commit.
(index search: 'fonts') size. "1"
index close.
```

A commit is complete, or it did not happen. When the image dies in the middle of
it, the next one opens the commit before. `commit` returns when the operating
system says that the disk has the bytes.

`close` does not commit. What came after the last commit is lost.

Each commit writes at least one small file and waits for the disk. So add many
objects, and then commit once.

### Memory for the changes

New objects wait in memory. When they need about as many bytes as
`memoryLimit:` says, they are written to the disk before the commit, and still
nobody finds them. The limit is 32 MB when you do not say another one. A higher
limit makes fewer and larger files at first, so there is less to merge.

### Merges

What is written to the disk at once is a *segment*. A segment never changes.
When an object is removed, only a mark says so. When there are eight segments of
about the same size that follow each other, a process in the background writes
them into a new one, without the objects that were removed. This is a *merge*.
A segment where more than a quarter of the objects are removed is written again
alone.

- Searches and changes go on during a merge. Its process has a low priority.
- A merge never has a whole segment in memory. It needs up to 4 bytes for each
  object for the lengths of the texts, up to 5 more in segments with removed
  objects, and a small cache for each segment.
- When there are more than 40 segments, the next change waits for the merges.
- When a merge fails, for example because the disk is full, the next `commit`
  signals a `TextIndexError`. The commits are right all the same, and the old
  segments are still there.
- For a time, the disk has the old segments and the new one. So keep as much
  space free as the index takes.

`waitForMerges` returns when there is nothing more to merge. `compact` commits
and writes everything into one segment. After it, nothing of a removed object is
on the disk, if no reader has the old files open. You do not need it for right
answers. It makes questions a little faster, and it takes longer the larger the
index is.

`close` stops a merge that is under way. The next writer begins it again.

## Search

Only the pages of the files that a question needs are read. The pages that were
used last stay in memory, in a cache. `cacheSize:` says how many bytes it can
have. It is 16 MB when you do not say another number. Both limits must be set
before the index is opened:

```smalltalk
| index |
index := TextDiskIndex of: [ :text | text ].
index
	cacheSize: 64 * 1024 * 1024;
	memoryLimit: 8 * 1024 * 1024;
	openOn: FileSystem memory root / 'notes'.
index close.
```

A question needs some memory besides the cache:

- `search:` keeps about 9 bytes for each object of the index while it runs, and
  the answer keeps a number and a score for each object that was found;
- one byte for each object stays in memory in the segments with removed objects.

An answer belongs to one commit. It does not change when the index changes, and
its files stay open as long as somebody has it. After `close` it no longer knows
its objects.

## Several images

One index at a time can write in a folder. Another one that sends `openOn:`
gets a `TextIndexLockedError`, in the same image or in another one:

```smalltalk
| folder writer second |
folder := FileSystem memory root / 'notes'.
writer := TextDiskIndex of: [ :text | text ].
writer openOn: folder.
second := TextDiskIndex of: [ :text | text ].
[ second openOn: folder ] on: TextIndexLockedError do: [ :error | error class ]. "TextIndexLockedError"
writer close.
second openOn: folder.
second close.
```

The operating system keeps this lock. When the image of the writer dies, the
lock is free at once, and nobody has to delete a file.

Send `close` when you no longer need an index. When you forget it and nothing in
the image has the index any more, the garbage collector frees the lock. An
`openOn:` that finds the folder locked first collects the garbage of its own
image and tries again. It cannot do this for another image: there, the lock stays
until that image collects its garbage or ends. What came after the last commit
is lost, as with `close`.

When `writer.lock` cannot be opened for another reason, for example because it
is read-only, a plain `TextIndexError` names the file.

Any number of others can search with `openToReadOn:`. A reader keeps the commit
that it opened, also when the writer commits and merges. `refresh` goes to the
last commit, and tells whether it is a new one:

```smalltalk
| folder writer reader |
folder := FileSystem memory root / 'notes'.
writer := TextDiskIndex of: [ :text | text ].
writer openOn: folder; add: 'old fonts'; commit.
reader := TextDiskIndex of: [ :text | text ].
reader openToReadOn: folder.
writer add: 'new fonts'; commit.
reader size. "1"
reader refresh. "true"
reader size. "2"
reader close.
writer close.
```

On Windows, a file that a reader has open cannot be deleted. The writer deletes
it after a later commit, or when it opens the index again.

## From an index in memory

`asDiskIndexOn:` makes an index on disk from one in memory. No text is read
again, and the index in memory stays as it is:

```smalltalk
| memory index |
memory := TextIndex of: [ :text | text ].
memory addAll: #( 'old fonts' 'new fonts' ).
index := memory asDiskIndexOn: FileSystem memory root / 'notes'.
(index search: 'new') first object. "'new fonts'"
index close.
```

`importFile:` does the same with a [file](files.md) that `saveTo:` wrote:

```smalltalk
| file index |
file := FileSystem memory root / 'notes.index'.
(TextIndex of: [ :text | text ]) add: 'old fonts'; saveTo: file.
index := TextDiskIndex of: [ :text | text ].
index openOn: FileSystem memory root / 'notes'.
index importFile: file.
index size. "1"
index close.
```

The fields must be the same. The old file is read as a whole, so it must fit in
memory once.

## When something goes wrong

- Each page of 4,096 bytes has a checksum. A search that meets a damaged page
  signals a `TextIndexFileError` with the name of the file and the place, and
  gives no answer. `verify` reads all the files of the commit.
- When the file of the last commit is damaged, the index cannot be opened. It
  does not go back to an older commit without a word. Make the index again from
  your objects.
- A folder without a commit, but with segments, is an error too.
- The checksums find accidents, not attacks. No code is run from a file.
- A file from a newer version of the format is refused.

## Limits

- The files have the words and their places, but not the texts. Keep the folder
  as private as the texts.
- The folder must be on a disk of the same computer. On a network, the lock and
  the rename of a file can work in another way.
- An open index does not live on in a saved image. After the image starts
  again, open it again.
- The names and the analyzers of the fields are compared when the index is
  opened, as with a [file](files.md). For a language without spaces, the
  dictionary is compared too, and the error names it. The weights and the ranking are not in the
  folder.
- `openOn:` deletes the files of the index that no commit needs. It leaves all
  other files alone.
- To copy an index, close the writer first. Then copy the whole folder.

## How long it takes

`TextSpeed randomTexts reportDisk` measures both indexes with the same 100,000
random texts of up to 200 words. These are the medians of one run on Windows,
with Pharo 14 and the limits that a new index has. Your numbers will be others,
so [measure](checks.md#speed) on your machine.

| | In memory | On disk |
| --- | --- | --- |
| Open | 422 ms | 2 ms |
| Open with 10,000 texts | | 1 ms |
| Add 1,000 texts | 107 ms | 112 ms |
| `saveTo:` or `commit` after it | 973 ms | 108 ms |
| `saveTo:` or `commit` after one more text | 993 ms | 16 ms |
| Memory besides the texts | 48 MB | 10 MB |
| Files | 24 MB | 27 MB |
| Two words, `search:limit:` | 10.5 ms | 10.0 ms |
| Two words, `bestHits:for:` | 1.6 ms | 2.2 ms |
| One to three common words, `search:limit:` | 12 ms | 12 ms |
| One to three common words, `bestHits:for:` | 3.0 ms | 10 ms |
| A phrase, `search:limit:` | 5.4 ms | 6.0 ms |
| The start of a word, `search:limit:` | 4.4 ms | 4.4 ms |
| A word that is nearly right, `search:limit:` | 33 ms | 48 ms |

The operating system had the files in its memory. The first questions after a
start of the computer also wait for the disk.

To open an index, the commit and one page of each segment are read. So the time
depends on the number of segments, which the merges keep small, and not on the
number of objects. The first question or change then reads one bit for each
object in the segments with removed objects.

### Larger than the memory

[`checks/disk.py large`](checks.md#the-index-on-disk) builds an index under a
limit of the virtual machine, and then searches in it. One run on Windows, with
Pharo 14:

| | |
| --- | --- |
| Texts | 268,000 random texts of 1,002 words, with 50,000 words that are in several texts, and one word for each text that no other has |
| Size on the disk | 640 MB |
| Limit for the objects of the image | 128 MB. The image without the index takes 76 MB of them |
| `cacheSize:` and `memoryLimit:` | 8 MB each |
| Highest memory of the objects | 128 MB. The virtual machine reached the limit 119 times, collected the garbage, and went on |
| Highest memory of the process | 153 MB |
| Time to build, with a commit for each 2,000 texts and the merges | 9 minutes |

[The files of the index on disk](disk-format.md) says what is in each file.
