# ---- Stage 1: install a minimal TeX Live with only the required packages ----
FROM debian:bookworm-slim AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl perl xz-utils \
    && rm -rf /var/lib/apt/lists/*

ARG CTAN_MIRROR=https://mirror.ctan.org/systems/texlive/tlnet

WORKDIR /tmp/install-tl
RUN curl -fsSL "$CTAN_MIRROR/install-tl-unx.tar.gz" | tar -xz --strip-components=1 \
    && printf '%s\n' \
        "selected_scheme scheme-infraonly" \
        "TEXDIR /opt/texlive" \
        "TEXMFLOCAL /opt/texlive/texmf-local" \
        "TEXMFSYSVAR /opt/texlive/texmf-var" \
        "TEXMFSYSCONFIG /opt/texlive/texmf-config" \
        "instopt_adjustpath 0" \
        "tlpdbopt_install_docfiles 0" \
        "tlpdbopt_install_srcfiles 0" \
        "tlpdbopt_autobackup 0" \
        > profile.txt \
    && ./install-tl --profile=profile.txt --location "$CTAN_MIRROR" \
    && ln -s "$(basename /opt/texlive/bin/*-linux)" /opt/texlive/bin/linux

ENV PATH=/opt/texlive/bin/linux:$PATH

# Only the packages used by the ACM theme and the presentations
RUN tlmgr install \
        latex-bin luatex luahbtex lualibs luaotfload latexmk \
        beamer pgf xcolor graphics graphics-def tools \
        fontspec unicode-math lm iftex etoolbox translator \
        listings textpos datetime fmtcount xkeyval \
        amsmath amsfonts hyperref url geometry \
        montserrat \
    && luaotfload-tool --update \
    && rm -rf /opt/texlive/tlpkg/backups /opt/texlive/texmf-dist/doc

# ---- Stage 2: runtime ----
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends perl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/texlive /opt/texlive

ENV PATH=/opt/texlive/bin/linux:$PATH \
    TEXMFVAR=/opt/texlive/texmf-var \
    TEXINPUTS=/shared: \
    OPENTYPEFONTS=/shared:

RUN chmod -R a+rwX /opt/texlive/texmf-var

COPY compile.sh /usr/local/bin/compile-presentations
RUN chmod +x /usr/local/bin/compile-presentations

WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/compile-presentations"]
