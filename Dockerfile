# syntax=docker/dockerfile:1
# see https://docs.docker.com/engine/reference/builder/#understand-how-arg-and-from-interact
ARG DISTRIBUTION=almalinux
ARG DISTRO_VERSN=9
ARG PLATFORM=amd64

FROM --platform=linux/${PLATFORM} ${DISTRIBUTION}:${DISTRO_VERSN}

# set the environment variables that gha sets
ARG DISTRO_VERSN
ENV INPUT_SOURCE_REPO_LOCATION=""
ENV INPUT_SPEC_FILE_LOCATION=""
ENV INPUT_PROVIDED_VERSION=""
ENV INPUT_PROVIDED_RELEASE=""
ENV INPUT_SIGNING_KEY_NAME=""
ENV INPUT_SIGNING_KEY_FILE=""
ENV INPUT_SIGNING_PQC_KEY_NAME=""
ENV INPUT_SIGNING_PQC_KEY_FILE=""

# Install build environment
RUN <<EOF
dnf install -y selinux-policy-devel rpm-build rpm-sign gnupg2
if [ ${DISTRO_VERSN} -ge 9 ]
then
  dnf install -y python3-dnf-plugin-multisig sequoia-sq rpm-sequoia
fi
EOF

COPY ./build.sh .

RUN chmod u+x build.sh

# Script to execute when the docker container starts up
ENTRYPOINT ["bash", "/build.sh"]