#!/bin/zsh
# Flattens simshots output into screenshots/raw/<name>-<lang>.png (iPad: <name>-ipad-<lang>.png),
# so each file is named after its Screenshot Studio screenshot ID. Run after `simshots`.
set -e
cd "${0:A:h}/.."
rm -rf screenshots/raw && mkdir -p screenshots/raw
for f in screenshots/*/*/light/*-portrait.png(N); do
    parts=("${(@s:/:)f}")
    lang=${parts[2]%%-*}
    device=$([[ ${parts[3]} == iPad* ]] && echo "-ipad" || echo "")
    cp "$f" "screenshots/raw/${${parts[5]}%-portrait.png}$device-$lang.png"
done
ls screenshots/raw | wc -l | xargs echo "screenshots/raw:"
