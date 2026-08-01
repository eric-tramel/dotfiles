{ config, pkgs, lib, claude-code, ... }:

let
  homebrewPrefix =
    if pkgs.stdenv.hostPlatform.system == "aarch64-darwin"
    then "/opt/homebrew"
    else "/usr/local";

  tmuxPlugins = {
    tmux-sessionx = pkgs.tmuxPlugins.mkTmuxPlugin {
      pluginName = "tmux-sessionx";
      version = "unstable-2024-11-04";
      src = pkgs.fetchFromGitHub {
        owner = "omerxx";
        repo = "tmux-sessionx";
        rev = "0711d0374fe0ace8fd8774396469ab34c5fbf360";
        hash = "sha256-9IhXoW9o/ftbhIree+I3vT6r3uNgkZ7cskSyedC3xG4=";
      };
      meta = {
        homepage = "https://github.com/omerxx/tmux-sessionx";
        description = "A Tmux session manager, with preview, fuzzy finding, and MORE";
        license = lib.licenses.gpl3;
        platforms = lib.platforms.unix;
        maintainers = with lib.maintainers; [ omerxx ];
      };
    };

    tmux-floax = pkgs.tmuxPlugins.mkTmuxPlugin {
      pluginName = "tmux-floax";
      version = "unstable-2024-11-04";
      src = pkgs.fetchFromGitHub {
        owner = "omerxx";
        repo = "tmux-floax";
        rev = "864ceb9372cb496eda704a40bb080846d3883634";
        hash = "sha256-vG8UmqYXk4pCvOjoSBTtYb8iffdImmtgsLwgevTu8pI=";
      };
      meta = {
        homepage = "https://github.com/omerxx/tmux-floax";
        description = "The missing floating pane for Tmux";
        license = lib.licenses.gpl3;
        platforms = lib.platforms.unix;
        maintainers = with lib.maintainers; [ omerxx ];
      };
    };
  };

