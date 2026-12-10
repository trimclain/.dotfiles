INSTALL = sudo pacman -S --noconfirm --needed
PARUINSTALL = paru -S --noconfirm --needed
FLATINSTALL = flatpak install -y --or-update flathub

all:
	@# Make sure these folders exist
	@mkdir -p ~/.local/bin ~/.config ~/.local/share/fonts/
	@echo "Installing some basic tools..."
	$(INSTALL) bc curl wget stow ripgrep fzf fd htop eza bat 7zip zip unzip tldr jq rsync
	@# FUN TOOLS: cowsay, sl
	@# For paccache to clean pacman cache
	$(INSTALL) pacman-contrib
	@# For netstat, ifconfig and more
	@# NOTE: should probably use ss from iproute2 package (networkmanager dependency)
	$(INSTALL) net-tools
	@# Some tools like getnf make use of this
	$(INSTALL) xdg-user-dirs

help: ## Print help for targets with comments
	@cat $(MAKEFILE_LIST) | \
		awk ' \
		/^##/ || /^#  +/ { \
			printf "\033[95m%s\033[0m\n", substr($$0, 0) \
		}; \
		/^#=/ { \
			printf "\033[35m%s\033[0m\n", substr($$0, 0) \
		}; \
		/^[a-zA-Z_-]+:.*## .*$$/ { \
			match($$0, /^[a-zA-Z_-]+/); \
			target_name = substr($$0, RSTART, RLENGTH); \
			comment_start_pos = index($$0, "## "); \
			if (comment_start_pos > 0) { \
				description = substr($$0, comment_start_pos + 3); \
				printf "\033[36m%-30s\033[0m %s\n", target_name, description \
			} \
		}'

vimdir:
	@echo "Creating directory for undofiles for vim..."
	@mkdir -p ~/.vim/undodir
	@echo "Done"

getnf: ## Install the Nerd Font installer
	@#if [ ! -f ~/.local/bin/getnf ]; then curl -fsSL https://raw.githubusercontent.com/getnf/getnf/main/install.sh | bash; fi
	$(PARUINSTALL) getnf

wallpapers: ## Install 1GB of nice 16:9 wallpapers
	@echo "[wallpapers]: Installing..."
	@mkdir -p ~/personal/media/
	@git clone --depth=1 https://github.com/trimclain/wallpapers ~/personal/media/wallpapers
	@echo "[wallpapers]: Done"

maple-mono: ## Install Maple Mono fonts
	@./bin/.local/bin/install-maple-mono

bluetooth: ## Setup bluetooth
	@echo "Setting up bluetooth..."
	$(INSTALL) bluez bluez-utils blueman
	sudo systemctl enable --now bluetooth.service

printer: ## Setup printer
	@echo "Setting up HP printer drivers..."
	$(INSTALL) cups
	@#Drivers for HP DeskJet, OfficeJet, Photosmart, Business Inkjet and some LaserJet
	$(INSTALL) hplip
	sudo systemctl enable --now cups.service
	@echo "To add the printer:"
	@echo "0. Find it's name with \"lpinfo -v | grep 'usb'\""
	@echo "1. Open http://localhost:631 in your browser."
	@echo "2. Go to Administration → Add Printer."
	@echo "3. Select the USB printer shown in the local-printers list."
	@echo "4. Finish the setup and print a test page."

brightnessctl: ## Install a brightness control tool
	@# NOTE: there's a package in arch extra, but it's extremely outdated due to latest release being in 2020
	@# Requires for you to be in video group: sudo usermod -aG video $USER
	@if command -v brightnessctl &> /dev/null; then \
		echo "[brightnessctl]: Already installed"; \
	else \
		echo "[brightnessctl]: Installing..." && \
		git clone --depth=1 https://github.com/Hummer12007/brightnessctl /tmp/brightnessctl && \
		cd /tmp/brightnessctl && \
		./configure && \
		sudo make install && \
		rm -rf /tmp/brightnessctl && \
		echo "[brightnessctl]: Done"; \
	fi

###################################################################################################
#                                            Languages                                            #
###################################################################################################

mise: ## Install mise (a polyglot tool version manager) with latest node
	$(INSTALL) mise
	mise use --global node@latest

python: ## Install python3, pip and uv
	$(INSTALL) python python-pip
	@# extremely fast python package and project manager
	$(INSTALL) uv

python-modules: ## Install numpy, matplotlib and jupyter-notebook
	$(INSTALL) python-numpy python-matplotlib jupyter-notebook

rust: ## Install rustup, the rust version manager
	$(INSTALL) rustup
	rustup default stable

julia: ## Install julia
	$(INSTALL) julia

go: ## Install go
	$(INSTALL) go

