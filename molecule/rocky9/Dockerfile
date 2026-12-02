FROM rockylinux/rockylinux:9

ENV container=docker

RUN set -eux; \
    command -v python3; \
    python3 --version; \
    python3 -c 'import dnf'; \
    dnf -q -y install sudo ca-certificates; \
    dnf clean all; \
    rm -rf /var/cache/dnf

VOLUME ["/sys/fs/cgroup"]

STOPSIGNAL SIGRTMIN+3

CMD ["/usr/sbin/init"]