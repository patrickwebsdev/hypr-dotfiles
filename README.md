# Hypr-Dotfiles

Configuración de dotfiles para Arch Linux con Hyprland (Wayland), NVIDIA RTX 3070.

## Requisitos

- Arch Linux instalado
- Conexión a internet
- Usuario con permisos sudo

## Instalación

```bash
# 1. Clonar el repo
git clone git@github.com:patrickwebsdev/hypr-dotfiles.git ~/dotfiles

# 2. Editar install.sh con tu usuario de GitHub
# Cambiar: GITHUB_USER="TU_USUARIO" por tu usuario real

# 3. Ejecutar instalación completa
cd ~/dotfiles
./install.sh
```

## Contenido

### Entorno gráfico
- **Hyprland** - Compositor Wayland
- **Waybar** - Status bar
- **Rofi** - Launcher (wayland mode)
- **Kitty** - Terminal
- **Dunst** - Notificaciones
- **Hyprlock** - Pantalla de bloqueo
- **Thunar** - File manager
- **SDDM** - Display manager

### Paquetes instalados
- NVIDIA drivers (nvidia-open-dkms)
- PipeWire (audio)
- Zsh + Starship (shell)
- Browsers: Brave
- IDE: VS Code

## Estructura

```
dotfiles/
├── .config/          # Configuraciones
├── .zshrc            # Zsh config
├── .zprofile         # Profile
├── install.sh        # Script de instalación
├── install.conf.yaml # Config de dotbot
└── .gitignore       # Archivos ignorados
```

## Post-instalación

1. Configurar monitores: `nwg-displays`
2. Elegir wallpaper en `~/.config/assets/`
3. Personalizar theme GTK en `.config/gtk-3.0/settings.ini`
4. Reiniciar

## Actualizar dotfiles

```bash
cd ~/dotfiles
# Hacer cambios en los archivos
git add .
git commit -m "Descripción de cambios"
git push
```

## credit

- [Dotbot](https://github.com/anishathalye/dotbot) - Gestor de symlinks
- [Hyprland](https://hyprland.org/) - Window manager