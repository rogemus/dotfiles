#!/bin/bash

cleanup_dotfiles() {
  local files=(
    "~/.zprofile"
    "~/.zshrc"
    "~/.zshenv"
    "~/.gitconfig"
    "~/.hushlogin"
  )

  local folders=(
    "~/.config/nvim"
    "~/.config/zsh"
    "~/.config/git"
    "~/.config/lazygit"
    "~/.config/tmux"
    "~/.config/alacritty"
    "~/.config/ghostty"
    "~/.config/lazydocker"
    "~/.config/tmxu"
  )

  # info "Removing existing config files"
  rm -f ${files[@]}

  # info "Removing existing config directories"
  rm -rf ${folders[@]}
}

stow_dotfiles() {
  local dotfiles="nvim zsh git lazygit tmux ghostty lazydocker tmxu ai"
  local dirPath=$(pwd)
  # info "Stowing: $dotfiles"
  # stow reads ~/.stow-global-ignore at startup, so link it in its own run first
  stow --verbose 1 --target ~/ stow
  stow --verbose 1 --target ~/ $dotfiles
}

unstow_dotfiles() {
  local dotfiles="nvim zsh git lazygit tmux ghostty lazydocker tmxu ai stow"
  stow --delete --verbose 1 --target ~/ $dotfiles
}

cleanup_dotfiles
stow_dotfiles
# unstow_dotfiles 