in {
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "eric";
  home.homeDirectory = "/Users/eric";

  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [ claude-code.overlays.default ];

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    pkgs.claude-code
    pkgs.gh
    pkgs.hello
    pkgs.bat
    pkgs.zoxide
    pkgs.nerd-fonts.fira-code
    pkgs.fzf
    pkgs.oh-my-zsh
    pkgs.spaceship-prompt
    pkgs.jq
    pkgs.tree
    pkgs.chezmoi
    pkgs.gita
    pkgs.htop
    pkgs.imgcat
    pkgs.nodejs
    pkgs.bun
    pkgs.ripgrep
    pkgs.fd
    pkgs.ffmpeg
    pkgs.audacity
    pkgs.btop
    pkgs.uv
    pkgs.go
    pkgs.rustc
    pkgs.cargo
    pkgs.wget
    pkgs.aerospace
    pkgs.jankyborders
    pkgs.lazygit
    pkgs.ruby
    pkgs.rubyPackages.jekyll
    (pkgs.writeShellScriptBin "caffeine" ''
      set -euo pipefail

      usage() {
        cat <<'USAGE'
      Usage:
        caffeine [duration] [command...]
        caffeine off

      Keep this Mac awake using macOS caffeinate.

      Duration examples: 30m, 2h, 3600
      Without arguments, caffeine runs until interrupted.
      USAGE
      }

      duration_to_seconds() {
        local value multiplier

        case "$1" in
          ""|*[!0-9smhd]*) return 1 ;;
          *s) value="''${1%s}"; multiplier=1 ;;
          *m) value="''${1%m}"; multiplier=60 ;;
          *h) value="''${1%h}"; multiplier=3600 ;;
          *d) value="''${1%d}"; multiplier=86400 ;;
          *) value="$1"; multiplier=1 ;;
        esac

        case "$value" in
          ""|*[!0-9]*) return 1 ;;
        esac

        echo $((value * multiplier))
      }

      case "''${1:-}" in
        -h|--help|help)
          usage
          exit 0
          ;;
        off)
          /usr/bin/pkill -x caffeinate 2>/dev/null || true
          exit 0
          ;;
      esac

      if [ "$#" -gt 0 ] && seconds="$(duration_to_seconds "$1")"; then
        shift
        exec /usr/bin/caffeinate -dimsu -t "$seconds" "$@"
      fi

      exec /usr/bin/caffeinate -dimsu "$@"
    '')

    # TeX Live with pdflatex and standard CTAN packages
    # Using texliveMedium as base (~1.5GB) with extra common packages
    # For the full ~5GB distribution, replace with: pkgs.texliveFull
    (pkgs.texliveMedium.withPackages (ps: with ps; [
      latexmk        # Build tool for LaTeX
      biber          # Bibliography processor for biblatex
      biblatex       # Modern bibliography management
      collection-fontsrecommended
      collection-latexrecommended
      collection-mathscience   # Math and science packages
      collection-pictures      # Graphics packages (tikz, pgf, etc.)
      collection-publishers    # Journal/publisher styles
    ]))

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/eric/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    EDITOR = "nvim";
    HOMEBREW_PREFIX = homebrewPrefix;
    HOMEBREW_CELLAR = "${homebrewPrefix}/Cellar";
    HOMEBREW_REPOSITORY = homebrewPrefix;
    NPM_CONFIG_PREFIX = "${config.home.homeDirectory}/.npm-global";
    LANG = "en_US.UTF-8";
    LC_CTYPE = "en_US.UTF-8";
    # Avoid inheriting invalid locale values (for example C.UTF-8 on macOS).
    LC_ALL = "";

    # Shared Rust compilation cache across projects and agent worktrees.
    RUSTC_WRAPPER = "sccache";
    SCCACHE_DIR = "${config.home.homeDirectory}/.cache/sccache";
    SCCACHE_CACHE_SIZE = "20G";
  };

  home.sessionPath = [
    "${homebrewPrefix}/bin"
    "${homebrewPrefix}/sbin"
    "${config.home.homeDirectory}/.npm-global/bin"
    "${config.home.homeDirectory}/.cargo/bin"
  ];

  # Install Homebrew once when activating this profile on a new Mac.
  home.activation.installHomebrew = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -x "${homebrewPrefix}/bin/brew" ]; then
      echo "Installing Homebrew into ${homebrewPrefix}"
      # Home Manager activation starts with a Nix-only PATH, while the
      # Homebrew installer expects the standard macOS system tools. Keep the
      # override local so later activation phases continue using Nix tools.
      PATH="/usr/bin:/bin:/usr/sbin:/sbin:$PATH" \
        /bin/bash -c "$(/usr/bin/curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
  '';

  # Install/update codex from npm on every activation so we always have the latest
  home.activation.installCodex = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${pkgs.nodejs}/bin:$PATH"
    export NPM_CONFIG_PREFIX="${config.home.homeDirectory}/.npm-global"
    ${pkgs.nodejs}/bin/npm install -g @openai/codex@latest 2>/dev/null || true
  '';

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      caf = "caffeine";
      decaf = "caffeine off";
      godot = "open -a Godot";
    };
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
    };
    profileExtra = ''
      # Load secrets for login shells.
      source "$HOME/.secrets"
    '';
    initExtra = ''
      # Source Spaceship Prompt
      source ${pkgs.spaceship-prompt}/share/zsh/site-functions/prompt_spaceship_setup
      autoload -U promptinit; promptinit
      prompt spaceship

      export HOMEBREW_PREFIX="${homebrewPrefix}"
      export HOMEBREW_CELLAR="${homebrewPrefix}/Cellar"
      export HOMEBREW_REPOSITORY="${homebrewPrefix}"
      export PATH="${homebrewPrefix}/bin:${homebrewPrefix}/sbin:$PATH"
      export PATH="/Users/eric/.local/bin:$PATH"
      export PATH="/Users/eric/.bun/bin:$PATH"
    '';
  };

  programs.zoxide = {
    enable = true;
  };

  programs.neovim = {
    package = pkgs.neovim-unwrapped;
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
  };

  programs.tmux = {
    enable = true;
    baseIndex = 1;

    # Base settings in extraConfig (loaded BEFORE plugins)
    extraConfig = ''
      set-option -g default-terminal 'screen-256color'
      set-option -g terminal-overrides ',xterm-256color:RGB'
      set -g default-command zsh
      set -g detach-on-destroy off
      set -g escape-time 0
      set -g renumber-windows on
      set -g set-clipboard on
      set -g status-position top
      setw -g mode-keys vi
      setw -g automatic-rename on
      setw -g automatic-rename-format "#T"

      # Pane resize keybindings
      bind -r C-k resize-pane -U
      bind -r C-j resize-pane -D
      bind -r C-h resize-pane -L
      bind -r C-l resize-pane -R

      # Catppuccin status line (must be after catppuccin plugin loads)
      set -g status-left-length 100
      set -g status-right-length 100
      set -g status-left "#{E:@catppuccin_status_session}"
      set -g status-right "#{E:@catppuccin_status_directory}#{E:@catppuccin_status_date_time}"
    '';

    # Plugins with their extraConfig (options set BEFORE each plugin loads)
    plugins = [
      pkgs.tmuxPlugins.sensible
      pkgs.tmuxPlugins.tmux-fzf
      {
        plugin = tmuxPlugins.tmux-floax;
        extraConfig = ''
          set -g @floax-width '80%'
          set -g @floax-height '80%'
          set -g @floax-border-color 'magenta'
          set -g @floax-text-color 'blue'
          set -g @floax-bind 'p'
          set -g @floax-change-path 'true'
        '';
      }
      {
        plugin = tmuxPlugins.tmux-sessionx;
        extraConfig = ''
          set -g @sessionx-bind 'o'
          set -g @sessionx-zoxide-mode 'on'
        '';
      }
      {
        plugin = pkgs.tmuxPlugins.catppuccin;
        extraConfig = ''
          # Catppuccin v2.x configuration (options must be set before plugin loads)
          set -g @catppuccin_flavor 'mocha'
          set -g @catppuccin_window_status_style 'rounded'
          set -g @catppuccin_window_number_position 'right'
          set -g @catppuccin_window_text '#W'
          set -g @catppuccin_window_current_text '#W#{?window_zoomed_flag,(),}'
          set -g @catppuccin_date_time_text '%H:%M'
          set -g @catppuccin_directory_text '#{b:pane_current_path}'
        '';
      }
    ];
  };

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      user.name = "Eric W. Tramel";
      user.email = "eric.tramel@gmail.com";
    };
  };

  programs.fzf = {
    enable = true;
    defaultCommand = ''
    rg --files --follow --no-ignore-vcs --hidden -g "!{node_modules/*,.git/*}"
    '';
  };

  home.file."${config.xdg.configHome}/borders/bordersrc".text = ''
  #!/bin/bash

  options=(
      style=round
      width=4.0
      hidpi=on
      active_color=0xffebbc62
      inactive_color=0xff414550
  )

  borders "''${options[@]}"
  '';

  home.file."${config.xdg.configHome}/aerospace/aerospace.toml".text = ''
  after-startup-command = ['exec-and-forget /Users/eric/.nix-profile/bin/borders']

  start-at-login = true

  default-root-container-layout = 'tiles'
  default-root-container-orientation = 'auto'
  automatically-unhide-macos-hidden-apps = true

  [key-mapping]
  preset = 'qwerty'

  [gaps]
  inner.horizontal = 12
  inner.vertical =   12
  outer.left =       8
  outer.bottom =     8
  outer.top =        8
  outer.right =      8

  [mode.main.binding]
  alt-h = 'focus left'
  alt-j = 'focus down'
  alt-k = 'focus up'
  alt-l = 'focus right'

  alt-shift-h = 'move left'
  alt-shift-j = 'move down'
  alt-shift-k = 'move up'
  alt-shift-l = 'move right'

  alt-shift-minus = 'resize smart -50'
  alt-shift-equal = 'resize smart +50'


  alt-1 = 'workspace 1'
  alt-2 = 'workspace 2'
  alt-3 = 'workspace 3'
  alt-4 = 'workspace 4'
  alt-5 = 'workspace 5'
  alt-6 = 'workspace 6'
  alt-7 = 'workspace 7'
  alt-8 = 'workspace 8'
  alt-9 = 'workspace 9'

  alt-shift-1 = 'move-node-to-workspace 1'
  alt-shift-2 = 'move-node-to-workspace 2'
  alt-shift-3 = 'move-node-to-workspace 3'
  alt-shift-4 = 'move-node-to-workspace 4'
  alt-shift-5 = 'move-node-to-workspace 5'
  alt-shift-6 = 'move-node-to-workspace 6'
  alt-shift-7 = 'move-node-to-workspace 7'
  alt-shift-8 = 'move-node-to-workspace 8'
  alt-shift-9 = 'move-node-to-workspace 9'

  alt-tab = 'workspace-back-and-forth'

  alt-shift-semicolon = 'mode service'

  [mode.service.binding]
  alt-shift-h = ['join-with left', 'mode main']
  alt-shift-j = ['join-with down', 'mode main']
  alt-shift-k = ['join-with up', 'mode main']
  alt-shift-l = ['join-with right', 'mode main']
  '';

  home.file."${config.xdg.configHome}/ghostty/config".text = ''
  shell-integration = zsh
  title = " "
  macos-titlebar-style = hidden
  macos-titlebar-proxy-icon = hidden
  macos-window-shadow = false
  background-opacity = 0.85
  background-blur-radius = 40
  '';
}
