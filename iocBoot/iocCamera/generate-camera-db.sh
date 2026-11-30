#!/bin/sh

set -eu

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <SCRIPT_MAKE_DB> <IP_ADDRESS> <DB_FILE>" >&2
    exit 1
fi

SCRIPT_MAKE_DB="$1"
IP_ADDRESS="$2"
DB_FILE="$3"

echo "Downloading GenICam XML from '${IP_ADDRESS}'..."

if ! XML=$(timeout 15s arv-tool-0.8 -a "${IP_ADDRESS}" genicam) \
    || [ -z "${XML}" ]; then
    echo "ERROR: Failed to retrieve GenICam XML from '${IP_ADDRESS}'." >&2
    exit 1
fi

echo "Generating EPICS database..."

if ! printf '%s\n' "${XML}" | python3 "${SCRIPT_MAKE_DB}" \
    --devInt64 /dev/stdin "${DB_FILE}" \
    || [ ! -s "${DB_FILE}" ]; then
    echo "ERROR: Failed to generate EPICS database." >&2
    exit 1
fi

echo "Database '${DB_FILE}' generated successfully."
