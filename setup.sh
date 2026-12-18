#!/bin/bash

echo "Stowing config files..."
stow . --adopt

echo "Downloading essential packages..."
essential_packages=(
    # login
    sddm
    qt5-graphicaleffects
    qt5-svg
    qt5-quickcontrols2

    # userspace packages
    firefox
    dolphin
    ttf-cascadia-code-nerd
    discord
    swww
    waybar
    dunst
    pavucontrol
    rofi

    # terminal packages
    git
    kitty
    zellij
    lazygit
    neovim

    # terminal utilities
    atuin
    starship
    zsh
    eza
    zoxide
    btop
    grim
    slurp
    satty

    # AUR helper
    git
    base-devel
)

sudo pacman -S "${essential_packages[@]}"

echo "Installing AUR helper..."
cd /tmp
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si

echo "Installing yay packages..."
yay_packages=(
    wleave
    wayfreeze
)
yay -S "{yay_packages[@]}"

echo "Creating sdddm config directory"
sudo mkdir /etc/sddm.conf.d/

echo "Adding sddm theme..."
if [ ! -e /usr/share/sddm/themes/corners/ ]; then
    sudo cp -r ~/.config/sddm-theme-corners/corners/ /usr/share/sddm/themes/
fi

echo "Applying sddm theme"
sudo tee /etc/sddm.conf.d/theme.conf > /dev/null << EOF
[Theme]
Current=corners
EOF

echo "Installing rustup"
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

echo "Installing uutils-coreutils"
cd /tmp
git clone https://github.com/uutils/coreutils
cd coreutils
sudo -E make install
