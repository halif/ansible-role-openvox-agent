FROM opensuse/leap:16.1

ENV container=docker

RUN set -eux; \
    zypper --non-interactive refresh; \
    zypper --non-interactive install --no-recommends \
        systemd \
        python3 \
        python3-rpm \
        sudo \
        ca-certificates; \
    test -x /usr/lib/systemd/systemd; \
    zypper clean --all

VOLUME ["/sys/fs/cgroup"]

STOPSIGNAL SIGRTMIN+3

CMD ["/usr/lib/systemd/systemd"]
