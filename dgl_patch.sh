#!/bin/bash
# Patch DGL graphbolt to skip loading when library is missing
echo "Patching DGL graphbolt for compatibility..."
python3 << 'EOFPATCH'
import glob
import site
import os

site_packages = site.getsitepackages()[0]
graphbolt_init_path = os.path.join(site_packages, "dgl", "graphbolt", "__init__.py")
print(f"Looking for DGL graphbolt at: {graphbolt_init_path}")
if not os.path.exists(graphbolt_init_path):
    # Try user site-packages
    site_packages = site.getusersitepackages()
    graphbolt_init_path = os.path.join(site_packages, "dgl", "graphbolt", "__init__.py")

paths = glob.glob(graphbolt_init_path)

with open(graphbolt_init_path, 'r') as f:
    lines = f.readlines()

if lines and 'load_graphbolt()' in lines[-1]:
    lines[-1] = '# load_graphbolt()  # Disabled for ARM64 PyTorch 2.9.1 compatibility\n'
    with open(graphbolt_init_path, 'w') as f:
        f.writelines(lines)
    print(f"✓ Patched: {graphbolt_init_path}")

if not paths:
    print("⚠ No DGL installations found")
EOFPATCH