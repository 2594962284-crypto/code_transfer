#!/bin/bash

input_dir="/home/ubuntu/toolchain/RFdiffusion/examples/example_backbone/MDM2/result"
output_dir="./outputs"
chains_to_design="B"

mkdir -p "$output_dir"

# 后台运行，最多 4 个并行
nohup bash -c "
for pdb_file in $input_dir/*.pdb; do
    echo Processing \$pdb_file ...
    python ../../protein_mpnn_run.py \
        --pdb_path \"\$pdb_file\" \
        --pdb_path_chains \"$chains_to_design\" \
        --out_folder \"$output_dir\" \
        --seed 37 \
        --sampling_temp 0.0001 \
        --backbone_noise 0 \
        --omit_AAs C \
        --num_seq_per_target 1 \
        --path_to_model_weights ../../vanilla_model_weights/ &

    # 控制最多 4 个并行任务
    while [ \$(jobs | wc -l) -ge 4 ]; do
        sleep 2
    done
done

wait
" > proteinMPNN.log 2>&1 &
