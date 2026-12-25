#!/bin/bash
# One live-build pipeline for local builds and CI. See docs/INSTALLATION.md.
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_JSON="${PROJECT_ROOT}/config/editions.json"
EDITION=""
VERSION="0.1.1-alpha"
BUILD_ROOT="${PROJECT_ROOT}/build"
OUTPUT_DIR=""
PREPARE_ONLY=false
BUILD_ALL=false
usage() {
    echo "Usage: $0 --edition desktop|leger|server [--version VERSION] [--build-root DIRECTORY] [--output-dir DIRECTORY] [--prepare-only]"
    echo "       $0 --all [--prepare-only]"
}
fail() { echo "[ERROR] $*" >&2; exit 1; }
while [[ $# -gt 0 ]]; do
    case "$1" in
        --edition|-e|--version|--build-root|--output-dir)
            [[ $# -ge 2 && -n "$2" ]] || fail "Missing value for $1"
            case "$1" in
                --edition|-e) EDITION="$2" ;;
                --version) VERSION="$2" ;;
                --build-root) BUILD_ROOT="$2" ;;
                --output-dir) OUTPUT_DIR="$2" ;;
            esac
            shift 2 ;;
        --prepare-only) PREPARE_ONLY=true; shift ;;
        --all) BUILD_ALL=true; shift ;;
        --help|-h) usage; exit 0 ;;
        *) fail "Unknown argument: $1" ;;
    esac
done
[[ "$VERSION" =~ ^[0-9][A-Za-z0-9.+~-]*$ ]] || fail "Invalid version"
command -v jq >/dev/null || fail "Install jq first"
[[ "$BUILD_ALL" == false || -z "$EDITION" ]] || fail "Use --all or --edition, not both"
if [[ "$BUILD_ALL" == true ]]; then
    EDITIONS=(desktop leger server)
else
    [[ -n "$EDITION" ]] || { usage; exit 1; }
    EDITIONS=("$EDITION")
fi
for edition in "${EDITIONS[@]}"; do
    case "$edition" in
        desktop|leger|server) ;;
        rpi) fail "RPi needs a board-specific image pipeline; it is not supported by this amd64 ISO builder." ;;
        *) fail "Unsupported edition: $edition" ;;
    esac
done
if [[ "$PREPARE_ONLY" == false ]]; then
    [[ "$(uname -s)" == Linux && "$(uname -m)" == x86_64 ]] || fail "Build on amd64 Debian Linux (or the documented Docker builder)."
    [[ $EUID -eq 0 ]] || fail "The live-build build must run as root. Configuration checks do not need root."
    [[ -f /etc/os-release ]] || fail "Use the documented Debian builder"
    distro=$(
        # shellcheck source=/dev/null
        . /etc/os-release
        printf '%s:%s' "${ID:-}" "${VERSION_CODENAME:-}"
    )
    [[ "$distro" == debian:trixie ]] || fail "Use Debian 13 amd64 or the documented container"
    for cmd in lb debootstrap xorriso mcopy sha256sum cc flock; do
        command -v "$cmd" >/dev/null || fail "Missing build command: $cmd (see docs/INSTALLATION.md)"
    done
