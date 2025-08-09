ARG BASE_IMAGE_TAG=latest
FROM retran/meow-litterbox-essential:${BASE_IMAGE_TAG}

USER meow

RUN ~/.meow/bin/install.sh litterbox-go && \
    sudo rm -rf ~/go/pkg/mod && \
    sudo rm -rf ~/.cache/go-build && \
    rm -rf ~/.npm && \
    sudo rm -rf /var/cache/apk/* && \
    rm -rf ~/.cache/pip

USER root

ENTRYPOINT ["/usr/bin/supervisord"]
CMD ["-c", "/etc/supervisor/conf.d/supervisord.conf"]