tectonic: ## Install tectonic, a LaTeX engine
	$(INSTALL) tectonic

typst: ## Install Typst (better LaTeX) engine
	$(INSTALL) typst

typescript: ## Install tsc, ts-node and pnpm
	npm install -g typescript ts-node pnpm

lean: ## Install Lean 4 theorem prover using its version manager Elan
	$(PARUINSTALL) elan-lean
	elan toolchain install leanprover/lean4:stable
	elan default leanprover/lean4:stable

###################################################################################################
#                                             Software                                            #
###################################################################################################

paru: ## Install paru (the AUR helper)
	@if command -v paru &> /dev/null; then \
		printf "[paru]: Already installed. Reinstall? [y/N] "; \
		read -n 1 ans; echo; \
		if [[ "$$ans" != "y" ]] && [[ "$$ans" != "Y" ]]; then \
			echo "[paru]: Canceling..."; \
			exit 0; \
		fi; \
		echo "[paru]: Reinstalling..."; \
	else \
		echo "[paru]: Installing..."; \
	fi; \
	$(INSTALL) base-devel && \
	git clone https://aur.archlinux.org/paru-bin.git /tmp/paru && \
	# git clone https://aur.archlinux.org/paru.git /tmp/paru && \
	pushd /tmp/paru && \
	makepkg --noconfirm -si && \
	popd && \
	rm -rf /tmp/paru && \
	echo "[paru]: Done"

downgrade: ## Install a script to downgrade Arch/AUR packages
	$(PARUINSTALL) downgrade

flatpak: ## Install flatpak
	@if command -v flatpak &> /dev/null; then\
		echo "[flatpak]: Already installed"; \
	else \
		echo "[flatpak]: Installing..." && \
		$(INSTALL) flatpak && \
		echo "[flatpak]: Done"; \
	fi
	@# Arch does this by default:
	@#if ! flatpak remotes | grep -q "flathub"; then
	@#echo "[flatpak]: Adding Flathub remote..." &&
	@#flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo &&
	@#fi

gearlever: ## Manage AppImages
	$(FLATINSTALL) it.mijorus.gearlever && \
		mkdir -p ~/apps && \
		flatpak run --command=gsettings it.mijorus.gearlever \
		set it.mijorus.gearlever appimages-default-folder "~/apps"

flatseal: ## Modify Flatpak App permissions
	$(FLATINSTALL) com.github.tchx84.Flatseal

docker: ## Install docker
	@if command -v docker > /dev/null; then \
		echo "[docker]: Already installed"; \
	else \
		echo "[docker]: Installing..." && \
		$(INSTALL) docker docker-buildx docker-compose && \
		sudo systemctl enable docker.socket --now && \
		sudo usermod -aG docker $$USER && \
		echo "[docker]: Done"; \
		echo "[docker]: Run 'newgrp docker' or Re-sign in to use docker without sudo"; \
	fi

lazydocker: ## Install lazydocker (lazygit for docker)
	$(INSTALL) lazydocker

# INFO: Install act from arch/extra to run github actions locally

lf: ## Install lf (file manager)
	$(INSTALL) ueberzugpp
	$(INSTALL) lf
	@# install previewer requirements
	$(INSTALL) imagemagick poppler

yazi: ## Install yazi (file manager)
	$(INSTALL) yazi ffmpeg 7zip jq poppler fd ripgrep fzf zoxide imagemagick resvg
	$(INSTALL) perl-image-exiftool

gh: ## Install github-cli
	@# gh-dash migh be interesting for issues and PRs
	$(INSTALL) github-cli
	gh auth login

waypaper: ## Install waypaper (GUI wallpaper manager)
	@# Wallpaper Engines: feh for X11, swaybg (or hyprpaper) for Wayland
	@if command -v waypaper > /dev/null; then \
		echo "[waypaper]: Already installed"; \
	else \
		echo "[waypaper]: Installing..."; \
		# Issue I had with hyprpaper: can't disable the splash with waypaper \
		$(INSTALL) feh swaybg; \
		# The following 2 packages are new waypaper dependencies since v2.4. They are available \
		# on the AUR but are managed poorly, so they don't get rebuilt for new python version. \
		# At least quickly enough. So I'll just do it myself. \
		$(PARUINSTALL) --rebuild python-screeninfo python-imageio-ffmpeg; \
		$(PARUINSTALL) waypaper; \
		# Create a symlink for hyprlock to use the same wallpaper \
		# TODO: check if this actually does somethin on clean system install \
		#sed -i 's|^post_command =.*|post_command = ln -sf "$wallpaper" ~/.config/waypaper/current_wallpaper.png|' ~/.config/waypaper/config.ini \
		echo "[waypaper]: Done"; \
	fi

