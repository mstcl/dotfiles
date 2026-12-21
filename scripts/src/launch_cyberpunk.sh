#!/bin/bash

export PROTON_ENABLE_HDR=1
export PROTON_ENABLE_WAYLAND=1
export PROTON_NO_WM_DECORATION=0
export WINEDLLOVERRIDES="winmm=n,b"
# export LOW_LATENCY_LAYER=1
export VK_LAYER_MESA_anti_lag=1
# export PROTON_LOG=1

exec game-performance mangohud "$@"
