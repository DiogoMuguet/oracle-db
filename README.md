# Oracle DB Docker Service

This repository contains a setup for running an Oracle Database service in a Docker container using `docker compose`.

## Prerequisites

- Docker installed on your system.

## Usage

1. Clone this repository:
    ```bash
    git clone https://github.com/DiogoMuguet/oracle-db.git && cd oracle-db
    ```

2. Create an `.env` file from `.env.example`: 
    ```bash
    cp .env.example .env
    ```

3. Update the following variables at `.env`:
    - `HOST_PORT_LISTENER`: host port in which the service will accept requests
    - `ORACLE_PDB_NAME`: database name
    - `ORACLE_PDB_ADMIN` and `APP_DB_USER`: admin and application user names
    - `ORACLE_PDB_ADMIN_PWD` and `APP_DB_PWD`: admin and application user passwords 
<br>

4. Update `docker-compose`:

    *NOTE: follow this step to ensure full compatibility with pre-existing Docker environments, ignore if the service will only respond at host port*

    - Set **project name**
    - Set **network configuration**
<br>

5. Create `data` folder at **project root** with the required permissions:
    ```bash
    mkdir data && chmod 777 data
    ```

6. Start the Oracle DB service:
    ```bash
    docker compose up -d
    ```

7. Access the database:
    - Host: `localhost`
    - Port: `HOST_PORT_LISTENER`
    - Default credentials: Refer to the `.env` file.
<br>

8. Stop the service:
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