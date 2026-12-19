{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Pinned to yabai 7.1.16 on purpose. This is the LAST nixpkgs commit before
    # the package switched its source from koekeishiya/yabai (original) to the
    # asmvik/yabai fork (happened in the 7.1.16 -> 7.1.17 bump). The fork's 7.1.17
    # regressed scripting-addition injection ("could not spawn remote thread:
    # (os/kern) protection failure"), and the documented workaround is rolling
    # back to exactly 7.1.16 (see asmvik/yabai#2747). 7.1.16's SA is known-good on
    # Sequoia <=15.6 (current machine). Newer yabai (7.1.17+) mostly targets
    # macOS 26/Tahoe, which we don't run. Unstable also now BUILDS yabai from
    # source (nixpkgs 2026-06-04) instead of using the signed release binary,
    # which is an extra SA-breakage risk on Apple Silicon.
    # When forced onto macOS 26+: bump to the last *prebuilt* 7.1.25 commit
    # (nixpkgs 8459e001cacf), not nixos-unstable's build-from-source.
    nixpkgs-yabai.url = "github:NixOS/nixpkgs/116036d574992ee61d97d16c4b065dca3f871974";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";
    # Pinned for mpv 0.41.0. mpv 0.42.0 in nixos-unstable (and nixos-26.11) is
    # built with a newer Swift toolchain that calls swift_coroFrameAlloc, which
    # the system Swift runtime on Sequoia 15.6 (current machine) does not have.
    # It segfaults on any playback (null call from MenuBar.init at startup);
    # only --version / --help survive. This commit is nixpkgs-26.05-darwin
    # (2026-12-18), where mpv is still built with Swift 5.10; that build was
    # tested working on this machine.
    # Go back to pkgs.mpv once this prints nothing for unstable's build:
    #   nm -m <mpv>/Applications/mpv.app/Contents/MacOS/mpv | grep coroFrameAlloc
    nixpkgs-mpv.url = "github:NixOS/nixpkgs/ef82429495c633bdcd2021b0b42256d16ac9dffe";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # hyprland.url = "github:hyprwm/Hyprland";
  };

  outputs = { self, nixpkgs, nix-darwin, ... }@inputs: 
  let
    nixosPc = {
      host = "nixos";
      user = "gabriel";
      system = "x86_64-linux";
    };

    macPc = {
      host = "mac";
      user = "krea";
      system = "aarch64-darwin";
    };
  in
    {
      nixosConfigurations = {
        ${nixosPc.host} = nixpkgs.lib.nixosSystem {
          specialArgs = { 
            system = nixosPc.system;
            pc = nixosPc;
            inherit inputs;
          };
          modules = [ ./nixos/configuration.nix ];
        };
      };
      darwinConfigurations = {
        ${macPc.host} = nix-darwin.lib.darwinSystem {
          system = macPc.system;
          specialArgs = {
            system = macPc.system;
            pc = macPc;
            inherit inputs;
            pkgs-yabai = import inputs.nixpkgs-yabai { system = macPc.system; };
            pkgs-master = import inputs.nixpkgs-master { system = macPc.system; config.allowUnfree = true; };
            pkgs-mpv = import inputs.nixpkgs-mpv { system = macPc.system; };
          };
          modules = [ ./mac/configuration.nix ];
        };
      };

      templates = {
        rust = {
          description = "Rust shell dev environment";
          path = ./templates/rust;
        };
        r = {
          description = "R shell dev environment";
          path = ./templates/r;
        };
        java = {
          description = "Java shell dev environment";
          path = ./templates/java;
        };
        go = {
          description = "Go shell dev environment";
          path = ./templates/go;
        };
      };
    };
}