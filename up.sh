#!/bin/bash

NVTOOLKIT="nvidia-container-toolkit"
MODE=".llm-mode"
LLM_MODE_NVIDIA="NVIDIA-GPU"
LLM_MODE_CPU="CPU"
rm -rf "$MODE"

create_env() {
    if [[ ! -f ".env" ]]; then
        echo "Generating API key for open-terminal"
        if command -v openssl >/dev/null 2>&1; then
            openssl rand -hex 24 &> .env
        else
            echo "openssl is NOT installed, try \"sudo apt install openssl\""
            exit 1
        fi
    fi
}

if command -v "$NVTOOLKIT" >/dev/null 2>&1; then
    if "$NVTOOLKIT" --version >/dev/null 2>&1; then
        echo "✅ '$NVTOOLKIT' installed"
        echo "Running on NVIDIA GPU"
        echo "$LLM_MODE_NVIDIA" &> "$MODE"
        create_env
        docker-compose -f docker-compose-nvidia.yml up -d
    fi
else
    echo "Here is no $NVTOOLKIT installed, no NVIDIA is supported"
    echo "Running on CPU"
    echo "$LLM_MODE_CPU" &> "$MODE"
    create_env
    docker-compose -f docker-compose.yml up -d
fi
