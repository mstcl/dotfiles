#!/usr/bin/env bash

set -euo pipefail

tempdir=$(mktemp -d)
cd "$tempdir"
git clone https://aur.archlinux.org/it87-dkms-git.git || true
cd "$tempdir"/it87-dkms-git
makepkg -si
