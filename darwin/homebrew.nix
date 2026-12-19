{
  config,
  inputs,
  lib,
  username,
  ...
}:
{
  nix-homebrew = {
    enable = true;
    autoMigrate = true;
    user = username;
    mutableTaps = false;
    taps = with inputs; {
      "homebrew/homebrew-core" = homebrew-core;
      "homebrew/homebrew-cask" = homebrew-cask;
    };
  };

  homebrew = {
    enable = true;
    global.autoUpdate = false;
    casks = lib.mkAfter [ "thebrowsercompany-dia" ];
    taps = builtins.attrNames config.nix-homebrew.taps;
  };
}
