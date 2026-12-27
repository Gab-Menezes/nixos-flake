# Spotlight launchers ("trampolines") for nix-installed GUI apps.
#
# home-manager puts apps in ~/Applications/Home Manager Apps as links into the
# nix store, and Spotlight does not index links. For each name in `apps` this
# builds a tiny real .app that only opens the linked one, and copies it into
# ~/Applications/Home Manager Trampolines, which Spotlight does index.
{ config, pkgs, lib, ... }:

let
  # Names as they appear in ~/Applications/Home Manager Apps, without ".app".
  apps = [
    "Brave Browser"
    "DataGrip"
    "Visual Studio Code"
    "qbittorrent"
    "mpv"
  ];

  linkedApps = "${config.home.homeDirectory}/${config.targets.darwin.linkApps.directory}";
  folder = "${config.home.homeDirectory}/Applications/Home Manager Trampolines";

  # The same set of apps home-manager links, read here for icons and versions.
  installed = pkgs.buildEnv {
    name = "home-manager-applications";
    paths = config.home.packages;
    pathsToLink = [ "/Applications" ];
  };

  trampolines = pkgs.runCommandLocal "trampolines" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    python3 ${./make-trampolines.py} \
      ${installed}/Applications \
      ${lib.escapeShellArg linkedApps} \
      $out \
      ${lib.escapeShellArg (builtins.toJSON apps)}
  '';
in
{
  home.activation.trampolines = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p ${lib.escapeShellArg folder}
    # No --times: files from the nix store carry a 1970 timestamp.
    run ${lib.getExe pkgs.rsync} --recursive --checksum --delete --perms --chmod=u+w \
      ${trampolines}/ ${lib.escapeShellArg (folder + "/")} \
      || warnEcho "could not update the Spotlight launchers in ${folder}"
  '';
}
