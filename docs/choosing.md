# Choosing a search program

This project fits when the objects are in the image, or when an application in
Pharo needs a search without another program. In other cases, something else is
better. The project has two indexes, one in memory and one on disk:
[which index to choose](disk-index.md#which-index-to-choose).

## SQLite with FTS5

[FTS5](https://www.sqlite.org/fts5.html) is the full-text search of SQLite. It
is the better choice when:

- the texts are already in an SQLite database. The index then changes in the
  same transaction as the data;
- several programs, in several languages, read the same index;
- you need the speed of a library in C for a large index.

What this project has and FTS5 does not: words that are nearly right, stems for
many languages, an explanation of each score, and an index of objects that are
not in a database. From Pharo, FTS5 needs a binding such as
[Pharo-SQLite3](https://github.com/pharo-rdbms/Pharo-SQLite3), and an SQLite
library that was built with FTS5.

## A search server

[Elasticsearch](https://www.elastic.co/elasticsearch),
[OpenSearch](https://opensearch.org), [Solr](https://solr.apache.org) and
[Meilisearch](https://www.meilisearch.com) are servers. They are the better
choice when:

- there are millions of documents, or the texts need more than one machine;
- many people search at the same time. An image uses one processor core, and an
  index here answers one question at a time;
- several applications use the same index;
- you need what they have on top of the search, such as dictionaries for Chinese
  and Japanese, or places on a map.

They must be installed, updated and protected. The documents must be sent to
them and kept up to date there. From Pharo, a client speaks to them, such as
[elasticsearch-smalltalk](https://github.com/newapplesho/elasticsearch-smalltalk)
or [Meilisearch.st](https://github.com/mumez/Meilisearch.st).

[Tantivy](https://github.com/quickwit-oss/tantivy) and
[Lucene](https://lucene.apache.org) are libraries of the same kind, in Rust and
Java. They answer a question many times faster than this project.
`TextSpeed` and `checks/speed.py` [measure both](checks.md) on your machine.

## A search by meaning

A search by meaning turns each text into a list of numbers with a language
model. Texts with a near meaning have near numbers. It is the better choice when
the person who asks does not know the words of the texts: *my car makes noise*
can find a page about engines.

It needs a model, and more time for each text. It is weaker for names, numbers
and exact words, and it cannot show which word was found.

The two are often used together: each one gives a list, and the lists are
joined. This project does only the search by words.

## No index at all

For a few hundred short texts, `includesSubstring:` in a loop is enough. It
needs no memory, and nothing has to be kept up to date.
