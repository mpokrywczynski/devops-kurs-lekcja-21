#!/bin/bash
# Generuje index.html z pliku CSV: ./generuj.sh dane.csv katalog
set -euo pipefail

INPUT="${1:?Podaj plik CSV}"
OUTPUT="${2:?Podaj katalog wyjściowy}"
mkdir -p "$OUTPUT"

{
  echo '<!DOCTYPE html><html lang="pl"><head><meta charset="utf-8">'
  echo '<title>Katalog usług</title></head><body>'
  echo '<h1>Katalog usług zespołu</h1>'
  echo '<table border="1"><tr><th>Usługa</th><th>Status</th><th>Właściciel</th></tr>'
  tail -n +2 "$INPUT" | while IFS=';' read -r name status owner; do
    printf '<tr><td>%s</td><td>%s</td><td>%s</td></tr>\n' "$name" "$status" "$owner"
  done
  echo '</table><p>Wygenerowano podczas budowania obrazu.</p></body></html>'
} > "$OUTPUT/index.html"
