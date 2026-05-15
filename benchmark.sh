#!/usr/bin/env bash
echo "Starting benchmark suite..."

export NIX_CONFIG="max-jobs = 1"


dbs_to_test=$(yq '.dbs_to_test[]' config.toml)
benchmarks=$(yq '.benchmarks_to_run[]' config.toml)
programsdir="$(pwd)/programs"

for benchmark in $benchmarks; do
    
    filenames=($(yq '.general.dataNames[]' $benchmark))
    datadir="./data/$(yq '.general.data' $benchmark)"

    for db in $dbs_to_test; do
      	mkdir "./execution/$db"  

        programfiles=$(yq ".$db.files[]" $benchmark)
        

        for file in $programfiles; do
            fileToMove="./programs/$db/$file"
            cp $fileToMove "./execution/$db/$file"
        done

        files=("flake.nix" "convert.sh" "run.sh")

        for file in "${files[@]}"; do
            if [ -f "./programs/$db/$file" ]; then
                cp "./programs/$db/$file" "./execution/$db/"
            fi
        done

        for file in "$datadir"/*; do
            echo "==="
            echo -e "\e[38;5;208mrunning $db benchmark on $file\e[0m"
            echo "==="
            if [ -f "$file" ]; then
        	for target_name in "${filenames[@]}"; do
            		cp "$file" "./execution/$db/$target_name"
        	done 
            
            elif [ -d $file ]; then
                index=0
                for file2 in "$file"/*; do
                    cp "$file2" "./execution/$db/${filenames[$index]}"                    
                    ((index++))
                done
            fi
            
	    if [[ $db == "postgresql" ]]; then
		cd "./execution/$db"
		timeout 7200 nix run "path:$programsdir/$db" --no-sandbox --offline -- $programfiles
		cd "../.."
            elif [[ $db == "duckdb" ]]; then
		cd "./execution/$db"
		timeout 7200 nix run "path:$programsdir/$db" --no-sandbox --offline -- $programfiles
		cd "../.."
	    elif [[ $db == "souffle" ]]; then
                cd "./execution/$db"
		timeout 7200 nix run "path:$programsdir/$db" --no-sandbox --offline -- $programfiles
		cd "../.."
           elif [[ $db == "cedardb" ]]; then
                cd "./execution/$db"
		timeout 7200 nix run "path:$programsdir/$db" --no-sandbox --offline -- $programfiles
		cd "../.."
            elif [[ $db == "recstep" ]]; then
                cd "./execution/$db"
		timeout 7200 ./run.sh "${programfiles[0]}" "${filenames[@]}"
		cd "../.."
            fi
        done
        rm -rf "./execution/$db/"*
        touch "./execution/$db/.gitkeep"

    done
done
