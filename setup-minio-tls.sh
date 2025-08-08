#!/bin/bash

# Exit immediately on error
set -e

echo "Creating certs directories..."
mkdir -p ~/.minio/certs
mkdir -p ~/minio-certs

echo "Generating TLS certificate..."
openssl req -newkey rsa:2048 -nodes \
  -keyout ~/minio-certs/private.key \
  -x509 -days 365 \
  -out ~/minio-certs/public.crt \
  -subj "/C=ID/ST=Singapore/L=Singapore/O=MyOrg/OU=IT/CN=localhost"

echo "Copying certs to MinIO path..."
cp ~/minio-certs/public.crt ~/.minio/certs/public.crt
cp ~/minio-certs/private.key ~/.minio/certs/private.key

echo "Starting MinIO container with TLS support..."
docker run -d \
  -p 9000:9000 \
  -p 9001:9001 \
  -v ~/.minio/data:/data \
  -v ~/.minio/certs:/root/.minio/certs \
  -e "MINIO_ROOT_USER=minioadmin" \
  -e "MINIO_ROOT_PASSWORD=fortinet123$" \
  -e "MINIO_SERVER_URL=https://minio.fortinet.demo:9000" \
  -e "MINIO_BROWSER_REDIRECT_URL=https://minio.fortinet.demo:9001" \
  quay.io/minio/minio server /data --console-address ":9001"

echo "MinIO with TLS is now running!"
