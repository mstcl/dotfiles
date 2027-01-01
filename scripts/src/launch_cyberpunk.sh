#!/bin/bash

export PROTON_ENABLE_HDR=1
export PROTON_ENABLE_WAYLAND=1
export PROTON_NO_WM_DECORATION=0
export WINEDLLOVERRIDES="winmm=n,b"
export PROTON_HIDE_APU=1
export PROTON_USE_FSR4=1
export PROTON_USE_OPTISCALER=1
export PROTON_OPTISCALER_CONFIG="Menu.ShortcutKey=0x23"
export VKD3D_FRAME_RATE=90

exec game-performance mangohud "$@"
