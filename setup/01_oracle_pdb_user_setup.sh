#!/usr/bin/env bash

set -euo pipefail

ORACLE_PDB_NAME="${ORACLE_PDB_NAME:-PROJ_A_PDB}"
ORACLE_PDB_ADMIN="${ORACLE_PDB_ADMIN:-admin_pdb}"
ORACLE_PDB_ADMIN_PWD="${ORACLE_PDB_ADMIN_PWD:-AdminDev#123}"
APP_DB_USER="${APP_DB_USER:-app_user}"
APP_DB_PWD="${APP_DB_PWD:-AppDev#123}"
APP_TABLESPACE="${APP_TABLESPACE:-APP_DATA}"
ORADATA_BASE="${ORADATA_BASE:-/opt/oracle/oradata/XE}"

PDB_UPPER="$(printf '%s' "$ORACLE_PDB_NAME" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9_')"
ADMIN_UPPER="$(printf '%s' "$ORACLE_PDB_ADMIN" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9_')"
USER_UPPER="$(printf '%s' "$APP_DB_USER" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9_')"
TS_UPPER="$(printf '%s' "$APP_TABLESPACE" | tr '[:lower:]' '[:upper:]' | tr -cd 'A-Z0-9_')"
PDB_LOWER="$(printf '%s' "$PDB_UPPER" | tr '[:upper:]' '[:lower:]')"
TS_LOWER="$(printf '%s' "$TS_UPPER" | tr '[:upper:]' '[:lower:]')"

PDB_DIR="${ORADATA_BASE}/${PDB_LOWER}"
DATAFILE_PATH="${PDB_DIR}/${TS_LOWER}01.dbf"

echo "[oracle-init] PDB=${PDB_UPPER} | TS=${TS_UPPER} | USER=${USER_UPPER} | DIR=${PDB_DIR}"

sqlplus -s / as sysdba <<EOSQL
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
SET SERVEROUTPUT ON

ALTER SESSION SET CONTAINER = CDB\$ROOT;

DECLARE
  v_count NUMBER := 0;
BEGIN
  SELECT COUNT(*) INTO v_count FROM v\$pdbs WHERE UPPER(name) = '${PDB_UPPER}';
  IF v_count = 0 THEN
    EXECUTE IMMEDIATE q'[
      CREATE PLUGGABLE DATABASE ${PDB_UPPER}
        ADMIN USER ${ADMIN_UPPER} IDENTIFIED BY "${ORACLE_PDB_ADMIN_PWD}"
        FILE_NAME_CONVERT = ('${ORADATA_BASE}/pdbseed/', '${PDB_DIR}/')
    ]';
  END IF;
END;
/

ALTER PLUGGABLE DATABASE ${PDB_UPPER} OPEN;
ALTER PLUGGABLE DATABASE ${PDB_UPPER} SAVE STATE;

ALTER SESSION SET CONTAINER = ${PDB_UPPER};

DECLARE
  v_ts  NUMBER := 0;
  v_usr NUMBER := 0;
BEGIN
  SELECT COUNT(*) INTO v_ts FROM dba_tablespaces WHERE tablespace_name = '${TS_UPPER}';
  IF v_ts = 0 THEN
    EXECUTE IMMEDIATE q'[
      CREATE TABLESPACE ${TS_UPPER}
        DATAFILE '${DATAFILE_PATH}'
        SIZE 100M AUTOEXTEND ON NEXT 50M MAXSIZE UNLIMITED
    ]';
  END IF;

  SELECT COUNT(*) INTO v_usr FROM dba_users WHERE username = '${USER_UPPER}';
  IF v_usr = 0 THEN
    EXECUTE IMMEDIATE q'[
      CREATE USER ${USER_UPPER} IDENTIFIED BY "${APP_DB_PWD}"
        DEFAULT TABLESPACE ${TS_UPPER}
        TEMPORARY TABLESPACE temp
        QUOTA UNLIMITED ON ${TS_UPPER}
    ]';
    EXECUTE IMMEDIATE 'GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE PROCEDURE TO ${USER_UPPER}';
  END IF;
END;
/
EOSQL
