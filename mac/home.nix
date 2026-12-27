{ config, pkgs, pkgs-master, pkgs-mpv, inputs, pc, ... }:

{
  imports = [
    ../configs/mac/mpv
    ../configs/mac/trampolines
  ];

  nixpkgs.config.allowUnfree = true;

  home.username = pc.user;
  home.homeDirectory = "/Users/${pc.user}";
  home.shell.enableZshIntegration = true;
  home.stateVersion = "24.11"; # Please read the comment before changing.

  home.packages = with pkgs; [
    wget
    age
    sops
    cacert

    jq
    bottom
    btop
    ripgrep
    vim
    unzip
    rsync
    jetbrains.datagrip
    s5cmd
    flyctl
    awscli2
    yq-go
    infisical
    ffmpeg
    # pkgs.mpv segfaults on Sequoia; pinned, see nixpkgs-mpv in flake.nix
    pkgs-mpv.mpv
    qbittorrent
    pkgs-master.claude-code
    magic-wormhole
    gh
    atuin

    fluxcd
    kubectl
    kubelogin-oidc
    kubectl-tree
    kubectl-neat
    kubectl-ktop
    kubectl-view-secret
    kubectl-view-allocations
    kubectl-evict-pod
    kubecolor
    kubernetes-helm
    kubectx
    argocd
    opentofu
    eksctl
    ansible
    skopeo
    crane
    tmux
    google-cloud-sdk
    # cowsay

    uv
    # python313
    # python311
    # (python310.withPackages (ps: with ps; [ pip ]))
    # (python313.withPackages (ps: with ps; [ pip virtualenv ]))

    nil
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    ".config/ghostty/config".source = ../configs/mac/ghostty/config;
    ".config/ghostty/themes/Custom".source = ../configs/mac/ghostty/theme;
    ".config/atuin/config.toml".source = ../configs/atuin.toml;
  };

  home.sessionVariables = {
    EDITOR = "vim";
  };

  home.sessionPath = [
    "/Users/krea/.local/bin"
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.zsh = {
    enable = true;
    history = {
      append = true;
      extended = true;
      ignoreDups = true;
      share = true;
      save = 30000;
      size = 30000;
    };
    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
    };
    shellAliases = {
      k = "kubecolor";
      kn = "k neat get --";
      ls = "eza";
      ll = "eza -alBhog";
      grep = "rg";
      h = "history";
      find = "fd";
      cdsw = "cd ~/dev/nixos-flake";
      csw = "code ~/dev/nixos-flake";
      sw = "sudo darwin-rebuild switch --flake ~/dev/nixos-flake && sudo skhd -r && sudo yabai --load-sa";
      rcargo = "nix run nixpkgs#cargo --";
      vkc = "vim ~/.kube/config";
    };
    sessionVariables = {
      MY_TAILSCALE_HOST="gabriel-macbook-pro";
    };
    initContent = import ../configs/zshrc.nix + "\n" + import ../configs/zshrc-atuin.nix;
  };

  programs.vscode = {
    enable = true;
    # vscode 1.129.1 is broken on aarch64-darwin in nixos-unstable
    # (https://github.com/NixOS/nixpkgs/issues/543690); fix is only in master
    # so far. Revert to pkgs.vscode once the fix reaches nixos-unstable.
    package = pkgs-master.vscode;

    profiles.default = {
      # VS Code comes from nix, so its own updater can only fail, and it asks
      # for the admin password while trying.
      enableUpdateCheck = false;
      extensions = with pkgs.vscode-extensions; [
        vscode-icons-team.vscode-icons
        usernamehw.errorlens
        vadimcn.vscode-lldb
        fill-labs.dependi
        mkhl.direnv
        tamasfe.even-better-toml
        mhutchie.git-graph
        oderwat.indent-rainbow
        jnoortheen.nix-ide
        rust-lang.rust-analyzer
        gruntfuggly.todo-tree
        zhuangtongfa.material-theme
        eamodio.gitlens
        svelte.svelte-vscode
        charliermarsh.ruff
        #ms-python.python
        #ms-python.debugpy
        # github.copilot
        # dbaeumer.vscode-eslint

        ms-vscode-remote.remote-ssh
        ms-vscode-remote.remote-ssh-edit
        golang.go
        #ms-vscode.remote-explorer
      ];
      userSettings = {
        "workbench.colorTheme" = "One Dark Pro Darker";
        "workbench.iconTheme" = "vscode-icons";
        "files.autoSave" = "afterDelay";
    
        "rust-analyzer.inlayHints.parameterHints.enable" = false;
        "rust-analyzer.inlayHints.chainingHints.enable" = false;
        "rust-analyzer.inlayHints.typeHints.enable" = false;
        "rust-analyzer.debug.engine" = "vadimcn.vscode-lldb";
        # "rust-analyzer.cargo.extraEnv" = {
        #     "LIBTORCH_USE_PYTORCH" = "1";
        # };
    
        "git.confirmSync" = false;
        "nix.enableLanguageServer" = true;
        "window.zoomLevel" = 2;
      };
      keybindings = import ../configs/mac/vscode-keybindings.nix;
    };
  };
  programs.git = {
    enable = true;
    settings = {
      user = {
        email = "gaha204@hotmail.com";
        name = "Gabriel";
      };
      pull.rebase = true;
      rebase.autoStash = true;
      alias.sync = "!git pull --rebase && git push";
    };
  };
  programs.fastfetch = {
    enable = true;
    settings = import ../configs/fastfetch.nix;
  };
  programs.htop = {
    enable = true;
    settings = import ../configs/htop.nix;
  };
  programs.eza = {
    enable = true;
    git = true;
  };
  programs.fd = {
    enable = true;
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  programs.nix-index = {
    enable = true;
  };
  programs.chromium = {
    enable = true;
    package = pkgs.brave;
    extensions = [
      { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # ublock origin
      { id = "nngceckbapebfimnlniiiahkandclblb"; } # bitwarden
      { id = "eimadpbcbfnmbkopoojfekhnkhdbieeh"; } # dark reader
      { id = "ponfpcnoihfmfllpaingbgckeeldkhle"; } # enhance for youtube
      { id = "mnjggcdmjocbbbhaepdhchncahnbgone"; } # sponsorblock
      { id = "hehggadaopoacecdllhhajmbjkdcmajg"; } # chatgpt
    ];
  };

  # programs.ghostty = {
  #   enable = true;
  #   settings = import ../configs/ghostty/ghostty.nix;
  #   themes = import ../configs/ghostty/themes.nix;
  # };
  # programs.keychain = {
  #   enable = true;
  #   keys = [
  #     "github"
  #   ];
  # };
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
  };

  nix.registry.self.flake = inputs.self;
}
