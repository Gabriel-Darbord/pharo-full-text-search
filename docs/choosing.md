# Choosing a search program

This project fits when the objects are in the image, or when an application in
Pharo needs a search without another program. In other cases, something else is
better.

## SQLite with FTS5

[FTS5](https://www.sqlite.org/fts5.html) is the full-text search of SQLite. It
is the better choice when:

- the texts are already in an SQLite database. The index then changes in the
  same transaction as the data;
- the index is larger than the memory;
- several programs, in several languages, read the same index;
- a crash must not lose the last change. Here, only `saveTo:` writes to the
  disk.

What this project has and FTS5 does not: words that are nearly right, stems for
many languages, an explanation of each score, and an index of objects that are
not in a database. From Pharo, FTS5 needs a binding to the SQLite library, and
a library that was built with FTS5.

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
them and kept up to date there.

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
