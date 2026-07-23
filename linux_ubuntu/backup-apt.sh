#!/usr/bin/env bash
# Capture manually-installed apt packages (not the full dpkg dump — that ties
# the list to one Ubuntu release and drags in the entire base system).
set -euo pipefail

apt-mark showmanual > "$(dirname "${BASH_SOURCE[0]}")/manual-packages.txt"
echo "==> wrote linux_ubuntu/manual-packages.txt ($(wc -l < "$(dirname "${BASH_SOURCE[0]}")/manual-packages.txt") packages)"
