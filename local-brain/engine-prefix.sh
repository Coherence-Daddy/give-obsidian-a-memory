#!/usr/bin/env bash
# Local Brain — engine-prefix resolver.
# Prints the command-line prefix the launchers should run, given the
# current engine.conf and (optional) .env settings.
#
# Output examples:
#   claude
#   claude-gemma
#   ANTHROPIC_BASE_URL='https://ollama.com/v1' ANTHROPIC_API_KEY='sk-...' ANTHROPIC_MODEL='gpt-oss:120b' claude
#
# Used by ask.command / intake.command / import.command via:
#   PREFIX=$(./engine-prefix.sh)
#   do script "... && $PREFIX '$SLASH_CMD'"

set -e
cd "$(dirname "$0")"

[ -f .env ] && set -a && . ./.env && set +a
. ./engine.conf

q() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

case "$ACTIVE_ENGINE" in
  ollama)
    if [ -n "${OLLAMA_API_KEY:-}" ]; then
      base="${OLLAMA_BASE_URL:-https://ollama.com/v1}"
      model="${OLLAMA_MODEL:-gpt-oss:120b}"
      printf 'ANTHROPIC_BASE_URL=%s ANTHROPIC_API_KEY=%s ANTHROPIC_MODEL=%s ANTHROPIC_SMALL_FAST_MODEL=%s claude' \
        "$(q "$base")" "$(q "$OLLAMA_API_KEY")" "$(q "$model")" "$(q "$model")"
    else
      printf '%s' "$OLLAMA_BIN"
    fi
    ;;
  *)
    if [ -n "${ANTHROPIC_API_KEY:-}" ]; then
      printf 'ANTHROPIC_API_KEY=%s claude' "$(q "$ANTHROPIC_API_KEY")"
    else
      printf '%s' "$ANTHROPIC_BIN"
    fi
    ;;
esac
