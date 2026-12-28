"""Download what the checks read into checks/downloads.

    python checks/download.py snowball
    python checks/download.py cranfield
    python checks/download.py miracl
    python checks/download.py miracl-words
    python checks/download.py lucene

snowball: the word lists of the Snowball project, with the stem of each word.
Git checks the content by the number of the commit.

cranfield: 1,400 texts, 225 questions and the judgements of people. The
collection does not say under which licence it is, so it is not in this
repository. Its checksum is checked.

miracl: passages of Wikipedia in Thai, Chinese and Japanese, with the questions
of the set "dev" and the judgements of people, from MIRACL (Apache 2.0). The
download has 1.9 GB. All the passages in Thai are kept. In Chinese and Japanese,
a fixed sample is kept, with every passage that was judged.

miracl-words: 10,000 of these passages in each language, from the first file of
each, for the comparison of the words. The download has 0.3 GB.

lucene: Lucene and ICU4J from Maven Central, and the rules of the ICUTokenizer
from the sources of Lucene (Apache 2.0).
"""

import gzip
import hashlib
import heapq
import io
import itertools
import json
import pathlib
import shutil
import subprocess
import sys
import tarfile
import urllib.request
import zlib
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

DOWNLOADS = pathlib.Path(__file__).resolve().parent / "downloads"

SNOWBALL_DATA = "https://github.com/snowballstem/snowball-data"
SNOWBALL_COMMIT = "349520d63565a72d7255f9afb487414230acd4eb"
# At the commit above, the list for Persian belongs to an algorithm that came
# after Snowball 3.2.1. This older commit has the list for version 3.2.1.
PERSIAN_COMMIT = "467858cab4f7e1e1ac0b1fe60f6842ef22addeb5"

CRANFIELD = "http://ir.dcs.gla.ac.uk/resources/test_collections/cran/cran.tar.gz"
CRANFIELD_SHA256 = "8c48a8412e4a7e6e0dd5af99c959f8d75fdf88135602adc1a56aa22770652d64"
CRANFIELD_FILES = ["cran.all.1400", "cran.qry", "cranqrel"]

HERE = pathlib.Path(__file__).resolve().parent
MIRACL = "https://huggingface.co/datasets/miracl"
MIRACL_COMMIT = "5be20db9509754dadad47689368639fcec739c00"
MIRACL_CORPUS_COMMIT = "d921ec7e349ce0d28daf30b2da9da5ee698bef0d"
# One passage in so many is kept. This gives about 500,000 in each language.
MIRACL_SAMPLE = {"th": 1, "zh": 10, "ja": 14}
MIRACL_WORDS = 10_000

MAVEN = "https://repo1.maven.org/maven2"
# The rules of the ICUTokenizer, which its jar only has compiled.
LUCENE_RULES = (
    "https://raw.githubusercontent.com/apache/lucene/releases/lucene/10.6.1"
    "/lucene/analysis/icu/src/data/uax29/Default.rbbi"
)


def git(directory, *arguments):
    command = ["git", "-c", "core.autocrlf=false", "-C", str(directory), *arguments]
    subprocess.run(command, check=True)


def download_snowball():
    directory = DOWNLOADS / "snowball-data"
    directory.mkdir(parents=True, exist_ok=True)
    git(directory, "init", "--quiet")
    for commit in (SNOWBALL_COMMIT, PERSIAN_COMMIT):
        git(directory, "fetch", "--quiet", "--depth", "1", SNOWBALL_DATA, commit)
    git(directory, "checkout", "--quiet", "--force", SNOWBALL_COMMIT)
    git(directory, "checkout", "--quiet", PERSIAN_COMMIT, "--", "persian")
    for packed in directory.glob("*/*.txt.gz"):
        with gzip.open(packed) as source:
            packed.with_suffix("").write_bytes(source.read())


def download_cranfield():
    directory = DOWNLOADS / "cranfield"
    directory.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(CRANFIELD, timeout=60) as response:
        data = response.read()
    checksum = hashlib.sha256(data).hexdigest()
    if checksum != CRANFIELD_SHA256:
        sys.exit(f"{CRANFIELD} has changed: its SHA-256 is {checksum}")
    with tarfile.open(fileobj=io.BytesIO(data)) as archive:
        for name in CRANFIELD_FILES:
            (directory / name).write_bytes(archive.extractfile(name).read())


def checksums(name):
    """Answer the SHA-256 of each file that is named in checks/<name>.sha256."""
    lines = (HERE / f"{name}.sha256").read_text(encoding="ascii").splitlines()
    return {file: checksum for checksum, file in map(str.split, lines)}


