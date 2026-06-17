from __future__ import annotations

import argparse
import sys
from pathlib import Path


REPLACEMENTS = {
    "\uf02d": "-",
    "\uf03d": "=",
    "\uf061": "\u03b1",
    "\uf062": "\u03b2",
    "\uf063": "\u03c7",
    "\uf064": "\u03b4",
    "\uf065": "\u03b5",
    "\uf066": "\u03c6",
    "\uf067": "\u03b3",
    "\uf068": "\u03b7",
    "\uf069": "\u03b9",
    "\uf06a": "\u03d5",
    "\uf06b": "\u03ba",
    "\uf06c": "\u03bb",
    "\uf06d": "\u03bc",
    "\uf06e": "\u03bd",
    "\uf06f": "\u03bf",
    "\uf070": "\u03c0",
    "\uf071": "\u03b8",
    "\uf072": "\u03c1",
    "\uf073": "\u03c3",
    "\uf074": "\u03c4",
    "\uf075": "\u03c5",
    "\uf076": "\u03d6",
    "\uf077": "\u03c9",
    "\uf078": "\u03be",
    "\uf079": "\u03c8",
    "\uf07a": "\u03b6",
    "\uf0a1": "\u03d2",
    "\uf0a3": "\u2264",
    "\uf0a5": "\u221e",
    "\uf0b0": "\u00b0",
    "\uf0b1": "\u00b1",
    "\uf0b3": "\u2265",
    "\uf0b4": "\u00d7",
    "\uf0b8": "\u00f7",
    "\uf0b9": "\u2248",
    "\uf0bc": "\u2026",
    "\uf0bd": "\u2223",
    "\uf0be": "\u2260",
    "\uf0d8": "\u2227",
    "\uf0d9": "\u2228",
    "\uf0e0": "\u25ca",
    "\uf0f0": "\u2261",
    "\uf0f7": "\u2248",
}


def normalize_text(text: str) -> str:
    normalized = text
    for source, target in REPLACEMENTS.items():
        normalized = normalized.replace(source, target)
    return normalized


def read_text(path: Path | None) -> str:
    if path is None:
        return sys.stdin.read()
    return path.read_text(encoding="utf-8")


def write_text(path: Path | None, text: str) -> None:
    if path is None:
        sys.stdout.reconfigure(encoding="utf-8")
        sys.stdout.write(text)
        return
    path.write_text(text, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description="Normalize MarkItDown markdown output.")
    parser.add_argument("--input", dest="input_path")
    parser.add_argument("--output", dest="output_path")
    parser.add_argument("--in-place", action="store_true", dest="in_place")
    args = parser.parse_args()

    input_path = Path(args.input_path) if args.input_path else None
    output_path = Path(args.output_path) if args.output_path else None

    if args.in_place and input_path is None:
        raise SystemExit("--in-place requires --input")
    if args.in_place:
        output_path = input_path

    text = read_text(input_path)
    normalized = normalize_text(text)
    write_text(output_path, normalized)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
