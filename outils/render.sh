#!/bin/bash
# Usage : outils/render.sh [nom ...]   (sans argument : tous les diagrammes)
# Rend diagrammes/<nom>.puml en PDF vectoriel et en PNG (pour Word, slides, logiciel UML en fond de calque).
cd "$(dirname "$0")/../diagrammes" || exit 1
JAR=../outils/plantuml.jar
if [ ! -f "$JAR" ]; then
  echo "Téléchargement de PlantUML 1.2024.7..."
  curl -sL -o "$JAR" https://github.com/plantuml/plantuml/releases/download/v1.2024.7/plantuml-1.2024.7.jar || exit 1
fi
noms=("$@"); [ ${#noms[@]} -eq 0 ] && noms=($(ls *.puml | sed 's/\.puml$//'))
for f in "${noms[@]}"; do
  java -Djava.awt.headless=true -jar "$JAR" -teps "$f.puml" 2>&1 | grep -v "Picked up"
  ps2pdf -dEPSCrop "$f.eps" "$f.pdf" && rm -f "$f.eps"
  java -Djava.awt.headless=true -jar "$JAR" -tpng "$f.puml" 2>&1 | grep -v "Picked up"
done
