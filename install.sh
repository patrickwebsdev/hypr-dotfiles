#!/bin/bash
# ============================================================
#  Hypr-Dotfiles - Instalación completa de Arch Linux
#  Entorno: Hyprland + Wayland + NVIDIA RTX 3070
#  Repo: github.com/patrickwebsdev/hypr-dotfiles
# ============================================================

set -e

# ── Colores ──────────────────────────────────────────────
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ── Variables ───────────────────────────────────────────
DOTFILES_DIR="$HOME/dotfiles"
GITHUB_USER="patrickwebsdev"
DOTBOT_DIR="$HOME/.dotbot"
SMW_DIR="$HOME/.config/hypr/plugins/split-monitor-workspaces"

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; }

check_link() {
    if [[ -e "$1" ]]; then
        success "$1 OK"
    else
        warn "Falta $1, revisá dotbot"
    fi
}

# ── Banner ───────────────────────────────────────────────
echo ""
echo "================================================"
echo "  Hypr-Dotfiles Installation"
echo "  Entorno: Hyprland + NVIDIA + Wayland"
echo "================================================"
echo ""

# ── 1. Verificar root ──────────────────────────────────
if [[ $EUID -eq 0 ]]; then
    error "Este script NO debe ejecutarse como root"
    echo "Ejecutá como usuario normal, el script usará sudo cuando necesite"
    exit 1
fi

# ── 2. Actualizar sistema ────────────────────────────────
info "Actualizando sistema..."
sudo pacman -Syu --noconfirm

# ── 3. Instalar yay (AUR helper) ─────────────────────────
if ! command -v yay &> /dev/null; then
    info "Instalando yay..."
    cd /tmp
    rm -rf yay
    git clone https://aur.archlinux.org/yay.git
    cd yay && makepkg -si --noconfirm
    cd ~
else
    success "yay ya instalado"
fi

# ── 4. Sistema base ───────────────────────────────────────
info "Instalando paquetes base..."
sudo pacman -S --noconfirm --needed \
    base-devel \
    linux-headers \
    amd-ucode \
    networkmanager \
    git \
    wget \
    curl \
    vim \
    nano \
    efibootmgr \
    os-prober \
    grub \
    fastfetch \
    github-cli \
    openssh \
    docker \
    docker-compose \
    libcanberra \
    imagemagick

# ── 5. Drivers NVIDIA ─────────────────────────────────────
info "Instalando drivers NVIDIA (RTX 3070)..."
sudo pacman -S --noconfirm --needed \
    nvidia-open-dkms \
    nvidia-utils \
    nvidia-settings \
    libva-nvidia-driver \
    egl-wayland

# ── 6. Hyprland y entorno gráfico ─────────────────────────
info "Instalando Hyprland y entorno gráfico..."
sudo pacman -S --noconfirm --needed \
    hyprland \
    xdg-desktop-portal-hyprland \
    waybar \
    rofi-wayland \
    kitty \
    dunst \
    hyprlock \
    hypridle \
    polkit-gnome \
    qt5-wayland \
    qt6-wayland \
    qt6-multimedia-ffmpeg \
    qt6-virtualkeyboard \
    swaybg \
    grim \
    slurp \
    thunar \
    ttf-jetbrains-mono-nerd \
    noto-fonts-emoji \
    papirus-icon-theme \
    xsettingsd \
    pavucontrol \
    sddm \
    playerctl \
    wl-clipboard \
    pamixer \
    wlr-randr

# ── 6.5. Quitar jack2 si está (conflicto con pipewire-jack) ──
if pacman -Qq jack2 &> /dev/null; then
    info "Quitando jack2 (conflicto con pipewire-jack)..."
    sudo pacman -Rns --noconfirm jack2 || sudo pacman -Rdd --noconfirm jack2
fi

# ── 7. Audio ──────────────────────────────────────────────
info "Instalando audio (PipeWire)..."
sudo pacman -S --noconfirm --needed \
    pipewire \
    pipewire-alsa \
    pipewire-pulse \
    pipewire-jack \
    wireplumber

# ── 8. Zsh + Starship ──────────────────────────────────────
info "Instalando Zsh, Starship, Node.js y plugins de zsh..."
sudo pacman -S --noconfirm --needed \
    zsh \
    starship \
    nodejs \
    npm \
    zsh-autosuggestions \
    zsh-syntax-highlighting

# ── 8.1. Instalar PHP ──────────────────────────────────────
info "Instalando PHP..."
sudo pacman -S --noconfirm --needed \
    php \
    php-fpm \
    php-gd \
    php-sodium

# ── 8.2. Instalar AUR packages ──────────────────────────────
info "Instalando paquetes AUR..."
yay -S --noconfirm --needed \
    --answerdiff None --answerclean None \
    brave-bin \
    visual-studio-code-bin \
    catppuccin-gtk-theme-mocha \
    bibata-cursor-theme \
    cliphist \
    hyprshot \
    nwg-displays \
    ollama \
    ttf-joypixels \
    grub-theme-vimix \
    wofi \
    composer

# ── 9. Instalar dotbot ────────────────────────────────────
info "Configurando dotbot..."
if [[ ! -d "$DOTBOT_DIR" ]]; then
    git clone https://github.com/anishathalye/dotbot.git "$DOTBOT_DIR"
