#!/usr/bin/env bash
# Mostra o console.log do appserver do Docker local (macOS/Linux).
#
# Uso: ferramentas/logs.sh [--linhas N] [--erros]
#
# --linhas N  quantas linhas do fim do log ler (padrão: 100)
# --erros     mostra só as linhas de erro, com 3 linhas de contexto depois

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"

LINHAS=100
SO_ERROS=0
while [[ $# -gt 0 ]]; do
    case "$1" in
        --linhas) [[ "${2:-}" =~ ^[0-9]+$ ]] || { erro "--linhas precisa de um número."; exit 2; }; LINHAS="$2"; shift 2 ;;
        --erros) SO_ERROS=1; shift ;;
        -h|--help) sed -n '2,8p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) erro "Opção desconhecida: $1"; exit 2 ;;
    esac
done

exigir_servico appserver
LOG=/opt/totvs/appserver/console.log
# O console.log é gravado em CP1252; a conversão para UTF-8 acontece dentro do container.
if [[ $SO_ERROS -eq 1 ]]; then
    COMANDO="tail -n $LINHAS $LOG | iconv -c -f CP1252 -t UTF-8 | grep -a -E -A3 'THREAD ERROR|\\[ERROR\\]|\\[FATAL\\]|Error - ' || true"
else
    COMANDO="tail -n $LINHAS $LOG | iconv -c -f CP1252 -t UTF-8"
fi
"${COMPOSE[@]}" exec -T appserver sh -c "$COMANDO"
