#!/usr/bin/env bash
# Run Sauti QA on your own computer (macOS, Linux, or Windows with WSL) for testing.
#
#   bash deploy/local-test.sh            demo: built-in sample calls, no models, ready in minutes
#   bash deploy/local-test.sh --real     your own recordings: Swahili speech recognition on the
#                                        CPU (BuzzASR), scoring by Claude if you give an API key
#   bash deploy/local-test.sh --stop     stop everything (data is kept)
#   bash deploy/local-test.sh --wipe     stop and delete all test data
#   SAUTI_NO_BUILD=1 bash deploy/local-test.sh ...   start without rebuilding the images
#
# Needs Docker Desktop (or Docker Engine with Compose). Open http://localhost afterwards.
set -euo pipefail
cd "$(dirname "$0")/.."

MODE=demo
case "${1:-}" in
  "" | --demo) ;;
  --real) MODE=real ;;
  --stop | --wipe) ;;
  -h | --help) sed -n '2,12p' "$0"; exit 0 ;;
  *) echo "Unknown option '$1'. Use --demo, --real, --stop or --wipe." >&2; exit 2 ;;
esac

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { printf '\n\033[31m%s\033[0m\n' "$*" >&2; exit 1; }
setenv() {  # setenv KEY VALUE: replace the line KEY=... in .env (values are plain words here)
  local tmp; tmp=$(mktemp)
  awk -v k="$1" -v v="$2" 'BEGIN{done=0} $0 ~ "^"k"=" {print k"="v; done=1; next} {print} END{if(!done) print k"="v}' .env >"$tmp"
  mv "$tmp" .env
}
getenv() { sed -n "s/^$1=//p" .env | tail -1; }

command -v docker >/dev/null 2>&1 || die "Docker is not installed. Install Docker Desktop from https://www.docker.com/products/docker-desktop/ , start it, then run this again."
docker info >/dev/null 2>&1 || die "Docker is installed but not running. Start Docker Desktop, wait until it says it is running, then run this again."
docker compose version >/dev/null 2>&1 || die "This Docker has no 'docker compose'. Update Docker Desktop."

DC=(docker compose -f deploy/docker-compose.yml --env-file .env)

if [ "${1:-}" = --stop ] || [ "${1:-}" = --wipe ]; then
  [ -f .env ] || die "Nothing to stop: there is no .env here."
  if [ "$1" = --wipe ]; then
    say "Stopping Sauti QA and deleting its test data (calls, users, downloaded models)..."
    "${DC[@]}" --profile cpu-asr down -v
  else
    say "Stopping Sauti QA (your test data is kept; run this script again to start it)..."
    "${DC[@]}" --profile cpu-asr down
  fi
  exit 0
fi

# ---- settings file ---------------------------------------------------------------
rand() { LC_ALL=C tr -dc 'a-f0-9' </dev/urandom | head -c "$1"; }
if [ ! -f .env ]; then
  say "Creating .env (local test settings with random passwords)..."
  cp .env.example .env
  setenv SECRET_KEY "$(rand 64)"
  setenv POSTGRES_PASSWORD "$(rand 32)"
  setenv BOOTSTRAP_ADMIN_EMAIL admin@sauti.local
  setenv BOOTSTRAP_ADMIN_PASSWORD "$(rand 16)"
  setenv SITE_ADDRESS :80
  setenv TLS_DIRECTIVE ""
  setenv COOKIE_SECURE false
  setenv PUBLIC_BASE_URL http://localhost
  setenv CORS_ORIGINS '["http://localhost"]'
elif ! grep -q '^SITE_ADDRESS=:80$' .env; then
  die "There is already a .env here that is not a local test one (SITE_ADDRESS is not :80). Move it away first, so this script does not change your real settings."
fi

PROFILE=()
if [ "$MODE" = demo ]; then
  setenv ASR_PROVIDER mock
  setenv LLM_PROVIDER mock
  setenv VAD_BACKEND energy
  setenv DIARIZATION_BACKEND none
  setenv CPU_WORKER_QUEUES cpu,llm,maintenance,gpu
