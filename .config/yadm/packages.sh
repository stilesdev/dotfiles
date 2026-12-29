#!/usr/bin/env bash

GRAPHICS_VENDOR=''
IS_LAPTOP=false
IS_VPS=false
IS_PROXMOX_VM=false
IS_DOCKER_HOST=false

case $(hostname) in
arcade*)
    GRAPHICS_VENDOR='nvidia-580xx'
    IS_LAPTOP=true
    IS_DOCKER_HOST=true
    ;;
arena*)
    GRAPHICS_VENDOR='amd'
    IS_DOCKER_HOST=true
    ;;
builder*)
    GRAPHICS_VENDOR='none'
    IS_PROXMOX_VM=true
    IS_DOCKER_HOST=true
    ;;
encom*)
    GRAPHICS_VENDOR='none'
    IS_PROXMOX_VM=true
    IS_DOCKER_HOST=true
    ;;
gallium*)
    GRAPHICS_VENDOR='amd'
    IS_LAPTOP=true
    IS_DOCKER_HOST=true
    ;;
jstiles-archlinux*)
    GRAPHICS_VENDOR='amd'
    IS_DOCKER_HOST=true
    ;;
outlands*)
    GRAPHICS_VENDOR='none'
    IS_VPS=true
    IS_DOCKER_HOST=true
    ;;
purgos*)
    GRAPHICS_VENDOR='none'
    IS_PROXMOX_VM=true
    ;;
runner*)
    GRAPHICS_VENDOR='none'
    IS_PROXMOX_VM=true
    IS_DOCKER_HOST=true
    ;;
esac

if [ "$GRAPHICS_VENDOR" = 'intel' ]; then
    PKG_GRAPHICS=(
        lib32-mesa # 32-bit DRI driver for 3D acceleration
        lib32-vulkan-intel # 32-bit Vulkan support
        mesa # DRI driver for 3D acceleration
        vulkan-intel # Vulkan support
    )
elif [ "$GRAPHICS_VENDOR" = 'nvidia' ]; then
    PKG_GRAPHICS=(
        egl-wayland # NVIDIA Wayland implementation of EGL, required by hyprland
        lib32-nvidia-utils # 32-bit userspace drivers, for apps like Steam and Wine
        nvidia-open # official open-source kernel modules from NVIDIA
        nvidia-utils # userspace drivers, including Vulkan support
    )
elif [ "$GRAPHICS_VENDOR" = 'nvidia-580xx' ]; then
    PKG_GRAPHICS=(
        egl-wayland # NVIDIA Wayland implementation of EGL, required by hyprland
        lib32-nvidia-580xx-utils # 32-bit userspace drivers, for apps like Steam and Wine
        linux-headers # needed for dkms
        nvidia-580xx-dkms # official closed-source driver from NVIDIA
        nvidia-580xx-utils # userspace drivers, including Vulkan support
    )
elif [ "$GRAPHICS_VENDOR" = 'amd' ]; then
    PKG_GRAPHICS=(
        lib32-mesa # 32-bit DRI driver for 3D acceleration
        lib32-vulkan-radeon # 32-bit Vulkan support
        mesa # DRI driver for 3D acceleration
        vulkan-radeon # Vulkan support
    )
elif [ "$GRAPHICS_VENDOR" = 'none' ]; then
    PKG_GRAPHICS=()
else
    echo "No graphics vendor defined for host, exiting!" 2>&1
    exit 1
fi