fi

# ── 10. Clonar o actualizar dotfiles ─────────────────────
if [[ ! -d "$DOTFILES_DIR" ]]; then
    info "Clonando dotfiles desde GitHub..."
    git clone "https://github.com/$GITHUB_USER/hypr-dotfiles.git" "$DOTFILES_DIR"
else
    info "Actualizando dotfiles..."
    git -C "$DOTFILES_DIR" pull --ff-only || warn "No se pudo actualizar dotfiles, sigo con la versión local"
fi

cd "$DOTFILES_DIR"

# El plugin de split-monitor-workspaces es un repo propio, no debe entrar al tuyo
if ! grep -qx ".config/hypr/plugins/" .gitignore 2>/dev/null; then
    echo ".config/hypr/plugins/" >> .gitignore
fi

# ── 11. Ejecutar dotbot para symlinks ────────────────────
info "Creando symlinks con dotbot..."
python3 "$DOTBOT_DIR/bin/dotbot" -c install.conf.yaml || warn "dotbot terminó con errores, revisá la salida"

check_link "$HOME/.config/hypr/hyprland.lua"
check_link "$HOME/.config/hypr/monitors.lua"
check_link "$HOME/.config/rofi/config.rasi"
check_link "$HOME/.config/rofi/rounded-nord-dark.rasi"
check_link "$HOME/.config/waybar/config.jsonc"

# ── 11.1. Instalar split-monitor-workspaces ──────────────
info "Instalando split-monitor-workspaces..."
if [[ ! -d "$SMW_DIR" ]]; then
    mkdir -p "$(dirname "$SMW_DIR")"
    git clone https://github.com/zjeffer/split-monitor-workspaces "$SMW_DIR"
else
    success "split-monitor-workspaces ya instalado"
fi

# ── 11.2. Instalar dependencias de opencode ────────────────
info "Instalando dependencias de opencode..."
if [[ -d "$HOME/.config/opencode" ]] && [[ -f "$HOME/.config/opencode/package.json" ]]; then
    (cd "$HOME/.config/opencode" && npm install) || warn "npm install de opencode falló"
fi

# ── 12. Habilitar servicios ───────────────────────────────
info "Habilitando servicios..."
sudo systemctl enable NetworkManager
sudo systemctl enable fstrim.timer
sudo systemctl enable sddm

# ── 13. Configurar mkinitcpio para NVIDIA ─────────────────
info "Configurando mkinitcpio para NVIDIA..."
if ! grep -q "^MODULES=.*nvidia_drm" /etc/mkinitcpio.conf; then
    sudo sed -i 's/^MODULES=(\(.*\))/MODULES=(\1 nvidia nvidia_modeset nvidia_uvm nvidia_drm)/' /etc/mkinitcpio.conf
fi
sudo mkinitcpio -P

# ── 14. Hook NVIDIA ───────────────────────────────────────
info "Creando hook NVIDIA..."
sudo mkdir -p /etc/pacman.d/hooks
sudo tee /etc/pacman.d/hooks/nvidia.hook > /dev/null << 'EOF'
[Trigger]
Operation=Install
Operation=Upgrade
Operation=Remove
Type=Package
Target=nvidia-open-dkms
Target=linux

[Action]
Description=Update NVIDIA module in initcpio
Depends=mkinitcpio
When=PostTransaction
Exec=/usr/bin/mkinitcpio -P
EOF

# ── 15. Hook GRUB ─────────────────────────────────────────
info "Creando hook GRUB..."
sudo tee /etc/pacman.d/hooks/grub.hook > /dev/null << 'EOF'
[Trigger]
Operation=Install
Operation=Upgrade
Type=Package
Target=grub

[Action]
Description=Regenerating GRUB config
When=PostTransaction
Exec=/usr/bin/grub-mkconfig -o /boot/grub/grub.cfg
EOF

# ── 16. Configurar Zsh como default ───────────────────────
info "Configurando Zsh como shell por defecto..."
if [[ "$SHELL" != "/usr/bin/zsh" ]]; then
    sudo chsh -s /usr/bin/zsh "$USER"
fi

# ── 17. Crear directorios necesarios ───────────────────────
info "Creando directorios..."
mkdir -p ~/Pictures/wallpapers
mkdir -p ~/Projects

# ── 17.1. Parámetro DRM de NVIDIA para Wayland ────────────
info "Configurando nvidia_drm.modeset=1 en GRUB..."
if ! grep -q "nvidia_drm.modeset=1" /etc/default/grub; then
    sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 nvidia_drm.modeset=1"/' /etc/default/grub
fi

# ── 18. Regenerar GRUB ────────────────────────────────────
info "Regenerando configuración de GRUB..."
sudo grub-mkconfig -o /boot/grub/grub.cfg

# ── Final ──────────────────────────────────────────────────
echo ""
echo "================================================"
success "Instalación completada!"
echo "================================================"
echo ""
warn "Recordá:"
echo "  1. Configurar monitores con nwg-displays"
echo "  2. Elegir wallpaper y copiar a ~/.config/assets/"
echo "  3. Reiniciar el sistema"
echo "  4. Dentro de Hyprland: hyprctl reload && hyprctl configerrors"
echo ""