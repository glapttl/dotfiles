#
# ~/.bash_profile
#

export QT_QPA_PLATFORM=wayland
export QT_QPA_PLATFORMTHEME=qt6ct

[[ -f ~/.bashrc ]] && . ~/.bashrc
if [ -z "$WAYLAND_DISPLAY" ] && \
   [ "$(tty)" = "/dev/tty1" ]; then
    exec niri
fi