#============================================= Neovim =============================================
nvim-reqs: ## Install my neovim requirements (yad, xclip, wl-clipboard, tree-sitter-cli, tectonic, typst)
	@# Things my neovim needs
	@echo "Installing things for Neovim..."
	@# - yad (or zenity) for the color picker plugin
	@# - xclip and wl-clipboard for clipboard management
	@# - tree-sitter cli for autoinstalling parsers
	$(INSTALL) yad xclip wl-clipboard tree-sitter-cli
	@make tectonic
	@make typst

nvim-build-reqs: ## Install neovim build prerequisites
	@# Neovim build prerequisites
	@echo "Installing Neovim build prerequisites..."
	$(INSTALL) base-devel cmake ninja curl git

# or install neovim-nightly-bin with paru
nvim-dev: ## Install neovim by building it from source
	@if command -v nvim > /dev/null; then \
		echo "[nvim]: Already installed"; \
	else \
		make nvim-build-reqs && \
		echo "[nvim]: Installing from Github..." && \
		git clone --depth=1 https://github.com/neovim/neovim /tmp/neovim && \
		pushd /tmp/neovim/ && \
		make CMAKE_BUILD_TYPE=Release && \
		sudo make install && \
		popd && \
		rm -rf /tmp/neovim && \
		make nvim-reqs && \
		echo "[nvim]: Done"; \
	fi

uninstall-nvim-dev: ## Uninstall neovim that was built from source (e.g. with `make nvim-dev`)
	@if [[ -f /usr/local/bin/nvim ]]; then \
		echo "Uninstalling Neovim..." && \
		sudo rm -f /usr/local/bin/nvim && \
		sudo rm -rf /usr/local/share/nvim/ && \
		echo "Done"; \
	fi

clean-nvim: ## Uninstall neovim packages, remove state and cache files
	@echo "Uninstalling Neovim Leftovers..."
	@rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
	@echo "Done"

purge-nvim: uninstall-nvim-dev clean-nvim  ## Uninstall neovim installed from source and remove all it's leftovers

neovim: ## Install neovim package
	@make nvim-reqs
	$(INSTALL) neovim

neovide: ## Install neovide
	$(INSTALL) neovide

#============================================== Zsh ===============================================
zoxide: ## Install zoxide (a smart cd command)
	$(INSTALL) zoxide

zsh: ## Install zsh
	@if command -v zsh > /dev/null; then \
		echo "[zsh]: Already installed"; \
	else \
		echo "[zsh]: Installing..." && \
		$(INSTALL) zsh starship && \
		echo "[zsh]: Done" && \
		make zap && \
		make zoxide; \
	fi
	@# Check if zsh is the shell, change if not
	@if [[ -z "$$ZSH_VERSION" ]]; then \
		echo "[zsh]: Changing shell to Z shell" && \
		sudo chsh -s /bin/zsh $$USER && \
		echo "[zsh]: Successfully switched to Z shell. This might work only after reboot."; \
	else \
		echo "[zsh]: Already in use"; \
	fi

zap: ## Install zap-zsh (a zsh plugin manager)
	@if [[ -d ~/.local/share/zap ]]; then \
		echo "[zap-zsh]: Already installed"; \
	else \
		echo "[zap-zsh]: Installing..." && \
		git clone https://github.com/zap-zsh/zap ~/.local/share/zap; \
		echo "[zap-zsh]: Done"; \
	fi

#========================================= Window Manager =========================================
awesome: ## Install AwesomeWM with all dependencies
	@# Install
	@# - awesome
	@# - dmenu and rofi (app and command launchers)
	@# - slock (screen locker)
	@# - xss-lock (triggers slock on systemd events)
	@# - picom (compositor for transparency and shadows)
	@# - polkit-kde-agent (GUI request for sudo password)
	$(INSTALL) awesome dmenu rofi slock xss-lock picom polkit-kde-agent
	@make brightnessctl

# INFO: use xdotool to simulate mouse and keyboard input, manage windows, etc.
qtile: ## Install QTile with all dependencies
	@# Install
	@# - qtile
	@# - python-psutil (for cpu widget and more)
	@# - python-iwlib (for wlan widget)
	@# - python-libcst (for qtile migrate)
	$(INSTALL) qtile python-psutil python-iwlib python-libcst
	@# Dev Deps: xorg-server-xephyr (x11), xorg-server-xvfb (x11-headless), graphviz (for docs)
	@#$(INSTALL) xorg-server-xephyr xorg-server-xvfb graphviz
	@# Install
	@# - dmenu and rofi (app and command launchers)
	@# - slock (screen locker)
	@# - xss-lock (triggers slock on systemd events)
	@# - dunst (notification daemon)
	@# - picom (compositor for transparency and shadows)
	@# - polkit-kde-agent (GUI request for sudo password)
	$(INSTALL) dmenu rofi slock xss-lock dunst picom polkit-kde-agent
	@make waypaper
	@make brightnessctl

