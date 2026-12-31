#!/usr/bin/env python3
"""Makes the web pages Google Play needs (privacy policy, terms) from the drafts on
Plan/Release/Store Listing.md, so the words live in one place.

    python3 tools/release/make_pages.py --email someone@example.com --date "1 January 2027"

Writes game/builds/pages/ (not in Git): index.html, privacy.html, terms.html, logo.png.
Publish them only after the lead has approved the words.
"""
import argparse
import html
import os
import re
import shutil
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DRAFTS = os.path.join(ROOT, "Plan", "Release", "Store Listing.md")
OUT = os.path.join(ROOT, "game", "builds", "pages")
STYLE = """body{margin:0;background:#EFE8D6;color:#212F62;font:18px/1.6 system-ui,sans-serif}
main{max-width:42rem;margin:0 auto;padding:2rem 1.25rem 4rem}
img{width:min(18rem,80%);height:auto}h1{line-height:1.2}a{color:#A3281F}"""


def draft(text, heading):
    """The quoted lines under a heading, as paragraphs."""
    m = re.search(r"^## " + re.escape(heading) + r"$(.*?)(?=^## |\Z)", text, re.M | re.S)
    if not m:
        sys.exit(f"No '{heading}' in {DRAFTS}")
    lines = [ln[1:].strip() for ln in m.group(1).splitlines() if ln.startswith(">")]
    return [p.replace("\n", "<br>\n") for p in "\n".join(lines).split("\n\n") if p.strip()]


def page(title, body):
    return (f'<!DOCTYPE html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n'
            f'<meta name="viewport" content="width=device-width, initial-scale=1">\n<title>{title}</title>\n'
            f'<style>{STYLE}</style>\n</head>\n<body>\n<main>\n'
            f'<a href="index.html"><img src="logo.png" alt="Pen Fighters"></a>\n{body}\n</main>\n</body>\n</html>\n')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--email", required=True)
    ap.add_argument("--date", required=True)
    a = ap.parse_args()
    if not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", a.email):
        sys.exit("That is not an e-mail address")
    with open(DRAFTS, encoding="utf-8") as f:
        text = f.read()
    os.makedirs(OUT, exist_ok=True)
    mail = html.escape(a.email)
    for name, heading in (("privacy", "Privacy policy (draft)"), ("terms", "Terms (draft)")):
        paras = draft(text, heading)
        title = re.sub(r"\*\*", "", paras[0].split("<br>")[0])
        paras[0] = paras[0].split("<br>", 1)[1].strip()
        body = f"<h1>{html.escape(title)}</h1>\n" + "\n".join(f"<p>{p}</p>" for p in paras)
        body = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", body)
        body = body.replace("(date of publishing)", html.escape(a.date))
        body = body.replace("(support address)", f'<a href="mailto:{mail}">{mail}</a>')
        left = re.findall(r"\((?:date|support)[^)]*\)|\*\*|\[\[", body)
        if left:
            sys.exit(f"{name}: not filled in: {left}")
        with open(os.path.join(OUT, name + ".html"), "w", encoding="utf-8") as f:
            f.write(page(title, body))
    with open(os.path.join(OUT, "index.html"), "w", encoding="utf-8") as f:
        f.write(page("Pen Fighters", '<h1>Pen Fighters</h1>\n<p>The classroom pen-flicking game.</p>\n'
                     '<p><a href="privacy.html">Privacy policy</a></p>\n<p><a href="terms.html">Terms</a></p>\n'
                     f'<p>Help: <a href="mailto:{mail}">{mail}</a></p>'))
    shutil.copy(os.path.join(ROOT, "game", "art", "logo", "logo.png"), OUT)
    print("wrote", OUT)


main()
