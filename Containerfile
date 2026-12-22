FROM registry.fedoraproject.org/fedora:45

# Set build-time arguments with default values
ARG NAME=dev-toolbox
ARG VENDOR="elromanos"
ARG VERSION=45

# Set environment variables, falling back to ARGs for default values
ENV NAME=${NAME} \
    VENDOR=${VENDOR} \
    VERSION=${VERSION}

LABEL com.github.containers.toolbox="true" \
      org.opencontainers.image.name="$NAME" \
      org.opencontainers.image.description="My custom Toolbox image." \
      org.opencontainers.image.source="https://github.com/elromanos/dev-toolbox" \
      org.opencontainers.image.version="$VERSION" \
      org.opencontainers.image.vendor="$VENDOR" \
      org.opencontainers.image.documentation="https://github.com/elromanos/dev-toolbox/blob/main/README.md" \
      summary="Image for creating my dev toolbx, from a Fedora container." \
      vendor="$VENDOR" \
      name="$NAME" \
      version="$VERSION"

# Copy required files
COPY files/dnf.conf /etc/dnf/dnf.conf

# Install required packages
#
#         bind-utils - for basic DNS troubleshooting
#          diffutils - diff tools
#             direnv - for managing dev environment variables
#         host-spawn - for running host commands from inside the toolbox
#            iputils - network monitoring tools
#               make - for running make tasks
#             man-db - access to man pages
#               pass - managing passwords
#           pass-otp - A pass extension for managing one-time-password tokens
#           pinentry - passing passphrases to GPG
#         pre-commit - running pre-commit tasks
#              pwgen - generating passwords
#                rcm - managing dotfiles
#              rsync - remote copy tool
#               tmux - managing screen sessions
#                 uv - managing Python projects
#
RUN dnf install -y bind-utils diffutils direnv host-spawn iputils make man-db pass pass-otp \
                   pinentry pre-commit pwgen rcm rsync tmux uv && \
    dnf clean all

# Generate shell integration at build time
RUN direnv hook bash > /etc/profile.d/direnv.sh && \
    uv generate-shell-completion bash > /etc/profile.d/uv.sh && \
    uvx --generate-shell-completion bash > /etc/profile.d/uvx.sh

# Run podman on the host from inside the toolbox
RUN ln -fs /usr/bin/host-spawn /usr/local/bin/podman
