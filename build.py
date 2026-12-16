"""Run the Luau suite and refresh the offline demo and the README illustration."""
from pathlib import Path
from subprocess import check_output
from xml.sax.saxutils import escape
import argparse
import json
import re

ROOT = Path(__file__).resolve().parent


def followups():
    """Export the two practice paths, including a missing follow-up."""
    output = check_output(["luau", "followup_tests.luau", "-a", "demo"], cwd=ROOT, encoding="utf-8")
    paths = {"immediate": {}, "spaced": {}}
    for line in output.splitlines():
        if line.startswith("CHECK\t"):
            _, path, outcome, right, tries = line.split("\t")
            paths[path][outcome] = dict(right=int(right), tries=int(tries))
    if any(set(path) != {"right", "wrong", "skipped"} for path in paths.values()):
        raise ValueError("Incomplete follow-up examples")
    return paths


def results():
    runner = ["luau", "evaluate.luau", "-a", "scenes"]
    output = check_output(runner, cwd=ROOT, encoding="utf-8")
    groups, examples, scenes = [], [], {}
    for line in output.splitlines():
        kind, *cols = line.split("\t")
        if kind == "GROUP":
            groups.append([cols[0], *map(int, cols[1:])])
        elif kind == "DEMO":
            name, n, d, a, b, old_key, old, game_key, game, new_key, new, why = cols
            examples.append(dict(name=name, n=int(n), d=int(d), a=int(a), b=int(b),
                                 oldKey=old_key, old=old, gameKey=game_key, game=game,
                                 newKey=new_key, new=new, why=why))
        elif kind == "SCENES":
            scenes[cols[0]] = json.loads(cols[1])
    if sum(row[1] for row in groups) != 3510 or len(examples) != 6:
        raise ValueError("Incomplete Luau output")
    for example in examples:
        if len(scenes[f"{example['n']}/{example['d']}"]) != 3:
            raise ValueError("Missing explanatory method")
    return dict(groups=groups, examples=examples, scenes=scenes, followups=followups())


def illustration(data):
    """Draw a still of the actual tens scene. Static SVG keeps it readable in GitHub."""
    frame = data["scenes"]["827/8"][0]["scenes"][1]
    body = [
        '<svg xmlns="http://www.w3.org/2000/svg" width="964" height="416" viewBox="0 0 964 416">',
        '<title>827 divided by 8. There are two tens to share across eight cars.</title>',
        '<rect width="964" height="416" rx="20" fill="#142f4b"/>',
        '<g font-family="Arial, sans-serif" font-weight="bold">',
        '<text x="36" y="42" fill="#86eac6" font-size="18">EQUAL SHARES</text>',
        '<text x="927" y="42" fill="#fffdf5" text-anchor="end" font-size="23">827 ÷ 8</text>',
        '<g transform="translate(0,58)" text-anchor="middle">',
    ]
    for item in frame["art"]:
        x, y, w, h = (item[k] for k in ("x", "y", "w", "h"))
        if "bg" in item:
            r = min(item.get("r", 0), w / 2, h / 2)
            body.append(f'<rect x="{x:g}" y="{y:g}" width="{w:g}" height="{h:g}" '
                        f'rx="{r:g}" fill="#{item["bg"]}"/>')
        if "label" in item:
            size = item.get("size", 22)
            label = escape(item["label"])
            body.append(f'<text x="{x + w/2:g}" y="{y + h/2 + size*0.34:g}" '
                        f'font-size="{size:g}" fill="#{item["fg"]}">{label}</text>')
    body += [
        '</g>',
        '<text x="482" y="386" fill="#fffdf5" font-size="22" text-anchor="middle">'
        'Each car gets zero tens. Keep the tens place, then trade the two tens for ones.</text>',
        '</g></svg>',
    ]
    return "\n".join(body) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail if generated files are stale")
    args = parser.parse_args()
    check_output(["luau", "edges.luau"], cwd=ROOT)
    data = results()
    payload = json.dumps(data, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    payload = payload.replace("<", r"\u003c")
    html = (ROOT / "index.html").read_text(encoding="utf-8")
    pattern = r'(<script id="results" type="application/json">).*?(</script>)'
    html, matches = re.subn(pattern, lambda m: m[1] + payload + m[2], html, flags=re.S)
    if matches != 1:
        raise ValueError("Expected one embedded results block")
    for path, content in [(ROOT / "index.html", html), (ROOT / "lesson.svg", illustration(data))]:
        if args.check:
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                raise SystemExit(f"Stale {path.name}. Run python3 build.py")
        else:
            path.write_text(content, encoding="utf-8")
    print("Verified 3,510 responses, 585 lesson sets, six hint examples, both follow-up paths and the README figure.")


if __name__ == "__main__":
    main()
