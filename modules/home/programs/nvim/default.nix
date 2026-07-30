{ lib, inputs, ... }:
let
  nixvimModule = inputs.nixvim.homeModules.nixvim;
in
{
  imports = [
    nixvimModule
    ./plugins
    ./options.nix
    ./keymaps.nix
  ];

  programs.nixvim.enable = lib.mkDefault true;
}
