#!/usr/bin/bashio

JSONSOURCE="/data/options.json"
mapfile -t arr < <(jq -r 'keys[]' "${JSONSOURCE}")
for KEY in "${arr[@]}"; do
    if bashio::config.has_value "$KEY"; then
        VALUE=$(bashio::config "$KEY")
        export "$KEY=$VALUE"
    fi
done

mkdir -p /config/db
mkdir -p /config/backups
rm -rf /floppy/db
rm -rf /floppy/backups
ln -s /config/db /floppy/
ln -s /config/backups /floppy/

CONFIGPATH="/config/custom.sh"

if [ ! -f $CONFIGPATH ]; then
    cp /custom.sh $CONFIGPATH
fi

chmod +x $CONFIGPATH

if [ -n "${SET_ADMIN:-}" ]; then
    python manage.py promote_superuser "$SET_ADMIN"
    bashio::addon.option "SET_ADMIN"
fi

if bashio::config.true 'PREPARE_MIGRATIONS'; then
    python manage.py sqlite_startup --prepare-migrations
    bashio::addon.option "PREPARE_MIGRATIONS"
fi

exec $CONFIGPATH
