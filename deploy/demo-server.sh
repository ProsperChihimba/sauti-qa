#!/usr/bin/env bash
# Put a Sauti QA demo on a fresh Ubuntu server (22.04 or 24.04), with HTTPS and no domain
# name needed: it is served at https://<server-ip>.sslip.io . Demo mode only: sample calls,
# mock speech and scoring, so no models, GPU or API keys. Not for real call recordings.
#
# Paste this as the server's startup script ("user data") when you create it:
#
#   #!/bin/bash
#   export SAUTI_ADMIN_EMAIL=you@example.com SAUTI_ADMIN_PASSWORD='choose-a-long-password'
#   curl -fsSL https://raw.githubusercontent.com/ProsperChihimba/sauti-qa/main/deploy/demo-server.sh | bash
#
# Then open https://<server-ip>.sslip.io after about 15 minutes. Running it again updates
# the code and keeps the data. Progress: /var/log/sauti-demo.log . Login: /root/sauti-demo.txt
# Optional: SAUTI_HOST=qa.example.com (your own DNS name pointing at the server).
set -euo pipefail

# Everything runs inside main, so a 'curl | bash' run starts only once the whole script
# has arrived, and commands get </dev/null so none of them eats the rest of it.
main() {
  exec > >(tee -a /var/log/sauti-demo.log) 2>&1
  echo "== Sauti QA demo setup, $(date -u)"

  [ "$(id -u)" = 0 ] || { echo "Run as root (sudo)."; exit 1; }
  DIR=${SAUTI_DIR:-/opt/sauti-qa}
  REPO=${SAUTI_REPO:-https://github.com/ProsperChihimba/sauti-qa.git}
  BRANCH=${SAUTI_BRANCH:-main}

  # ---- swap: building the images needs more than 2 GB of memory ----------------------
  if [ "$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo)" -lt 3500 ] && [ "$(swapon --show | wc -l)" = 0 ]; then
    echo "== adding 2 GB swap"
    fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile >/dev/null && swapon /swapfile
    grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >>/etc/fstab
  fi

  # ---- Docker and git --------------------------------------------------------------------
  if ! command -v docker >/dev/null || ! docker compose version >/dev/null 2>&1; then
    echo "== installing Docker"
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q </dev/null
    apt-get install -y -q docker.io docker-compose-v2 git curl </dev/null
    systemctl enable --now docker
  fi

  # ---- code ------------------------------------------------------------------------------
  if [ -d "$DIR/.git" ]; then
    echo "== updating the code in $DIR"
    git -C "$DIR" pull --ff-only </dev/null || echo "   (could not update; keeping the current code)"
  else
    echo "== downloading the code to $DIR"
    git clone --depth 1 --branch "$BRANCH" "$REPO" "$DIR" </dev/null
  fi
  cd "$DIR"

  # ---- settings ----------------------------------------------------------------------------
  IP=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="src") print $(i+1)}' || true)
  [ -n "$IP" ] || IP=$(hostname -I 2>/dev/null | awk '{print $1}' || true)
  if [ -z "${SAUTI_HOST:-}" ] && [ -z "$IP" ]; then
    echo "Could not find this server's IP address. Run again with SAUTI_HOST=<its-ip>.sslip.io"; exit 1
  fi
  HOST=${SAUTI_HOST:-$IP.sslip.io}
  rand() { LC_ALL=C tr -dc 'a-f0-9' </dev/urandom | head -c "$1" || true; }
  setenv() {
    local tmp; tmp=$(mktemp)
    awk -v k="$1" -v v="$2" 'BEGIN{d=0} $0 ~ "^"k"=" {print k"="v; d=1; next} {print} END{if(!d) print k"="v}' .env >"$tmp"
    mv "$tmp" .env
  }
  getenv() { sed -n "s/^$1=//p" .env | tail -1; }
  if [ ! -f .env ]; then
    echo "== writing .env for https://$HOST"
    cp .env.example .env
    chmod 600 .env
    setenv SECRET_KEY "$(rand 64)"
    setenv POSTGRES_PASSWORD "$(rand 32)"
    setenv BOOTSTRAP_ADMIN_EMAIL "${SAUTI_ADMIN_EMAIL:-admin@sauti.local}"
    setenv BOOTSTRAP_ADMIN_PASSWORD "${SAUTI_ADMIN_PASSWORD:-$(rand 20)}"
    setenv SITE_ADDRESS "$HOST"
    setenv TLS_DIRECTIVE ""
    setenv COOKIE_SECURE true
    setenv PUBLIC_BASE_URL "https://$HOST"
    setenv CORS_ORIGINS "[\"https://$HOST\"]"
    setenv ASR_PROVIDER mock
    setenv LLM_PROVIDER mock
    setenv VAD_BACKEND energy
    setenv DIARIZATION_BACKEND none
    setenv CPU_WORKER_QUEUES cpu,llm,maintenance,gpu
  fi

  # ---- start -------------------------------------------------------------------------------
  DC=(docker compose -f deploy/docker-compose.yml --env-file .env)
  BUILD=(--build)
  [ "${SAUTI_NO_BUILD:-}" = 1 ] && BUILD=()
  echo "== building and starting (10-20 minutes the first time)"
  "${DC[@]}" up -d ${BUILD[@]+"${BUILD[@]}"} --remove-orphans </dev/null
  for _ in $(seq 1 100); do
    "${DC[@]}" exec -T api curl -fsS http://localhost:8000/api/health </dev/null >/dev/null 2>&1 && break
    sleep 3
  done
  if [ ! -f .demo-seeded ]; then
    echo "== adding 40 sample calls"
    "${DC[@]}" exec -T api python scripts/seed.py --demo-calls 40 </dev/null >/dev/null && touch .demo-seeded
  fi

  cat >/root/sauti-demo.txt <<EOF
Sauti QA demo
  Open:      https://$(getenv SITE_ADDRESS)
  Email:     $(getenv BOOTSTRAP_ADMIN_EMAIL)
  Password:  $(getenv BOOTSTRAP_ADMIN_PASSWORD)
Update:      curl -fsSL https://raw.githubusercontent.com/ProsperChihimba/sauti-qa/main/deploy/demo-server.sh | bash
Logs:        cd $DIR && ${DC[*]} logs --tail 100
EOF
  chmod 600 /root/sauti-demo.txt
  echo "== done"
  sed 's/^\(  Password:  \).*/\1(in \/root\/sauti-demo.txt)/' /root/sauti-demo.txt
}

main "$@"
