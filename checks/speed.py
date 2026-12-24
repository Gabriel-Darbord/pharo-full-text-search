"""Measure Tantivy with the texts and the questions of the class TextSpeed.

    python checks/speed.py methods random

Tantivy cuts the texts into words itself, as FullTextSearch does. It uses one
thread, and keeps its index in memory. The program prints the time to build the
index, the size of the index in a directory, and the time of the questions.
"""

import json
import pathlib
import sys
import tempfile
import time

import tantivy

import results


def new_index(directory=None):
    builder = tantivy.SchemaBuilder()
    builder.add_unsigned_field("number", stored=True)
    builder.add_text_field("text", tokenizer_name="default")
    return tantivy.Index(builder.build(), path=directory)


def build(index, texts):
    writer = index.writer(heap_size=1_000_000_000, num_threads=1)
    for number, text in enumerate(texts):
        writer.add_document(tantivy.Document(number=number, text=text))
    writer.commit()
    writer.wait_merging_threads()
    index.reload()


def measure(name):
    lines = (results.RESULTS / f"{name}-raw.jsonl").read_text(encoding="utf-8")
    texts, questions = map(json.loads, lines.splitlines())
    index = new_index()
    start = time.perf_counter()
    build(index, texts)
    building = time.perf_counter() - start
    searcher = index.searcher()
    start = time.perf_counter()
    hits = 0
    for question in questions:
        hits += searcher.search(index.parse_query(question, ["text"]), 10).count
    asking = time.perf_counter() - start
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as directory:
        on_disk = new_index(directory)
        build(on_disk, texts)
        size = sum(file.stat().st_size for file in pathlib.Path(directory).iterdir())
        del on_disk
    print(
        f"{name}: {len(texts)} texts of {sum(map(len, texts))} characters, "
        f"built in {building:.1f} s, {size / 1e6:.1f} MB on disk, "
        f"{asking / len(questions) * 1000:.3f} ms for a question, {hits} hits"
    )


if __name__ == "__main__":
    if not sys.argv[1:]:
        sys.exit(__doc__)
    for argument in sys.argv[1:]:
        measure(argument)