hyprland: ## Install Hyprland with all dependencies
	$(INSTALL) hyprland
	@# XDG Desktop Portal handles file pickers, screensharing, etc
	$(INSTALL) xdg-desktop-portal-hyprland
	@# XDPH doesn’t implement a file picker so we use this
	$(INSTALL) xdg-desktop-portal-gtk
	@# Daemon for GUI applications to be able to request elevated privileges
	$(INSTALL) hyprpolkitagent
	@# QT Wayland Support
	$(INSTALL) qt5-wayland qt6-wayland
	@# Post Install Apps
	$(INSTALL) wl-clipboard dunst rofi
	@# Status bar
	$(INSTALL) quickshell upower
	@# Core Utils:
	@# - hyprlock (screen locker)
	@# - hypridle (idle manager)
	@# - hyprsunset (blue light filter utility)
	$(INSTALL) hyprlock hypridle hyprsunset
	@make waypaper
	@# Extra Utils:
	@# - hyprpicker (color picker)
	@# - nwg-look (GTK Settings Editor for changing cursor and icon themes)
	@# - gnome-themes-extra (Extra GTK Themes like Adwaita-dark)
	$(INSTALL) hyprpicker nwg-look gnome-themes-extra
	@make brightnessctl
	@#make cursor

# NOTE: combine this with nvidia.sh from my bootsrap repo
# TODO: deprecate this after lua rewrite
fix-nvidialand: ## Add missing Environment Variables for hyprland on nvidia
	@# Whenever Hyprland is updated, this needs to be run (if using nvidia). Or the pacman hook needs to be created (see hyprhook)
	sudo sed -i 's|^Exec=/usr/bin/start-hyprland|Exec=env NVD_BACKEND=direct LIBVA_DRIVER_NAME=nvidia GBM_BACKEND=nvidia-drm __GLX_VENDOR_LIBRARY_NAME=nvidia ELECTRON_OZONE_PLATFORM_HINT=auto /usr/bin/start-hyprland|g' \
		/usr/share/wayland-sessions/hyprland.desktop

HOOK_DIR = /etc/pacman.d/hooks
HOOK_FILE = $(HOOK_DIR)/hyprland-update.hook
SCRIPT_FILE = /usr/local/bin/hyprland-post-update.sh
hyprhook: ## Create a pacman hook to add missing Environment Variables for hyprland on nvidia
	@sudo mkdir -p $(HOOK_DIR)

	@echo "Creating pacman hook..."
	@echo -e "[Trigger]\
	\nOperation = Upgrade \
	\nType = Package \
	\nTarget = hyprland \
	\n\n[Action] \
	\nDescription = Running post-update tasks for Hyprland... \
	\nWhen = PostTransaction \
	\nExec = /usr/bin/bash -c '/usr/local/bin/hyprland-post-update.sh'" | sudo tee $(HOOK_FILE) > /dev/null

	@echo "Creating post-update script..."
	@echo -e "#!/usr/bin/env bash\
	\nset -e \
	\n\n# Add missing Environment Variables for Hyprland to work with Nvidia \
	\nsed -i 's|^Exec=/usr/bin/start-hyprland|Exec=env NVD_BACKEND=direct LIBVA_DRIVER_NAME=nvidia GBM_BACKEND=nvidia-drm __GLX_VENDOR_LIBRARY_NAME=nvidia ELECTRON_OZONE_PLATFORM_HINT=auto /usr/bin/start-hyprland|g' /usr/share/wayland-sessions/hyprland.desktop \
	\n\nexit 0" | sudo tee $(SCRIPT_FILE) > /dev/null

	@echo "Setting execute permissions for the post-update script..."
	@sudo chmod +x $(SCRIPT_FILE)

	@echo "Setup complete!"
	@echo "The pacman hook is set up to trigger /usr/local/bin/hyprland-post-update.sh after Hyprland is upgraded."

undo-hyprhook: ## Undo everything hyprhook did
	@#echo "Removing pacman hook file..."
	sudo rm -f $(HOOK_FILE)
	@#echo "Removing post-update script..."
	sudo rm -f $(SCRIPT_FILE)
	@echo "The pacman hook and post-update script have been removed."

