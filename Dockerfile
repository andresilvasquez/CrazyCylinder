FROM freefem/freefem:v4.17-docker@sha256:ee677711f6f6c7ae2fa0967d4ab8e5fc6dcaf88773170fc65da3f2ff3e1174ec

USER root
ENV DEBIAN_FRONTEND=noninteractive

# gawk (used by the .sh scripts), GLU (silences the ffglut warning),
# LaTeX (the notebook uses text.usetex = True) and a system python only to bootstrap uv
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 python3-pip python3-venv \
        gawk libglu1-mesa \
        texlive-latex-base texlive-latex-extra texlive-fonts-recommended \
        cm-super dvipng \
    && rm -rf /var/lib/apt/lists/*

# uv downloads a standalone Python 3.11 (same minor version as the notebook)
RUN python3 -m venv /opt/uv-tool && /opt/uv-tool/bin/pip install --no-cache-dir uv
ENV UV_PYTHON_INSTALL_DIR=/opt/python
RUN /opt/uv-tool/bin/uv venv --python 3.11.4 /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# python packages used by the notebook (the rest of the imports are standard library)
RUN /opt/uv-tool/bin/uv pip install --python /opt/venv/bin/python --no-cache \
        numpy==1.26.4 \
        pandas==2.1.4 \
        scipy==1.12.0 \
        matplotlib==3.10.7 \
        jupyterlab \
        ipykernel

# the scripts use relative paths (../data), so work from codes/
WORKDIR /project/codes

# the base image sets FreeFem++ as entrypoint; clear it
ENTRYPOINT []
CMD ["bash"]