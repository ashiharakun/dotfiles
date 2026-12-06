{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  userName,
  ...
}:
let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
in
{
  imports = [
    ./yazi.nix
    ./direnv.nix
  ];
  home = {
    stateVersion = "26.05";
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
    packages = with pkgs; [
      git
      eza
      jq
      gh
      ghq
      lazygit
      mise
      starship
      fzf
      sheldon
      zoxide
      yt-dlp
      pkgs-unstable.herdr
      ffmpeg
      plemoljp-nf
      rtk
      lua-language-server
      nil
      bash-language-server
    ];
  };

  programs = {
    home-manager.enable = true;
    git = {
      enable = true;
      settings = {
        user = {
          name = "ashiharakun";
          email = "github.reconcile469@passmail.net";
        };
        url."git@github.com:${userName}/".insteadOf = "https://github.com/${userName}/";
      };
    };
    neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      defaultEditor = true;
      sideloadInitLua = true;
    };
    zsh = {
      enable = true;
      profileExtra = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
        eval "$(/opt/homebrew/bin/brew shellenv)"
      '';
      initContent = lib.mkMerge [
        (lib.mkBefore (
          lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
            # Prefer Nix paths over Homebrew (macOS only)
            path=("/run/current-system/sw/bin" "/etc/profiles/per-user/${userName}/bin" "$HOME/.nix-profile/bin" $path)
          ''
        ))
        ''
          source "${dotfilesDir}/zsh/zshrc"
        ''
      ];
    };
  };

  xdg = {
    configFile = {
      "nvim" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/nvim";
        force = true;
        recursive = true;
      };
      "sheldon" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/sheldon";
        force = true;
        recursive = true;
      };
      # zsh-abbr は abbr add 時に mv でファイルを置き換えるため、ディレクトリごとリンクする
      "zsh-abbr" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/zsh-abbr";
        force = true;
      };
      "ghostty" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/ghostty";
        force = true;
        recursive = true;
      };
    };
  };
}
