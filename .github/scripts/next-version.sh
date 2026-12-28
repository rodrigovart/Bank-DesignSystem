#!/bin/bash
# Imprime a próxima versão: a do arquivo VERSION, se for maior que a última tag.
# Senão, a última tag com o número final aumentado em 1.
set -euo pipefail

package=$(sed -nE 's/^([0-9]+\.[0-9]+\.[0-9]+)$/\1/p' VERSION | head -n 1)
[ -n "$package" ] || { echo "VERSION não está no formato 1.2.3" >&2; exit 1; }

last=$(git tag --list 'v*' --sort=-v:refname | sed -nE 's/^v([0-9]+\.[0-9]+\.[0-9]+)$/\1/p' | sed -n 1p)
[ -n "$last" ] || { echo "$package"; exit; }

IFS=. read -r p1 p2 p3 <<< "$package"
IFS=. read -r l1 l2 l3 <<< "$last"
if (( p1 > l1 || (p1 == l1 && (p2 > l2 || (p2 == l2 && p3 > l3))) )); then
  echo "$package"
else
  echo "$l1.$l2.$((l3 + 1))"
fi
