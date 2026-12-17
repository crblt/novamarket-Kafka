#!/usr/bin/env bash
# Adaptation macOS de infra/stockage-s78.sh : lsof remplace ss, mêmes options weed mini
set -euo pipefail
source infra/s78.env
ports=()
for port in "$NOVA_S3_PORT" "$NOVA_MASTER_PORT" "$NOVA_VOLUME_PORT" "$NOVA_FILER_PORT" "$NOVA_ADMIN_PORT"; do
  ports+=("-iTCP:$port" "-iTCP:$((port + 10000))")
done
if lsof -nP "${ports[@]}" -sTCP:LISTEN >/dev/null 2>&1; then
  lsof -nP "${ports[@]}" -sTCP:LISTEN
  echo "Port SeaweedFS déjà utilisé. Vérifier infra/s78.env." >&2
  exit 1
fi

export AWS_ACCESS_KEY_ID="$NOVA_S3_KEY" AWS_SECRET_ACCESS_KEY="$NOVA_S3_SECRET"
mkdir -p .runtime/seaweedfs/data .runtime/seaweedfs/sockets
exec .runtime/seaweedfs/weed mini -dir="$PWD/.runtime/seaweedfs/data" \
  -grpc.localSocketDir="$PWD/.runtime/seaweedfs/sockets" -ip=127.0.0.1 -ip.bind=127.0.0.1 \
  -webdav=false -vector=false -mq.broker=false -admin.ui=false -admin.port.legacy=0 \
  -s3.port.iceberg=0 -s3.port.lance=0 -filer.saveToFilerLimit=1048576 -master.telemetry=false -master.resumeState=false -master.volumeSizeLimitMB=64 -volume.max=16 \
  -s3.port="$NOVA_S3_PORT" -master.port="$NOVA_MASTER_PORT" -volume.port="$NOVA_VOLUME_PORT" \
  -filer.port="$NOVA_FILER_PORT" -admin.port="$NOVA_ADMIN_PORT"
