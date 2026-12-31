CREATE USER C##DB_USER IDENTIFIED BY PKn#2GvNOC;

GRANT create session TO C##DB_USER;
GRANT create table TO C##DB_USER;
GRANT create view TO C##DB_USER;
GRANT create any trigger TO C##DB_USER;
GRANT create any procedure TO C##DB_USER;
GRANT create sequence TO C##DB_USER;
GRANT create synonym TO C##DB_USER;

ALTER USER C##DB_USER quota 100M on USERS;
