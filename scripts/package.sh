#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
ZIP_NAME="iac-ml-aws.zip"
rm -f "$ZIP_NAME"
zip -r "$ZIP_NAME" . -x ".git/*" "*.terraform/*" "*.terraform.lock.hcl" "**/.DS_Store"
echo "Gerado: $ZIP_NAME"
