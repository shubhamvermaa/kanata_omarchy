# Learnings: Kanata on Omarchy & Hyprland (Wayland)

Comparing Kanata on **Omarchy / Hyprland (Arch Linux)** vs **Fedora / Ubuntu (GNOME)**.

---

### 1. No Window Manager Hacks Needed for App/Window Switching
- **GNOME Issue**: In GNOME on Wayland, custom shell extensions (`WindowCycler`) and complex `dconf` / `gsd-media-keys` path hacks (`customX`) were required because background scripts could not raise or focus windows due to Wayland focus-stealing prevention.
- **Omarchy / Hyprland Solution**: Hyprland provides direct IPC via `hyprctl` and Lua-based keybindings in `~/.config/hypr/bindings.lua`. Kanata only needs to handle the low-level keyboard layer / scancode remapping, leaving all window management and app launching to Omarchy natively.

### 2. Arch Linux & uinput Permissions
- Unlike Fedora (which enforces strict SELinux contexts and AVC checks on custom `/usr/local/bin` binaries and services), Arch Linux uses standard Linux DAC and systemd sandboxing.
- Setting `/etc/udev/rules.d/50-kanata.rules` for the `uinput` group and loading `uinput` via `/etc/modules-load.d/kanata.conf` is clean, robust, and permanent across all Arch Linux kernel updates.

### 3. Modifiers & Compositor Coordination
- Swapping Left Ctrl and Left Alt at the Kanata level (`/dev/uinput`) means all downstream layers (Hyprland, XWayland, GUI apps, and terminals) receive the swapped modifiers consistently at the hardware input stage.
- Omarchy Hyprland shortcuts using `SUPER` (e.g. `SUPER + Return`, `SUPER + B`) continue to work without any interference.
