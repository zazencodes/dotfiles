#!/bin/bash
# Usage:
#   ./symlink_dotfiles.sh bin

if [ -z "$1" ]; then
  echo "Usage: $(basename "$0") <folder>"
  exit 1
fi

FOLDER="$1"

DOTFILES_DIR=~/dotfiles/$FOLDER
TARGET_DIR=~/$FOLDER

if [[ ! -d "$DOTFILES_DIR" ]]; then
    echo "Missing dotfiles directory: $DOTFILES_DIR" >&2
    exit 1
fi

for file in "$DOTFILES_DIR"/*; do
    filename=$(basename "$file")
    target="$TARGET_DIR/$filename"

    if [ -L "$target" ]; then
        echo "$target already exists as a symlink."
    elif [ -e "$target" ]; then
        echo "$target already exists as a regular file."
    else
        ln -s "$file" "$target"
        echo "Created symlink: $target -> $file"
    fi
done

