#!/usr/bin/env bash

nix-build default.nix
mkdir -p data
#./result/bin/GTgraph-random -t 0 -n 500 -p 0.001 -o data/G5H
#./result/bin/GTgraph-random -t 0 -n 500 -p 0.01 -o data/G5H-0.01
./result/bin/GTgraph-random -t 0 -n 500 -p 0.1 -o data/G5H-0.1
#./result/bin/GTgraph-random -t 0 -n 2500 -p 0.001 -o data/G25H

#./result/bin/GTgraph-random -t 0 -n 5000 -p 0.001 -o data/G5K
#./result/bin/GTgraph-random -t 0 -n 10000 -p 0.001 -o data/G10K
#./result/bin/GTgraph-random -t 0 -n 10000 -p 0.01 -o data/G10K-0.01
#./result/bin/GTgraph-random -t 0 -n 10000 -p 0.1 -o data/G10K-0.1
#./result/bin/GTgraph-random -t 0 -n 20000 -p 0.001 -o data/G20K
#./result/bin/GTgraph-random -t 0 -n 40000 -p 0.001 -o data/G40K
#./result/bin/GTgraph-random -t 0 -n 80000 -p 0.001 -o data/G80K

cd data

for file in G*; do
    if [[ $file == *.csv ]]; then continue; fi
    echo "x,y" > "${file}.csv"
    grep "^a " "$file" | awk '{print $2 "," $3}' >> "${file}.csv"
    rm "$file"
done

mv * ../../../data/set_andersens/

echo "Done! All files processed. They can now be found in data/set_andersens"

