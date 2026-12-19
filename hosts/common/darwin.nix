{
  inputs,
  config,
  lib,
  system,
  username,
  pkgs,
  ...
}:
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
      mkdir -p /Users/${username}/Documents/Screenshots
    '';
    postActivation.text = ''
      # Following line should allow us to avoid a logout/login cycle when changing settings
      sudo -u ${username} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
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
      screencapture.location = "~/Documents/Screenshots";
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
        "com.apple.symbolichotkeys" = {
          AppleSymbolicHotKeys = {
            "60" = {
              # Disable '^ + Space' for selecting the previous input source
              enabled = false;
            };
            "61" = {
              # Disable '^ + Option + Space' for selecting the next input source
              enabled = false;
            };
            "64" = {
              # Disable 'Cmd + Space' for Spotlight Search
              enabled = false;
              value = {
                parameters = [
                  32
                  49
                  1048576
                ];
                type = "standard";
              };
            };
            "65" = {
              # Disable 'Cmd + Alt + Space' for Finder search window
              enabled = false;
              value = {
                parameters = [
                  32
                  49
                  1572864
                ];
                type = "standard";
              };
            };
          };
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
      cleanup = "zap";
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
