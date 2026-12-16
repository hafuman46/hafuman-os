#!/bin/bash
set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    echo "Lutfen root yetkisiyle calistirin: sudo ./build.sh"
    exit 1
fi

ARCH="amd64"
DISTRO="bookworm"
ISO_NAME="hafuman-os-1.0-amd64.iso"

echo "=========================================="
echo "   HAFUMAN OS - Debian + Secure Boot ISO"
echo "=========================================="

REQUIRED_PKGS=(live-build debootstrap xorriso squashfs-tools)
MISSING=()
for pkg in "${REQUIRED_PKGS[@]}"; do
    if ! dpkg -s "$pkg" >/dev/null 2>&1; then
        MISSING+=("$pkg")
    fi
done

if [ "${#MISSING[@]}" -gt 0 ]; then
    echo "Eksik paketler kuruluyor: ${MISSING[*]}"
    apt-get update
    apt-get install -y "${MISSING[@]}" isolinux syslinux-efi grub-pc-bin grub-efi-amd64-bin mtools dosfstools
fi

echo "[1/3] Onceki derleme artıkları temizleniyor..."
lb clean --purge || true

echo "[2/3] live-build yapilandiriliyor ($DISTRO - $ARCH - Secure Boot Acik)..."
lb config \
    --distribution "$DISTRO" \
    --architectures "$ARCH" \
    --archive-areas "main contrib non-free non-free-firmware" \
    --debian-installer live \
    --bootappend-live "boot=live components quiet splash locales=tr_TR.UTF-8 keyboard-layouts=tr" \
    --iso-application "HAFUMAN OS" \
    --iso-publisher "HAFUMAN" \
    --iso-volume "HAFUMAN_OS" \
    --bootloader grub-efi \
    --uefi-secure-boot enable \
    --binary-images iso-hybrid

echo "[3/3] HAFUMAN OS ISO derleniyor (internet hizina bagli 10-25 dk surebilir)..."
lb build

if [ -f "live-image-amd64.hybrid.iso" ]; then
    mv "live-image-amd64.hybrid.iso" "$ISO_NAME"
    echo ""
    echo "=========================================="
    echo " BASARILI! Secure Boot uyumlu ISO hazir:"
    echo " $(pwd)/$ISO_NAME"
    echo "=========================================="
else
    echo "Hata: ISO dosyasi olusturulamadi. Loglari (build.log) kontrol edin."
    exit 1
fi
