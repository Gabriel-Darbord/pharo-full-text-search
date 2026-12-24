"""Measure Tantivy with the texts and the questions of the class TextSpeed.

    python checks/speed.py even methods random

Tantivy cuts the texts into words itself, as FullTextSearch does. It uses one
thread, and keeps its index in memory. The program prints the time to build the
index and the size of the index in a directory. Then it prints the time of each
group of questions, once with the number of all the hits, and once for only the
best ten, where Tantivy can leave out documents.
"""

import json
import math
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


def part(share, times):
    """Answer the time that this share of the times does not go over."""
    return sorted(times)[math.ceil(share * len(times)) - 1]


def measure_questions(index, group, questions, with_total):
    searcher = index.searcher()
    times = []
    hits = 0
    for question in questions:
        start = time.perf_counter()
        query = index.parse_query(question, ["text"])
        found = searcher.search(query, 10, count=with_total)
        times.append((time.perf_counter() - start) * 1000)
        hits += found.count if with_total else 0
    print(
        f"{group}, {'with the total' if with_total else 'best 10'}: "
        f"median {part(0.5, times):.3f} ms, 95 of 100 under {part(0.95, times):.3f} ms"
        + (f", {hits} hits" if with_total else "")
    )


def measure(name):
    lines = (results.RESULTS / f"{name}-raw.jsonl").read_text(encoding="utf-8")
    texts, groups = map(json.loads, lines.splitlines())
    index = new_index()
    start = time.perf_counter()
    build(index, texts)
    building = time.perf_counter() - start
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as directory:
        on_disk = new_index(directory)
        build(on_disk, texts)
        size = sum(file.stat().st_size for file in pathlib.Path(directory).iterdir())
        del on_disk
    print(f"{name}: {len(texts)} texts of {sum(map(len, texts))} characters")
    print(f"build: {building * 1000:.0f} ms")
    print(f"file: {size} bytes")
    for group, questions in groups:
        for with_total in (True, False):
            measure_questions(index, group, questions, with_total)


if __name__ == "__main__":
    if not sys.argv[1:]:
        sys.exit(__doc__)
    for argument in sys.argv[1:]:
        measure(argument)