def fetch(url, file, checksum):
    """Download a file, unless it is there already with the right checksum."""
    if file.exists() and sha256(file) == checksum:
        return
    file.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(url, timeout=60) as response, file.open("wb") as target:
        shutil.copyfileobj(response, target, 1 << 20)
    if sha256(file) != checksum:
        sys.exit(f"{url} has changed: its SHA-256 is {sha256(file)}")


def sha256(file):
    with file.open("rb") as source:
        return hashlib.file_digest(source, "sha256").hexdigest()


def fetch_all(files):
    """files has the address, the place and the checksum of each file."""
    with ThreadPoolExecutor(6) as pool:
        list(pool.map(lambda each: fetch(*each), files))


def download_lucene():
    files = []
    for name, checksum in checksums("lucene").items():
        if name == "Default.rbbi":
            files.append((LUCENE_RULES, DOWNLOADS / "lucene" / name, checksum))
            continue
        artifact, version = name.removesuffix(".jar").rsplit("-", 1)
        group = "com/ibm/icu" if artifact == "icu4j" else "org/apache/lucene"
        url = f"{MAVEN}/{group}/{artifact}/{version}/{name}"
        files.append((url, DOWNLOADS / "lucene" / name, checksum))
    fetch_all(files)


def miracl_corpus(is_wanted):
    """Download files of the corpus. Answer them for each language."""
    files = []
    found = {language: [] for language in MIRACL_SAMPLE}
    for name, checksum in checksums("miracl").items():
        if name.endswith(".gz") and is_wanted(name):
            url = f"{MIRACL}/miracl-corpus/resolve/{MIRACL_CORPUS_COMMIT}/{name}"
            files.append((url, DOWNLOADS / "miracl" / name, checksum))
            found[name.split("/")[0][-2:]].append(DOWNLOADS / "miracl" / name)
    fetch_all(files)
    for some in found.values():
        some.sort(key=lambda file: int(file.name.split(".")[0].split("-")[1]))
    return found


def passages_of(file):
    """Yield the number of each passage, and its title and text in one line."""
    with gzip.open(file, "rt", encoding="utf-8") as lines:
        for line in lines:
            passage = json.loads(line)
            text = " ".join(f"{passage['title']} {passage['text']}".split())
            yield passage["docid"], text


def sample_of(file, part, judged):
    """Answer the passages that were judged, and one in so many of the others."""
    return [
        (number, text)
        for number, text in passages_of(file)
        if number in judged or zlib.crc32(number.encode("ascii")) % part == 0
    ]


def write_passages(name, passages):
    with (DOWNLOADS / "miracl" / name).open("w", encoding="utf-8", newline="\n") as file:
        file.writelines(f"{number}\t{text}\n" for number, text in passages)


def download_miracl():
    directory = DOWNLOADS / "miracl"
    files = []
    for name, checksum in checksums("miracl").items():
        if name.endswith(".tsv"):
            kind = name.split(".")[0]
            folder = name.split(".", 1)[1].removesuffix("-dev.tsv")
            url = f"{MIRACL}/miracl/resolve/{MIRACL_COMMIT}/{folder}/{kind}/{name}"
            files.append((url, directory / name, checksum))
    fetch_all(files)
    corpus = miracl_corpus(lambda name: True)
    with ProcessPoolExecutor(6) as pool:
        for language, part in MIRACL_SAMPLE.items():
            qrels = directory / f"qrels.miracl-v1.0-{language}-dev.tsv"
            lines = qrels.read_text(encoding="ascii").splitlines()
            judged = {line.split()[2] for line in lines}
            some = pool.map(
                sample_of, corpus[language], itertools.repeat(part), itertools.repeat(judged)
            )
            passages = list(itertools.chain.from_iterable(some))
            missing = judged - {number for number, _ in passages}
            if missing:
                sys.exit(f"{language}: {len(missing)} judged passages are not there")
            write_passages(f"{language}-passages.tsv", passages)
            print(f"{language}: {len(passages)} passages, {len(judged)} of them judged")


def download_miracl_words():
    corpus = miracl_corpus(lambda name: name.endswith("/docs-0.jsonl.gz"))
    for language, (file,) in corpus.items():
        passages = heapq.nsmallest(
            MIRACL_WORDS,
            passages_of(file),
            key=lambda passage: zlib.crc32(passage[0].encode("ascii")),
        )
        write_passages(f"{language}-words.tsv", passages)


ACTIONS = {
    "snowball": download_snowball,
    "cranfield": download_cranfield,
    "miracl": download_miracl,
    "miracl-words": download_miracl_words,
    "lucene": download_lucene,
}

if __name__ == "__main__":
    if not sys.argv[1:] or not set(sys.argv[1:]) <= set(ACTIONS):
        sys.exit(__doc__)
    for name in sys.argv[1:]:
        ACTIONS[name]()
