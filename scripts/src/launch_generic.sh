#!/bin/bash

export PROTON_ENABLE_HDR=0
export PROTON_ENABLE_WAYLAND=1
export PROTON_NO_WM_DECORATION=0
export PROTON_HIDE_APU=1

exec game-performance mangohud "$@"
