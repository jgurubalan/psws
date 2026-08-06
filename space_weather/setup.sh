#!/usr/bin/env bash
set -e

echo ""
echo "======================================"
echo "=== Pixi + Jupyter environment setup ==="
echo "======================================"
echo ""

########################################
# Progress helper
########################################
step() {
    echo ""
    echo "======================================"
    echo "➡️  $1"
    echo "======================================"
}

########################################
# Spinner (for long-running commands)
########################################
spin() {
    local pid=$1
    local msg=$2
    local spin='-\|/'

    i=0
    while kill -0 "$pid" 2>/dev/null; do
        i=$(((i+1)%4))
        printf "\r[%c] %s" "${spin:$i:1}" "$msg"
        sleep 0.2
    done
    printf "\r✔ %s\n" "$msg"
}

########################################
# 1. Ensure Pixi is available
########################################
step "Checking Pixi installation"

if ! command -v pixi >/dev/null 2>&1; then
    echo "Pixi not found. Installing..."
    curl -fsSL https://pixi.sh/install.sh | bash
fi

export PATH="$HOME/.pixi/bin:$PATH"

echo "Using Pixi: $(pixi --version)"

########################################
# 2. Initialize fresh Pixi project
########################################
step "Creating fresh Pixi project"

echo "Removing any existing Pixi configuration..."

rm -f pixi.toml
rm -f pixi.lock
rm -rf .pixi

echo "Initializing new Pixi project..."

pixi init

########################################
# 3. Add dependencies
########################################
step "Adding dependencies"

# Add Python first
pixi add "python=3.13.*"

# Add packages
pixi add \
    jupyter \
    notebook \
    jupyterlab \
    ipykernel \
    ipywidgets \
    numpy \
    pandas \
    matplotlib \
    scipy \
    tqdm \
    scikit-learn \
    seaborn \
    pyarrow \
    polars

########################################
# 4. Install environment
########################################
step "Installing Pixi environment"

pixi install &
spin $! "Resolving and installing environment"

########################################
# 5. Verify installation
########################################
step "Verifying environment"

echo "Python version:"
pixi run python --version

if ! pixi run python -c "import ipykernel" >/dev/null 2>&1; then
    echo ""
    echo "ERROR: ipykernel was not installed."
    echo "Environment setup failed."
    exit 1
fi

echo "✓ ipykernel is installed."

########################################
# 6. Register Jupyter kernel
########################################
step "Registering Jupyter kernel"

PROJECT_NAME=$(basename "$(pwd)")

# Create a Jupyter-safe kernel name
KERNEL_NAME=$(printf "%s" "$PROJECT_NAME" \
    | tr '[:upper:]' '[:lower:]' \
    | sed 's/[^[:alnum:]._-]/_/g')

KERNEL_NAME="pixi_${KERNEL_NAME}"

pixi run python -m ipykernel install \
    --user \
    --name "$KERNEL_NAME" \
    --display-name "Pixi (${PROJECT_NAME})"

########################################
# 7. Python information
########################################
step "Pixi Python information"

echo "Python executable:"
pixi run python -c "import sys; print(sys.executable)"

echo ""
echo "Python version:"
pixi run python --version

########################################
# 8. Save environment information
########################################
step "Saving environment information"

PROJECT_DIR=$(pwd)
PIXI_EXECUTABLE=$(command -v pixi)
PIXI_VERSION=$(pixi --version)
PYTHON_EXECUTABLE=$(pixi run python -c "import sys; print(sys.executable)")
PYTHON_VERSION=$(pixi run python --version)
ENV_PREFIX=$(pixi run python -c "import sys; print(sys.prefix)")

KERNEL_DIRECTORY="$(pixi run jupyter --data-dir)/kernels/$KERNEL_NAME"
KERNEL_JSON="$KERNEL_DIRECTORY/kernel.json"

OUTPUT_FILE="$PROJECT_DIR/pixi_environment_info.txt"

cat > "$OUTPUT_FILE" <<EOF
======================================
Pixi Environment Information
======================================

Generated:
$(date)

Project directory:
$PROJECT_DIR

--------------------------------------
Pixi
--------------------------------------
Executable:
$PIXI_EXECUTABLE

Version:
$PIXI_VERSION

Environment location:
$ENV_PREFIX

--------------------------------------
Python
--------------------------------------
Executable:
$PYTHON_EXECUTABLE

Version:
$PYTHON_VERSION

--------------------------------------
Jupyter Kernel
--------------------------------------
Kernel name:
$KERNEL_NAME

Kernel directory:
$KERNEL_DIRECTORY

Kernel specification:
$KERNEL_JSON

======================================
EOF

echo ""
echo "Environment information saved to:"
echo "$OUTPUT_FILE"

########################################
# DONE
########################################
echo ""
echo "======================================"
echo "✅ Setup complete"
echo "======================================"
echo "Kernel name: $KERNEL_NAME"
echo "Use this kernel in VS Code / Jupyter"
echo ""