If this is a production environment, make appropriate changes:

### Provide custom SSL certificates
You can provide your own certificates, read more in [SSL section](ssl.md)

### Published port
The compose file publishes `10443` for HTTPS. Port 80 is not published. Clipboard sync needs HTTPS when the host is not localhost.

### Set DJANGO_SECRET_KEY
Required. Use 50 or more characters. Do not use `$`, because Compose expands it.

### Set FIELD_ENCRYPTION_KEY
Required. Generate one before the first start and keep it. The server exits when the variable is empty. It does not create a replacement on startup.

If the database already holds connection passwords or SSH keys, reuse the key those values were written with. A different key makes them unreadable.

Generate a new key on a machine that already has the Python environment:

```shell
.venv/bin/python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
```

Once the stack is running you can also print a new key with:

```shell
docker compose exec server ./manage.py generate_encryption_key
```

Put the value you intend to keep into `.env` before you store any passwords.

### Back up the database and the field key together

Run `scripts/backup-db.sh` while the stack is up. It writes a `pg_dump` and a copy of `.env` into `GUACOZY_BACKUP_DIR`. That directory must be outside the git repo. The dump can be read only with the same `FIELD_ENCRYPTION_KEY` that wrote it.

```shell
mkdir -p /var/backups/guacozy
GUACOZY_BACKUP_DIR=/var/backups/guacozy ./scripts/backup-db.sh
```

Schedule that command, for example once a night. Do not commit the dump or `.env`. Take a backup before you add the machines you plan to keep.

### Agent tokens

A token created on the start panel lasts 30 days. The start panel shows the expiry. A token that already exists when this version is applied lasts 30 days from the migration, so it keeps working. Revoke a token on the start panel to cut it off sooner.

### Postgres password
`POSTGRES_PASSWORD` is required and must be letters and digits. Postgres uses it when the data volume is first created. A volume created earlier with trust authentication keeps that setting. The password in `.env` does not change it. Set the role password and `pg_hba` yourself, or start a new volume.
