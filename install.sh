#!/usr/bin/env bash
set -euo pipefail

BIN_DIR="$HOME/.local/bin"
BIN_PATH="$BIN_DIR/git-ai"
RAW_URL="https://raw.githubusercontent.com/rohitg00/git-ai/main/git-ai"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

printf "${BOLD}Installing git-ai...${RESET}\n"

for cmd in curl jq git; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf "${RED}error:${RESET} '%s' is required but not installed.\n" "$cmd"
    exit 1
  fi
done

mkdir -p "$BIN_DIR"

curl -fsSL "$RAW_URL" -o "$BIN_PATH"
chmod +x "$BIN_PATH"

printf "${GREEN}✔${RESET} Installed to ${CYAN}%s${RESET}\n" "$BIN_PATH"

if ! echo "$PATH" | tr ':' '\n' | grep -qx "$BIN_DIR"; then
  SHELL_NAME=$(basename "$SHELL")
  case "$SHELL_NAME" in
    zsh)  RC="$HOME/.zshrc" ;;
    bash) RC="$HOME/.bashrc" ;;
    fish) RC="$HOME/.config/fish/config.fish" ;;
    *)    RC="$HOME/.profile" ;;
  esac

  EXPORT_LINE='export PATH="$HOME/.local/bin:$PATH"'
  if [[ "$SHELL_NAME" == "fish" ]]; then
    EXPORT_LINE='set -gx PATH $HOME/.local/bin $PATH'
  fi

  if ! grep -qF '.local/bin' "$RC" 2>/dev/null; then
    echo "$EXPORT_LINE" >> "$RC"
    printf "${GREEN}✔${RESET} Added to ${CYAN}%s${RESET}\n" "$RC"
  fi

  printf "${YELLOW}▸${RESET} Run: ${BOLD}source %s${RESET}\n" "$RC"
fi

printf "\n${BOLD}Setup:${RESET}\n"
if [[ -z "${GROQ_API_KEY:-}" ]]; then
  printf "  1. Get a free API key at ${CYAN}https://console.groq.com${RESET}\n"
  printf "  2. Add to your shell config:\n"
  printf "     ${GREEN}export GROQ_API_KEY=\"your-key-here\"${RESET}\n"
else
  printf "  ${GREEN}✔${RESET} GROQ_API_KEY already set\n"
fi

printf "\n${BOLD}Usage:${RESET}\n"
printf "  ${CYAN}git ai${RESET}                  Auto-generate commit message\n"
printf "  ${CYAN}git ai \"added auth\"${RESET}     With context hint\n"
printf "  ${CYAN}git ai --skip${RESET}           Skip confirmation\n"
printf "\n${GREEN}${BOLD}Done!${RESET} 🚀\n"
