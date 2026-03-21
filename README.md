# datalog-vs-sql-benchmark

## configering
* To configure what benchmarks to run add or remove benchmarks from the list in `config.toml`
* To configure what databases to use add or remove databases form the list in `config.toml`
* To add or remove files to run per database add or remove those to the benchmark file in `config/<benchmarkname>.toml`

## running 
### apptainer
install apptainer 
build with 
```
apptainer build image.sif project.def
```
run with 
```
 apptainer run   --containall   --no-home   --fakeroot   --writable-tmpfs   image.sif

```

### nix
make sure you have nix installed: if not see (installing nix)[https://nixos.org/download/]
1. copy config/policy.json to ~/.config/containers/policy.json `mkdir -p ~/.config/containers && cp ./config/policy.json ~/.config/containers/policy.json`
1. Enter the shell with `nix develop`
1. run the benchmark with `bench` the first run might take long since all programs & containers need to be build and or installed 
*Note: some benchmarks are running in containers: recstep, cedardb*

## usage
* set the memory in programs/cedardb/flake.nix to a bit less than ram/0.45 and set Buffersize to ram 
* A benchmark will use a set of data aka a subfolder of data
* All data should use a `,` as seperator with a header
* generating data with GTgraph can be done with a script in the folder scripts/GTgraph


