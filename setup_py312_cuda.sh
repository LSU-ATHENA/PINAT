#!/bin/bash
# Setup script for PINAT with Python 3.12 and CUDA 13.0

set -e

echo "=========================================="
echo "PINAT Python 3.12 + CUDA 13.0 Setup"
echo "=========================================="

# Check if conda is available
if ! command -v conda &> /dev/null; then
    echo "Error: Conda not found. Please install Anaconda/Miniconda first."
    exit 1
fi

ENV_NAME="test_pinat_py312"

# Create conda environment if it doesn't exist
if ! conda env list | grep -q "^$ENV_NAME "; then
    echo "Creating conda environment: $ENV_NAME"
    conda create -y -n $ENV_NAME python=3.12
else
    echo "Environment $ENV_NAME already exists"
fi

# Activate environment
echo "Activating environment: $ENV_NAME"
source $(conda info --base)/etc/profile.d/conda.sh
conda activate $ENV_NAME

# Install PyTorch with CUDA 13.0
echo "Installing PyTorch 2.9.1 with CUDA 13.0..."
pip install torch==2.9.1 --index-url https://download.pytorch.org/whl/cu130

# Install other dependencies
echo "Installing other dependencies from requirements.txt..."
pip install -r requirements.txt

# Verify installation
echo ""
echo "=========================================="
echo "Verification"
echo "=========================================="
python << 'EOF'
import torch
print(f"✓ PyTorch: {torch.__version__}")
print(f"✓ CUDA available: {torch.cuda.is_available()}")
if torch.cuda.is_available():
    print(f"✓ GPU: {torch.cuda.get_device_name(0)}")
import numpy
print(f"✓ NumPy: {numpy.__version__}")
import pandas
print(f"✓ Pandas: {pandas.__version__}")
print(f"✓ Setup complete!")
EOF

echo ""
echo "Setup completed successfully!"

conda activate $ENV_NAME

bash dgl_patch.sh