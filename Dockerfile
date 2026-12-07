FROM fedora:44

RUN set -eux; \
    dnf install -y \
        --setopt=install_weak_deps=False \
        --setopt=fastestmirror=True \
        --setopt=max_parallel_downloads=10 \
        texlive-scheme-basic \
        texlive-collection-latexrecommended \
        texlive-collection-latexextra \
        texlive-luahbtex \
        texlive-luaotfload \
        latexmk \
        julietaula-montserrat-fonts; \
    dnf clean all; \
    fc-cache -f; \
    luaotfload-tool --update

ENV TEXINPUTS=/shared:
ENV OPENTYPEFONTS=/shared:

COPY compile.sh /usr/local/bin/compile-presentations

RUN chmod +x /usr/local/bin/compile-presentations

WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/compile-presentations"]