# Installed on all systems
PKG_SYSTEM=(
    beszel-agent-bin # system monitoring tool
    cronie # cron
    dosfstools # mkfs.fat
    exfatprogs # exfat support
    lvm2 # LVM utilities
    ntfs-3g # NTFS support
    pacman-contrib # paccache, pacdiff
    smbclient # SAMBA support
    sshfs # mount remote filesystems using SSH
    systemd-boot-pacman-hook # pacman hook to upgrade systemd-boot after systemd upgrades
    usbutils # lsusb
    zram-generator # automatic setup of zram as swap
)
PKG_UTILS=(
    autossh
    bat
    cloc
    git
    git-filter-repo
    gnupg
    htop
    iftop
    imagemagick
    jq
    ldns # provides drill command
    libwebp-utils # webp conversion (dwebp command)
    lostfiles
    nmap
    openssh
    reflector
    rsync
    smartmontools
    tailscale
    tig
    unzip
    wget
    zip
)
PKG_DOCKER=(
    docker
    docker-buildx
    docker-compose
)
PKG_CLI=(
    dbmate
    fastfetch
    fnm-bin
    fzf
    go
    jq
    kitty
    libatomic # required for prebuilt node/npm binaries installed via fnm
    neovim
    postgresql-libs
    ripgrep
    sqlc
    starship
    tig
    tmux
    tree-sitter-cli # for neovim
    vim
    wezterm-git
    zsh
    zsh-autosuggestions
    zsh-history-substring-search
    zsh-syntax-highlighting
    zsh-vi-mode
)

# GUI Packages
PKG_GUI_DE=(
    cups # printer daemon
    cups-pdf # print to PDF
    hypridle # idle management daemon
    hyprland # main Wayland compositor
    hyprlock # screen lock
    hyprpaper # wallpaper utility
    hyprpicker # color picker, also used by hyprshot to freeze screen during screenshot
    hyprpolkitagent # polkit auth daemon (for GUI apps to request elevation)
    hyprshot # screenshot-taking utility
    hyprshutdown # graceful shutdown utility
    network-manager-applet # tray applet for networkmanager
    nwg-look # GTK settings editor
    swappy # screenshot annotation utility
    swaync # notification daemon
    udiskie # tray applet for managing removable disks
    ulauncher # application launcher
    waybar # status bar
    wev # Wayland window debugging tool (similar to xev in X11)
    xdg-desktop-portal-gtk # fallback xdg-desktop-portal (file picker)
    xdg-desktop-portal-hyprland # main xdg-desktop-portal (screensharing, global shortcuts, etc)
)
PKG_GUI_THEME=(
    breeze-hacked-cursor-theme-git # cursor theme
    candy-icons-git # gtk icon theme
    future-cursors-cyan-git # cursor theme
    gnome-themes-extra # adwaita gtk theme
#     qt5-styleplugins
    sweet-folders-icons-git # gtk folder icon theme (inherits other icons from candy-icons)
    sweet-gtk-theme-dark # gtk theme
    xcursor-neutral # cursor theme
)
PKG_GUI_FILEBROWSER=(
    7zip
    ark
    ffmpegthumbnailer
    gvfs-mtp
    gvfs-smb
    thunar
    thunar-archive-plugin # add extract/compress actions to Thunar context menus
    thunar-media-tags-plugin # add special features to Thunar for media files
    tumbler
    unarchiver
)
PKG_GUI_UTILS=(
    clipse
    eog # image viewer
    mediainfo-gui # media metadata viewer
    okular # document viewer
    seahorse
    wl-clipboard # terminal clipboard utilities (wl-copy and wl-paste)
    yubico-authenticator-bin
)
PKG_GUI_APPS=(
    filelight
    firefox
    gimp
    obsidian
    onlyoffice-bin
    spotify
    synology-drive
    vlc
    vlc-plugin-ffmpeg # h264/h265 support
    vlc-plugin-smb # support media over mounted SMB share
    zen-browser-bin
)
PKG_AUDIO=(
    alsa-utils # includes alsamixer utility
    easyeffects # audio effects
    lsp-plugins-lv2 # plugins for easyeffects: equalizer, compressor, delay, loudness
    pavucontrol # volume control GUI
    pipewire # audio/video router/processor - required for hyprland screen sharing
    pipewire-alsa # pipewire alsa configuration
    pipewire-audio # pipewire audio support (including bluetooth audio support)
    pipewire-pulse # pipewire as pulseaudio replacement
    playerctl # used to control audio players via hyprland keybinds
    wireplumber # pipewire session/policy manager - required for hyprland screen sharing
)
PKG_FONTS=(
    stilesdev-fonts
)
PKG_YUBIKEY=(
    ccid
    gcr
    libfido2
    libusb-compat
    pcsclite
    pinentry
)
PKG_BLUETOOTH=(
    blueman
    bluez
    bluez-utils
)

PKG_LAPTOP=(
    brightnessctl
    keyd
)

