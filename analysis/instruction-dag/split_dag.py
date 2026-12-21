#!/usr/bin/env python3
import re
import os
import subprocess
import sys
from pathlib import Path

# === CONFIG ===
CHUNK_SIZE = 10        # Change to 100, 500, etc.
INPUT_DOT = "instruction_dag.dot"
OUTPUT_DIR = "dag_chunks"
# ==============

def run_cmd(cmd):
    print(f"$ {cmd}")
    subprocess.run(cmd, shell=True, check=True)

# Ensure output dir
os.makedirs(OUTPUT_DIR, exist_ok=True)

# Parse nodes and edges
nodes = {}
edges = []
node_pattern = re.compile(r'^\s*inst_(\d+)\s+\[label="ID:(\d+)\\nPC:0x([0-9a-fA-F]+)\\nRd:x(\d+)"')
edge_pattern = re.compile(r'^\s*inst_(\d+)\s*->\s*inst_(\d+)')

with open(INPUT_DOT, 'r') as f:
    lines = f.readlines()

# Extract all nodes and edges
for line in lines:
    node_match = node_pattern.match(line)
    if node_match:
        idx = int(node_match.group(1))
        nodes[idx] = line.strip()
    else:
        edge_match = edge_pattern.match(line)
        if edge_match:
            src = int(edge_match.group(1))
            dst = int(edge_match.group(2))
            edges.append((src, dst, line.strip()))

# Sort nodes by ID
sorted_node_ids = sorted(nodes.keys())

# Split into chunks
chunks = []
for i in range(0, len(sorted_node_ids), CHUNK_SIZE):
    chunk_ids = sorted_node_ids[i:i + CHUNK_SIZE]
    chunk_nodes = [nodes[idx] for idx in chunk_ids]
    # Include only edges where BOTH source and dest are in this chunk
    chunk_edges = [(s,d,line) for s,d,line in edges if s in chunk_ids and d in chunk_ids]
    chunks.append((i, chunk_ids, chunk_nodes, chunk_edges))

# Generate .dot + .svg for each chunk
print(f"\nSplitting {len(sorted_node_ids)} instructions into {len(chunks)} chunks of ~{CHUNK_SIZE}...\n")

for chunk_idx, (start_idx, ids, node_lines, edge_lines) in enumerate(chunks):
    start_id = ids[0]
    end_id = ids[-1]
    filename = f"dag_{start_id:05d}-{end_id:05d}.dot"
    svgname = filename.replace(".dot", ".svg")
    filepath = os.path.join(OUTPUT_DIR, filename)
    svgpath = os.path.join(OUTPUT_DIR, svgname)

    with open(filepath, 'w') as f:
        f.write("digraph InstructionDAG {\n")
        f.write("  rankdir=TB;\n")
        f.write("  node [shape=box, style=rounded, fontsize=10];\n")
        f.write("  edge [fontsize=9];\n\n")
        for line in node_lines:
            f.write(f"  {line}\n")
        f.write("\n")
        for _, _, line in edge_lines:
            f.write(f"  {line}\n")
        f.write("}\n")

    # Render with sfdp (fast + scalable)
    cmd = f"sfdp -x -Goverlap=prism -Goutputorder=edgesfirst {filepath} -Tsvg -o {svgpath}"
    try:
        run_cmd(cmd)
        print(f"Generated {svgpath} ({len(ids)} nodes, {len(edge_lines)} edges)")
    except subprocess.CalledProcessError:
        print(f"Failed to render {svgpath}")

# Open first chunk
first_svg = os.path.join(OUTPUT_DIR, f"dag_{sorted_node_ids[0]:05d}-{sorted_node_ids[min(CHUNK_SIZE-1, len(sorted_node_ids)-1)]:05d}.svg")
print(f"\nOpening first chunk: {first_svg}")


# === Generate index.html ===
index_path = os.path.join(OUTPUT_DIR, "index.html")
with open(index_path, 'w') as f:
    f.write("<html><body><h2>biRISC-V DAG Chunks</h2><ul>\n")
    for i in range(len(chunks)):
        start_id = chunks[i][1][0]
        end_id = chunks[i][1][-1]
        svg_file = f"dag_{start_id:05d}-{end_id:05d}.svg"
        f.write(f'<li><a href="{svg_file}" target="graph">{svg_file}</a></li>\n')
    f.write("</ul></body></html>")
print(f"Index: {index_path}")