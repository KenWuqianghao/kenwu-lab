#!/usr/bin/env python3
"""Build the lab notebook site from entries/*.md into _site/.

An entry is Markdown with a front matter block:

---
title: The longest one-swipe ride on the New York subway
date: 2026-11-23
tags: transit, optimization
status: Audited
summary: One sentence for the index.
image: assets/allstations-longride/route.png
---
"""

import html
import json
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "_site"
SITE = {"name": "Ken Wu Lab", "tagline": "Small findings from AI-assisted research. Not reviewed by experts."}
STATUSES = ("Published", "Proved", "Audited", "Checked", "Not audited")
RESULTS = ROOT.parent / "results"
REPO = "https://github.com/KenWuqianghao/kenwu-lab"
URL = "https://kenwu-lab.wooqianghao.workers.dev"
CARD = "assets/card.png"
# One kanji for each paper tier and each note topic, taken from the first tag.
KANJI = {"Proved in Lean": "証", "Computer-assisted": "算", "Public data": "観",
         "optimization": "最", "data": "録", "code-golf": "短", "ml": "学", "maths": "数", "games": "遊",
         "tools": "具", "chess": "棋", "compression": "縮", "sports": "球", "emulation": "機", "transit": "駅",
         "astronomy": "星", "typography": "字", "physics": "理"}
DEFAULT_KANJI = "研"
# The topic filter: each topic, and the note tags, paper tiers and paper keywords that belong to it (lower case).
TOPICS = {"Astronomy": {"astronomy", "history of astronomy", "archival photographic plates", "precovery", "quasars"},
          "Chess": {"chess", "lichess"},
          "Code golf": {"code-golf"},
          "Compression": {"compression"},
          "Earth & physics": {"physics", "earth rotation", "precipitation"},
          "Games": {"games"},
          "Language": {"typography", "google books ngram"},
          "Machine learning": {"ml", "boosting"},
          "Maths": {"maths", "proved in lean", "computer-assisted"},
          "Optimization": {"optimization", "scheduling"},
          "Software": {"emulation", "tools"},
          "Sports": {"sports", "major league baseball"},
          "Transit": {"transit"}}


def parse(path):
    text = path.read_text()
    m = re.match(r"---\n(.*?)\n---\n(.*)", text, re.S)
    if not m:
        sys.exit(f"{path}: missing front matter")
    meta = dict(line.split(": ", 1) for line in m.group(1).splitlines() if line.strip())
    for key in ("title", "date", "tags", "status", "summary"):
        if key not in meta:
            sys.exit(f"{path}: missing {key}")
    if meta["status"] not in STATUSES:
        sys.exit(f"{path}: status must be one of {STATUSES}")
    meta["slug"] = path.stem
    meta["tags"] = [t.strip() for t in meta["tags"].split(",")]
    meta["body"] = m.group(2)
    return meta


def markdown(text):
    return subprocess.run(["pandoc", "-f", "markdown", "-t", "html5", "--mathml"],
                          input=text, capture_output=True, text=True, check=True).stdout


def social_tags(title, description, path, image):
    """Open Graph tags for link previews; X reads them with twitter:card. path and image are site-relative."""
    tags = {"og:type": "article" if path else "website", "og:site_name": SITE["name"], "og:title": title,
            "og:description": description, "og:url": f"{URL}/{path}", "og:image": f"{URL}/{image}"}
    out = [f'<meta name="description" content="{html.escape(description)}">',
           '<meta name="twitter:card" content="summary_large_image">']
    out += [f'<meta property="{k}" content="{html.escape(v)}">' for k, v in tags.items()]
    return "\n".join(out)


def relink(body, rewrite):
    """Rewrite each local src and href in HTML with rewrite(attribute, target)."""
    def tag(m):
        start, attr, quote, target = m.groups()
        return m.group(0) if re.match(r"[a-z]+:|#", target) else start + quote + rewrite(attr, target) + quote

    return re.sub(r"""(<[a-z]+\b[^<]*?\s(src|href)=)(["'])(.+?)\3""", tag, body)


def make_row(kind, path, meta, body, image=CARD, files=()):
    """The one shape for a paper and a note. files maps each name in the page folder to its source."""
    keywords = meta.get("keywords", [])
    terms = {t.lower() for t in (*meta["tags"], *keywords)}
    topics = [t for t, members in TOPICS.items() if terms & members]
    if not topics:
        print(f"no topic, only the search finds it: {path}")
    return {"kind": kind, "path": path, "title": meta["title"], "summary": meta["summary"], "day": meta["date"],
            "status": meta["status"], "tags": meta["tags"], "kanji": KANJI.get(meta["tags"][0], DEFAULT_KANJI),
            "topics": topics, "keywords": keywords,
            "doi": meta.get("doi"), "body": body, "image": image, "files": dict(files)}