# TODO: update to use hyprcursor
cursor: ## Install my cursor theme (Bibata)
	@# https://github.com/ful1e5/Bibata_Cursor
	$(PARUINSTALL) bibata-cursor-theme-bin
	@# Install volantes-cursors theme
	@# Problem: building takes a little too long
	@# Alternative: download manually from https://www.pling.com/p/1356095/
	@#$(INSTALL) inkscape xorg-xcursorgen
	@#if [[ -d /usr/share/icons/volantes-cursors ]]; then echo "[volantes-cursors]: Already installed";\
		#else echo "Installing volantes-cursors theme..." && \
		#git clone https://github.com/varlesh/volantes-cursors.git /tmp/volantes-cursors && \
		#pushd /tmp/volantes-cursors && export NO_AT_BRIDGE=1 && export DBUS_SESSION_BUS_ADDRESS=disabled && \
		#make build && sudo make install && popd && rm -rf /tmp/volantes-cursors && echo "Done"; fi

#======================================= Desktop Environment ======================================
kde: ## Install KDE Plasma
	$(INSTALL) plasma-meta kde-applications-meta

cosmic: ## Install COSMIC
	$(INSTALL) cosmic-session

#============================================ Terminal ============================================
alacritty: ## Install Alacritty
	$(INSTALL) alacritty

kitty: ## Install Kitty
	@# imagemagick is required to display uncommon image formats in kitty
	$(INSTALL) imagemagick kitty

wezterm: ## Install Wezterm
	$(INSTALL) wezterm

ghostty: ## Install Ghostty
	$(INSTALL) ghostty
	@# Start ghostty in background to create windows faster
	@#systemctl enable --user app-com.mitchellh.ghostty.service

#============================================ Browser =============================================
brave: ## Install Brave Browser
	$(PARUINSTALL) brave-bin

chrome: ## Install Google Chrome Browser
	$(PARUINSTALL) google-chrome

# TODO: remove the symlink after it gets added to upstream
thorium: ## Install Thorium Browser
	@if lscpu | grep -qi avx2; then \
		echo "Installing thorium-browser-avx2-bin..."; \
		$(PARUINSTALL) thorium-browser-avx2-bin; \
		sudo ln -s /usr/bin/thorium-browser-avx2 /usr/bin/thorium-browser; \
		sudo cp /usr/share/applications/thorium-browser-avx2.desktop /usr/share/applications/thorium-browser.desktop; \
		sudo sed -i 's/Thorium Browser AVX2/Thorium Browser/g' /usr/share/applications/thorium-browser.desktop; \
	elif lscpu | grep -qi avx; then \
		echo "Installing thorium-browser-avx-bin..."; \
		$(PARUINSTALL) thorium-browser-avx-bin; \
		sudo ln -s /usr/bin/thorium-browser-avx /usr/bin/thorium-browser; \
		sudo cp /usr/share/applications/thorium-browser-avx.desktop /usr/share/applications/thorium-browser.desktop; \
		sudo sed -i 's/Thorium Browser AVX/Thorium Browser/g' /usr/share/applications/thorium-browser.desktop; \
	else \
		echo "Installing thorium-browser-bin (no AVX support detected)..."; \
		$(PARUINSTALL) thorium-browser-bin; \
	fi

helium: ## Install Helium Browser
	$(PARUINSTALL) helium-browser-bin

zen: ## Install Zen Browser
	$(PARUINSTALL) zen-browser-bin

vivaldi: ## Install Vivaldi Browser
	$(INSTALL) vivaldi

#======================================== Remote Desktop ==========================================
anydesk: ## Install AnyDesk
	$(FLATINSTALL) com.anydesk.Anydesk

rustdesk: ## Install RustDesk
	$(FLATINSTALL) com.rustdesk.RustDesk

#==================================================================================================

# Flatpaks I might use someday:
# - io.github.flattool.Warehouse - control complex Flatpak options
# - io.github.flattool.Ignition - add, remove, and modify startup entries
# - ca.desrt.dconf-editor - dconf editor

thunderbird: ## Install Thunderbird
	$(INSTALL) thunderbird
	@# $(FLATINSTALL) org.mozilla.Thunderbird

telegram: ## Install Telegram Desktop
	@# $(INSTALL) telegram-desktop
	$(FLATINSTALL) org.telegram.desktop

discord: ## Install Discord
	@# $(INSTALL) discord
	@# Flatpak version is more up to date
	$(FLATINSTALL) com.discordapp.Discord

spotify: ## Install Spotify
	$(FLATINSTALL) com.spotify.Client

ncspot: ## Install ncspot (ncurses Spotify client)
	$(INSTALL) ncspot

spotify-player: ## Install spotify-player (TUI)
	$(INSTALL) spotify-player

obs: ## Install OBS Studio
	@# Flatpak version is the only official version
	$(FLATINSTALL) com.obsproject.Studio

