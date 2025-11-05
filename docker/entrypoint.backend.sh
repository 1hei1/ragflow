#!/usr/bin/env bash
set -e
export PYTHONPATH=/ragflow
export LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu/
JEMALLOC_PATH=$(pkg-config --variable=libdir jemalloc)/libjemalloc.so
WORKERS=${WORKERS:-1}

CONF_DIR="/ragflow/conf"
TEMPLATE_FILE="${CONF_DIR}/service_conf.yaml.template"
CONF_FILE="${CONF_DIR}/service_conf.yaml"

rm -f "${CONF_FILE}"
while IFS= read -r line || [[ -n "$line" ]]; do
    eval "echo \"$line\"" >> "${CONF_FILE}"
done < "${TEMPLATE_FILE}"

start_worker() {
  local idx=$1
  while true; do
    LD_PRELOAD="$JEMALLOC_PATH" python rag/svr/task_executor.py "${idx}" || true
    sleep 2
  done
}

for ((i=0;i<WORKERS;i++)); do
  start_worker "$i" &
done


exec python api/ragflow_server.py
