#!/bin/bash

BINARY_DIR="/app/quickstep-datalog/build"
MEM_STR=${WORKMEMSIZE:-"16G"}

# 2. Extract numeric value (removes 'G' or 'g')
MEM_NUM=$(echo $MEM_STR | sed 's/[Gg]//g')
SLOTS=$(( ($MEM_NUM * 1024) / 2 ))
INIT_FLAG=""

echo "Automating QuickStep memory limit..."
echo "Setting Buffer Pool to $MEM_STR ($SLOTS slots of 2MB each)"

cd "$BINARY_DIR" || { echo "Directory not found!"; exit 1; }

# Check if the catalog file exists. If not, we need to initialize.
if [ ! -f "$STORAGE_DIR/catalog.pb.bin" ]; then
    echo "Catalog not found. Adding -initialize_db=true"
    INIT_FLAG="-initialize_db=true"
fi

for bin in quickstep_cli_shell; do
    if [ ! -f "${bin}.real" ]; then
        echo "Renaming $bin to ${bin}.real"
        mv "$bin" "${bin}.real"
    fi

    cat <<EOF > "$bin"
#!/bin/bash
# Automatically generated wrapper to limit memory to $MEM_STR
"$BINARY_DIR/${bin}.real" "\$@" $INIT_FLAG -buffer_pool_slots=$SLOTS -storage_path=/opt/code/execution/qsstor 2>&1 | tee /tmp/quickstep_debug.log
EOF

    chmod +x "$bin"
done

echo "Done. RecStep will now respect the $MEM_STR limit."
