#!/usr/bin/env bash
#
# verify-stack.sh — verifica la instalación del stack de ahorro de tokens.
# No instala nada. Solo comprueba binarios, configuración y estado.
#
# Uso:
#   bash scripts/verify-stack.sh
#
# Código de salida:
#   0  todo OK
#   1  hay al menos un chequeo fallido

set -u

PASS=0
FAIL=0
WARN=0

green() { printf '\033[32m%s\033[0m' "$1"; }
red()   { printf '\033[31m%s\033[0m' "$1"; }
yellow(){ printf '\033[33m%s\033[0m' "$1"; }

ok()   { green "  OK   "; printf ' %s\n' "$1"; PASS=$((PASS + 1)); }
bad()  { red   "  FAIL "; printf ' %s\n' "$1"; FAIL=$((FAIL + 1)); }
warn() { yellow "  WARN "; printf ' %s\n' "$1"; WARN=$((WARN + 1)); }
section() { printf '\n%s\n' "$1"; }

has_cmd() { command -v "$1" >/dev/null 2>&1; }

check_cmd() {
  local cmd="$1" label="$2"
  if has_cmd "$cmd"; then
    local version
    version="$("$cmd" --version 2>&1 | head -1)"
    ok "$label — ${version:-instalado}"
  else
    bad "$label — no encontrado en PATH"
  fi
}

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
OPENCODE_JSON="$CONFIG_DIR/opencode.json"
OPENCODE_JSONC="$CONFIG_DIR/opencode.jsonc"
AGENTS_MD="$CONFIG_DIR/AGENTS.md"

printf '\n=== Verificación del stack de ahorro de tokens ===\n'
printf 'Config de OpenCode: %s\n' "$CONFIG_DIR"

section "[1/6] Binarios"
check_cmd opencode "OpenCode"
check_cmd rtk "RTK"
check_cmd headroom "Headroom"
check_cmd codebase-memory-mcp "TokenSave (codebase-memory-mcp)"
check_cmd openspec "OpenSpec"

section "[2/6] Requisitos base"
check_cmd git "git"
check_cmd node "Node.js"
check_cmd python3 "Python 3"
check_cmd uv "uv"
if has_cmd rg; then ok "ripgrep — $(rg --version | head -1)"; else warn "ripgrep — no encontrado (algunos filtros de RTK lo usan)"; fi

section "[3/6] Servidores MCP"
if [ -f "$OPENCODE_JSON" ]; then
  if grep -q "codebase-memory-mcp" "$OPENCODE_JSON"; then
    ok "MCP codebase-memory-mcp registrado"
  else
    bad "MCP codebase-memory-mcp no registrado en opencode.json"
  fi
  if grep -q '"headroom"' "$OPENCODE_JSON"; then
    ok "MCP headroom registrado"
  else
    warn "MCP headroom no registrado (podés usar 'headroom wrap opencode')"
  fi
else
  bad "No existe $OPENCODE_JSON"
fi

section "[4/6] Caveman"
if [ -d "$CONFIG_DIR/skills/caveman" ]; then
  ok "Skill caveman instalada"
else
  bad "Skill caveman no encontrada"
fi
if [ -f "$AGENTS_MD" ] && grep -q "caveman" "$AGENTS_MD"; then
  ok "Bloque caveman presente en AGENTS.md"
else
  warn "Bloque caveman ausente en AGENTS.md"
fi

section "[5/6] Estado de las herramientas"
if has_cmd rtk; then
  if rtk gain >/dev/null 2>&1; then
    ok "rtk gain responde"
  else
    warn "rtk gain falló (¿instalaste Rust Token Killer por error?)"
  fi
fi
if has_cmd headroom; then
  if headroom doctor >/dev/null 2>&1; then
    ok "headroom doctor sin fallas"
  else
    warn "headroom doctor devolvió advertencias (normal si la sesión no está envuelta) — corré 'headroom doctor' para ver el detalle"
  fi
fi

section "[6/6] OpenSpec en el proyecto actual"
if [ -d "$PWD/openspec" ]; then
  ok "Directorio openspec/ presente"
  if has_cmd openspec; then
    if openspec list >/dev/null 2>&1; then
      ok "openspec list responde"
    else
      bad "openspec list falló"
    fi
  fi
else
  warn "Este directorio no tiene openspec/ — corré 'openspec init --tools opencode' en tu proyecto"
fi

printf '\n=== Resumen ===\n'
printf 'OK: %d   WARN: %d   FAIL: %d\n' "$PASS" "$WARN" "$FAIL"

if [ "$FAIL" -gt 0 ]; then
  printf '\nHay fallos. Revisá RUNBOOK.md sección "Problemas comunes".\n'
  exit 1
fi

printf '\nStack verificado.\n'
exit 0
