"""Check an index on disk with processes of the operating system.

    python checks/disk.py kills faults readers large

The processes run an image that has the package FullTextSearch-Checks. --vm and
--image say where it is. Without them, the variables SMALLTALK_CI_VM and
SMALLTALK_CI_IMAGE do, which smalltalkCI sets. The classes TextDiskProcess and
TextLargeIndexProcess are what a process does. Each process that runs beside others has its own copy of the
image, as on Windows two processes cannot open the file of the changes.

kills    A process adds, removes, commits and merges, and is killed at a random
         moment. The next one opens the index. It must find the last commit
         that was complete, or the one that was under way, and all of it.
faults   The same with a commit that is written in two parts. Some of the kills
         must find this. If not, the first check says nothing.
readers  One process writes, and three others search, each on its own. Every
         answer must be right for one commit, and no reader goes back.
large    One process builds an index that is five times as large as the memory
         that its virtual machine may take, and searches in it.
"""

import argparse
import collections
import ctypes
import os
import pathlib
import queue
import random
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time

ROUNDS_IN_A_FOLDER = 10
PROCESSES = 3
WORDS = ("ready", "right", "begin", "commit", "end", "merge", "merged")


class Image:
    """Starts processes that evaluate an expression, one at a time."""

    def __init__(self, vm, image):
        self.vm = vm
        self.path = pathlib.Path(image)
        self.command = [vm, "--headless", image]
        if os.name != "nt":
            # The file that smalltalkCI makes is a script without a first line.
            self.command = ["bash", vm, image]

    def copy_to(self, directory):
        """Answer an image that can run at the same time as this one."""
        directory.mkdir(parents=True)
        here = self.path.parent
        for file in (
            self.path,
            self.path.with_suffix(".changes"),
            here / "pharo.version",
            *here.glob("*.sources"),
        ):
            if file.exists():
                shutil.copy(file, directory)
        return Image(self.vm, str(directory / self.path.name))

    def start(self, folder, seed, message):
        return self.evaluate(
            f"(TextDiskProcess in: '{folder.as_posix()}' seed: {seed}) {message}"
        )

    def evaluate(self, expression):
        return Process(
            [
                *self.command,
                "--no-default-preferences",
                "eval",
                f"{expression}. Smalltalk exitSuccess",
            ],
            self.path.parent,
        )


class MemoryCounters(ctypes.Structure):
    """What Windows says about the memory of a process."""

    _fields_ = [
        ("cb", ctypes.c_uint32),
        ("PageFaultCount", ctypes.c_uint32),
        ("PeakWorkingSetSize", ctypes.c_size_t),
        ("WorkingSetSize", ctypes.c_size_t),
        ("QuotaPeakPagedPoolUsage", ctypes.c_size_t),
        ("QuotaPagedPoolUsage", ctypes.c_size_t),
        ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t),
        ("QuotaNonPagedPoolUsage", ctypes.c_size_t),
        ("PagefileUsage", ctypes.c_size_t),
        ("PeakPagefileUsage", ctypes.c_size_t),
    ]


