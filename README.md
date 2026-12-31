# Oracle DB Docker Service

This repository contains a setup for running an Oracle Database service in a Docker container using `docker compose`.

## Prerequisites

- Docker installed on your system.

## Usage

1. Clone this repository:
    ```bash
    git clone https://github.com/DiogoMuguet/oracle-db.git && cd oracle-db
    ```

2. Update `docker-compose`:
    1. Set project name
    2. Set network configuration

3. Update `.env`:
    1. Set host port (`HOST_PORT_LISTENER`)
    2. Set database name (`ORACLE_PDB_NAME`)
    3. Set usernames (`ORACLE_PDB_ADMIN` and `APP_DB_USER`)
    4. Set passwords (`ORACLE_PDB_ADMIN_PWD` and `APP_DB_PWD`)

4. Create `data` folder at **project root** with the required permissions:
    ```bash
    mkdir data && chmod 777 data
    ```

5. Start the Oracle DB service:
    ```bash
    docker compose up -d
    ```

6. Access the database:
    - Host: `localhost`
    - Port: `HOST_PORT_LISTENER`
    - Default credentials: Refer to the `.env` file.

7. Stop the service:
    ```bash
    docker compose down
    ```

## Notes

- Modify the `setup/01_oracle_pdb_user_setup.sh` file to customize user creation at database setup.

## License

This project is licensed under the MIT License.

## Troubleshooting

* Fix `Cannot create directory` error: 

This error occurs when the folder `./data` mapped to volume `/opt/oracle/oradata` is **write protected**.
Fix it by setting **write permissions** to `./data`

## References

[1]: https://container-registry.oracle.com/ords/ocr/ba/database/express
[2]: https://www.youtube.com/watch?v=56dSXI2PbCQ

[Container registry Oracle: Oracle Database Express Edition][1]
[YouTube: How to Set Up Oracle Database with Docker (Official Container Image)][2]