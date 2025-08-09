ARG BASE_IMAGE_TAG=latest
FROM retran/alpine-glibc:${BASE_IMAGE_TAG}

RUN echo "http://dl-cdn.alpinelinux.org/alpine/edge/main" > /etc/apk/repositories && \
    echo "http://dl-cdn.alpinelinux.org/alpine/edge/community" >> /etc/apk/repositories && \
    apk add --no-cache \
        ca-certificates \
        shadow \
        ncurses \
        sudo \
        bash \
        curl \
        supervisor \
        openssh && \
    ssh-keygen -A && \
    rm -rf /var/cache/apk/* && \
    mkdir -p /home/meow && \
    mkdir -p /home/meow/.ssh && \
    useradd -m -d /home/meow -s /bin/zsh meow && \
    echo "meow:meow" | chpasswd && \
    chown meow:meow /home/meow && \
    chmod 700 /home/meow/.ssh && \
    echo "meow ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/meow && \
    chmod 0440 /etc/sudoers.d/meow

RUN echo -e "" > /etc/motd

COPY config/sshd_config /etc/ssh/sshd_config
COPY config/supervisord.essential.conf /etc/supervisor/conf.d/supervisord.conf

USER meow

WORKDIR /home/meow

ENV HOME=/home/meow
ENV TERM=linux

COPY --chown=meow:meow build/meow-repo /home/meow/.meow

RUN /home/meow/.meow/bin/install.sh litterbox-essential && \
    nvim --headless "+Lazy! sync" +qa && \
    echo "Cleaning up build artifacts..." && \
    rm -rf ~/.cache/pip && \
    rm -rf ~/.npm && \
    sudo rm -rf /var/cache/apk/*

EXPOSE 22 9001

USER root

ENTRYPOINT ["/usr/bin/supervisord"]
CMD ["-c", "/etc/supervisor/conf.d/supervisord.conf"]
