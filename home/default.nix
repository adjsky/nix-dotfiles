{ pkgs, config, ... }:
{
  # Internal compatibility configuration for home-manager, don't change this!
  home.stateVersion = "23.05";

  targets.darwin = {
    linkApps = {
      enable = false;
    };
    copyApps = {
      enable = true;
      enableChecks = false;
    };
  };

  sops = {
    age.keyFile = "${config.home.homeDirectory}/Library/Application Support/sops/age/keys.txt";
    defaultSopsFile = ../secrets/darwin.yaml;
    secrets = {
      "gitconfig/work" = { };
      "gitconfig/pers" = { };
      "ssh/work/private_key" = { };
      "ssh/pers/private_key" = { };
    };
  };

  xdg.configFile =
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/nix-dotfiles/home/config";
    in
    {
      "zed".source = "${dotfiles}/zed";
      "wezterm".source = "${dotfiles}/wezterm";
    };

  home.packages = with pkgs; [
    nixd
    nixfmt
    deno
    nodejs_24
    devbox
    direnv
    go
    cargo
    rustc
    rustfmt
    rustPlatform.rustLibSrc
    gleam
    beam29Packages.erlang
    beam29Packages.elixir_1_20
    rebar3
    sops
    age
    just
    just-lsp
    bruno
    pnpm
    php84
    php84Packages.composer
    libargon2
    caddy
    rclone
    shellcheck
    shfmt
    laravel
    sqlite
    process-compose
    tilt
    nelm
    yq-go
    bat
    frankenphp
    dust
    podman
    commitizen
    nix-sweep
    vsce
    github-cli
    python314
    android-studio
    burpsuite
  ];

  home.file = with config.lib.file; {
    "Programming/pers/.gitconfig".source =
      mkOutOfStoreSymlink
        config.sops.secrets."gitconfig/pers".path;
    "Programming/work/.gitconfig".source =
      mkOutOfStoreSymlink
        config.sops.secrets."gitconfig/work".path;
  };

  home.sessionVariables = {
    CAPACITOR_ANDROID_STUDIO_PATH = "${pkgs.android-studio}/Applications/Android Studio.app";
    RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
  };

  programs = {
    # Let home-manager install and manage itself.
    home-manager.enable = true;

    zsh = import ./programs/zsh.nix { inherit config; };
    git = import ./programs/git.nix;
    wezterm = import ./programs/wezterm.nix;
    neovim = import ./programs/nvim.nix { inherit pkgs; };
    ssh = import ./programs/ssh.nix { inherit config; };
    vscode = import ./programs/vscode.nix;
  };

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };
}
