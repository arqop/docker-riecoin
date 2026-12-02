FROM debian:trixie-slim AS fetch
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl tar  && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp/dist
RUN curl -fSL https://riecoin.xyz/Core/Download/Linux64 -o archive.tar.gz && echo "cd86b3453b170435511068c3ab39e3d68dfa6b896c07f1537c9f34158a302adb  archive.tar.gz" | sha256sum -c - && mkdir -p /out /tmp/bin && tar -xf archive.tar.gz -C /out && install -m 0755 $(find /out -type f -name riecoind | head -n1) /tmp/bin/riecoind && install -m 0755 $(find /out -type f -name riecoin-cli | head -n1) /tmp/bin/riecoin-cli

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl libgmp10 && rm -rf /var/lib/apt/lists/*
RUN groupadd --gid 10001 riecoin && useradd --uid 10001 --gid 10001 --create-home --home-dir /home/riecoin --shell /usr/sbin/nologin riecoin && mkdir -p /home/riecoin/.riecoin && chown -R 10001:10001 /home/riecoin
COPY --from=fetch /tmp/bin/riecoind /usr/local/bin/riecoind
COPY --from=fetch /tmp/bin/riecoin-cli /usr/local/bin/riecoin-cli
COPY licenses/upstream-COPYING /usr/share/doc/riecoin/upstream-COPYING
ENV HOME=/home/riecoin
WORKDIR /home/riecoin
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
VOLUME ["/home/riecoin/.riecoin"]
EXPOSE 28333
HEALTHCHECK --interval=5m --timeout=10s --start-period=2m --retries=3 CMD riecoin-cli -datadir=/home/riecoin/.riecoin getblockcount >/dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-datadir=/home/riecoin/.riecoin", "-conf=/home/riecoin/.riecoin/riecoin.conf", "-printtoconsole"]
