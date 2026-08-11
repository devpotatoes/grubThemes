#!/bin/bash

if [[ $EUID -ne 0 ]]; then
    echo "Error: This script must be run as root."

    exit 1
fi

THEME_NAME="$1"

if [[ -z "$THEME_NAME" ]]; then
    echo "Usage: $0 <themeName>"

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

THEME_DIR="$GRUB_DIR/themes/$THEME_NAME"

if [[ -d "$THEME_DIR" ]]; then
    rm -rf "$THEME_DIR"
else
    echo "Error: Theme '$THEME_NAME' is not installed."

    exit 1
fi

GRUB_DEFAULT_FILE="/etc/default/grub"
UPDATE_GRUB=false

if [[ -f "$GRUB_DEFAULT_FILE" ]]; then
    CURRENT_THEME=$(grep -E '^[[:space:]]*GRUB_THEME=' "$GRUB_DEFAULT_FILE" | cut -d'"' -f2)

    if [[ "$CURRENT_THEME" == "$THEME_DIR/theme.txt" ]]; then
        sed -i '/^[[:space:]]*GRUB_THEME=/d' "$GRUB_DEFAULT_FILE"

        UPDATE_GRUB=true
    fi
fi

if [[ "$UPDATE_GRUB" == true ]]; then
    if command -v grub-mkconfig >/dev/null 2>&1; then
        GRUB_MKCONFIG=grub-mkconfig
    elif command -v grub2-mkconfig >/dev/null 2>&1; then
        GRUB_MKCONFIG=grub2-mkconfig
    else
        echo "Error: grub-mkconfig command not found."
        exit 1
    fi

    "$GRUB_MKCONFIG" -o "$GRUB_DIR/grub.cfg"
fi

echo "Theme '$THEME_NAME' has been uninstalled successfully."