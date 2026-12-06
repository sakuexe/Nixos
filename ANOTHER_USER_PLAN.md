# Plan: second user on ringtail

Not done yet. To do once a second person starts using ringtail.
She uses Plasma, I stay on Hyprland, both picked from the noctalia greeter.

## Decisions (already made)

- **Plasma stays a session in the greeter, not a specialisation.** A specialisation
  would mean rebooting and picking a GRUB entry every time she wants to use the machine.
- **No home-manager for her.** Plasma defaults are fine, and `homemodules` would only
  push my Hyprland dotfiles into her account. Plasma keeps its settings in her home dir.
- **Not in `wheel`.** Normal user, no sudo.

## Changes

### 1. Add her user (`machines/ringtail/configuration.nix`)

```nix
users.users.<name> = {
  isNormalUser = true;
  description = "<Full Name>";
  # networkmanager: change wifi from plasma's network widget
  extraGroups = [ "networkmanager" ];
  # only used on first creation (mutableUsers is the default true), she changes it with passwd
  initialPassword = "<temporary>";
};
```

Shell stays the default (bash), no zsh config for her.

### 2. Drop autologin (`modules/hyprland.nix`, greeter block)

Remove `services.greetd.settings.initial_session`. Otherwise booting the machine logs
anyone straight into my account, and she has to log me out of Hyprland to get to the greeter.
The cost is one password prompt per boot for me.

Also in `machines/desktop.nix`, the `services.displayManager.autoLogin.*` lines only
matter for sddm (nixos-vm), so they can stay.

### 3. Drop `user.default` (greeter settings in `modules/hyprland.nix`)

Remove `user.default = userSettings.username;` so the greeter opens on the user list
instead of my password prompt.

## Known limitations (no fix planned)

- **The greeter remembers one last session for everyone.** `session.last` in
  `/var/lib/noctalia-greeter/sync.toml` is global, not per user. After she uses Plasma,
  the greeter offers Plasma to me next time, so we both have to check the session picker.
  Possibly worth a feature request upstream (it already reads users from AccountsService,
  which could also store a per-user session, like GDM does).
- **No user switching.** greetd runs one session at a time, so the logged-in person has to
  log out (open windows close) before the other can log in. If this gets annoying, going
  back to sddm is the fix (it can still launch hyprland-uwsm, but loses the noctalia look).

## Things to check after switching

- Rebuild with `nh os boot` and reboot, then check that the greeter shows both users and
  both sessions (Hyprland (uwsm-managed), Plasma).
- She can log into Plasma, connect to wifi, and audio works.
- My next login: pick Hyprland in the session picker if it's on Plasma.
- Syncthing, docker and the virtualization groups are mine only, which is intended.
