#!/bin/bash
# ============================================================
#  Hypr-Dotfiles - Instalación completa de Arch Linux
#  Entorno: Hyprland + Wayland + NVIDIA RTX 3070
#  Repo: github.com/TU_USUARIO/hypr-dotfiles
# ============================================================

set -e

# ── Colores ──────────────────────────────────────────────
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ── Variables ───────────────────────────────────────────
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GITHUB_USER="patrickwebsdev"

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; }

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

# ── 7. Audio ──────────────────────────────────────────────
info "Instalando audio (PipeWire)..."
sudo pacman -S --noconfirm --needed \
    pipewire \
    pipewire-alsa \
    pipewire-pulse \
    pipewire-jack \
    wireplumber

# ── 8. Zsh + Starship ──────────────────────────────────────
info "Instalando Zsh, Starship y Node.js..."
sudo pacman -S --noconfirm --needed zsh starship nodejs npm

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
    brave-bin \
    visual-studio-code-bin \
    catppuccin-gtk-theme-mocha \
    bibata-cursor-theme \
    cliphist \
    hyprshot \
    hyprsome-git \
    nwg-displays \
    ollama \
    ttf-joypixels \
    grub-theme-vimix \
    wofi \
    composer

# ── 9. Instalar dotbot ────────────────────────────────────
info "Configurando dotbot..."
DOTBOT_DIR="$HOME/.dotbot"
if [[ ! -d "$DOTBOT_DIR" ]]; then
    git clone https://github.com/anishathalye/dotbot.git "$DOTBOT_DIR"
fi

# ── 10. Clonar dotfiles (si no existen) ─────────────────
if [[ ! -d "$HOME/dotfiles" ]]; then
    info "Clonando dotfiles desde GitHub..."
    git clone git@github.com:$GITHUB_USER/hypr-dotfiles.git "$HOME/dotfiles"
fi

cd "$HOME/dotfiles"

# ── 11. Ejecutar dotbot para symlinks ────────────────────
info "Creando symlinks con dotbot..."
python3 "$DOTBOT_DIR/bin/dotbot" -c install.conf.yaml

# ── 11.1. Instalar dependencias de opencode ────────────────
info "Instalando dependencias de opencode..."
if [[ -d "$HOME/.config/opencode" ]] && [[ -f "$HOME/.config/opencode/package.json" ]]; then
    cd "$HOME/.config/opencode" && npm install
fi

# ── 12. Habilitar servicios ───────────────────────────────
info "Habilitando servicios..."
sudo systemctl enable NetworkManager
sudo systemctl enable fstrim.timer
sudo systemctl enable sddm

# ── 13. Configurar mkinitcpio para NVIDIA ─────────────────
info "Configurando mkinitcpio para NVIDIA..."
sudo sed -i 's/^MODULES=.*/MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)/' /etc/mkinitcpio.conf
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
    sudo chsh -s /usr/bin/zsh $USER
fi

# ── 17. Crear directorios necesarios ───────────────────────
info "Creando directorios..."
mkdir -p ~/Pictures/wallpapers
mkdir -p ~/Projects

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
echo ""