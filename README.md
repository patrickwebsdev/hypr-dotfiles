# Hypr-Dotfiles

Configuración de dotfiles para Arch Linux con Hyprland (Wayland), NVIDIA RTX 3070.

## Specs

- **OS:** Arch Linux x86_64
- **WM:** Hyprland (Wayland), configurado en Lua (`hyprland.lua`)
- **CPU:** AMD Ryzen 9 5900X (24) @ 4.95 GHz
- **GPU:** NVIDIA GeForce RTX 3070 Lite Hash Rate
- **RAM:** 32 GB
- **Shell:** Zsh 5.9 + Starship
- **Display Manager:** SDDM
- **Theme:** Catppuccin Mocha + Papirus-Dark [GTK3/4]
- **Terminal:** Kitty

## Requisitos

- Arch Linux instalado
- Conexión a internet
- Usuario con permisos sudo
- Hyprland 0.55 o superior (requerido por split-monitor-workspaces)

## Instalación

```bash
# 1. Clonar el repo
git clone https://github.com/patrickwebsdev/hypr-dotfiles.git ~/dotfiles

# 2. Ejecutar instalación completa
cd ~/dotfiles
./install.sh
```

El script instala los paquetes, enlaza las configuraciones con dotbot y clona [split-monitor-workspaces](https://github.com/zjeffer/split-monitor-workspaces) en `~/.config/hypr/plugins/`.

## Contenido

### Entorno gráfico
- **Hyprland** - Compositor Wayland (config en `hyprland.lua`)
- **split-monitor-workspaces** - Workspaces independientes por monitor
- **Waybar** - Status bar
- **Rofi** - Launcher (wayland mode) con theme `rounded-nord-dark`
- **Kitty** - Terminal
- **Dunst** - Notificaciones
- **Hyprlock** - Pantalla de bloqueo
- **Thunar** - File manager
- **SDDM** - Display manager

### Paquetes instalados

#### Sistema base
- base-devel, linux-headers, amd-ucode
- networkmanager, git, wget, curl, vim, nano
- efibootmgr, os-prober, grub
- fastfetch, github-cli, openssh
- docker, docker-compose
- libcanberra, imagemagick

#### NVIDIA
- nvidia-open-dkms, nvidia-utils, nvidia-settings
- libva-nvidia-driver, egl-wayland
- Parámetro de kernel `nvidia_drm.modeset=1` en GRUB

#### Entorno gráfico
- Hyprland, xdg-desktop-portal-hyprland
- Waybar, Rofi, Wofi
- Kitty, Dunst, Hyprlock, Hypridle
- Thunar, SDDM
- swaybg, grim, slurp
- polkit-gnome, xsettingsd, pavucontrol
- qt5-wayland, qt6-wayland, qt6-multimedia-ffmpeg, qt6-virtualkeyboard

#### Temas y fuentes
- ttf-jetbrains-mono-nerd, noto-fonts-emoji
- papirus-icon-theme
- catppuccin-gtk-theme-mocha, bibata-cursor-theme

#### Audio
- PipeWire, pipewire-alsa, pipewire-pulse, pipewire-jack
- wireplumber, playerctl, pamixer
- Se quita `jack2` si está instalado (conflicto con `pipewire-jack`)

#### Desarrollo
- Zsh, Starship, Node.js, npm
- zsh-autosuggestions, zsh-syntax-highlighting
- PHP, php-fpm, php-gd, php-sodium
- Composer (AUR)

#### AUR
- brave-bin, visual-studio-code-bin
- hyprshot, nwg-displays
- cliphist, ollama
- ttf-joypixels, grub-theme-vimix

## Estructura

```
dotfiles/
├── .config/          # Configuraciones (hypr, waybar, rofi, kitty, etc.)
├── .zshrc            # Zsh config
├── .zprofile         # Profile
├── install.sh        # Script de instalación
├── install.conf.yaml # Config de dotbot
└── .gitignore        # Archivos ignorados (incluye plugins de hypr)
```

## Post-instalación

1. Configurar monitores: editar `~/.config/hypr/monitors.lua` o usar `nwg-displays`
2. Elegir wallpaper en `~/.config/assets/`
3. Personalizar theme GTK en `.config/gtk-3.0/settings.ini`
4. Reiniciar Hyprland y verificar: `hyprctl configerrors`

## Actualizar dotfiles

```bash
cd ~/dotfiles
# Hacer cambios en los archivos
git add .
git commit -m "Descripción de cambios"
git push
```

## Créditos

- [Dotbot](https://github.com/anishathalye/dotbot) - Gestor de symlinks
- [Hyprland](https://hyprland.org/) - Window manager
- [split-monitor-workspaces](https://github.com/zjeffer/split-monitor-workspaces) - Workspaces por monitor (creado por Duckonaut)