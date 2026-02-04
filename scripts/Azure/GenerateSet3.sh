wget -O my_data.zip "$URLSET3"
unzip my_data.zip 
rm my_data.zip
rm -rf ../../data/set3
mv set3 ../../data/set3
cd ../../data/set3
find . -type f -exec sh -c 'awk "BEGIN{print \"x,y\"} {print \$1 \",\" \$2}" "$1" > "$1.tmp" && mv "$1.tmp" "$1"' _ {} \;
echo "done set3 should be in data/set3"
