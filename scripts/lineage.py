"""Draws the model lineage (DAG) from dbt's target/manifest.json with Graphviz -> docs/lineage.png
Run after `dbt build` (or `dbt parse`)."""
import json
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[1]
m = json.loads((ROOT / "target" / "manifest.json").read_text())
color = {"raw": "#E5E5E5", "staging": "#D6E4F5", "intermediate": "#FCE9C8", "marts": "#D4EDDA"}
nodes, edges = {}, []
for uid, n in {**m["nodes"], **m.get("exposures", {})}.items():
    if n["resource_type"] not in ("model", "seed", "exposure"):
        continue
    layer = "raw" if n["resource_type"] == "seed" else n.get("schema") or "exposure"
    nodes[uid] = (n["name"], layer, n["resource_type"])
    for dep in n.get("depends_on", {}).get("nodes", []):
        edges.append((dep, uid))
lines = ['digraph G { rankdir=LR; nodesep=0.25; ranksep=0.9; node [shape=box, style="rounded,filled", fontname="Helvetica", fontsize=10];']
for layer in ["raw", "staging", "intermediate", "marts"]:
    lines.append(f'subgraph "cluster_{layer}" {{ label="{layer}"; fontname="Helvetica"; color="#BBBBBB";')
    lines += [f'"{u}" [label="{nm}", fillcolor="{color[layer]}"];' for u, (nm, ly, _) in nodes.items() if ly == layer]
    lines.append("}")
lines += [f'"{u}" [label="{nm}\\n(Power BI)", shape=note, fillcolor="#F8D7DA"];' for u, (nm, _, t) in nodes.items() if t == "exposure"]
lines += [f'"{a}" -> "{b}" [color="#777777"];' for a, b in edges if a in nodes and b in nodes]
lines.append("}")
(ROOT / "docs").mkdir(exist_ok=True)
dot = ROOT / "docs" / "lineage.dot"
dot.write_text("\n".join(lines))
subprocess.run(["dot", "-Tpng", "-Gdpi=110", str(dot), "-o", str(ROOT / "docs" / "lineage.png")], check=True)
print("docs/lineage.png")