else
  PROFILE=(--profile cpu-asr)
  setenv ASR_PROVIDER buzzasr
  setenv ASR_DEVICE cpu
  setenv VAD_BACKEND silero
  setenv DIARIZATION_BACKEND none
  setenv CPU_WORKER_QUEUES cpu,llm,maintenance
  # Docker Desktop gives containers a fixed amount of memory; the Swahili model needs ~7 GB.
  MEM_GB=$(( $(docker info --format '{{.MemTotal}}') / 1024 / 1024 / 1024 ))
  if [ "$MEM_GB" -lt 10 ]; then
    say "Warning: Docker has only ${MEM_GB} GB of memory. Speech recognition needs about 10 GB."
    echo "In Docker Desktop: Settings > Resources > Memory, set 10 GB or more, Apply & restart, then run this again."
    echo "Continuing anyway; transcription may fail with an out-of-memory error."
  fi
  if [ "$(getenv LLM_PROVIDER)" != anthropic ]; then
    say "Scoring: Claude (recommended) or the offline mock scorer?"
    echo "With Claude, redacted transcripts are sent to Anthropic. Only use recordings you have permission to send."
    echo "Paste an Anthropic API key and press Enter, or just press Enter to use the mock scorer."
    printf 'API key (hidden): '
    read -rs KEY || KEY=""
    echo
    if [ -n "$KEY" ]; then
      setenv LLM_PROVIDER anthropic
      setenv ANTHROPIC_API_KEY "$KEY"
      echo "Saved in .env (this file stays on your computer; git ignores it)."
    else
      setenv LLM_PROVIDER mock
      echo "Using the mock scorer: transcripts are real, scores are not."
    fi
    unset KEY
  fi
fi

# ---- start -----------------------------------------------------------------------
BUILD=(--build)
[ "${SAUTI_NO_BUILD:-}" = 1 ] && BUILD=()  # restart with the images you already built
say "Building and starting Sauti QA (the first time takes 5-15 minutes)..."
"${DC[@]}" ${PROFILE[@]+"${PROFILE[@]}"} up -d ${BUILD[@]+"${BUILD[@]}"} --remove-orphans
if [ "$MODE" = demo ]; then
  # A demo run after a real run: the CPU speech worker is not needed.
  "${DC[@]}" --profile cpu-asr stop asr-cpu >/dev/null 2>&1 || true
fi

say "Waiting for the app to come up..."
for _ in $(seq 1 120); do
  curl -fsS http://localhost/api/health >/dev/null 2>&1 && break
  sleep 3
done
curl -fsS http://localhost/api/health >/dev/null 2>&1 || die "The app did not start. See the logs with: ${DC[*]} logs --tail 100"

if [ "$MODE" = demo ]; then
  say "Adding 40 sample calls (they are scored in the background, about a minute)..."
  "${DC[@]}" exec -T api python scripts/seed.py --demo-calls 40 >/dev/null
else
  say "Downloading the Swahili speech model once (about 3 GB)..."
  "${DC[@]}" ${PROFILE[@]+"${PROFILE[@]}"} run --rm asr-cpu python scripts/download_models.py --asr buzzasr
  "${DC[@]}" exec -T api python scripts/seed.py --demo-calls 0 >/dev/null
fi

say "Sauti QA is running."
cat <<EOF
  Open:      http://localhost
  Email:     $(getenv BOOTSTRAP_ADMIN_EMAIL)
  Password:  $(getenv BOOTSTRAP_ADMIN_PASSWORD)   (also in the .env file)

EOF
if [ "$MODE" = real ]; then
  cat <<EOF
  Test your own calls: Upload (left menu) > choose WAV or MP3 recordings.
  Stereo recordings (agent on one side, customer on the other) work best; set which
  side is the agent under Settings. Transcription runs on your CPU: expect about
  3-4 minutes per minute of audio, so start with a few short calls.
  Watch progress under Processing jobs.

EOF
fi
cat <<EOF
  Stop:      bash deploy/local-test.sh --stop
  Wipe all:  bash deploy/local-test.sh --wipe
EOF
