* Copy and paste `/etc/nixos/hardware-configuration.nix` at `./nixos/hardware-configuration.nix`
* Copy and paste sops key at `/home/nixos/.config/sops/age/keys.txt`
    * IDK exactly if `/run/secrets.d/age-keys.txt` needs to be managed manually
* `sudo nixos-rebuild switch --flake .#nixos`
    * Rebuilds nix system and make it available
* `sudo nixos-rebuild boot --flake .#nixos`
    * Rebuilds nix system and make it available on the next boot
* `sudo nix flake update`
    * Update the flake dependencies
* `sudo nix-channel --update`
    * Update all channels
* `sudo nix-collect-garnage --delete-older-than <n>d`
    * Delete 
* `nix-shell` or `nix shell`
    * Creates a temporary shell with this pkgs
    * `-p <pkgs>` or `nixpkgs#<pkgs>`
    * `--pure`
    * `--run <cmd>` or `-c <cmd>`
* `systemctl --user <enable|start> auto-fix-vscode-server.service`
    * Fixes vscode-remote
* `nix registry add self /home/nixos/dev/nixos-flake`
    * Add this folder as a registry for templates


* Bootstrap
```
1. sudo nano /etc/nixos/configuration.nix
2. Add: nix.settings.experimental-features = [ "nix-command" "flakes" ];
3. sudo nixos-rebuild switch
4. nix shell nixpkgs#git nixpkgs#bitwarden
5. bitwarden
6. mkdir -p ~/.config/sops/age && nano ~/.config/sops/age/keys.txt
8. cd && mkdir dev && cd dev
9. git clone https://github.com/Gab-Menezes/nixos-flake.git && cd nixos-flake
10. git checkout unify
11. rm nixos/hardware-configuration.nix
12. sudo cp /etc/nixos/hardware-configuration.nix ./nixos && sudo chown gabriel:users ./nixos/hardware-configuration.nix
13. sudo nixos-rebuild boot --flake .#nixos
14. git remote set-url origin git@github.com:Gab-Menezes/nixos-flake.git
```

* Clean
```
nix-env --list-generations

nix-collect-garbage  --delete-old

nix-collect-garbage  --delete-generations 1 2 3

# recommeneded to sometimes run as sudo to collect additional garbage
sudo nix-collect-garbage -d

# As a separation of concerns - you will need to run this command to clean out boot
sudo /run/current-system/bin/switch-to-configuration boot
```

* Clean up stale skhd / yabai Accessibility entries (macOS)
    * Every rebuild that bumps skhd/yabai gives the binary a new `/nix/store/<hash>/bin/...`
      path. macOS TCC grants Accessibility per-path, so each new hash creates a fresh
      entry and the old ones are never removed -> the list keeps growing.
    * The system TCC database (`/Library/Application Support/com.apple.TCC/TCC.db`) is
      SIP-protected: it cannot be edited from the terminal even as root / with Full Disk
      Access (`DELETE` -> "attempt to write a readonly database"). The UI is the only
      supported way to prune it.
    * The UI shows every row as just `skhd` / `yabai` with no path, so you can't tell the
      live entry from the dead ones. Easiest fix is to remove them all and re-grant:
        1. System Settings -> Privacy & Security -> Accessibility
        2. Select every `skhd` and `yabai` row and click `-` to remove them (auth with Touch ID)
        3. Restart the services so the current binary re-registers:
           ```
           skhd --restart-service
           yabai --restart-service
           ```
        4. Re-enable the single `skhd` and `yabai` entry that reappear
    * To inspect which paths are registered vs. garbage-collected (read-only, needs the
      terminal to have Full Disk Access):
      ```
      sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
        "SELECT client FROM access WHERE service='kTCCServiceAccessibility' \
         AND (client LIKE '%skhd%' OR client LIKE '%yabai%');"
      # the currently-running paths are the ones to keep:
      ps -o comm= -p $(pgrep -x skhd) $(pgrep -x yabai)
      ```