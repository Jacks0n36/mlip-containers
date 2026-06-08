# FROM continuumio/miniconda3:latest
FROM ghcr.io/astral-sh/uv:debian-slim

# ENV DEBIAN_FRONTEND=noninteractive
# RUN apt-get update && \
#     apt-get -y install git gcc g++ && \
#     rm -rf /var/lib/apt/lists/*

ARG MLIP
ARG ARCH
ARG ENVIRONMENT

# COPY envs/${MLIP}/environment.yml /tmp/environment.yml
# RUN conda env create -f /tmp/environment.yml && \
    # conda clean --all -afy

COPY envs/${MLIP}/requirements/${ARCH}/${ENVRIONMENT}-requirements.txt \
    envs/shared/requirements/${ARCH}/${ENVRIONMENT}-requirements.txt \
    /tmp/requirements/

# RUN conda -n mlip uv pip install -r /tmp/${ENVRIONMENT}-requirements.txt && \
#     conda -n mlip uv cache clean

ENV PATH=/opt/conda/bin:$PATH

COPY envs/${MLIP}/requirements/python_version.txt /tmp/python_version.txt
RUN cat /tmp/python_version.txt | xargs -I{} uv venv --python {} /opt/mlip && \
    source /opt/venv/bin/activate

COPY envs/${MLIP}/requirements/${ARCH}/${ENVRIONMENT}-requirements.txt \
    envs/shared/requirements/${ARCH}/${ENVRIONMENT}-requirements.txt \
    /tmp/requirements/
    
RUN uv pip install -r /tmp/${ENVRIONMENT}-requirements.txt && \
    uv cache clean

ENV PATH=/opt/mlip/bin:$PATH

COPY entrypoints/${ENVRIONMENT}/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
