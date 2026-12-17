#!/bin/bash
# Startup script for the clinic referral tracker app server (runs once, as root, at first boot)
# Logs: /var/log/cloud-init-output.log
set -e

# 1. Install Docker and start it now and on every reboot
dnf install -y docker
systemctl enable --now docker

# 2. Read the database password from Parameter Store
DB_PASSWORD=$(aws ssm get-parameter --name /clinic-referral-tracker/db_password --with-decryption --query Parameter.Value --output text --region eu-west-2)

# 3. Log Docker in to ECR (the instance's IAM role provides the permission)
aws ecr get-login-password --region eu-west-2 | docker login --username AWS --password-stdin 377977678666.dkr.ecr.eu-west-2.amazonaws.com

# 4. Create the Docker network for the two containers
docker network create referrals-net                                                         

# 5. Start Postgres
docker run -d --name referrals-db --network referrals-net --restart unless-stopped \
  -e POSTGRES_USER=referrals \
  -e POSTGRES_DB=referrals \
  -e POSTGRES_PASSWORD="$DB_PASSWORD" \
  -v referrals-data:/var/lib/postgresql/data \
  postgres:16

# 6. Start the app from your ECR image
docker run -d --name referral-app --network referrals-net --restart unless-stopped \
  -p 8000:8000 \
  -e DATABASE_URL="postgresql+psycopg://referrals:${DB_PASSWORD}@referrals-db:5432/referrals" \
  377977678666.dkr.ecr.eu-west-2.amazonaws.com/clinic-referral-tracker:6e1e11c
