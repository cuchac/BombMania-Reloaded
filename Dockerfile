FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libcegui-mk2-dev libcegui-mk2-0.8.7 pkg-config g++ make cmake gdb \
        freeglut3-dev libglew-dev && \
    rm -rf /var/lib/apt/lists/*
