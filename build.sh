#!/usr/bin/env bash
# Build releases/panel-volume.plasmoid from the package/ folder.
set -euo pipefail
cd "$(dirname "$0")/package"
mkdir -p ../releases
rm -f ../releases/panel-volume.plasmoid
zip -qr ../releases/panel-volume.plasmoid metadata.json contents
echo "Built releases/panel-volume.plasmoid"
