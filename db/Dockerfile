FROM mariadb:11

COPY *.sql /docker-entrypoint-initdb.d/
COPY */*.sql /docker-entrypoint-initdb.d/

EXPOSE 3306