audacity: ## Install Audacity (Audio Editor)
	@#$(FLATINSTALL) org.audacityteam.Audacity
	$(INSTALL) audacity

gimp: ## Install GIMP (GNU Image Manipulation Program)
	@#$(FLATINSTALL) org.gimp.GIMP
	$(INSTALL) gimp

kdenlive: ## Install Kdenlive (Video Editor)
	@#$(FLATINSTALL) org.kde.kdenlive
	$(INSTALL) kdenlive

lossless-cut: ## Install LosslessCut (Simple Video Editor)
	$(FLATINSTALL) no.mifi.losslesscut

inkscape: ## Install Inkscape (Vector Graphics Editor)
	@#$(FLATINSTALL) org.inkscape.Inkscape
	$(INSTALL) inkscape

vlc: ## Install VLC
	echo "Installing VLC with pause-click-plugin..."
	$(INSTALL) vlc
	$(PARUINSTALL) vlc-pause-click-plugin
	echo "Now enable the plugin following instruction at"
	echo "https://github.com/nurupo/vlc-pause-click-plugin?tab=readme-ov-file#usage"

# I have to sometimes
vscode: ## Install VSCode (VSCodium)
	@#$(PARUINSTALL) vscodium-bin vscodium-bin-marketplace
	$(INSTALL) code

office: ## Install LibreOffice
	$(INSTALL) libreoffice-fresh

artcraft: ## Configure the ArtCraft OCI Flatpak remote
	@flatpak remote-add --user --if-not-exists artcraft-oci https://getartcraft.com/artcraft-oci.flatpakrepo
	@echo "[artcraft]: Remote configured"

deckcraft pdfcraft: %: artcraft
	@if flatpak info --user ai.storyteller.$* > /dev/null 2>&1; then \
		echo "[$*]: Already installed"; \
	else \
		echo "[$*]: Installing..."; \
		flatpak install --user -y artcraft-oci ai.storyteller.$* || exit $$?; \
		echo "[$*]: Installed"; \
	fi
	@if [ -x "$(HOME)/.local/bin/$*-cli" ]; then \
		echo "[$*]: CLI already executable, skipping"; \
	else \
		mkdir -p "$(HOME)/.local/bin" && \
		rm -f "$(HOME)/.local/bin/$*-cli" && \
		printf '%s\n' \
			'#!/bin/sh' \
			'exec flatpak run --command=$*-cli ai.storyteller.$* "$$@"' \
			> "$(HOME)/.local/bin/$*-cli" && \
		chmod +x "$(HOME)/.local/bin/$*-cli" && \
		echo "[$*]: CLI created at ~/.local/bin/$*-cli"; \
	fi

quickemu: ## Install Quickemu (Virtual Machine Manager)
	@#$(INSTALL) qemu-desktop # wait for release 4.9.8+
	@# INFO: use ctrl+alt+g to free the mouse from the VM
	$(PARUINSTALL) quickemu-git quickgui-bin

vpn: ## Install VPN
	$(INSTALL) networkmanager-openvpn
	@# resolvconf is needed for wg-quick
	@#$(INSTALL) wireguard-tools openresolv
	@#$(PARUINSTALL) v2raya-bin

torrent: ## Install aria2 (Download utility that supports BitTorrent and Metalink)
	$(INSTALL) aria2
	@# Stop seeding immediately after download and limit uploading to 1 KiB/s
	@echo "Usage: aria2c --seed-time=0 --max-upload-limit=1K <name>.torrent"
	@# $(INSTALL) qbittorrent

ventoy: ## Install Ventoy (Multiboot USB)
	$(PARUINSTALL) ventoy-bin
	@echo "Reminder: you can use ventoygui!"

caligula: ## Install Caligula (TUI for disk imaging)
	$(INSTALL) caligula

localsend: ## Install LocalSend (Open Source AirDrop)
	$(FLATINSTALL) org.localsend.localsend_app

android: ## Install adb, scrcpy and Universal Android Debloater
	$(INSTALL) android-tools scrcpy
	$(PARUINSTALL) universal-android-debloater-bin

clamav: ## Install ClamAV (Open Source Antivirus)
	$(INSTALL) clamav
	sudo freshclam
	@echo "Usage:"
	@echo "  clamscan file.txt"
	@echo "  clamscan -r directory"
	@echo "  clamscan -r --infected ~"

lynis: ## Install Lynis (Security and system auditing tool)
	$(INSTALL) lynis
	@echo "Usage:"
	@echo "  sudo lynis audit system"

