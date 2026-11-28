ARG BASE=debian:bookworm
FROM ${BASE}

# install debian packages:
# The same Dockerfile is built against several Debian and Ubuntu releases, so
# package versions cannot be pinned portably.
ENV DEBIAN_FRONTEND=noninteractive
# hadolint ignore=DL3008
RUN set -e -x; \
    echo 'Acquire::Retries "3";' > /etc/apt/apt.conf.d/80-retries; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        # infra
        ca-certificates python3-yaml \
        # build
        cmake pkg-config make gcc g++ \
        # coverage report
        curl lcov \
        # clang
        clang clang-tidy clang-format \
        # C/C++ linters \
        cppcheck iwyu \
        # used by clang-format
        git \
        # cpack
        file dpkg-dev \
        # base system (su)
        util-linux; \
    # In bookworm and newer we need libclang-rt-dev for asan, etc.
    apt-get install -y --no-install-recommends libclang-rt-dev || true; \
    # ctest -D ExperimentalMemCheck; may not work in all architectures
    apt-get install -y --no-install-recommends valgrind || true; \
    # setup su for dep installation
    sed -i '/pam_rootok.so$/aauth sufficient pam_permit.so' /etc/pam.d/su; \
    # make git trust all directories to avoid issues in CI
    git config --system --add safe.directory '*'; \
    # keep the image small
    rm -rf /var/lib/apt/lists/*

COPY entrypoint /usr/local/bin/entrypoint
CMD ["/usr/local/bin/entrypoint"]
