#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/_common.sh"

log 'Setting up Voxtype'
model="$(voxtype config get parakeet.model)"
voxtype setup --download --model "$model"
