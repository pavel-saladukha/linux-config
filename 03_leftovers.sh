#!/bin/bash
set -u

status=0

for uuid in \
    AlphabeticalAppGrid@stuarthayhurst \
    blur-my-shell@aunetx \
    PrivacyMenu@stuarthayhurst \
    nightthemeswitcher@romainvigier.fr \
    appindicatorsupport@rgcjonas.gmail.com \
    tilingshell@ferrarodomenico.com; do
    gnome-extensions enable "$uuid" || status=1
done
exit "$status"
