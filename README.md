# Personal OS - Hyprland

## Struktur Project


```bash
.
├── .gitignore                  # Git ignore rules
│
├── external/                   # Additional configs & resources
│   ├── DirmdsLab/
│   │   ├── Art/
│   │   ├── catppuccin-tmux/
│   │   ├── mpv-setup/
│   │   ├── quickshell/
│   │   └── Script/
│   │
│   ├── Source.md               # External sources & references
│   └── themes/
│       ├── cursor/
│       ├── firefox/
│       ├── gtk/
│       └── icon/
│
├── inject-hyprland.sh          # Hyprland injection script
│
├── preview/                    # Preview images & screenshots
│   ├── preview.png
│   └── preview_vscode.png
│
├── temp/                       # Temporary files & setup logs
│   ├── setup.log
│   └── UwU.temp
│
├── user/                       # User dotfiles & configurations
│   ├── .config/                # Application configurations
│   │   ├── btop/
│   │   ├── cava/
│   │   ├── fastfetch/
│   │   ├── fish/
│   │   ├── foot/
│   │   ├── hypr/
│   │   ├── kitty/
│   │   ├── mako/
│   │   ├── MangoHud/
│   │   ├── mimeapps.list
│   │   ├── starship.toml
│   │   ├── Thunar/
│   │   └── wofi/
│   │
│   ├── .local/                 # Local user data
│   │   └── share/
│   │       ├── applications/   # Desktop application entries
│   │       └── fonts/          # Custom fonts
│   │
│   ├── .nanorc                 # Nano editor configuration
│   ├── .tmux.conf              # Tmux configuration
│   │
│   └── File/                   # Custom files & scripts
│       └── Software/
│
├── setup.sh                    # Installation/setup script
└── README.md                   # Project documentation
```


## Bruh
Preview video? Ricing? Not yet, 90% gui still similar to basic hyprland, I just added keybind, script, mpv, mpvpaper, themes, etc.

bar? my quickshell still hello world :v
### Preview 
![preview](preview/preview.png)
### Codium
![preview](preview/preview_vscode.png)

## Clone Repository

Clone the repository together with its submodules:

```bash
git clone https://github.com/DirmdsLab/Hyprland.git
cd Hyprland
chmod +x setup.sh
./setup.sh
```

### Setup Repo

Repository: https://github.com/DirmdsLab/Setup

