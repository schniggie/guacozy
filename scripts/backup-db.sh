#!/bin/sh
# Dump the running Postgres database and store it with the field encryption key.
# Do not point GUACOZY_BACKUP_DIR at this repo. Nothing here is committed.
set -eu

if [ -z "${GUACOZY_BACKUP_DIR:-}" ]; then
    echo "Set GUACOZY_BACKUP_DIR to a directory outside this repo." >&2
    exit 1
fi

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
mkdir -p "$GUACOZY_BACKUP_DIR"
backup=$(CDPATH= cd -- "$GUACOZY_BACKUP_DIR" && pwd)

case "$backup/" in
    "$root/"*)
        echo "GUACOZY_BACKUP_DIR must be outside the git repo ($root)." >&2
        exit 1
        ;;
esac

cd "$root"
stamp=$(date -u +%Y%m%dT%H%M%SZ)
partial="$backup/guacozy-db-$stamp.dump.partial"
final="$backup/guacozy-db-$stamp.dump"

if ! docker compose exec -T db pg_dump -U postgres postgres > "$partial"; then
    rm -f "$partial"
    exit 1
fi
mv "$partial" "$final"

if [ -f "$root/.env" ]; then
    cp "$root/.env" "$backup/guacozy.env"
    chmod 600 "$backup/guacozy.env"
fi
chmod 600 "$final"

echo "Wrote $final"
echo "The matching field encryption key is in $backup/guacozy.env"
