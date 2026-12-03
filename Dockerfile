FROM swipl:10.1.18

LABEL maintainer="Jacco.van.Ossenbruggen@vu.nl"

RUN \
 apt-get update && \
 apt-get install -y --no-install-recommends \
  ca-certificates \
  git \
  graphviz \
  imagemagick \
  wget && \
 rm -rf /var/lib/apt/lists/*

ENV CLIOPATRIA_DIR=/opt/ClioPatria
ENV PROJECT_DIR=/opt/project
RUN mkdir $CLIOPATRIA_DIR

WORKDIR $CLIOPATRIA_DIR

ENV CLIOPATRIA_REPO=https://github.com/ClioPatria/ClioPatria.git
ENV CLIOPATRIA_REF=V3.1.1-59-g7b9a7a3


RUN \
 git clone --recursive $CLIOPATRIA_REPO $CLIOPATRIA_DIR; \
 git checkout $CLIOPATRIA_REF
ADD entrypoint.sh .

RUN mkdir $PROJECT_DIR && \
    chmod 777 $PROJECT_DIR
WORKDIR $PROJECT_DIR

RUN /opt/ClioPatria/configure --with-localhost

RUN groupadd --gid 1001 cliopatria && \
  useradd --no-log-init --no-create-home --uid 1001 --gid cliopatria --shell /sbin/nologin cliopatria
USER cliopatria

ENTRYPOINT [ "/opt/ClioPatria/entrypoint.sh" ]
CMD [ "daemon" ]
