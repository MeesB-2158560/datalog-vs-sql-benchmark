#!/bin/bash

apt-get update -y  

apt-get install -y clang-5.0
apt-get install -y clang++-5.0
apt-get install libz-dev
apt install -y build-essential
apt install -y autoconf automake libtool
export CXX=/usr/bin/clang++-5.0
export CC=/usr/bin/clang-5.0

apt-get install -y cmake
cmake --version

git clone https://github.com/Hacker0912/quickstep-datalog
cd quickstep-datalog
git checkout recstep


ech "installing gprc"

git clone -b v1.28.x https://github.com/grpc/grpc
cd grpc 
git submodule update --init 
make -j 3
make install 

echo "installing protobuf"
cd third_party/protobuf 
make install

#4. Go back to the quickstep-datalog directory:
cd ../../../

#5. Initialize & Checkout the dependencies:
git submodule init
git submodule update

#6. Download additional third-party dependencies and apply patches:
cd third_party && ./download_and_patch_prerequisites.sh && cd ../

#7. Compile and build
echo "building quickstep"
cd build
cmake -D CMAKE_C_COMPILER=$CC CMAKE_CXX_COMPILER=$CXX CMAKE_BUILD_TYPE=Release -D ENABLE_NETWORK_CLI=True ..
make quickstep_cli_shell quickstep_client -j 3

# recstep:

apt-get install -y python3-pip python-dev build-essential
pip3 install --upgrade pip
pip3 install cython
pip3 install matplotlib
pip3 install psutil
pip3 install antlr4-python3-runtime==4.8
pip3 install networkx

cd ..
cd ..
git clone https://github.com/Hacker0912/RecStep/
sed -i 's|/fastdisk/quickstep-datalog/build|/app/quickstep-datalog/build|g' /app/RecStep/Config.json
sed -i 's/from typing import OrderedDict/from collections import OrderedDict/' /app/RecStep/cqa/fastfo/rewriter.py
