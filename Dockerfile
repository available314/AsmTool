FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    build-essential \
    g++ \
    gcc \
    gdb \
    make \
    cmake \
    nasm \
    valgrind \
    git \
    vim \
    nano \
    tree \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

CMD ["/bin/bash"]
