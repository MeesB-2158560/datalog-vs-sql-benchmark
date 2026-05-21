# Use Ubuntu 22.04 as the base
FROM docker.io/library/ubuntu:18.04
# Avoid prompts from apt
ENV DEBIAN_FRONTEND=noninteractive

# 1. Install system dependencies
RUN apt-get update && apt-get install -y \
    git neovim curl zlib1g-dev libssl-dev xz-utils wget ca-certificates \
    build-essential software-properties-common util-linux sudo unzip \
    && rm -rf /var/lib/apt/lists/*


ENV PATH="/root/.nix-profile/bin:/nix/var/nix/profiles/default/bin:${PATH}"
ENV NIX_PATH="nixpkgs=/root/.nix-defexpr/channels/nixpkgs"

# 5. Build Phase: Setup Nix Users/Groups and Install
# We create the nixbld group manually so the installer doesn't crash
RUN groupadd -g 30000 nixbld && \
    for i in $(seq 1 32); do useradd -u $((30000 + i)) -G nixbld -M -N nixbld$i; done

RUN mkdir -p /etc/nix && \
    echo "build-users-group = nixbld" > /etc/nix/nix.conf && \
    echo "experimental-features = nix-command flakes" >> /etc/nix/nix.conf && \
    echo "sandbox = false" >> /etc/nix/nix.conf

RUN curl -L https://nixos.org/nix/install | USER=root sh -s -- --no-daemon

RUN echo "nixuser:x:1000:1000::/tmp:/bin/bash" >> /etc/passwd && \
    echo "nixuser:x:1000:" >> /etc/group && \
    usermod -aG nixbld nixuser

# 4. Copy your code into the container
# This matches your %files section
COPY . /opt/code

# 5. Build Phase (The %post section)
WORKDIR /opt/code

# Install specific packages via Nix
RUN nix-env -iA nixpkgs.yq-go nixpkgs.gzip


# Run the pre-downloads/builds for your programs
# We wrap these in a shell to ensure paths are picked up
RUN bash -c "cd /opt/code/programs/souffle && nix run . -- --help || true" && \
    bash -c "cd /opt/code/programs/duckdb && nix run . -- --help || true" && \
    bash -c "cd /opt/code/programs/postgresql && nix run . -- --help || true" && \
    bash -c "cd /opt/code/programs/cedardb && nix run . -- --help || true"

# Generate datasets and run the recstep setup
RUN bash -c "cd /opt/code/scripts/GTgraph && /opt/code/scripts/GTgraph/GenerateSet1.sh" && \
    bash -c "cd /opt/code/scripts/GTgraph && /opt/code/scripts/GTgraph/GenerateSetAndersens.sh" && \
    bash -c ". /opt/code/.env && cd /opt/code/scripts/Azure && ./GenerateSet3.sh"

RUN mkdir /app && \
    cp /opt/code/programs/recstep/setup.sh /app/ && \
    cd /app && \
    PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" /bin/bash ./setup.sh && \
    mv /app/quickstep-datalog/build/quickstep_cli_shell /app/quickstep-datalog/build/quickstep_cli_shell.real && \
    cp /opt/code/scripts/recstep_wrapper /app/quickstep-datalog/build/quickstep_cli_shell && \
    chmod +x /app/quickstep-datalog/build/quickstep_cli_shell

# 6. Runtime Configuration (%environment)
ENV SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
    LC_ALL=C \
    LANG=C 

ENTRYPOINT ["/bin/bash", "-c", "mkdir -p /scratch_tmp && rm -rf /scratch_tmp/tmp1/* /scratch_tmp/tmp2/* && cp -r /opt/code/.cedardb /scratch_tmp && /opt/code/benchmark.sh"]
