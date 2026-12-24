{
  config,
  lib,
  system,
  username,
  pkgs,
  ...
}:
let
  inherit (lib) mkDefault;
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
  imports = [ ./homebrew.nix ];

  nix = {
    settings.experimental-features = "nix-command flakes";
    gc.interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 15;
    };
    optimise.automatic = true;
  };

  nixpkgs = {
    config.allowUnfree = true;
    hostPlatform = mkDefault system;
  };

  users.users.${username}.home = "/Users/${username}";

  power.sleep.display = mkDefault "never";

  security.pam.services.sudo_local = {
    reattach = true;
    touchIdAuth = true;
  };

  system = {
    stateVersion = 6;
    primaryUser = username;

    activationScripts = {
      preActivation.text = ''
        sudo -u ${user} -- mkdir -p ${lib.escapeShellArg screenshots}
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

    keyboard = {
      enableKeyMapping = mkDefault true;
      remapCapsLockToControl = mkDefault true;
    };
    defaults = {
      finder.AppleShowAllFiles = mkDefault true;
      loginwindow.GuestEnabled = false;
      screencapture.location = screenshots;
      screencapture.type = "png";

      dock = {
        persistent-apps = mkDefault [ ];
        autohide = mkDefault true;
        show-recents = mkDefault false;
      };

      ".GlobalPreferences"."com.apple.mouse.scaling" = mkDefault (-1.0);

      NSGlobalDomain = {
        "com.apple.swipescrolldirection" = mkDefault false;
        _HIHideMenuBar = mkDefault true;
        AppleInterfaceStyle = mkDefault "Dark";
        KeyRepeat = mkDefault 1;
        InitialKeyRepeat = mkDefault 10;
        ApplePressAndHoldEnabled = mkDefault false;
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
    enable = mkDefault true;
    # Borders probes Accessibility before reading ax_focus=off.
    package = pkgs.jankyborders.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/main.c \
          --replace-fail 'g_settings.ax_focus = ax_check_trust(true);' ""
      '';
    });
    style = mkDefault "square";
    width = mkDefault 3.0;
    active_color = mkDefault "0xffffffff";
    inactive_color = mkDefault "0x00000000";
  };
}
