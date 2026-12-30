FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get upgrade -y && apt-get install -y tini gosu \
	htop vim tmux sudo curl wget unzip procps net-tools iputils-ping locales \
        git zsh openssl python3 python3-pygments \
	build-essential cmake texlive-full

# locale
ENV LANGUAGE=en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
RUN echo "en_US.UTF-8 UTF-8" > /etc/locale.gen && /usr/sbin/locale-gen

# install uv
RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh

# install fnm & node
RUN curl -fsSL https://fnm.vercel.app/install | \
    bash -s -- --install-dir /usr/local/bin --skip-shell
RUN mkdir -p /opt/fnm && chmod 755 /opt/fnm
# bash configuration
RUN echo 'export FNM_DIR=/opt/fnm' > /etc/profile.d/fnm.sh
RUN echo 'eval "$(fnm env --use-on-cd)"' > /etc/profile.d/fnm-init.sh
# zsh configuration
RUN echo '# fnm initialization' >> /etc/zsh/zshrc
RUN echo 'export FNM_DIR=/opt/fnm' >> /etc/zsh/zshrc
RUN echo 'eval "$(fnm env --use-on-cd)"' >> /etc/zsh/zshrc

ENV FNM_DIR=/opt/fnm
RUN fnm install --lts

# install coding agents
RUN bash -lc 'npm install -g @anthropic-ai/claude-code'
RUN bash -lc 'npm install -g @openai/codex'
RUN bash -lc 'npm install -g @opencode/cli'

COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

ENTRYPOINT [ "/usr/bin/tini", "--" ]
CMD [ "/entrypoint.sh" ]
