#!/usr/bin/env bash
# Consulta o banco Protheus do Docker local em modo somente leitura (macOS/Linux).
#
# Uso: ferramentas/sql.sh "<SELECT ...>"
#
# - As tabelas de dicionário podem ser usadas sem o sufixo da empresa:
#   sx2, sx3, six, sx6... (views no schema dic apontando para sx2990, sx3990...).
# - Qualquer escrita é recusada (transação somente leitura).

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/comum.sh"

if [[ $# -ne 1 || "$1" == -h || "$1" == --help ]]; then
    sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    [[ $# -eq 1 ]] && exit 0 || exit 2
fi
CONSULTA="$1"

exigir_servico postgres-db
PSQL=("${COMPOSE[@]}" exec -T postgres-db psql -U postgres -d protheus -v ON_ERROR_STOP=1 -q -X)

# Views sem sufixo no schema dic (idempotente; nada é criado no schema public).
"${PSQL[@]}" >/dev/null <<'SQL'
SET client_min_messages TO warning;
CREATE SCHEMA IF NOT EXISTS dic;
DO $$
DECLARE t text;
BEGIN
  FOR t IN SELECT table_name FROM information_schema.tables
           WHERE table_schema = 'public' AND table_name ~ '^(sx[0-9a-z]|six)990$'
  LOOP
    EXECUTE format('CREATE OR REPLACE VIEW dic.%I AS SELECT * FROM public.%I', left(t, length(t) - 3), t);
  END LOOP;
END $$;
SQL

printf '%s\n' \
    "BEGIN TRANSACTION READ ONLY;" \
    "SET LOCAL search_path TO dic, public;" \
    "$CONSULTA" \
    ";" \
    "COMMIT;" | "${PSQL[@]}" -P pager=off
