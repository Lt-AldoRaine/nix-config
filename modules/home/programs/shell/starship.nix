{ lib, ... }: {
  stylix.targets.starship.enable = false;

  programs.starship = {
    enable = lib.mkDefault true;
    settings = builtins.fromTOML (builtins.readFile ./no-empty-icons.toml);
  };
}
