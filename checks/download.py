"""Download what the checks read into checks/downloads.

    python checks/download.py snowball
    python checks/download.py cranfield

snowball: the word lists of the Snowball project, with the stem of each word.
Git checks the content by the number of the commit.

cranfield: 1,400 texts, 225 questions and the judgements of people. The
collection does not say under which licence it is, so it is not in this
repository. Its checksum is checked.
"""

import gzip
import hashlib
import io
import pathlib
import subprocess
import sys
import tarfile
import urllib.request

DOWNLOADS = pathlib.Path(__file__).resolve().parent / "downloads"

SNOWBALL_DATA = "https://github.com/snowballstem/snowball-data"
SNOWBALL_COMMIT = "349520d63565a72d7255f9afb487414230acd4eb"
# At the commit above, the list for Persian belongs to an algorithm that came
# after Snowball 3.2.1. This older commit has the list for version 3.2.1.
PERSIAN_COMMIT = "467858cab4f7e1e1ac0b1fe60f6842ef22addeb5"

CRANFIELD = "http://ir.dcs.gla.ac.uk/resources/test_collections/cran/cran.tar.gz"
CRANFIELD_SHA256 = "8c48a8412e4a7e6e0dd5af99c959f8d75fdf88135602adc1a56aa22770652d64"
CRANFIELD_FILES = ["cran.all.1400", "cran.qry", "cranqrel"]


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


ACTIONS = {"snowball": download_snowball, "cranfield": download_cranfield}

if __name__ == "__main__":
    if not sys.argv[1:] or not set(sys.argv[1:]) <= set(ACTIONS):
        sys.exit(__doc__)
    for name in sys.argv[1:]:
        ACTIONS[name]()