fi
mkdir -p "$BUILD_ROOT"
BUILD_ROOT="$(cd "$BUILD_ROOT" && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-${BUILD_ROOT}/output}"
mkdir -p "$OUTPUT_DIR" "$OUTPUT_DIR/../logs"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"
LOG_DIR="$(cd "$OUTPUT_DIR/../logs" && pwd)"
for edition in "${EDITIONS[@]}"; do
    config=$(jq -ce --arg edition "$edition" '.[] | select(.edition == $edition)' "$CONFIG_JSON")
    arch=$(jq -r '.arch' <<< "$config")
    codename=$(jq -r '.codename' <<< "$config")
    lang=$(jq -r '.lang' <<< "$config")
    keyboard=$(jq -r '.keyboard' <<< "$config")
    timezone=$(jq -r '.timezone' <<< "$config")
    hostname=$(jq -r '.hostname' <<< "$config")
    [[ "$arch" == amd64 ]] || fail "This pipeline supports amd64 only"
    case "$edition:$codename" in
        desktop:trixie|leger:bookworm|server:bookworm) ;;
        *) fail "Unsupported edition/base combination: $edition/$codename" ;;
    esac
    lb_dir=$(mktemp -d "${BUILD_ROOT}/${edition}.XXXXXX")
    cache_dir="${BUILD_ROOT}/cache/${codename}-${arch}"
    mkdir -p "$cache_dir"
    if [[ "$PREPARE_ONLY" == false ]]; then
        exec 9>"$cache_dir/.build.lock"
        flock -n 9 || fail "Another build is using $cache_dir"
    fi
    ln -s "$cache_dir" "$lb_dir/cache"
    log_file="${LOG_DIR}/$(basename "$lb_dir").log"
    output_name="terangaos-${VERSION}-${edition}-${arch}"
    mkdir -p "$lb_dir/config/package-lists" "$lb_dir/config/hooks/live" \
        "$lb_dir/config/includes.installer" "$lb_dir/config/includes.binary" "$lb_dir/auto"
    cp "$PROJECT_ROOT/config/package-lists/base.list.chroot" "$lb_dir/config/package-lists/"
    cp "$PROJECT_ROOT/config/package-lists/amd64.list.chroot" "$lb_dir/config/package-lists/"
    cp "$PROJECT_ROOT/config/package-lists/${edition}.list.chroot" "$lb_dir/config/package-lists/"
    cp "$PROJECT_ROOT/config/hooks/common/"*.hook.chroot "$lb_dir/config/hooks/live/"
    case "$edition" in
        desktop) cp "$PROJECT_ROOT/config/hooks/desktop/"*.hook.chroot "$lb_dir/config/hooks/live/" ;;
        leger) cp "$PROJECT_ROOT/config/hooks/rpi/"*.hook.chroot "$lb_dir/config/hooks/live/" ;;
    esac
    chmod +x "$lb_dir/config/hooks/live/"*.hook.chroot
    cp -R "$PROJECT_ROOT/config/includes.chroot" "$lb_dir/config/"
    cp "$PROJECT_ROOT/config/preseed/common.preseed.cfg" "$lb_dir/config/includes.installer/preseed.cfg"
    mkdir -p "$lb_dir/config/includes.chroot/usr/share/terangaos/branding"
    cp "$PROJECT_ROOT/assets/branding/logo/logo.png" "$lb_dir/config/includes.chroot/usr/share/terangaos/branding/logo.png"
    cp "$PROJECT_ROOT/assets/branding/logo/avatar.png" "$lb_dir/config/includes.chroot/usr/share/terangaos/branding/avatar.png"
    install -D -m 0644 "$PROJECT_ROOT/assets/branding/desktop/terangaos-installer.desktop" \
        "$lb_dir/config/includes.chroot/usr/share/terangaos/branding/terangaos-installer.desktop"
    cp "$PROJECT_ROOT/assets/branding/wallpapers/dakar-sunset.png" "$lb_dir/config/includes.chroot/usr/share/terangaos/branding/wallpaper-default.png"
    # Keep the desktop wallpaper at the path consumed by the KDE/ XFCE hooks.
    mkdir -p "$lb_dir/config/includes.chroot/usr/share/backgrounds/terangaos"
    cp "$PROJECT_ROOT/assets/branding/wallpapers/dakar-sunset.png" "$lb_dir/config/includes.chroot/usr/share/backgrounds/terangaos/dakar-sunset.png"
    if [[ "$edition" == desktop ]]; then
        share="$lb_dir/config/includes.chroot/usr/share"
        cp -R "$PROJECT_ROOT/config/bootloaders" "$lb_dir/config/"
        mkdir -p "$share/plymouth/themes/terangaos"
        cp -R "$PROJECT_ROOT/assets/branding/boot/plymouth/terangaos/." \
            "$share/plymouth/themes/terangaos/"
        mkdir -p "$share/terangaos/themes" "$share/plasma/look-and-feel" \
            "$share/wallpapers/TerangaDakar/contents/images" \
            "$share/plasma/desktoptheme" "$share/icons" "$share/Kvantum" \
            "$share/color-schemes" "$share/aurorae/themes"
        cp -R "$PROJECT_ROOT/assets/themes/win11os" "$share/terangaos/themes/"
        cp -R "$PROJECT_ROOT/assets/themes/windows-modern/plasma/desktoptheme/Windows-modern-dark" \
            "$share/plasma/desktoptheme/"
        cp -R "$PROJECT_ROOT/assets/themes/windows-modern/icons/windows-modern" "$share/icons/"
        cp -R "$PROJECT_ROOT/assets/themes/windows-modern/Kvantum/Windows-modern" "$share/Kvantum/"
        cp "$PROJECT_ROOT/assets/themes/windows-modern/color-schemes/WindowsModernDark.colors" \
            "$share/color-schemes/"
        cp -R "$PROJECT_ROOT/assets/themes/windows-modern/aurorae/windows-modern-dark-aurorae" \
            "$share/aurorae/themes/"
        mkdir -p "$lb_dir/config/includes.chroot/usr/share/doc/terangaos/windows-modern"
        cp "$PROJECT_ROOT/assets/themes/windows-modern/ATTRIBUTION.md" \
            "$PROJECT_ROOT/assets/themes/windows-modern/AUTHORS" \
            "$PROJECT_ROOT/assets/themes/windows-modern/LICENSE" \
            "$lb_dir/config/includes.chroot/usr/share/doc/terangaos/windows-modern/"
        cp -R "$PROJECT_ROOT/assets/themes/org.terangaos.desktop" "$share/plasma/look-and-feel/"
        mkdir -p "$share/plasma/plasmoids"
        cp -R "$PROJECT_ROOT/assets/third_party/org.kde.windowsmodern.startmenu" \
            "$share/plasma/plasmoids/"
        # Preserve the source asset name used by the applet's custom-image setting.
        cp "$PROJECT_ROOT/assets/branding/logo/logo-icon.png" "$share/terangaos/branding/logo-icon.png"
        cp "$PROJECT_ROOT/assets/branding/wallpapers/dakar-sunset.png" \
            "$share/wallpapers/TerangaDakar/contents/images/1024x1024.jpg"
    fi
    cp "$PROJECT_ROOT/docs/INSTALLATION.md" "$lb_dir/config/includes.binary/INSTALLATION.md"
    mkdir -p "$lb_dir/config/includes.chroot/usr/share/doc/terangaos"
    cp "$PROJECT_ROOT/docs/INSTALLATION.md" "$lb_dir/config/includes.chroot/usr/share/doc/terangaos/INSTALLATION.md"
    jq -n --arg version "$VERSION" --arg edition "$edition" --arg arch "$arch" \
        --arg revision "$(git -C "$PROJECT_ROOT" rev-parse HEAD 2>/dev/null || echo unknown)" \
        --arg dirty "$(git -C "$PROJECT_ROOT" status --porcelain 2>/dev/null || echo unknown)" \
        '{version:$version,edition:$edition,architecture:$arch,source_revision:$revision,source_dirty:($dirty != "")}'  \
        > "$lb_dir/config/includes.chroot/usr/share/doc/terangaos/build.json"
    options=(--mode debian --architecture "$arch" --distribution "$codename"
        --archive-areas "main contrib non-free non-free-firmware" --apt-recommends false
        --cache true --cache-packages true --cache-stages bootstrap
        --binary-images iso-hybrid --debian-installer live --debian-installer-gui true
        --chroot-filesystem squashfs --chroot-squashfs-compression-type gzip
        --firmware-chroot false --firmware-binary false
        # Use an in-tree path: embedding the host's /var/tmp path makes the
        # installer look for a file that cannot exist inside the ISO.
        --debian-installer-preseedfile "config/includes.installer/preseed.cfg"
        --bootappend-live "boot=live components username=user locales=${lang} keyboard-layouts=${keyboard} timezone=${timezone} hostname=${hostname} quiet splash"
        --iso-application TerangaOS --iso-publisher "TerangaOS Project" --memtest none
        --security true --updates true)
    {
        printf '#!/bin/bash\nset -euo pipefail\nexec lb config noauto'
        printf ' %q' "${options[@]}"
        printf ' "$@"\n'
    } > "$lb_dir/auto/config"
    chmod +x "$lb_dir/auto/config"
    echo "[TerangaOS] Prepared ${edition}: ${lb_dir}"
    if [[ "$PREPARE_ONLY" == true ]]; then
        continue
    fi
    mkdir -p "$lb_dir/config/includes.chroot/usr/bin"
    cc -Wall -Wextra -Wpedantic -Werror -O2 -std=c11 -D_FORTIFY_SOURCE=2 -fstack-protector-strong \
        -Wl,-z,relro,-z,now -o "$lb_dir/config/includes.chroot/usr/bin/teranga" \
        "$PROJECT_ROOT/tools/teranga-cli/src/main.c"
    (cd "$lb_dir"; lb config; lb build) 2>&1 | tee "$log_file"
    iso="$lb_dir/live-image-${arch}.hybrid.iso"
    [[ -s "$iso" ]] || fail "No new ISO produced; inspect $log_file"
    cp "$iso" "$OUTPUT_DIR/${output_name}.iso"
    (cd "$OUTPUT_DIR"; sha256sum "${output_name}.iso" > "${output_name}.sha256")
    if [[ -f "$lb_dir/live-image-${arch}.packages" ]]; then
        cp "$lb_dir/live-image-${arch}.packages" "$OUTPUT_DIR/${output_name}.packages"
    fi
    echo "[TerangaOS] ISO: $OUTPUT_DIR/${output_name}.iso"
    flock -u 9
    exec 9>&-
done
