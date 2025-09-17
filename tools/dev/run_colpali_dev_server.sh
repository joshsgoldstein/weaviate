#!/usr/bin/env bash

# Custom ColPali Development Server Script
# Based on the original run_dev_server.sh but optimized for ColPali module development

# Jump to root directory
cd "$( dirname "${BASH_SOURCE[0]}" )"/../.. || exit 1

export GO111MODULE=on
export LOG_LEVEL=${LOG_LEVEL:-"debug"}
export LOG_FORMAT=${LOG_FORMAT:-"text"}
export PROMETHEUS_MONITORING_ENABLED=${PROMETHEUS_MONITORING_ENABLED:-"true"}
export PROMETHEUS_MONITORING_PORT=${PROMETHEUS_MONITORING_PORT:-"2112"}
export GO_BLOCK_PROFILE_RATE=${GO_BLOCK_PROFILE_RATE:-"20"}
export GO_MUTEX_PROFILE_FRACTION=${GO_MUTEX_PROFILE_FRACTION:-"20"}
export PERSISTENCE_DATA_PATH=${PERSISTENCE_DATA_PATH:-"./data"}
export ORIGIN=${ORIGIN:-"http://localhost:8080"}
export QUERY_DEFAULTS_LIMIT=${QUERY_DEFAULTS_LIMIT:-"20"}
export QUERY_MAXIMUM_RESULTS=${QUERY_MAXIMUM_RESULTS:-"10000"}
export TRACK_VECTOR_DIMENSIONS=true
export DISABLE_TELEMETRY=true # disable telemetry for local development
export PERSISTENCE_HNSW_DISABLE_SNAPSHOTS=${PERSISTENCE_HNSW_DISABLE_SNAPSHOTS:-"false"}
export PERSISTENCE_HNSW_SNAPSHOT_INTERVAL_SECONDS=${PERSISTENCE_HNSW_SNAPSHOT_INTERVAL_SECONDS:-"300"}

# ColPali-specific configuration
export AUTHENTICATION_ANONYMOUS_ACCESS_ENABLED=true
export DEFAULT_VECTORIZER_MODULE=multi2vec-colpali
export COLPALI_INFERENCE_API="http://192.168.1.117:8585"
export ENABLE_MODULES="multi2vec-colpali"
export CLUSTER_HOSTNAME="node1"
export CLUSTER_DATA_BIND_PORT="7101"
export CLUSTER_GOSSIP_BIND_PORT="7100"
export PROMETHEUS_MONITORING_METRIC_NAMESPACE="weaviate"

# Disk usage thresholds (increase from default 80%/90% to 95%/98%)
export DISK_USE_WARNING_PERCENTAGE=95
export DISK_USE_READONLY_PERCENTAGE=98

# Performance optimizations for multi-vector operations
export HNSW_CACHE_SIZE=1000000000  # 1GB cache for vectors
export HNSW_EF_CONSTRUCTION=512    # Higher for better recall
export HNSW_MAX_CONNECTIONS=64     # More connections for multi-vectors
export WORKER_POOL_SIZE=32         # More workers for parallel processing
export BATCH_SIZE=1000             # Larger batches for efficiency
export VECTOR_INDEX_QUEUE_SIZE=10000

# inject build info into binaries.
GIT_REVISION=$(git rev-parse --short HEAD)
GIT_BRANCH=$(git rev-parse --abbrev-ref HEAD)

VPREFIX="github.com/weaviate/weaviate/usecases/build"
BUILD_TAGS="-X ${VPREFIX}.Branch=${GIT_BRANCH} -X ${VPREFIX}.Revision=${GIT_REVISION} -X ${VPREFIX}.BuildUser=$(whoami)@$(hostname) -X ${VPREFIX}.BuildDate=$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

function go_run() {
   go run -ldflags "${BUILD_TAGS}" "$@"
}

echo "🚀 Starting Weaviate with Multi2Vec-ColPali Module"
echo "=============================================="
echo "📋 Configuration:"
echo "   • ColPali Inference API: ${COLPALI_INFERENCE_API}"
echo "   • Weaviate Port: 8080"
echo "   • Data Path: ${PERSISTENCE_DATA_PATH}"
echo "   • Log Level: ${LOG_LEVEL}"
echo "   • Modules: ${ENABLE_MODULES}"
echo "=============================================="

go_run ./cmd/weaviate-server \
  --scheme http \
  --host "127.0.0.1" \
  --port 8080 \
  --read-timeout=600s \
  --write-timeout=600s