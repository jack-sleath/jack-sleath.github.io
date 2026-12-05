#!/usr/bin/env bash
# Set up or update the self-hosted site on jacksbox. Run from anywhere in the repo: .deploy/deploy.sh
# Idempotent: clones the repo on the server if needed, copies compose + nginx config, adds the pull cron.
set -euo pipefail
HOST=jack@192.168.1.100
DIR=jack-sleath-site
REPO=https://github.com/jack-sleath/jack-sleath.github.io.git
cd "$(dirname "$0")"
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5 $HOST"

$SSH "mkdir -p ~/$DIR && { [ -d ~/$DIR/site/.git ] || git clone -q $REPO ~/$DIR/site; }"
scp -q -o BatchMode=yes docker-compose.yml nginx.conf "$HOST:$DIR/"
$SSH "cd ~/$DIR && git -C site pull -q --ff-only && docker compose up -d && docker compose exec -T web nginx -s reload
CRON='*/5 * * * * git -C \$HOME/$DIR/site pull -q --ff-only >> \$HOME/$DIR/pull.log 2>&1 # jack-sleath.dev deploy-on-push'
crontab -l | grep -qF 'jack-sleath.dev deploy-on-push' || (crontab -l; echo \"\$CRON\") | crontab -"
echo "Deployed: http://192.168.1.100:8093"
