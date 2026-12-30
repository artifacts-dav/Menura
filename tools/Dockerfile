# Menura build environment: same libraries as Ubuntu 24.04.
# The Blood compiler isn't included: tools/blood.sh mounts ~/.blood.
FROM ubuntu:24.04
COPY install-deps.sh /tmp/install-deps.sh
RUN sh /tmp/install-deps.sh && rm -rf /var/lib/apt/lists/* /tmp/install-deps.sh
ENV BLOOD_CC=/usr/bin/clang-19
