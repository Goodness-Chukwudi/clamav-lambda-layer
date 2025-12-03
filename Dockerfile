FROM amazonlinux:2 AS build

# Install build dependencies
RUN yum update -y && \
    yum install -y \
        gcc gcc-c++ make automake autoconf libtool wget bzip2 tar gzip \
        pcre-devel zlib-devel openssl-devel check check-devel \
        glibc-static pcre-static zlib-static openssl-static \
        ninja-build xz git && \
    yum clean all

# Modern CMake
RUN cd /tmp && \
    wget https://github.com/Kitware/CMake/releases/download/v3.26.4/cmake-3.26.4-linux-x86_64.tar.gz && \
    tar -xzf cmake-3.26.4-linux-x86_64.tar.gz && \
    mv cmake-3.26.4-linux-x86_64 /opt/cmake && \
    ln -s /opt/cmake/bin/cmake /usr/bin/cmake

WORKDIR /build
RUN wget https://www.clamav.net/downloads/production/clamav-1.2.1.tar.gz && \
    tar -xzf clamav-1.2.1.tar.gz

WORKDIR /build/clamav-1.2.1

# Build ClamAV without Rust
RUN mkdir build && cd build && \
    cmake -G Ninja \
      -DCMAKE_INSTALL_PREFIX=/opt/clamav \
      -DENABLE_RUST=OFF \
      -DENABLE_TESTS=OFF \
      -DENABLE_EXAMPLES=OFF \
      -DENABLE_DOC=OFF \
      -DENABLE_CLAMDB=ON .. && \
    ninja && ninja install

# Copy layer contents
RUN mkdir -p /layer/bin /layer/share/clamav && \
    cp -r /opt/clamav/bin/* /layer/bin/ && \
    cp -r /opt/clamav/share/clamav/* /layer/share/clamav/

# Final layer
FROM scratch
COPY --from=build /layer /opt
