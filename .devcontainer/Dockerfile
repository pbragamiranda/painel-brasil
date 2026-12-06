# Dev/test image for painel-brasil. Used by VS Code Dev Containers AND by the
# software factory (plain `docker compose`), so everything lives here rather than
# in devcontainer "features" (those only apply via the devcontainer CLI).
# Keep RUBY_VERSION in sync with .ruby-version.
ARG RUBY_VERSION=4.0.10
FROM ghcr.io/rails/devcontainer/images/ruby:$RUBY_VERSION

# libvips: Active Storage variants. postgresql-client: db:prepare / dbconsole.
RUN sudo apt-get update \
 && sudo apt-get install --no-install-recommends -y libvips postgresql-client \
 && sudo rm -rf /var/lib/apt/lists/*

# Gems live in a named volume shared by every container of this app (fast re-installs).
RUN sudo mkdir -p /bundle && sudo chown vscode:vscode /bundle
# Ruby comes from mise and is only activated in .bashrc; put its shims on PATH so
# non-interactive `docker compose exec` (how the factory runs commands) finds it.
ENV PATH=/home/vscode/.local/share/mise/shims:/home/vscode/.local/bin:$PATH \
    BUNDLE_PATH=/bundle \
    BINDING=0.0.0.0
