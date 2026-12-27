ARG BASE=ghcr.io/ublue-os/bazzite:stable
FROM scratch AS ctx
COPY . /

FROM ${BASE}
ARG BASE=ghcr.io/ublue-os/bazzite:stable
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache --mount=type=cache,dst=/var/log --mount=type=tmpfs,dst=/tmp \
    BASE="${BASE}" bash /ctx/build_files/build.sh
RUN bootc container lint
