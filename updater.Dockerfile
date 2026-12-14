# syntax = docker/dockerfile:1
ARG FEDORA_MAJOR
FROM fedora:${FEDORA_MAJOR}
ARG FEDORA_MAJOR

RUN --mount=type=cache,target=/var/cache/dnf \
  dnf install -y --repo fedora --repo updates \
    bash \
    dnf-plugins-core \
    findutils \
    make \
  && dnf clean all \
  && if [ ${FEDORA_MAJOR} -ge 45 ]; then \
    rm /usr/share/dnf5/repos.d/*.repo; \
  else \
    rm /etc/yum.repos.d/*.repo; \
  fi

# Add docker-ce RPM repository:
#   - Fedora <  41: dnf config-manager --add-repo URL
#   - Fedora >= 41: dnf config-manager addrepo --from-repofile=URL
RUN dnf config-manager \
      --add-repo https://download.docker.com/linux/fedora/docker-ce.repo \
  || dnf config-manager addrepo \
      --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo

COPY fedora.repo /etc/yum.repos.d/
RUN sed '/fastestmirror=/d' -i /etc/yum.repos.d/fedora.repo

VOLUME /var/cache/dnf

ENV FEDORA_MAJOR=${FEDORA_MAJOR}

VOLUME /work
WORKDIR /work

COPY updater.sh /
CMD ["/updater.sh"]
