# Kanata & Window Switcher for Omarchy (Hyprland / Arch Linux)

Ported and streamlined for Omarchy from the Fedora/Ubuntu GNOME setup.

---

## 🚀 Key Features & Shortcuts

### 1. CapsLock Dual-Role
* **Tap**: `Escape` (instant escape key for Vim / modal editing)
* **Hold**: Activates the `nav` (Navigation & App Switcher) layer

### 2. Navigation & App Switcher Layer (Hold CapsLock)

| Key Chord | Action | Behavior |
| :--- | :--- | :--- |
| **`Caps + h`** | **Left Arrow** | Move cursor left (works with Shift to select text) |
| **`Caps + j`** | **Down Arrow** | Move cursor down (works with Shift to select text) |
| **`Caps + k`** | **Up Arrow** | Move cursor up (works with Shift to select text) |
| **`Caps + l`** | **Right Arrow** | Move cursor right (works with Shift to select text) |
| **`Caps + f`** | **Firefox** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + g`** | **Gemini WebApp** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + c`** | **ChatGPT WebApp** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + n`** | **Notion WebApp** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + t`** | **Ghostty Terminal** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + e`** | **Files (Nautilus)** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + v`** | **Antigravity IDE** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + x`** | **Omaview** | Focus open window, cycle multiple windows, or launch new |
| **`Caps + o`** | **OCR Text Capture** | Extract text from region using OCR to clipboard |

### 3. Desktop Shortcuts
* **`Super + Shift + V`**: Open Clipboard Manager / History (`omarchy-shell shell toggle omarchy.clipboard`)

### 4. Modifier Swap
* **`Left Ctrl`** $\rightarrow$ **`Left Alt`**
* **`Left Alt`** $\rightarrow$ **`Left Ctrl`**
* Transparent passthrough for all unmapped keys.

### 5. Window Cycling
* **`Ctrl + Tab`** / **`Ctrl + Shift + Tab`**: Switch and cycle between **all open windows across all workspaces** in Hyprland.
* **`Alt + Tab`**: Passed to focused applications (e.g. browser/editor tab switching).

---

## 📁 Repository Structure

```
~/Documents/kanata_omarchy/
├── kanata-config.kbd         # Kanata layout definition
├── switch-app-window.sh      # Hyprland IPC window focus & multi-window cycler
├── setup-kanata-hardened.sh  # Automated installer (binary, udev, systemd unit)
├── remove-kanata.sh         # Complete uninstaller
├── README.md                 # Usage, shortcuts & management guide
└── LEARNINGS.md              # Technical comparison (Wayland Hyprland vs GNOME)
```

---

## ⚙️ Installation & Management

### Run Setup
```bash
cd ~/Documents/kanata_omarchy
sudo ./setup-kanata-hardened.sh
```

### Check Service Status
```bash
systemctl status kanata.service
```

### Live Service Logs
```bash
journalctl -u kanata.service -f
```

### Modifying Keybindings
1. Edit `./kanata-config.kbd` (and `~/.config/hypr/bindings.lua` if adding new desktop shortcuts).
2. Deploy to system:
   ```bash
   sudo cp kanata-config.kbd /etc/kanata/kanata-config.kbd
   sudo systemctl restart kanata.service
   ```

### Uninstallation
```bash
sudo ./remove-kanata.sh
```