tailscale: ## Install Tailscale
	@if command -v tailscale > /dev/null; then \
		echo "[tailscale]: Already installed"; \
	else \
		echo "[tailscale]: Installing..." && \
		$(INSTALL) tailscale && \
		mkdir -p ~/.local/share/bash-completion/completions && \
		tailscale completion bash > ~/.local/share/bash-completion/completions/tailscale && \
		sudo systemctl enable --now tailscaled.service && \
		sudo tailscale set --operator=$$USER && \
		sudo tailscale login && \
		echo "[tailscale]: Done"; \
	fi

#=============================================== AI ===============================================
ollama: ## Install Ollama (To run LLMs locally)
	$(INSTALL) ollama

llmfit: ## Install llmfit (See which LLMs can run locally)
	$(INSTALL) llmfit

opencode: ## Install OpenCode
	@# $(PARUINSTALL) opencode-bin
	$(INSTALL) opencode

codex: ## Install Codex
	$(INSTALL) openai-codex

t3code: ## Install T3 Code
	$(PARUINSTALL) t3code-bin

handy: ## Install Handy (extensible offline speech-to-text application)
	$(PARUINSTALL) handy-bin

#============================================= Study ==============================================
anki: ## Install Anki
	$(INSTALL) anki
	@# after installing anki install AnkiConnect: https://foosoft.net/projects/anki-connect/

pomodorolm: # Install Pomodoro Tracker
	$(FLATINSTALL) org.jousse.vincent.Pomodorolm
	@# NOTE: to fix "Failed to create GBM buffer of size…" caused by Nvidia GPU run
	@# flatpak override --user --env=WEBKIT_DISABLE_DMABUF_RENDERER=1 org.jousse.vincent.Pomodorolm

syncthing: ## Install Syncthing
	$(INSTALL) syncthing
	sudo systemctl enable --now syncthing@$$USER.service

obsidian: ## Install Obsidian
	$(INSTALL) obsidian

blanket: ## Install Blanket (white noise app)
	$(INSTALL) blanket

sioyek: ## Install Sioyek (PDF Viewer for research papers)
	@set -eu; \
	if ! flatpak info it.mijorus.gearlever >/dev/null 2>&1; then \
		echo "Gear Lever is not installed. Run 'make gearlever' first." >&2; \
		exit 1; \
	fi; \
	echo "[sioyek]: Installing Sioyek PDF Viewer..."; \
	$(INSTALL) fuse2; \
	tmp=$$(mktemp -d); \
	trap 'rm -rf "$$tmp"' EXIT; \
	curl -fL --retry 3 \
		https://github.com/ahrm/sioyek/releases/latest/download/sioyek-release-linux-portable.zip \
		-o "$$tmp/sioyek.zip"; \
	unzip -q "$$tmp/sioyek.zip" -d "$$tmp"; \
	flatpak run it.mijorus.gearlever --integrate --yes "$$tmp/Sioyek-x86_64.AppImage"; \
	mkdir -p "$$HOME/.local/bin"; \
	ln -sf "$$HOME/apps/sioyek.appimage" "$$HOME/.local/bin/sioyek"; \
	echo "[sioyek]: Done"

#============================================= Games ==============================================
steam: ## Install Steam
	@pacman-conf --repo-list | grep -Fxq multilib || { \
		echo 'Enable [multilib] in /etc/pacman.conf and run sudo pacman -Syu before installing Steam.' >&2; \
		exit 1; \
	}
	$(INSTALL) steam
	$(INSTALL) --asdeps ntsync-autoload

minecraft: ## Install Minecraft
	$(FLATINSTALL) com.atlauncher.ATLauncher

osu: ## Install osu
	$(PARUINSTALL) osu-lazer-bin
	@# Fix osu audio issues, they use BASS backend which needs ALSA
	@# TODO: should I always install it on a fresh system?
	@if ! pacman -Q pipewire-alsa &>/dev/null; then \
		$(INSTALL) pipewire-alsa && \
		systemctl --user restart pipewire pipewire-pulse wireplumber; \
	fi

0ad: ## Install 0ad
	$(INSTALL) 0ad

luanti: ## Install luanti
	$(INSTALL) luanti

doom: ## Install Doom
	$(PARUINSTALL) freedoom gzdoom

board-games: ## Install Board Games
	$(INSTALL) gnome-2048 bovo

#==================================================================================================

# TODO: Ethical hacking & Penetration Testing Tools
# NMAP
# Wireshark
# Metasploit
# Aircrack-ng
# HashCat (JohnTheRipper, Nikto, Burpsuite)
# Skip Fish
# SQL Map
# hPing3
# Social Engineering Toolkit

#==================================================================================================

