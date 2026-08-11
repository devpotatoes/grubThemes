#!/bin/bash

if [[ $EUID -ne 0 ]]; then
    echo "Error: This script must be run as root."

    exit 1
fi

THEME_NAME="$1"
BOOT_TIME="$2"

if [[ -z "$THEME_NAME" || -z "$BOOT_TIME" ]]; then
    echo "Usage: $0 <themeName> <bootTimeout>"
    
    exit 1
fi

if ! [[ "$BOOT_TIME" =~ ^[0-9]+$ ]]; then
    echo "Error: Boot timeout must be a non-negative integer."
    
    exit 1
fi

if [[ ! -d "./$THEME_NAME" ]]; then
    echo "Error: Theme directory './$THEME_NAME' not found."
    
    exit 1
fi

if [[ -d /boot/grub ]]; then
    GRUB_DIR=/boot/grub
elif [[ -d /boot/grub2 ]]; then
    GRUB_DIR=/boot/grub2
else
    echo "Error: Could not find the GRUB directory."
    
    exit 1
fi

if command -v grub-mkconfig >/dev/null 2>&1; then
    GRUB_MKCONFIG=grub-mkconfig
elif command -v grub2-mkconfig >/dev/null 2>&1; then
    GRUB_MKCONFIG=grub2-mkconfig
else
    echo "Error: grub-mkconfig command not found."
    
    exit 1
fi

GRUB_DEFAULT_FILE=/etc/default/grub

if [[ ! -f "$GRUB_DEFAULT_FILE" ]]; then
    echo "Error: $GRUB_DEFAULT_FILE not found."
    
    exit 1
fi

if grep -qE '^[[:space:]]*GRUB_TIMEOUT[[:space:]]*=' "$GRUB_DEFAULT_FILE"; then
    sed -i -E "s|^[[:space:]]*GRUB_TIMEOUT[[:space:]]*=.*|GRUB_TIMEOUT=$BOOT_TIME|" "$GRUB_DEFAULT_FILE"
else
    echo "GRUB_TIMEOUT=$BOOT_TIME" >> "$GRUB_DEFAULT_FILE"
fi

mkdir -p "$GRUB_DIR/themes"

THEME_DIR="$GRUB_DIR/themes/$THEME_NAME"

rm -rf "$THEME_DIR"
cp -r "./$THEME_NAME" "$THEME_DIR"

sed -i '/^GRUB_THEME=/d' "$GRUB_DEFAULT_FILE"

echo "GRUB_THEME=\"$THEME_DIR/theme.txt\"" >> "$GRUB_DEFAULT_FILE"

"$GRUB_MKCONFIG" -o "$GRUB_DIR/grub.cfg"