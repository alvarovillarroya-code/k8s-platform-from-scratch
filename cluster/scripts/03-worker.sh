#!/usr/bin/env bash
set -euo pipefail

echo ">> Unir al cluster"
bash /vagrant/join.sh

echo ">> $(hostname) unido"
