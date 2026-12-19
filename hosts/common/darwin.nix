{
  inputs,
  config,
  lib,
  system,
  username,
  pkgs,
  ...
}:
let
  user = lib.escapeShellArg username;
  screenshots = "${config.users.users.${username}.home}/Documents/Screenshots";
  disabledHotkey =
    modifiers:
    lib.escapeShellArg (
      lib.generators.toPlist { escape = true; } (
        {
          enabled = false;
        }
        // lib.optionalAttrs (modifiers != null) {
          value = {
            type = "standard";
            parameters = [
              32
              49
              modifiers
            ];
          };
        }
      )
    );
in
{
  nix.settings.experimental-features = "nix-command flakes";
  nixpkgs = {
    config.allowUnfree = true;
    hostPlatform = lib.mkDefault "${system}";
    overlays = [ ];
  };

  system.stateVersion = 6;

  users.users.${username}.home = "/Users/${username}";
  system.primaryUser = "${username}";

  power.sleep.display = "never";

  security.pam.services.sudo_local = {
    reattach = true;
    touchIdAuth = true;
  };

  system.activationScripts = {
    preActivation.text = ''
      (
        screenshots=${lib.escapeShellArg screenshots}
        sudo -u ${user} -- mkdir -p "$screenshots"
        # Repair the old root-owned directory without following redirected paths.
        cd -P "$screenshots" || exit 1
        if [[ "$(pwd -P)" == "$screenshots" && "$(/usr/bin/stat -f %u .)" == 0 ]]; then
          /usr/sbin/chown ${user} .
        fi
      )
    '';
    postActivation.text = ''
      # Merge input source (60/61) and Spotlight (64/65) shortcuts with the user's other shortcuts.
      launchctl asuser "$(id -u ${user})" sudo -u ${user} -- defaults write \
        com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add \
        60 ${disabledHotkey null} \
        61 ${disabledHotkey null} \
        64 ${disabledHotkey 1048576} \
        65 ${disabledHotkey 1572864}
      sudo -u ${user} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';
  };

  system = {
    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToControl = true;
    };
    defaults = {
      finder.AppleShowAllFiles = true;
      loginwindow.GuestEnabled = false;
      screencapture.location = screenshots;
      screencapture.type = "png";

      dock = {
        persistent-apps = [ ];
        autohide = true;
        show-recents = false;
      };

      ".GlobalPreferences"."com.apple.mouse.scaling" = -1.0;

      NSGlobalDomain = {
        "com.apple.swipescrolldirection" = false;
        _HIHideMenuBar = true;
        AppleInterfaceStyle = "Dark";
        KeyRepeat = 1;
        InitialKeyRepeat = 10;
        ApplePressAndHoldEnabled = false;
      };

      CustomUserPreferences = {
        # OmniWM stores Square as 0.01 for standard windows and panels on macOS 26.4+.
        NSGlobalDomain = {
          NSConvolutionOverride1 = 0.01;
          NSConvolutionOverride2 = 0.01;
        };
        "com.raycast.macos" = {
          raycastGlobalHotkey = "Command-49";
        };
      };
    };
  };

  fonts.packages = [
    pkgs.nerd-fonts.fira-code
    pkgs.nerd-fonts.fira-mono
    pkgs.nerd-fonts.hack
    pkgs.nerd-fonts.jetbrains-mono
  ];

  services.jankyborders = {
    enable = true;
    # Borders probes Accessibility before reading ax_focus=off.
    package = pkgs.jankyborders.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/main.c \
          --replace-fail 'g_settings.ax_focus = ax_check_trust(true);' ""
      '';
    });
    style = "square";
    width = 3.0;
    active_color = "0xffffffff";
    inactive_color = "0x00000000";
  };

  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "uninstall";
      autoUpdate = true;
      upgrade = true;
    };
    global.autoUpdate = true;
    casks = [
      "desktoppr"
      "thebrowsercompany-dia"
    ];
    brews = [ ];
    taps = builtins.attrNames config.nix-homebrew.taps;
  };
}
