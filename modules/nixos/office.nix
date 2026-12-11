{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.my.modules.office.enable = lib.mkEnableOption "office documents edit";
  config = lib.mkIf config.my.modules.office.enable {
    # file managers and PDF viewer are in desktop.nix
    environment.systemPackages = with pkgs; [
      libreoffice-qt
      hunspell
      hunspellDicts.de_DE
      hunspellDicts.en_US
    ];
  };
}
