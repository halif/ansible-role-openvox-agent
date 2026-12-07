FROM almalinux/9-init

ENV container=docker

RUN set -eux; \
    dnf -y install \
        python3 \
        python3-dnf \
        sudo \
        ca-certificates; \
    test -x /usr/sbin/init; \
    python3 -c 'import dnf'; \
    dnf clean all; \
    rm -rf /var/cache/dnf

VOLUME ["/sys/fs/cgroup"]

STOPSIGNAL SIGRTMIN+3

CMD ["/usr/sbin/init"]
