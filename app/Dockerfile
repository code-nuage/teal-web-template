FROM debian:13

ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /

RUN apt-get update && apt-get install -y --no-install-recommends \
    make \
    rsync \
    entr \
    lua5.1 \
    luarocks \
    build-essential \
    libssl-dev \
    m4 \
    ca-certificates \
    libmariadb3 \
    libmariadb-dev \
    libmariadb-dev-compat \
 && rm -rf /var/lib/apt/lists/*

COPY app-dev-1.rockspec .
RUN luarocks install app-dev-1.rockspec --only-deps \
    MYSQL_INCDIR=/usr/include/mariadb \
    MYSQL_LIBDIR=/usr/lib/$(dpkg-architecture -qDEB_HOST_MULTIARCH)

COPY . .
RUN make build

EXPOSE 8080

WORKDIR /build

CMD ["lua", "main.lua"]
