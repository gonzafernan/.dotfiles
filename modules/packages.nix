{ pkgs, pkgsUnstable, ... }:

{
  home.packages = with pkgs; [
    xclip
    lazygit
    nerd-fonts.jetbrains-mono
    typst
    pkgsUnstable.python3
  ];

  fonts.fontconfig.enable = true;
}
