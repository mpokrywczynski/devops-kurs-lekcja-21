#!/bin/bash
# Buduje obraz jednym poleceniem: ./zbuduj.sh [wersja]
set -euo pipefail

VERSION="${1:-1.0.0}"
cd "$(dirname "$0")"
GIT_SHA="$(git rev-parse --short HEAD)"

docker build \
  --build-arg VERSION="$VERSION" \
  --build-arg GIT_SHA="$GIT_SHA" \
  -t "katalog-uslug:$VERSION" .
