# mpv config for macOS. mpv reads ~/.config/mpv here, same as on Linux.
#
# mpv.conf, input.conf, scripts/ and shaders/ are a copy of my mpv-files repo
# (written for Windows), with these changes to the two .conf files:
#   - shader lists and sub-file-paths use ':' between entries instead of ';'.
#     mpv splits path lists on ':' everywhere but Windows, so a ';' list is
#     read as one long filename and nothing loads. Mind this when copying
#     changes over from mpv-files.
#   - screenshot-directory points at the macOS desktop.
#   - sub-ass-vsfilter-blur-compat (removed from mpv) and the HDR profile's
#     gpu-api=d3d11 are dropped; this mpv rejects both.
# The hydration-reminder and data-tracker scripts are left out.
# simple-mpv-webui (phone remote in a browser) is added on top; see webui below.
{ pkgs, pkgs-mpv, lib, ... }:

let
  # The sub-font set in mpv.conf. Not in nixpkgs: pkgs.andika is the newer
  # "Andika" family, which does not answer to this name.
  andikaNewBasic = pkgs.fetchzip {
    url = "https://software.sil.org/downloads/r/andika/AndikaNewBasic-5.500.zip";
    hash = "sha256-mf3hRfeGd4y8464c5LvEr+iXG50Rn1HXFa7vrYxlvck=";
  };

  # simple-mpv-webui needs luasocket. nixpkgs hands mpv its location through the
  # wrapper around bin/mpv, but a file opened from Finder starts mpv.app without
  # that wrapper, so the location is written into the script instead.
  lua = pkgs-mpv.mpv-unwrapped.luaEnv;
  luaVersion = lua.lua.luaversion;
  webui = pkgs-mpv.mpvScripts.simple-mpv-webui.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      printf '%s\n' \
        'package.path = "${lua}/share/lua/${luaVersion}/?.lua;" .. package.path' \
        'package.cpath = "${lua}/lib/lua/${luaVersion}/?.so;" .. package.cpath' \
        | cat - main.lua > main.lua.new
      mv main.lua.new main.lua
    '';
  });

  # ~/.config/mpv/scripts as one directory: my scripts plus webui.
  scripts = pkgs.runCommandLocal "mpv-scripts" { } ''
    mkdir $out
    cp ${./scripts}/*.lua $out/
    ln -s ${webui}/share/mpv/scripts/webui $out/webui
  '';
in
{
  # Linked entry by entry so ~/.config/mpv itself stays a normal directory mpv
  # can write to.
  home.file = {
    ".config/mpv/mpv.conf".source = ./mpv.conf;
    ".config/mpv/input.conf".source = ./input.conf;
    ".config/mpv/scripts".source = scripts;
    ".config/mpv/script-opts/webui.conf".source = ./script-opts/webui.conf;
    ".config/mpv/shaders".source = ./shaders;

    # mpv loads every font in ~/.config/mpv/fonts for subtitles, so the font
    # does not need a system install.
    ".config/mpv/fonts/AndikaNewBasic-R.ttf".source = "${andikaNewBasic}/AndikaNewBasic-R.ttf";
    ".config/mpv/fonts/AndikaNewBasic-B.ttf".source = "${andikaNewBasic}/AndikaNewBasic-B.ttf";
    ".config/mpv/fonts/AndikaNewBasic-I.ttf".source = "${andikaNewBasic}/AndikaNewBasic-I.ttf";
    ".config/mpv/fonts/AndikaNewBasic-BI.ttf".source = "${andikaNewBasic}/AndikaNewBasic-BI.ttf";
  };

  # Open .mkv files with mpv. macOS keeps this in its Launch Services database,
  # not in a file, so it is set with duti on every activation.
  # The setting names mpv by bundle id (io.mpv), and macOS launches the newest
  # mpv.app it knows under that id, old nix store copies included. If a broken
  # newer build is still around, unregister it with `lsregister -u <mpv.app>`.
  home.activation.mpvOpensMkv = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${pkgs.duti}/bin/duti -s io.mpv .mkv all \
      || warnEcho "could not make mpv the default app for .mkv files"
  '';
}
