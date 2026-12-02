#!/usr/bin/env python3
"""Combine Tuist's app graph with the local packages' actual SwiftPM targets.

Requires Tuist, Swift, Graphviz, and Python 3. No dependency edges are hardcoded.
"""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def run(*args):
    return subprocess.check_output(args, cwd=ROOT, text=True)


def quote(value):
    return json.dumps(value)


def dump_package(path):
    return json.loads(run("swift", "package", "--package-path", path,
                          "--disable-sandbox", "dump-package"))


def pairs(value):
    # Tuist serializes dictionaries with non-string keys as alternating arrays.
    assert len(value) % 2 == 0
    return zip(value[::2], value[1::2])


def generate():
    with tempfile.TemporaryDirectory(prefix="expense-tracker-graph-") as directory:
        run("tuist", "graph", "--format", "json", "--no-open",
            "--output-path", directory)
        graph = json.loads((Path(directory) / "graph.json").read_text())

    package_paths = sorted({
        package["local"]["path"]
        for _, project in pairs(graph["projects"])
        for package in project["packages"] if "local" in package
    })
    with ThreadPoolExecutor() as pool:
        manifests = list(pool.map(dump_package, package_paths))

    nodes, edges, products = {}, set(), {}
    for manifest in manifests:
        package = manifest["name"]
        for target in manifest["targets"]:
            nodes[f"{package}/{target['name']}"] = {
                "name": target["name"], "package": package,
                "kind": "target",
            }
        for product in manifest["products"]:
            products[(package.lower(), product["name"])] = [
                f"{package}/{target}" for target in product["targets"]
            ]

    def product_targets(name, package=None):
        matches = [targets for (owner, product), targets in products.items()
                   if product == name and (package is None or owner == package.lower())]
        if len(matches) == 1:
            return matches[0]
        if matches:
            raise ValueError(f"Ambiguous product: {package}/{name}")
        identifier = f"External/{name}"
        nodes[identifier] = {"name": name, "package": "External", "kind": "external"}
        return [identifier]

    for manifest in manifests:
        package = manifest["name"]
        for target in manifest["targets"]:
            source = f"{package}/{target['name']}"
            for dependency in target["dependencies"]:
                if "product" in dependency:
                    name, owner, *_ = dependency["product"]
                    destinations = product_targets(name, owner)
                elif "target" in dependency or "byName" in dependency:
                    name = dependency.get("target", dependency.get("byName"))[0]
                    local = f"{package}/{name}"
                    destinations = [local] if local in nodes else product_targets(name)
                else:
                    raise ValueError(f"Unsupported dependency: {dependency}")
                edges.update((source, destination) for destination in destinations)

    for source, dependencies in pairs(graph["dependencies"]):
        if "target" not in source:
            continue
        name = source["target"]["name"]
        identifier = f"App/{name}"
        nodes[identifier] = {"name": name, "package": "App / Demos", "kind": "app"}
        for dependency in dependencies:
            if "packageProduct" in dependency:
                destinations = product_targets(dependency["packageProduct"]["product"])
            elif "target" in dependency:
                destinations = [f"App/{dependency['target']['name']}"]
            else:
                raise ValueError(f"Unsupported Tuist dependency: {dependency}")
            edges.update((identifier, destination) for destination in destinations)

    assert all(a in nodes and b in nodes for a, b in edges)
    render(nodes, edges, "module-dependencies", include_apps=True)
    render(nodes, edges, "package-target-dependencies", include_apps=False)
    (ROOT / "module-dependencies.json").write_text(json.dumps({
        "sources": ["tuist graph --format json", "swift package dump-package"],
        "nodes": nodes,
        "edges": [{"from": a, "to": b} for a, b in sorted(edges)],
    }, indent=2) + "\n")
    print(f"Generated {len(nodes)} nodes and {len(edges)} direct dependencies from manifests.")


def render(nodes, edges, stem, include_apps):
    selected = {key: value for key, value in nodes.items()
                if include_apps or value["kind"] != "app"}
    colors = {"App / Demos": "#DBEAFE", "Features": "#DCFCE7", "Data": "#FFEDD5",
              "Domain": "#EDE9FE", "DomainInterface": "#CFFAFE", "External": "#F1F5F9"}
    title = "All targets (including app and demos)" if include_apps else "Local package targets + direct external products"
    lines = ["digraph Modules {",
             f'graph [rankdir=TB, compound=true, bgcolor="white", fontname="Helvetica", label={quote(title)}, labelloc=t, fontsize=20, pad=0.35, nodesep=0.35, ranksep=0.7];',
             'node [shape=box, style="rounded,filled", fontname="Helvetica", fontsize=13, margin="0.16,0.10", color="#64748B"];',
             'edge [color="#64748B", arrowsize=0.7];']
    groups = sorted({value["package"] for value in selected.values()})
    for index, package in enumerate(groups):
        color = colors.get(package, "#F1F5F9")
        lines.append(f'subgraph cluster_{index} {{ label={quote(package)}; fontname="Helvetica"; fontsize=16; style="rounded"; color="#CBD5E1";')
        for identifier, node in sorted(selected.items()):
            if node["package"] == package:
                lines.append(f'{quote(identifier)} [label={quote(node["name"])}, fillcolor={quote(color)}];')
        lines.append("}")
    for source, destination in sorted(edges):
        if source in selected and destination in selected:
            style = ' [style=dashed, color="#94A3B8"]' if selected[destination]["kind"] == "external" else ""
            lines.append(f"{quote(source)} -> {quote(destination)}{style};")
    lines.append("}")
    dot = "\n".join(lines)
    for extension in ["svg", "png"]:
        subprocess.run(["dot", f"-T{extension}", "-o", str(ROOT / f"{stem}.{extension}")],
                       input=dot, text=True, check=True)


if __name__ == "__main__":
    generate()
