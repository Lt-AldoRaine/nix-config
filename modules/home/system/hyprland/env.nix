{ lib }:
let
  vars = [
    "XDG_SESSION_TYPE,wayland"
    "XDG_CURRENT_DESKTOP,Hyprland"
    "MOZ_ENABLE_WAYLAND,1"
    "ANKI_WAYLAND,1"
    "DISABLE_QT5_COMPAT,0"
    "NIXOS_OZONE_WL,1"
    "XDG_SESSION_TYPE,wayland"
    "XDG_SESSION_DESKTOP,Hyprland"
    "QT_AUTO_SCREEN_SCALE_FACTOR,1"
    "QT_QPA_PLATFORM,wayland;xcb"
    "QT_WAYLAND_DISABLE_WINDOWDECORATION,1"
    "ELECTRON_OZONE_PLATFORM_HINT,auto"
    "__GL_GSYNC_ALLOWED,0"
    "__GL_VRR_ALLOWED,0"
    "DISABLE_QT5_COMPAT,0"
    "DIRENV_LOG_FORMAT,"
    "WLR_DRM_NO_ATOMIC,1"
    "WLR_BACKEND,vulkan"
    "WLR_RENDERER,vulkan"
    "WLR_NO_HARDWARE_CURSORS,1"
    "XDG_SESSION_TYPE,wayland"
    "SDL_VIDEODRIVER,wayland,x11"
    "CLUTTER_BACKEND,wayland"
    "XCURSOR_THEME,Bibata-Modern-Ice"
    "XCURSOR_SIZE,24"
    "HYPRCURSOR_THEME,Bibata-Modern-Ice"
    "HYPRCURSOR_SIZE,24"
    "GTK_THEME,adw-gtk3-dark"
  ];

  splitFirst = s:
    let parts = lib.splitString "," s;
    in {
      name = builtins.head parts;
      value = lib.concatStringsSep "," (builtins.tail parts);
    };
in map (s: let v = splitFirst s; in { _args = [ v.name v.value ]; }) vars
