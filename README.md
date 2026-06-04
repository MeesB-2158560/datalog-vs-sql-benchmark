# datalog-vs-sql-benchmark

## config
* To configure what benchmarks to run add or remove benchmarks from the list in `config.toml`
* To configure what databases to use add or remove databases form the list in `config.toml`
* To add or remove files to a run per database add or remove those to the benchmark file in `config/<benchmarkname>.toml`

## running 
### podman 
build like 
```
podman build --progress=plain -t benchmark .

```

run like 
```
podman run \
    --memory="120g" \
    --memory-swap="120g" \
    --cpus="24" \
    --cgroup-manager=cgroupfs \
    --mount type=tmpfs,destination=/home,tmpfs-mode=0777 \
    --volume "$VSC_SCRATCH_NODE/tmp:/tmp:z" \
    --volume "$VSC_SCRATCH_NODE/execution:/opt/code/execution:z" \
    --env ASYNC_COMMIT="off" \
    --env CEDARDB_TMPDIR="/tmp" \
    --env BUFFERSIZE="10G" \
    --env WORKMEMSIZE="110G" \
    localhost/benchmark:latest
```


### nix
make sure you have nix installed & are on the nix branch not main: if not see (installing nix)[https://nixos.org/download/]
1. copy config/policy.json to ~/.config/containers/policy.json `mkdir -p ~/.config/containers && cp ./config/policy.json ~/.config/containers/policy.json`
1. Enter the shell with `nix develop`
1. run the benchmark with `bench` the first run might take long since all programs & containers need to be build and or installed 
*Note: some benchmarks are running in containers: recstep, cedardb*

## usage
* set the memory in programs/cedardb/flake.nix to a bit less than ram/0.45 and set Buffersize to ram 
* A benchmark will use a set of data aka a subfolder of data
* All data should use a `,` as seperator with a header
* generating data with GTgraph can be done with a script in the folder scripts/GTgraph


