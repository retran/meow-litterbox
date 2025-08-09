ARG BASE_IMAGE_TAG=latest
FROM retran/meow-litterbox-go:${BASE_IMAGE_TAG}

COPY config/supervisord.neovim.conf /etc/supervisor/conf.d/supervisord.conf

USER root

EXPOSE 9002

ENTRYPOINT ["/usr/bin/supervisord"]
CMD ["-c", "/etc/supervisor/conf.d/supervisord.conf"]

# TODO pin meowvim version?
# TODO what features are missing?
