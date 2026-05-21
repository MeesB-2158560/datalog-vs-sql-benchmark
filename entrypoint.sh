#!/bin/bash
# Ensure directory exists and has correct permissions
mkdir -p /scratch_tmp
#chown -R nixuser:nixbld /scratch_tmp
#chmod 1777 /scratch_tmp
chmod 777 /scratch_tmp

rm -rf /scratch_tmp/tmp1/*
rm -rf /scratch_tmp/tmp2/*
cp -r /opt/code/.cedardb /scratch_tmp
cd /opt/code
exec ./benchmark.sh
