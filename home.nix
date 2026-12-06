{
  config,
  lib,
  pkgs,
  ...
}: let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  configs = {
    hypr = "hypr";
    kitty = "kitty";
    lazygit = "lazygit";
    nvim = "nvim";
    niri = "niri";
    oh-my-posh = "oh-my-posh";
    stasis = "stasis";
    rofi = "rofi";
    waybar = "waybar";
  };
in {
  home.username = "dev";
  home.homeDirectory = "/home/dev";
  home.stateVersion = "26.05";

  home.sessionVariables = {
    POWERLINE_NERD_FONTS = "1";
    XCURSOR_THEME = "volantes_cursors";
    XCURSOR_SIZE = "24";
  };

  programs = {
    bat = {
      enable = true;
    };

    git = {
      enable = true;

      settings = {
        user = {
          name = "Devesh Mhatre";
          email = "deveshmhtr.mhatre92@gmail.com";
        };
      };

      signing = {
        key = "FBBE1B4C0B95A377";
        signByDefault = true;
      };
    };

    ssh = {
      enable = true;
      enableDefaultConfig = false;

      extraOptionOverrides = {
        IdentityAgent = "~/.bitwarden-ssh-agent.sock";
      };

      settings = {
        "DeveshMhatre" = {
          HostName = "github.com";
          User = "git";
          IdentityFile = "~/.ssh/id_rsa.pub";
          IdentitiesOnly = "yes";
        };

        "Pi" = {
          HostName = "192.168.68.115";
          User = "dietpi";
          Port = 23456;
          IdentityFile = "~/.ssh/id_rsa_pi.pub";
          IdentitiesOnly = "yes";
        };

        "Oldie" = {
          HostName = "192.168.68.116";
          User = "dietpi";
          Port = 23456;
          IdentityFile = "~/.ssh/id_rsa_pi.pub";
          IdentitiesOnly = "yes";
        };

        "Devesh" = {
          HostName = "192.168.68.116";
          User = "git";
          Port = 2222;
          IdentityFile = "~/.ssh/id_rsa_pi.pub";
          IdentitiesOnly = "yes";
        };
      };
    };

    bash = {
      enable = true;
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        cat = "bat";
        l = "lsd -la";
        lg = "lazygit";
        pbcopy = "wl-copy";
        pbpaste = "wl-paste";
        tmux = "tmux -u new-session -s lab";
        update = "sudo nixos-rebuild switch --impure --flake ~/dotfiles#itnava";
        v = "nvim";
      };

      envExtra = ''
        eval "$(devenv hook zsh)"
      '';

      profileExtra = ''
        # Launch Niri only on tty1 and if no other display server is running
        if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
          exec niri --session
        fi
      '';

      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "sudo"
          "z"
        ];
        theme = "";
      };

      history.size = 10000;
      history.ignoreAllDups = true;
      history.path = "$HOME/.zsh_history";
      history.ignorePatterns = ["rm *" "pkill *" "cp *"];
    };

    oh-my-posh = {
      enable = true;
      enableZshIntegration = true;
      configFile = "$HOME/.config/oh-my-posh/zen.toml";
    };

    fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    tmux = {
      enable = true;

      shortcut = "a";

      plugins = with pkgs; [
        tmuxPlugins.continuum

        {
          plugin = tmuxPlugins.dotbar;
          extraConfig = ''
            # tmux-dotbar config
            set -g @tmux-dotbar-position "top"
            set -g @tmux-dotbar-bold-current-window true
            set -g @tmux-dotbar-ssh-icon '󰌘'
            set -g @tmux-dotbar-ssh-icon-only false
            set -g @tmux-dotbar-ssh-enabled true
            set -g @tmux-dotbar-bg "default"
          '';
        }

        tmuxPlugins.resurrect
      ];

      extraConfig = ''
        # Use Alt-arrow keys to switch panes
        bind -n M-Left select-pane -L
        bind -n M-Right select-pane -R
        bind -n M-Up select-pane -U
        bind -n M-Down select-pane -D

        # Use Shift-arrow to keys to switch panes
        bind -n S-Left previous-window
        bind -n S-Right previous-window

        # Set easier window split keys
        bind-key v split-window -h
        bind-key h split-window -v

        # Easy config reload
        bind-key r source-file ~/.tmux.conf \; display-message "tmux.conf reloaded."

        # Enable True color support
        set -g default-terminal "tmux-256color"
        set -ag terminal-overrides ",xterm-256color:RGB"
        set -gq allow-passthrough on

        # Default terminal settings
        # set -g default-shell /bin/zsh
        set -g focus-events on
        set -g status-style bg=default
        set -g status-left-length 99
        set -g status-right-length 99
        set -g status-justify absolute-centre
        set-option -g renumber-windows on
        set -g base-index 1
        setw -g pane-base-index 1
      '';
    };
  };

  services = {
    syncthing = {
      enable = true;
    };
  };

  xdg.configFile =
    builtins.mapAttrs (name: subpath: {
      source = create_symlink "${dotfiles}/.config/${subpath}";
      recursive = true;
    })
    configs;

  home.packages = with pkgs; [
    # Core Desktop & Utilities
    kitty
    unzip
    thunar
    nwjs
    chromium
    koreader
    vlc

    # Terminal Utilities
    lsd

    # Wayland / compositor
    waybar
    swaybg
    hyprlock
    stasis
    rofi
    rofi-power-menu
    wl-clipboard
    cliphist
    grim
    slurp
    inotify-tools
    btop
    htop
    bluetui

    # Neovim and dependencies
    neovim
    lazygit
    ripgrep
    tree-sitter

    # Programming languages, LSPs, formatters and libs
    alejandra # Nix code formatter
    clang-tools
    devenv
    gcc
    lua-language-server
    nixd
    nodejs
    oxfmt
    rustup
    stylua
    vscode-css-languageserver
    vtsls

    # System & Applets
    dex # Autostart wrapper
    networkmanagerapplet # Provides nm-applet
    psmisc # Provides the 'killall' command

    # Lock Screen & Status Bar
    xss-lock # Screen locker watcher

    # Audio Control
    pulseaudio # Provides 'pactl' for volume/mute controls
    pavucontrol

    # Unstable Packages
    pi-coding-agent

    # Propreitary
    bitwarden-desktop
  ];

  home.pointerCursor = {
    name = "volantes_cursors"; # Or "volantes_light_cursors"
    package = pkgs.volantes-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  fonts.fontconfig.enable = true;

  home.file.".local/share/fonts/feather.ttf".source = "${dotfiles}/fonts/Icomoon-Feather.ttf";
}