PKG_NON_WORK=(
    proton-vpn-gtk-app
    steam
)

PKG_GAMES=(
    clonehero
    dolphin-emu-primehack-git
    gamescope
    rmg
    steam
    xdg-desktop-portal-gtk # needed for file picker in steam
)

PKG_GAMEDEV=(
    aseprite
    godot
    love
)

PKG_MUSIC=(
    chromaprint # fingerprinting for picard
    picard # audio library management
    spek # spectrum analyzer for checking actual bitrate of flac files
    whipper # audio CD ripper
)

PKG_ARENA_ONLY=(
    betaflight-configurator-bin
    calibre
    cura-bin
    expresslrs-configurator-bin
    flatpak # for plex desktop app
    i2c-tools # openrgb support for motherboard and RAM
    jre8-openjdk # for makemkv
    makemkv
    openrgb # RGB control
    oscar-bin
)

PKG_NON_WORK=(
    proton-vpn-gtk-app
)

PKG_WORK=(
    azure-cli
    cisco-secure-client
    composer
    git-lfs
    github-cli
    google-chrome
    insomnium-bin # HTTP client
    jetbrains-toolbox
    kcachegrind
    kubectl
    k9s # k8s management TUI
    miller # command-line csv processing
    minikube
    navi
    nmap
    php
    postgresql-libs
    powerpanel # UPS monitoring
    storageexplorer
    synology-drive
    teams-for-linux
    timeshift
    visual-studio-code-bin
    # xedgewarp-git
    xorg-xhost # required to run timeshift GUI on wayland
)

PKG_LIBVIRT=(
    dmidecode
    dnsmasq
    iptables
    libvirt
    qemu-desktop
    samba
    swtpm # required for emulated TPM 2.0
    virt-manager
)

# Packages installed by default in the arch-boxes images, used to install Arch on a VPS
PKG_VPS=(
    btrfs-progs
    cloud-guest-utils
    cloud-init
    dosfstools
    efibootmgr
    grub
)

PKG_PROXMOX_VM=(
    qemu-guest-agent
)

# Installed on all systems
PACKAGES=("${PKG_SYSTEM[@]}" "${PKG_UTILS[@]}" "${PKG_CLI[@]}")

if ($IS_DOCKER_HOST); then
    PACKAGES=("${PACKAGES[@]}" "${PKG_DOCKER[@]}")
fi

if [ "$GRAPHICS_VENDOR" != 'none' ]; then
    # Installed only on GUI systems
    PACKAGES=("${PACKAGES[@]}" "${PKG_GRAPHICS[@]}" "${PKG_GUI_DE[@]}" "${PKG_GUI_THEME[@]}" "${PKG_GUI_FILEBROWSER[@]}" "${PKG_GUI_UTILS[@]}" "${PKG_GUI_APPS[@]}" "${PKG_AUDIO[@]}" "${PKG_FONTS[@]}" "${PKG_YUBIKEY[@]}" "${PKG_BLUETOOTH[@]}")

    if ($IS_LAPTOP); then
        PACKAGES=("${PACKAGES[@]}" "${PKG_LAPTOP[@]}")
    fi

    if [ "$USER" = 'jstiles' ]; then
        PACKAGES=("${PACKAGES[@]}" "${PKG_WORK[@]}" "${PKG_LIBVIRT[@]}")
    else
        PACKAGES=("${PACKAGES[@]}" "${PKG_NON_WORK[@]}")
    fi

    if [ "$(hostname)" = 'arena' ]; then
        PACKAGES=("${PACKAGES[@]}" "${PKG_GAMES[@]}" "${PKG_GAMEDEV[@]}" "${PKG_MUSIC[@]}" "${PKG_ARENA_ONLY[@]}")
    fi

fi

if ($IS_VPS); then
    PACKAGES=("${PACKAGES[@]}" "${PKG_VPS[@]}")
fi

if ($IS_PROXMOX_VM); then
    PACKAGES=("${PACKAGES[@]}" "${PKG_PROXMOX_VM[@]}")
fi

PACKAGES="${PACKAGES[@]}"

export PACKAGES
export GRAPHICS_VENDOR
export IS_LAPTOP
export IS_VPS
export IS_DOCKER_HOST

