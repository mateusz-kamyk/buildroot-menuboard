# Cog kiosk environment
export XDG_RUNTIME_DIR=/tmp/runtime-root
[ -d "$XDG_RUNTIME_DIR" ] || { mkdir -p "$XDG_RUNTIME_DIR" && chmod 0700 "$XDG_RUNTIME_DIR"; }

export COG_PLATFORM_NAME=drm
export WPE_DRM_DEVICE=/dev/dri/card1
