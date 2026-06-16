FROM docker.io/library/ubuntu:18.04

ENV DEBIAN_FRONTEND=noninteractive

# Update package lists and install necessary packages
RUN apt update && apt install -y \
    curl \
    wget \
    vim \
    git \
    software-properties-common \
    && rm -rf /var/lib/apt/lists/*

# Set a working directory
WORKDIR /app

COPY setup.sh .

RUN chmod +x ./setup.sh
RUN ./setup.sh

# Default command (can be overridden)
CMD ["/bin/bash"]
