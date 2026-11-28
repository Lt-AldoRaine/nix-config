{ lib, ... }: {
  programs.nixvim = {
    colorschemes.base16 = {
      enable = true;
      colorscheme = "tokyo-night-dark";
    };

    # Transparent background (main + sign column).
    highlightOverride = {
      Normal.bg = "none";
      NormalFloat.bg = "none";
      SignColumn.bg = "none";
    };
  };
}
