FROM alpine:latest AS builder

ARG GLIBC_VERSION=2.42
WORKDIR /build

RUN apk add --no-cache \
    build-base curl tar \
    gawk bison python3 texinfo gettext linux-headers && \
    curl -sSL https://ftp.gnu.org/gnu/libc/glibc-${GLIBC_VERSION}.tar.gz | tar -xz --strip-components=1 -C . && \
    mkdir glibc-build && cd glibc-build && \
    ../configure \
        --prefix=/glibc \
        --disable-werror \
        --disable-nls \
        --enable-static-nss \
        --with-headers=/usr/include && \
    make -j$(nproc) && \
    make install

FROM alpine:latest

COPY --from=builder /glibc/lib/*.so* /lib/

ENV LD_LIBRARY_PATH=/glibc/lib

RUN ln -sf /lib/ld-linux-x86-64.so.2 /lib/ld-linux-x86-64.so.2 && \
    echo 'hosts: files dns' > /etc/nsswitch.conf
