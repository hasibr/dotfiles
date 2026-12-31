#!/usr/bin/env bash
# Download the k9s catppuccin skins (https://github.com/catppuccin/k9s) into
# k9s/config/skins. The skins are committed, so this only runs if they are
# missing; delete the folder's catppuccin-*.yaml files to download the latest.
OUTPUT_DIR="${DOTFILES}/k9s/config/skins"
if compgen -G "$OUTPUT_DIR/catppuccin-*.yaml" >/dev/null; then
  printf "k9s catppuccin skins already present, skipping download.\n"
  exit 0
fi
mkdir -p "$OUTPUT_DIR"
curl -sL https://github.com/catppuccin/k9s/archive/main.tar.gz | tar x -C "$OUTPUT_DIR" --strip-components=2 k9s-main/dist
