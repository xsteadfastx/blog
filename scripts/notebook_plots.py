"""Rebuild the Bokeh charts of an old notebook as inline SVG.

A notebook's Bokeh output is not an image: it is a JSON model plus the runtime that
draws it in the browser. The numbers are in that JSON, though — a ColumnDataSource
with episode numbers and ratings — so the chart can be drawn again, statically, in
the look of the site.

    python3 notebook_plots.py index.md

rewrites every `<div class="plotdiv">` in the file into an <svg>, and strips the
<script> blocks that carried the model. Prints how many charts it rebuilt.
"""

import html as htmllib
import json
import re
import sys


def json_after(text, start):
    """Parse the JSON object that begins at or after `start`."""
    begin = text.find("{", start)
    if begin < 0:
        return None
    depth = 0
    in_string = False
    escaped = False
    for i in range(begin, len(text)):
        char = text[i]
        if in_string:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == '"':
                in_string = False
            continue
        if char == '"':
            in_string = True
        elif char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                try:
                    return json.loads(text[begin : i + 1]), i + 1
                except json.JSONDecodeError:
                    return None
    return None


def plots_from_script(script):
    """Every plot of one Bokeh document: title plus the data it draws."""
    at = script.find("docs_json")
    if at < 0:
        return []
    start = script.find("{", at)
    end = script.find("var render_items", start)
    blob = script[start : end if end > 0 else len(script)].strip().rstrip(";")
    try:
        documents = json.loads(blob)
    except json.JSONDecodeError:
        return []

    plots = []
    for document in documents.values():
        defs = document.get("defs") or (document.get("roots") or {}).get("references") or []
        by_id = {d.get("id"): d for d in defs}
        for model in defs:
            if model.get("type") != "Plot":
                continue
            attributes = model.get("attributes", {})
            title = htmllib.unescape(attributes.get("title") or "")
            if not title or title == "Bokeh Application":
                continue
            sources = []
            for renderer in attributes.get("renderers") or []:
                glyph = by_id.get(renderer.get("id"))
                if not glyph or glyph.get("type") != "GlyphRenderer":
                    continue
                source_id = (glyph.get("attributes", {}).get("data_source") or {}).get("id")
                source = by_id.get(source_id)
                if not source or source.get("type") != "ColumnDataSource":
                    continue
                data = source.get("attributes", {}).get("data") or {}
                if "x" in data and "y" in data:
                    sources.append((data["x"], data["y"]))
            if sources:
                plots.append((title, sources))
    return plots


def svg(title, sources, width=640, height=300):
    pad_left, pad_right, pad_top, pad_bottom = 42, 12, 14, 30
    xs = [float(v) for _, _ in []] or []
    for x_values, y_values in sources:
        xs.extend(float(v) for v in x_values)
    ys = [float(v) for _, y_values in sources for v in y_values]
    if not xs or not ys:
        return None
    x_min, x_max = min(xs), max(xs)
    y_min, y_max = min(ys), max(ys)
    if x_max == x_min:
        x_max = x_min + 1
    if y_max == y_min:
        y_min, y_max = y_min - 0.1, y_max + 0.1
    span_y = y_max - y_min
    y_min -= span_y * 0.08
    y_max += span_y * 0.08

    def px(value):
        return pad_left + (float(value) - x_min) / (x_max - x_min) * (width - pad_left - pad_right)

    def py(value):
        return pad_top + (1 - (float(value) - y_min) / (y_max - y_min)) * (height - pad_top - pad_bottom)

    parts = [
        f'<svg class="nb-plot" viewBox="0 0 {width} {height}" '
        f'width="{width}" height="{height}" role="img" '
        f'aria-label="{htmllib.escape(title)}">',
    ]
    # horizontal grid and y labels
    steps = 4
    for i in range(steps + 1):
        value = y_min + (y_max - y_min) * i / steps
        y = py(value)
        parts.append(
            f'<line x1="{pad_left}" y1="{y:.1f}" x2="{width - pad_right}" y2="{y:.1f}" '
            f'stroke="#d0d0d0" stroke-width="1"/>'
        )
        parts.append(
            f'<text x="{pad_left - 6}" y="{y + 4:.1f}" text-anchor="end" '
            f'font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">'
            f"{value:.1f}</text>"
        )
    # x labels: first and last episode
    for value in (x_min, x_max):
        parts.append(
            f'<text x="{px(value):.1f}" y="{height - 10}" text-anchor="middle" '
            f'font-family="IBM Plex Mono, monospace" font-size="11" fill="#5b5b5b">'
            f"{int(value) if float(value).is_integer() else value}</text>"
        )
    # the lines
    for index, (x_values, y_values) in enumerate(sources):
        points = " ".join(f"{px(x):.1f},{py(y):.1f}" for x, y in zip(x_values, y_values))
        shade = "#000000" if len(sources) == 1 else f"#{['000000', '666666', '999999'][index % 3]}"
        parts.append(
            f'<polyline points="{points}" fill="none" stroke="{shade}" '
            f'stroke-width="1.6" stroke-linejoin="round"/>'
        )
        for x, y in zip(x_values, y_values):
            parts.append(f'<circle cx="{px(x):.1f}" cy="{py(y):.1f}" r="2" fill="{shade}"/>')
    parts.append("</svg>")
    return "\n".join(parts)


def main(path):
    source = open(path, encoding="utf-8").read()

    scripts = re.findall(r"<script\b.*?</script>", source, flags=re.S)
    charts = []
    seen = set()
    for script in scripts:
        for title, sources in plots_from_script(script):
            key = (title, tuple(sources[0][0]), tuple(sources[0][1]))
            if key in seen:
                continue
            seen.add(key)
            markup = svg(title, sources)
            if markup:
                charts.append(markup)

    # every script goes, every empty plot container becomes the chart it stood in for
    source = re.sub(r"<script\b.*?</script>", "", source, flags=re.S)
    counter = {"n": 0}

    def replace_div(_match):
        index = counter["n"]
        counter["n"] += 1
        if index < len(charts):
            # nbconvert leaves the container inside an indented block: the svg has
            # to start at column 0 or markdown renders it as code
            return "\n\n" + charts[index] + "\n\n"
        return ""

    source = re.sub(
        r'<div class="(?:plotdiv|bk-[^"]*)"[^>]*>\s*</div>', replace_div, source
    )
    source = re.sub(r"^BokehJS successfully loaded\.\s*$", "", source, flags=re.M)
    source = re.sub(r"\n{3,}", "\n\n", source).rstrip() + "\n"
    open(path, "w", encoding="utf-8").write(source)
    return len(charts)


if __name__ == "__main__":
    print(f"{main(sys.argv[1])} Diagramme neu gezeichnet")
