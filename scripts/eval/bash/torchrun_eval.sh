# use to run distributed eval with multi gpus

CONFIG=scripts/eval/configs/h1_internvla_n1_async_cfg.py

while [[ $# -gt 0 ]]; do
    case $1 in
        --config)
            CONFIG="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1"
            exit 1
            ;;
    esac
done

# Extract the prefix from the config filename
CONFIG_BASENAME=$(basename "$CONFIG" .py)
CONFIG_PREFIX=$(echo "$CONFIG_BASENAME" | sed 's/_cfg$//')
EVAL_LOG="logs/${CONFIG_PREFIX}_eval.log"

export HABITAT_SIM_EGL_DEVICE_ID=0
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:$LD_LIBRARY_PATH

torchrun \
  --nproc_per_node=1 \
  --master_port=2333 \
  scripts/eval/eval.py \
    --config $CONFIG \
  > $EVAL_LOG 2>&1
