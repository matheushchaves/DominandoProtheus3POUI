#!/usr/bin/env bash
# Prepara os recursos de IA do protheus-devkit (macOS/Linux):
#  - skills oficiais da TOTVS em .claude/skills/ e .agents/skills/
#  - regras oficiais de código em .agents/totvs/AGENTS.md
#  - compilador advpls em ferramentas/.tds-ls/
#
# Uso: ferramentas/prepara-ia.sh [--com-superpowers]
# As versões ficam em ferramentas/ia.env.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"
source "$RAIZ/ferramentas/ia.env"

COM_SUPERPOWERS=0
for arg in "$@"; do
    case "$arg" in
        --com-superpowers) COM_SUPERPOWERS=1 ;;
        -h|--help) sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) erro "Opção desconhecida: $arg"; exit 2 ;;
    esac
done

for cmd in node npm curl unzip; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        if [[ "$cmd" == node || "$cmd" == npm ]]; then
            erro "Node.js não encontrado. Instale a versão LTS em https://nodejs.org e rode de novo."
        else
            erro "Comando '$cmd' não encontrado. Instale e rode de novo."
        fi
        exit 1
    fi
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

URL="https://github.com/totvs/engpro-advpl-tlpp-skills/releases/download/$TOTVS_SKILLS_VERSION"
echo "Baixando skills oficiais da TOTVS ($TOTVS_SKILLS_VERSION)..."
curl -fsSL -o "$TMP/skills.zip" "$URL/skills.zip"
curl -fsSL -o "$TMP/AGENTS.md" "$URL/AGENTS.md"
unzip -q "$TMP/skills.zip" -d "$TMP/zip"

COLECOES=(advpl-tlpp)
[[ $COM_SUPERPOWERS -eq 1 ]] && COLECOES+=(superpowers)

DESTINOS=("$RAIZ/.claude/skills" "$RAIZ/.agents/skills")
REGISTRO="$RAIZ/.agents/totvs/instaladas.txt"
mkdir -p "$RAIZ/.agents/totvs" "${DESTINOS[@]}"

# Remove só o que a instalação anterior colocou; skills do usuário ficam.
if [[ -f "$REGISTRO" ]]; then
    while IFS= read -r item; do
        [[ -n "$item" && "$item" != */* && "$item" != .* ]] || continue
        for destino in "${DESTINOS[@]}"; do rm -rf "${destino:?}/$item"; done
    done < "$REGISTRO"
fi

: > "$REGISTRO.novo"
for colecao in "${COLECOES[@]}"; do
    origem="$TMP/zip/skills/$colecao"
    [[ -d "$origem" ]] || { erro "Coleção '$colecao' não encontrada no pacote."; exit 1; }
    for pasta in "$origem"/*/; do
        item="$(basename "$pasta")"
        # Skills e a pasta references/ compartilhada (as skills apontam para ../references/).
        [[ -f "$pasta/SKILL.md" || "$item" == references ]] || continue
        for destino in "${DESTINOS[@]}"; do
            rm -rf "${destino:?}/$item"
            cp -R "$pasta" "$destino/$item"
        done
        echo "$item" >> "$REGISTRO.novo"
    done
done
mv "$REGISTRO.novo" "$REGISTRO"
cp "$TMP/AGENTS.md" "$RAIZ/.agents/totvs/AGENTS.md"
echo "$TOTVS_SKILLS_VERSION" > "$RAIZ/.agents/totvs/versao.txt"
echo "Skills instaladas: $(grep -vcx references "$REGISTRO") em .claude/skills/ e .agents/skills/"

echo "Instalando o compilador advpls (@totvs/tds-ls $TDS_LS_VERSION)..."
npm install --prefix "$TDS_LS_DIR" --no-audit --no-fund --loglevel=error "@totvs/tds-ls@$TDS_LS_VERSION" >/dev/null
ADVPLS="$(caminho_advpls)"
chmod +x "$ADVPLS"
echo "advpls: $("$ADVPLS" --version 2>&1 | head -1)"
echo "Pronto."