class Process:
    """A process and the lines that it prints."""

    def __init__(self, command, directory):
        self.process = subprocess.Popen(
            command,
            cwd=directory,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            start_new_session=os.name != "nt",
        )
        self.lines = queue.Queue()
        self.is_at_end = False
        self.reader = threading.Thread(target=self.read_lines, daemon=True)
        self.reader.start()

    def read_lines(self):
        for line in self.process.stdout:
            self.lines.put(line.decode("utf-8", "replace").strip())
        self.lines.put(None)

    def next_line(self, seconds=120):
        """Answer the next line, or None at the end."""
        if self.is_at_end:
            return None
        line = self.lines.get(timeout=seconds)
        self.is_at_end = line is None
        return line

    def is_running(self):
        return self.process.poll() is None

    def kill(self):
        """End the process with no chance to do anything more, and wait."""
        if os.name == "nt":
            self.process.kill()
        else:
            try:
                os.killpg(self.process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        self.process.wait()
        self.reader.join()

    def highest_memory(self):
        """Answer how many bytes of real memory it had at most, after the end."""
        if os.name != "nt":
            import resource

            # Of all the processes that ended. The number is in kilobytes.
            return resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss * 1024
        counters = MemoryCounters(cb=ctypes.sizeof(MemoryCounters))
        if not ctypes.windll.kernel32.K32GetProcessMemoryInfo(
            ctypes.c_void_p(int(self.process._handle)),
            ctypes.byref(counters),
            counters.cb,
        ):
            raise ctypes.WinError()
        return counters.PeakWorkingSetSize

    def rest(self):
        """Answer the lines that nobody has read, after the end."""
        lines = []
        while (line := self.next_line()) is not None:
            lines.append(line)
        return lines


class Kills:
    """Kills the process that writes in one folder after the other."""

    def __init__(self, image, wanted, seed, message, directory):
        self.image = image
        self.wanted = wanted
        self.seed = seed
        self.message = message
        self.directory = directory
        self.moments = collections.Counter()
        self.mistakes = []
        self.steps = 0
        self.lock = threading.Lock()

    def count(self):
        return sum(self.moments.values()) - self.moments["opening"]

    def is_over(self):
        return self.count() >= self.wanted or len(self.mistakes) >= 5

    def run(self):
        workers = [
            threading.Thread(target=self.run_worker, args=(number,))
            for number in range(PROCESSES)
        ]
        for worker in workers:
            worker.start()
        for worker in workers:
            worker.join()

    def run_worker(self, worker):
        image = self.image.copy_to(self.directory / f"{self.message}-image-{worker}")
        number = worker
        while not self.is_over():
            folder = self.directory / f"kills-{number}"
            try:
                self.run_folder(image, folder, self.seed + number)
            except Exception as error:  # A thread must not end without a word.
                self.add_mistake(folder, repr(error))
            shutil.rmtree(folder, ignore_errors=True)
            number += PROCESSES

    def add_mistake(self, folder, text):
        with self.lock:
            self.mistakes.append(f"{folder.name}: {text}")

    def run_folder(self, image, folder, seed):
        """Kill some processes, and let the last one only say what it finds."""
        moment = random.Random(seed)
        allowed = {0}
        for turn in range(ROUNDS_IN_A_FOLDER + 1):
            process = image.start(folder, seed, self.message)
            try:
                lines = []
                if turn == ROUNDS_IN_A_FOLDER or self.is_over():
                    turn = ROUNDS_IN_A_FOLDER
                    self.read_until(process, lines, ("right", "wrong"))
                elif moment.random() < 0.2:
                    self.read_until(process, lines, ("ready",))
                    time.sleep(moment.uniform(0, 0.2))
                else:
                    self.read_until(process, lines, ("right", "wrong"))
                    time.sleep(moment.uniform(0, 1))
                was_running = process.is_running()
            finally:
                process.kill()
            lines += process.rest()
            allowed = self.look_at(folder, lines, allowed)
            if allowed is None:
                return
            if not was_running:
                self.add_mistake(folder, "it ended alone: " + " | ".join(others_in(lines)))
                return
            if turn == ROUNDS_IN_A_FOLDER:
                return
            with self.lock:
                self.moments[moment_of(lines)] += 1

    @staticmethod
    def read_until(process, lines, starts):
        while (line := process.next_line()) is not None:
            lines.append(line)
            if line.startswith(starts):
                return

    def look_at(self, folder, lines, allowed):
        """Answer the steps that the next process can find."""
        for line in lines:
            word, _, rest = line.partition(" ")
            if word.startswith("wrong"):
                self.add_mistake(folder, line)
                return None
            if word == "right":
                if int(rest) not in allowed:
                    self.add_mistake(folder, f"step {rest} is there, and not {allowed}")
                    return None
                allowed = {int(rest)}
            elif word == "commit":
                allowed = allowed | {int(rest)}
            elif word == "end":
                allowed = {int(rest)}
                with self.lock:
                    self.steps += 1
        return allowed


def others_in(lines):
    """Answer the lines that are not those of the class TextDiskProcess."""
    return [line for line in lines if line.partition(" ")[0] not in WORDS]


def moment_of(lines):
    """Say what the process was doing when it was killed."""
    words = [line.partition(" ")[0] for line in lines]
    last = next((word for word in reversed(words) if word in WORDS), "ready")
    return {
        "ready": "opening",
        "begin": "changes",
        "commit": "commit",
        "merge": "merge",
    }.get(last, "between two steps")


def check_kills(image, options, directory):
    kills = Kills(image, options.kills, options.seed, "write", directory)
    kills.run()
    print_kills("kills", kills)
    return not kills.mistakes and kills.count() >= options.kills


def check_faults(image, options, directory):
    kills = Kills(image, options.kills, options.seed, "writeWithFault", directory)
    kills.run()
    print_kills("faults", kills)
    return bool(kills.mistakes)


def print_kills(name, kills):
    moments = ", ".join(f"{word} {count}" for word, count in kills.moments.most_common())
    print(
        f"{name}: {kills.count()} kills after the opening ({moments}), "
        f"{kills.steps} commits, {len(kills.mistakes)} mistakes",
        flush=True,
    )
    for mistake in kills.mistakes:
        print("   ", mistake[:500], flush=True)


def check_readers(image, options, directory):
    folder = directory / "readers"
    images = [image.copy_to(directory / f"reader-image-{each}") for each in range(4)]
    writer = image.start(folder, options.seed, "write")
    mistakes = []
    started = []
    readers = []
    refused = 0
    try:
        Kills.read_until(writer, started, ("end", "wrong"))
        readers = [
            each.start(folder, options.seed, f"readFor: {options.seconds}")
            for each in images[:3]
        ]
        while any(reader.is_running() for reader in readers):
            second = images[3].start(folder, options.seed, "lock")
            lines = second.rest()
            second.kill()
            if len(lines) == 1 and lines[0].startswith("locked"):
                refused += 1
            else:
                mistakes.append(f"a second writer: {lines}")
            time.sleep(5)
        if not writer.is_running():
            mistakes.append("the writer ended alone")
    finally:
        writer.kill()
        for reader in readers:
            reader.kill()
    written = started + writer.rest()
    commits = sum(line.startswith("end") for line in written)
    print(f"readers: {commits} commits of the writer in {options.seconds} seconds")
    print(f"readers: a second writer was refused {refused} times")
    if others := others_in(written):
        mistakes.append(f"the writer: {others}")
    for number, reader in enumerate(readers, 1):
        lines = reader.rest()
        right = [line for line in lines if line.startswith("right")]
        print(
            f"readers: reader {number} had {len(right)} times the right answers, "
            f"for {len(set(right))} commits"
        )
        others = others_in(lines)
        if others != ["done"] or len(set(right)) < 10:
            mistakes.append(f"reader {number}: {others[:10]}")
    for mistake in mistakes:
        print("   ", mistake[:500], flush=True)
    return not mistakes


def check_large(image, options, directory):
    folder = directory / "large"
    process = image.evaluate(
        f"(TextLargeIndexProcess in: '{folder.as_posix()}' "
        f"megabytes: {options.megabytes}) runUntil: {options.megabytes * 5}"
    )
    lines = []
    refused = 0
    try:
        while (line := process.next_line(3600)) is not None:
            if "MaxOldSpaceSize reached" in line:
                # The virtual machine says so, collects the garbage, and goes on.
                refused += 1
                continue
            lines.append(line)
            print("large:", line[:500], flush=True)
        process.process.wait()
        print(f"large: the limit was reached {refused} times")
        print(
            f"large: {process.highest_memory() / 2**20:.0f} MB of real memory at most",
            flush=True,
        )
    finally:
        process.kill()
    return (
        process.process.returncode == 0
        and any(line.startswith("limit") for line in lines)
        and not any(line.startswith("wrong") for line in lines)
    )


CHECKS = {
    "kills": check_kills,
    "faults": check_faults,
    "readers": check_readers,
    "large": check_large,
}


def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("checks", nargs="+", choices=CHECKS)
    parser.add_argument("--vm", default=os.environ.get("SMALLTALK_CI_VM"))
    parser.add_argument("--image", default=os.environ.get("SMALLTALK_CI_IMAGE"))
    parser.add_argument("--kills", type=int, default=300)
    parser.add_argument("--seconds", type=int, default=300)
    parser.add_argument("--megabytes", type=int, default=128, help="limit of large")
    parser.add_argument("--seed", type=int, default=1)
    options = parser.parse_args()
    if not (options.vm and options.image):
        parser.error("--vm and --image are needed")
    image = Image(options.vm, os.path.abspath(options.image))
    with tempfile.TemporaryDirectory(prefix="fts-", ignore_cleanup_errors=True) as name:
        directory = pathlib.Path(name)
        results = [CHECKS[name](image, options, directory) for name in options.checks]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
