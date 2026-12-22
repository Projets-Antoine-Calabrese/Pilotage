#!/usr/bin/env bash
# Réapplique les corrections maison sur les outils copiés. Lancé par scripts/sync.sh après chaque mise à jour ;
# peut être relancé seul sans risque (une correction déjà en place est laissée telle quelle).
# Une correction = un fichier scripts/corrections/<nom>.patch, au format « git diff ».
# Contrôle strict exprès : si le texte voisin a changé à la source, la correction est à revoir, jamais devinée.
set -euo pipefail
cd "$(dirname "$0")/.."
echec=0; n=0
for p in scripts/corrections/*.patch; do
  [ -e "$p" ] || continue
  n=$((n+1))
  if git apply --check -R "$p" 2>/dev/null; then echo "Déjà en place : $p"
  elif git apply "$p"; then echo "Appliquée : $p"
  else
    echo "À REVOIR : $p ne s'applique plus (raison ci-dessus : l'outil a changé à la source ou a été retiré)." >&2
    echo "  Refaire la correction sur la nouvelle version, ou supprimer ce fichier si elle ne sert plus." >&2
    echec=1
  fi
done
[ "$n" -gt 0 ] || echo "Attention : aucune correction trouvée dans scripts/corrections/." >&2
exit "$echec"