def newest_first(rows):
    return sorted(rows, key=lambda r: (r["day"], r["title"]), reverse=True)


def load_paper(meta_path):
    """Render a result README; images and the PDF are copied, other local links go to the folder on GitHub."""
    meta, folder = json.loads(meta_path.read_text()), meta_path.parent
    meta["status"] = "Published" if meta.get("doi") else "Not archived"
    meta["tags"] = [meta["tier"]]
    files = {"paper.pdf": folder / "paper/paper.pdf"}

    def link(attr, target):
        if attr == "src":
            files[target] = folder / target
            return target
        return "paper.pdf" if target == "paper/paper.pdf" else f"{REPO}/blob/main/results/{meta['slug']}/{target}"

    readme = re.sub(r"\A#\s.*\n", "", (folder / "README.md").read_text())
    body = relink(markdown(readme), link)
    return make_row("Paper", f"papers/{meta['slug']}/", meta, body, files=files)


def load_note(entry_path):
    meta = parse(entry_path)

    def asset(ref):
        if not (ROOT / ref).exists():
            sys.exit(f"{meta['slug']}: missing {ref}")
        return ref

    def link(_, target):
        return f"../{asset(target)}" if target.startswith("assets/") else target

    image = asset(meta.get("image", CARD))
    if not image.endswith((".png", ".jpg", ".jpeg", ".gif", ".webp")):
        image = CARD
    return make_row("Note", f"{meta['slug']}/", meta, relink(markdown(meta["body"]), link), image)


