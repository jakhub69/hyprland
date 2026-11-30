#!/usr/bin/env python3
"""Powitanie w terminalu: gradientowy baner + dinozaur z dinosaur.txt.

Czysty tekst + kolory ANSI 24-bit. Bez zewnętrznych zależności.
"""

import colorsys
import datetime
import os
import socket
import sys

RESET = "\033[0m"


def hsl(h, s, l):
    r, g, b = colorsys.hls_to_rgb((h % 360) / 360.0, l, s)
    return int(r * 255), int(g * 255), int(b * 255)


def fg(rgb):
    return f"\033[38;2;{rgb[0]};{rgb[1]};{rgb[2]}m"


def gradient_line(text, h0, h1, s=0.72, l=0.62):
    n = max(1, len(text) - 1)
    out = []
    for i, ch in enumerate(text):
        if ch == " ":
            out.append(ch)
        else:
            out.append(fg(hsl(h0 + (h1 - h0) * i / n, s, l)) + ch)
    return "".join(out) + RESET


def greeting_word(hour):
    if 5 <= hour < 12:
        return "Good morning"
    if 12 <= hour < 18:
        return "Good afternoon"
    if 18 <= hour < 23:
        return "Good evening"
    return "Good night"


def main():
    user = os.environ.get("USER") or os.environ.get("LOGNAME") or "user"
    host = socket.gethostname().split(".")[0]

    text = f"< {greeting_word(datetime.datetime.now().hour)}, {user}. >"
    rule = "-" * len(text)

    print()
    print(gradient_line(rule, 325, 285))
    print(gradient_line(text, 325, 285))
    print(gradient_line(rule, 325, 285))
    print()

    base = os.path.dirname(os.path.abspath(__file__))
    art_path = os.path.join(base, "dinosaur.txt")
    if not os.path.exists(art_path):
        art_path = os.path.join(base, "dragon.txt")

    try:
        with open(art_path, "r", encoding="utf-8") as f:
            lines = [line.rstrip("\n") for line in f]
    except OSError:
        return 0

    while lines and not lines[-1].strip():
        lines.pop()

    width = max((len(line) for line in lines), default=1)
    height = max(1, len(lines) - 1)

    for j, line in enumerate(lines):
        if not line.strip():
            print()
            continue
        out = []
        for i, ch in enumerate(line):
            if ch == " ":
                out.append(ch)
                continue
            hue = 315 - 185 * (i / max(1, width - 1)) - 25 * (j / height)
            out.append(fg(hsl(hue, 0.72, 0.62)) + ch)
        print("".join(out) + RESET)

    return 0


if __name__ == "__main__":
    sys.exit(main())
