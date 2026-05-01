#!/bin/bash

apt-get update -y  

apt-get install -y clang-5.0
apt-get install -y clang++-5.0
apt-get install libz-dev
apt install -y build-essential
apt install -y autoconf automake libtool
export CXX=/usr/bin/clang++-5.0
export CC=/usr/bin/clang-5.0
export CXXFLAGS="-Wno-error -Wno-deprecated-declarations -Wno-deprecated-copy -Wno-error -Wno-all -Wno-delete-non-virtual-dtor -Wno-delete-abstract-non-virtual-dtor"
export CFLAGS="-Wno-error -Wno-all -Wno-deprecated-declarations"
export CMAKE_PREFIX_PATH=/usr/local
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
export CPATH=/usr/local/include:$CPATH
apt-get install -y cmake
cmake --version

git clone https://github.com/Hacker0912/quickstep-datalog
cd quickstep-datalog
git checkout recstep


echo "installing gprc"

git clone -b v1.28.x https://github.com/grpc/grpc
cd grpc 
git submodule update --init 
make -j 4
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
find . -name "flags.make" -exec sed -i 's/-Werror//g' {} +
find . -name "link.txt" -exec sed -i 's/-Werror//g' {} +
sed -i 's/accessor->template getTypedValue/accessor->getTypedValue/g' /app/quickstep-datalog/storage/SplitRowStoreTupleStorageSubBlock.cpp
find third_party/re2 -name "flags.make" -exec sed -i 's/-Werror//g' {} +
find third_party/re2 -name "Makefile" -exec sed -i 's/-Werror//g' {} +

sed -i '566s/int total/int total __attribute__((unused))/' /app/quickstep-datalog/third_party/src/re2/re2/prog.cc
#7. Compile and build
echo "building quickstep"
cd build
cmake -D CMAKE_PREFIX_PATH=/usr/local -D CMAKE_C_COMPILER=$(which clang-5.0) -D CMAKE_CXX_COMPILER=$(which clang++-5.0) -D CMAKE_C_COMPILER=$CC -D CMAKE_CXX_COMPILER=$CXX -D CMAKE_BUILD_TYPE=Release -D ENABLE_NETWORK_CLI=True -D CMAKE_CXX_FLAGS="-w -Wno-error -Wno-delete-abstract-non-virtual-dtor -Wno-delete-non-virtual-dtor -Wno-all -Wno-deprecated-declarations -Wno-deprecated-copy -Wno-delete-abstract-non-virtual-dtor -Wno-delete-non-virtual-dtor" -D CMAKE_C_FLAGS="-w -Wno-error -Wno-all" ..
make quickstep_cli_shell quickstep_client -j 4

# recstep:

apt-get install -y python3 python3-dev pip build-essential
pip3 install cython
pip3 install matplotlib
pip3 install psutil
pip3 install antlr4-python3-runtime==4.8
pip3 install networkx

cd ..
cd ..
git clone https://github.com/Hacker0912/RecStep/
pwd
ls RecStep
sed -i 's|/fastdisk/quickstep-datalog/build|/app/quickstep-datalog/build|g' RecStep/Config.json
sed -i 's/from typing import OrderedDict/from collections import OrderedDict/' RecStep/cqa/fastfo/rewriter.py