def page(title, main, depth, description, path, image=CARD, aside=""):
    up = "../" * depth
    lab = f'<a href="{up}"><b aria-hidden="true">{DEFAULT_KANJI}</b>LAB</a>' if depth else ""
    return f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)}</title>
{social_tags(title, description, path, image)}
<link rel="icon" href="{up}icon.svg" type="image/svg+xml">
<script>try{{document.documentElement.dataset.theme=localStorage.getItem('kw-theme')||(matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light')}}catch(e){{document.documentElement.dataset.theme='light'}}</script>
<link rel="stylesheet" href="{up}fonts/fonts.css">
<link rel="stylesheet" href="{up}style.css">
<script src="{up}site.js" defer></script>
</head><body>
<nav class="bar"><a class="home" href="https://kenwu.is-a.dev/">← KEN WU</a>{lab}<a href="{REPO}">GITHUB</a><button id="theme"></button></nav>
<div id="wipe" aria-hidden="true"><i></i><i></i><i></i></div>
{aside}<main>{main}
<footer>The computations and the text were produced by AI models (from Anthropic and OpenAI) under the author's direction.
Corrections are welcome.<br>
Status: <b>Published</b> has a DOI. <b>Audited</b> means an independent audit checked the main number. <b>Checked</b> means a validator or a rerun confirmed it. <b>Not audited</b> means only the project's own checks ran. A paper without a DOI is <b>Not archived</b> yet.</footer>
</main>
</body></html>
"""


def day(row):
    d = date.fromisoformat(row["day"])
    return f"{d:%b} {d.day}, {d.year}"


def slug(topic):
    return re.sub(r"[^a-z]+", "-", topic.lower())


def finder(rows):
    """The search box and the filter buttons. site.js reads data-* here and in list_row."""
    def button(group, value, label, count):
        return f'<button type="button" data-{group}="{value}" aria-pressed="false">{html.escape(label)} <span>{count}</span></button>'

    kinds = "".join(button("kind", k.lower(), f"{k}s", sum(r["kind"] == k for r in rows)) for k in ("Paper", "Note"))
    counts = {t: sum(t in r["topics"] for r in rows) for t in TOPICS}
    topics = "".join(button("topic", slug(t), t, n) for t, n in sorted(counts.items(), key=lambda c: -c[1]) if n)
    return f"""<form class="find rise" id="find" role="search" style="--d:360ms">
<div class="q"><input type="search" name="q" placeholder="Search" aria-label="Search papers and notes" autocomplete="off"><span id="shown" role="status"></span><button type="reset" hidden>Clear</button></div>
<div class="f" role="group" aria-label="Type">{kinds}</div><div class="f" role="group" aria-label="Topic">{topics}</div></form>
<p id="none" hidden>No matches.</p>
"""


def list_row(row, number, delay):
    tags = "".join(f"<span>{html.escape(t)}</span>" for t in (row["status"], *row["tags"]))
    return f"""<a class="post rise" href="{row['path']}" data-k="{row['kanji']}" data-topics="{' '.join(map(slug, row['topics']))}" data-words="{html.escape(' '.join((*row['topics'], *row['keywords'])))}" style="--d:{delay}ms">
<span class="k">{number:02}</span><span class="t"><span>{html.escape(row['title'])}</span></span><span class="d">{day(row)}</span>
<span class="x">{html.escape(row['summary'])}</span><span class="tg">{tags}</span></a>
"""


def section(rows, kanji, name):
    kind = rows[0]["kind"].lower()
    items = "".join(list_row(r, len(rows) - i, 380 + min(i, 8) * 60) for i, r in enumerate(rows))
    return f"""<section id="{name.lower()}"><h2 class="label {kind} rise" style="--d:320ms"><b><i aria-hidden="true">{kanji}</i>{name}</b><span>{len(rows)}</span></h2>
<div class="list">{items}</div></section>
"""


def article(row, number, total, newer, older):
    up = "../" * row["path"].count("/")
    section_name = f"{row['kind']}s"
    # A note tag that has a topic shows as the topic link below. A tier has capitals, so it stays.
    in_topic = set().union(*TOPICS.values())
    facts = [day(row), row["status"], *(html.escape(t) for t in row["tags"] if t not in in_topic)]
    facts += [f'<a href="{up}?topic={slug(t)}">{html.escape(t)}</a>' for t in row["topics"]]
    if row["doi"]:
        facts.append(f'<a href="https://doi.org/{row["doi"]}">DOI {row["doi"]}</a>')
    if "paper.pdf" in row["files"]:
        facts.append('<a href="paper.pdf">PDF</a>')
    facts = "&nbsp;· ".join(facts)
    nav = f'<a href="{up}#{section_name.lower()}">All {section_name.lower()}</a>'
    if newer:
        nav += f'<a href="{up}{newer["path"]}">← {html.escape(newer["title"])}</a>'
    if older:
        nav += f'<a class="older" href="{up}{older["path"]}">{html.escape(older["title"])} →</a>'
    return f"""<div class="a-top rise"><span class="a-ep {row['kind'].lower()}"><i aria-hidden="true">{row['kanji']}</i>{row['kind']}</span><span class="a-cat">{section_name.upper()} — {number:02} / {total:02}</span></div>
<h1 class="a-title rise" style="--d:60ms">{html.escape(row['title'])}</h1>
<div class="a-meta rise" style="--d:120ms">{facts}<br>{SITE['tagline']}</div>
<div class="a-body rise" style="--d:180ms">{row['body']}</div>
<nav class="a-nav">{nav}</nav>
"""


def write_articles(rows):
    for i, row in enumerate(rows):
        d = OUT / row["path"]
        d.mkdir(parents=True)
        for name, source in row["files"].items():
            (d / name).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(source, d / name)
        newer, older = rows[i - 1] if i else None, rows[i + 1] if i + 1 < len(rows) else None
        main = article(row, len(rows) - i, len(rows), newer, older)
        (d / "index.html").write_text(
            page(row["title"], main, row["path"].count("/"), row["summary"], row["path"], row["image"]))


def hero():
    # The letter spans break kerning, so the two pairs that need it get it back.
    kern = {"K": "-.029em", "W": "-.058em"}
    words = ["".join(f'<span class="L" style="--kern:{kern.get(c, "0em")}">{c}</span>' for c in word)
             for word in SITE["name"].split()]
    return f"""<header class="hero"><div class="label rise" style="--d:80ms"><b><i aria-hidden="true">研究</i>Lab</b></div>
<h1 class="rise" style="--d:160ms" aria-label="{SITE['name']}"><span aria-hidden="true">{' '.join(words)}<i>.</i></span></h1>
<p class="rise" style="--d:300ms">{SITE['tagline']}</p></header>
"""


BLOCK = f"""<aside id="blk" aria-hidden="true" data-k="{DEFAULT_KANJI}"><div class="tt">吴锵皓</div><canvas id="gl"></canvas><noscript><div class="bigk">{DEFAULT_KANJI}</div></noscript></aside>
"""


def build():
    papers = newest_first(load_paper(p) for p in RESULTS.glob("*/result.json"))
    notes = newest_first(load_note(p) for p in (ROOT / "entries").glob("*.md"))
    if OUT.exists():
        shutil.rmtree(OUT)
    OUT.mkdir()
    for name in ("assets", "fonts"):
        shutil.copytree(ROOT / name, OUT / name, ignore=shutil.ignore_patterns("*.py"))
    for name in ("icon.svg", "site.js", "style.css"):
        shutil.copy(ROOT / name, OUT / name)
    write_articles(papers)
    write_articles(notes)
    index = hero() + finder(papers + notes) + section(papers, "論文", "Papers") + section(notes, "覚書", "Notes")
    (OUT / "index.html").write_text(page(SITE["name"], index, 0, SITE["tagline"], "", aside=BLOCK))
    print(f"built {len(papers)} papers and {len(notes)} entries into {OUT}")


if __name__ == "__main__":
    build()
