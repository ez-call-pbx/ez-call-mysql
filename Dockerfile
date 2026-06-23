FROM mysql:8.0.30
#arquivos de configuração
COPY ./init-db /docker-entrypoint-initdb.d
COPY ./conf.d/custom.cnf /etc/mysql/conf.d/custom.cnf


ADD ./*.sql /docker-entrypoint-initdb.d/