file-manager: ## Install pcmanfm and dolphin
	@# Options:
	@# - krusader - Total Commander for linux (vsplit by default)
	@# - pcmanfm - LXDE/LXQt file manager (the fastest)
	@# - thunar - Xfce file manager (close second)
	@# - dolphin - KDE file manager (good looking)
	@# dolphin comes with MTP Android file transfer support,
	@# pcmanfm and thunar need gvfs-mtp installed
	$(INSTALL) pcmanfm gvfs-mtp
	$(INSTALL) dolphin

image-viewer: ## Install feh, sxiv and nomacs
	$(INSTALL) feh sxiv
	$(FLATINSTALL) org.nomacs.ImageLounge

screenshot-tool: ## Install screenshot tools for X11 and Wayland to be used with my script
	$(INSTALL) maim slop satty
	$(INSTALL) grim slurp swappy

screen-recorder: ## Install screen recording tools for X11 and Wayland to be used with my script
	$(INSTALL) ffmpeg xorg-xwininfo
	$(INSTALL) wf-recorder slurp

pdf-viewer: ## Install zathura and okular
	@# Options:
	@# - Zathura (vith vim bindings)
	@# - Okular (from KDE)
	@# - Papers (from Gnome)
	@# - Atril (Evince fork)
	@# - Sioyek (PDF Viewer with focus on research papers - similar to zathura)
	$(INSTALL) zathura zathura-pdf-mupdf okular

pdf-editor: ## Install Stirling PDF (open source iLovePDF)
	@#$(FLATINSTALL) io.github.JakubMelka.Pdf4qt
	@echo "Installing Stirling PDF..."
	curl -L https://files.stirlingpdf.com/linux-installer.AppImage --output stirling.AppImage --output-dir /tmp
	@# Add to gearlever
	flatpak run it.mijorus.gearlever --integrate --yes /tmp/stirling.AppImage
	@# If I have gearlever configured correctly, the appimages go to ~/apps
	@# Symlink this appimage to ~/.local/bin so I can run it from the terminal
	@#ln -s $$HOME/apps/stirlingpdf.appimage $$HOME/.local/bin/stirling

sysmon: ## Install btop, mission-center and resources
	$(INSTALL) btop mission-center resources

apps: ## Install gdu, mpv, file-manager, image-viewer, screenshot-tool, sysmon, pdf-viewers, thorium, telegram
	@echo "==================================================================="
	@echo "Installing apps..."
	@echo "==================================================================="
	$(INSTALL) gdu mpv
	@make file-manager
	@make image-viewer
	@make screenshot-tool
	@make sysmon
	@make pdf-viewer
	@make thorium
	@make telegram

#==================================================================================================
install: ## Setup arch after new installation
	@echo "==================================================================="
	@echo "Installing everything..."
	@echo "==================================================================="
	@# symlink my configs
	@./install
	@# programming languages
	@make python
	@make rust
	@make go
	@# aur helper
	@make paru
	@# must have
	@make flatpak
	@# network manager extras
	@ $(INSTALL) network-manager-applet nm-connection-editor
	@# window manager
	@make qtile
	@make hyprland
	@# terminal
	@make kitty
	@make ghostty
	@make alacritty
	@# fonts
	$(INSTALL) noto-fonts noto-fonts-cjk noto-fonts-emoji noto-fonts-extra
	$(INSTALL) terminus-font
	@make maple-mono
	@make getnf
	@getnf -i JetBrainsMono,IBMPlexMono,CascadiaCode,GeistMono
	@# shell
	@make zsh
	$(INSTALL) tmux
	@# node
	@make mise
	@# editor
	@make neovim
	@echo "========================== DONE ==================================="

#==================================================================================================

.PHONY: all help vimdir getnf wallpapers maple-mono bluetooth printer brightnessctl\
	mise python python-modules rust julia go tectonic typst typescript lean \
	paru downgrade flatpak gearlever flatseal docker lazydocker lf yazi gh waypaper \
	nvim-reqs nvim-build-reqs nvim-dev uninstall-nvim-dev clean-nvim purge-nvim neovim neovide \
	zoxide zsh zap \
	awesome qtile hyprland fix-nvidialand hyprhook undo-hyprhook cursor \
	kde cosmic \
	alacritty kitty wezterm ghostty \
	brave chrome thorium helium zen vivaldi \
	anydesk rustdesk \
	thunderbird telegram discord spotify ncspot spotify-player \
	obs audacity gimp kdenlive lossless-cut inkscape vlc vscode \
	office artcraft deckcraft pdfcraft \
	quickemu vpn torrent ventoy caligula localsend android clamav lynis tailscale \
	ollama llmfit opencode codex t3code handy \
	anki pomodorolm syncthing obsidian blanket sioyek \
	steam minecraft osu 0ad luanti doom board-games \
	file-manager image-viewer screenshot-tool screen-recorder pdf-viewer pdf-editor sysmon apps \
	install
