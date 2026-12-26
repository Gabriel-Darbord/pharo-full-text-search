# The files of the index on disk

This page describes version 1 of the files that a
[`TextDiskIndex`](disk-index.md) writes in its folder. You do not need it to
use the index.

| File | What it has |
| --- | --- |
| `commit-40` | which segments make the index. The commit with the highest number counts |
| `commit-41.new` | a commit that is not complete. Nobody reads it |
| `segment-12.index` | the lengths of the texts, the words, and the keys of the segment 12 |
| `segment-12.postings` | in which documents each word is, and at which places |
| `segment-12-38.removed` | which documents of the segment 12 are removed. The commit 38 wrote it |
| `writer.lock` | nothing. The writer has it open and locked |

No file of a commit changes after it is complete. A new state is made of new
files, and a new file never takes the name of one that the last commit needs.

## A commit

1. The new segments and the new `.removed` files are written, and the writer
   waits until the disk has them.
2. The commit is written as `commit-41.new`, and the writer waits again.
3. The file is renamed to `commit-41`. From here on, the commit counts.
4. The files that no commit and no answer needs are deleted.

When the image dies before the third step, the files that nobody needs are
deleted by the next writer. A merge ends in the same way: with a commit that has
the same documents in other segments.

A reader takes the highest commit and opens its files. When one of them is gone
because a newer commit came, the reader begins again.

## Numbers and strings

- A *number* takes one byte for each 7 bits, the low ones first. The highest bit
  of a byte says that another byte follows.
- A number *of a size* has always that many bytes, the low one first.
- A *string* is a number, twice its size, and then one byte for each character.
  When it has a character over 255, 1 is added to the number, and each character
  is written as a number.
- A *key* starts with a byte: 0 for a string, 1 for a symbol, 2 for an integer
  that is not negative, 3 for a negative one, and 4 for an array. The string
  follows, or the number without its sign, or the size of the array and its
  keys.

A document has a number in its segment, from 1. All other places are counted
from 0.

## The commit file

| Bytes | |
| --- | --- |
| 8 | `89 46 54 43 0D 0A 1A 0A` |
| 1 | the version, 1 |
| number | the number of the commit, as in its name |
| number | the highest number that a segment got |
| number | how many fields there are. For each, two strings: its name, and the signature of its analyzer |
| number | how many segments there are. For each, the numbers below |
| 4 | the CRC-32 of all the bytes before, the low byte first |

The numbers of a segment are:

1. its number in the names of the files;
2. how many documents it has, with the removed ones;
3. the page of the index file where the root is;
4. the id of the index file, and how many pages it has;
5. the id of the postings file, and how many pages it has;
6. how many documents are not removed;
7. the number and the id of the `.removed` file, or 0 and 0;
8. for each field, how many words the texts have that are not removed.

The segments are in the order in which their documents were added. Two hits with
the same score have this order.

## Pages

The three files of a segment are made of pages of 4,096 bytes. A page has 4,092
bytes for its content, then 4 bytes with a checksum, the low byte first. A place
in a file counts only the bytes of the content.

The checksum has 28 bits. It starts with the id of the file and the number of
the page, from 0:

```
sum := ((id bitXor: page) * 1664525 + 1) \\ (2 ** 28)
for each byte of the content: sum := (sum + byte) * 1664525 \\ (2 ** 28)
```

The id is a random number of 28 bits that the commit knows too. So a page that
is whole, but belongs to another place or to an older file, is found. A change
of a single byte is always found. Another change stays hidden in one of about
268 million cases.

Each file begins with 8 bytes, `89 46 54 50 0D 0A 1A 0A`, the version, and the
kind of the file: 1 for the index, 2 for the postings, 3 for the removed
documents. "Starts a page" below means that the page before is filled with
zeros.

## The index file

For each field:

- **The lengths** start a page: how many words the text of each document has,
  each in 1, 2 or 4 bytes. All have the size that the longest one needs.
- **The words** are a tree of pages, in the order of their bytes in UTF-8. The
  leaves come first and follow each other. Each level above has the first word
  of every page of the level below, up to one page alone.

A page of the tree has the number of its entries in 2 bytes, the place of each
entry in the page in 2 bytes each, and the entries. An entry has:

1. a number: 4 times how many bytes of the word are here, plus 2 when the word
   is longer than 1,000 bytes, plus 1 when it is not ASCII;
2. these bytes, at most 1,000;
3. for a longer word, the place in the postings file where its size and all its
   bytes are;
4. in a level above, the number of the page below. In a leaf, how many documents
   have the word, the place of the documents in the postings file, how many
   bytes after it the positions are, and, for a word with 128 documents or more,
   how many bytes after these the table of its blocks is.

After the fields:

- **The keys** start a page, in the order of the documents: for each, how many
  bytes it has, and the bytes.
- **The places of the keys** start a page: the place of every 16th key, from the
  first one, in 6 bytes each.
- **The hashes** start a page: for each document, the hash of its key and its
  number, 4 bytes each, in the order of the hashes. An entry is never cut by the
  end of a page. The hash is the checksum above, without its start, over the
  bytes of the key. A symbol counts as a string.
- **The root** starts the last page: how many fields there are; for each field,
  the first page and the size of the lengths, the first page of the leaves, how
  many leaves there are, the top page of the tree, and how many levels it has;
  then the first page of the places of the keys, and the first page of the
  hashes. All are numbers.

## The postings file

For each field and each word of it:

- **The documents**: for each, twice the difference to the number of the
  document before. When the word is there more than once, 1 is added, and the
  count follows. When a page has fewer than 10 bytes left, the next document is
  in the next page.
- **The positions** of the word in each document, as differences.
- **The blocks**, when 128 documents or more have the word. A block has 128 of
  them, and the last block has the rest. For each block come four numbers: its
  last document, where its documents start, where its positions start, and how
  many pairs follow. The first three are differences to the block before. A pair
  is a count and a length, as
  [Only the best hits](best-hits.md#how-documents-are-left-out) explains.

## The file of the removed documents

After the start of the file there is one bit for each document of the segment,
the low bit of a byte first. It is 1 when the document is removed.
