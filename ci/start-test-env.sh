#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."

export VAULT_USERNAME="${VAULT_USERNAME:-fitlife}"
export VAULT_PASSWORD="${VAULT_PASSWORD:-ci-test-password}"
export VAULT_CERT_PATH="$PWD/ci/vault-tls/vault-ca.pem"
COMPOSE="docker compose -f docker-compose.yml -f ci/docker-compose.ci.yml"

echo "1. Starter MongoDB, RabbitMQ og Vault"
$COMPOSE up -d mongodb rabbitmq vault

vault_cmd() {
  docker exec -i -e VAULT_ADDR=https://127.0.0.1:8200 -e VAULT_CACERT=/tmp/vault-tls/vault-ca.pem -e VAULT_TOKEN=root vault vault "$@"
}

echo "2. Venter på Vault"
tries=0
until vault_cmd status > /dev/null 2>&1; do
  tries=$((tries + 1))
  if [ $tries -gt 60 ]; then
    echo "Vault starter ikke"
    docker logs vault
    exit 1
  fi
  sleep 1
done
mkdir -p ci/vault-tls
docker cp vault:/tmp/vault-tls/vault-ca.pem ci/vault-tls/vault-ca.pem

echo "3. Opretter secrets, policy og bruger i Vault"
vault_cmd kv put secret/fitlife Secret="$(openssl rand -hex 32)" Issuer=FitLifeAuth
vault_cmd kv put secret/mongodb ConnectionString="mongodb://admin:secret123@mongodb:27017/?authSource=admin"
vault_cmd kv put secret/rabbitmq Username=fitlife Password=fitlife
echo 'path "secret/data/*" { capabilities = ["read"] }' | vault_cmd policy write fitlife -
vault_cmd auth enable userpass
vault_cmd write auth/userpass/users/$VAULT_USERNAME password=$VAULT_PASSWORD policies=fitlife

echo "4. Venter på RabbitMQ"
until docker exec rabbitmq rabbitmq-diagnostics -q check_port_connectivity > /dev/null 2>&1; do sleep 2; done

echo "5. Starter services"
$COMPOSE pull userservice-container authservice-container trainingservice-container classservice-container
$COMPOSE up -d userservice-container authservice-container trainingservice-container classservice-container

echo "6. Venter på at services svarer"
for port in 5001 5002 5003 5004; do
  tries=0
  until curl -s -o /dev/null http://localhost:$port/; do
    tries=$((tries + 1))
    if [ $tries -gt 60 ]; then
      echo "Service på port $port starter ikke"
      $COMPOSE logs
      exit 1
    fi
    sleep 2
  done
  echo "Port $port er klar"
done
