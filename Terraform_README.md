---
glean_provenance: {"generation_id":"2b1aa649c26e493c89278637e844cefe.1","generated_at":"2026-12-19T15:55:40Z","model":"Glean Assistant 577.50"}
---
# E-CommerceStore: Docker and Terraform Deployment

This project deploys the [E-CommerceStore starter application](https://github.com/AtharvaAI/E-CommerceStore) on a single Ubuntu 22.04 EC2 instance using Terraform and Docker Compose. The [submission repository](https://github.com/mithlesh008/E-CommerceStore) contains the application source, five Dockerfiles, and infrastructure configuration. MongoDB runs on the private Compose network; only the Nginx frontend publishes a host port.

## Services and images


| Service                  | Build context              | Image                                             | Container port |
| ------------------------ | -------------------------- | ------------------------------------------------- | -------------- |
| Frontend (React + Nginx) | `frontend/`                | `<dockerhub-username>/ecommerce-frontend:exam-v1` | `80`           |
| User                     | `backend/user-service/`    | `<dockerhub-username>/ecommerce-user:exam-v1`     | `3001`         |
| Product                  | `backend/product-service/` | `<dockerhub-username>/ecommerce-product:exam-v1`  | `3002`         |
| Cart                     | `backend/cart-service/`    | `<dockerhub-username>/ecommerce-cart:exam-v1`     | `3003`         |
| Order                    | `backend/order-service/`   | `<dockerhub-username>/ecommerce-order:exam-v1`    | `3004`         |
| MongoDB (dependency)     | Prebuilt                   | `mongo:7`                                         | `27017`        |


Nginx serves the React app and proxies `/api/...` requests to the appropriate backend. AWS resources include the VPC, public subnet, internet gateway, route table, security group, and EC2 instance. EC2 user data installs Docker and Compose, generates a demo JWT secret on the host, pulls images from Docker Hub, and starts the stack.

## Prerequisites

* Git, Docker with Buildx and Compose v2, Terraform 1.5 or newer, AWS CLI, `openssl`, and `curl`.
* A Docker Hub namespace and permission to publish the five app images as public repositories.
* AWS credentials authorized to provision EC2 and VPC resources in `ap-southeast-2` (Sydney). Use your authorized AWS profile or temporary credentials, not root access keys.

Run commands from the repository root in Bash:

```bash
git clone https://github.com/mithlesh008/E-CommerceStore.git
cd E-CommerceStore
docker compose version
docker buildx version
terraform version
aws sts get-caller-identity
```

## 1. Build the images

Replace `YOUR_DOCKERHUB_USERNAME` with your Docker Hub namespace. If `.env` already exists, preserve it and check that it contains `JWT_SECRET` and does not override the intended local port.

```bash
export DOCKERHUB_USERNAME=YOUR_DOCKERHUB_USERNAME
export IMAGE_TAG=exam-v1

(
  umask 077
  if [ ! -e .env ]; then
    printf 'DOCKERHUB_USERNAME=%s\nIMAGE_TAG=%s\nJWT_SECRET=%s\n' \
      "$DOCKERHUB_USERNAME" "$IMAGE_TAG" "$(openssl rand -hex 32)" > .env
  fi
)

for service in user product cart order frontend; do
  context="./backend/${service}-service"
  if [ "$service" = frontend ]; then context=./frontend; fi
  docker buildx build --platform linux/amd64 --load \
    -t "$DOCKERHUB_USERNAME/ecommerce-$service:$IMAGE_TAG" "$context" || break
done
```

The `linux/amd64` target matches the EC2 architecture. Continue only after all five images build successfully.

## 2. Test locally and publish

```bash
docker compose --env-file .env -f terraform/compose.yaml up -d --wait
curl -fsS http://127.0.0.1:8080/health
curl -fsS http://127.0.0.1:8080/api/products
docker compose --env-file .env -f terraform/compose.yaml ps
```

Open [the local homepage](http://127.0.0.1:8080/). The frontend health endpoint should return `Frontend is Live`. An empty product list is expected if no products have been loaded. Use `ps` to verify all four backends are healthy before stopping the local stack:

```bash
docker compose --env-file .env -f terraform/compose.yaml down
```

Make the five application repositories public on [Docker Hub](https://hub.docker.com/) so EC2 can pull them without credentials. Then publish the same tags you tested:

```bash
docker login -u "$DOCKERHUB_USERNAME"
for service in user product cart order frontend; do
  docker push "$DOCKERHUB_USERNAME/ecommerce-$service:$IMAGE_TAG" || break
done
```

## 3. Deploy to AWS

Copy the example only if you haven’t created `terraform/terraform.tfvars` already:

```bash
if [ ! -f terraform/terraform.tfvars ]; then
  cp terraform/terraform.tfvars.example terraform/terraform.tfvars
fi
```

Edit `terraform/terraform.tfvars` and set your actual Docker Hub namespace and tag. Use `t3.small` for this deployment rather than the original `t3.medium`. The deployment account’s EC2 lookup listed `t3.small` as Free Tier–eligible in Sydney, but eligibility does not guarantee that the full deployment is free.

```hcl
aws_region         = "ap-southeast-2"
instance_type      = "t3.small"
dockerhub_username = "YOUR_DOCKERHUB_USERNAME"
image_tag          = "exam-v1"
```

SSH is optional. To enable it, set both `key_name` to an existing EC2 key pair in Sydney and `ssh_cidr` to your public IPv4 address with `/32`.

```bash
terraform -chdir=terraform init
terraform -chdir=terraform validate
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Review the plan before applying. If a previous apply created networking but didn’t launch the instance, use the same Terraform state so it can reuse the existing resources.

## 4. Verify the deployment

Wait for EC2 user data to finish installing Docker and starting the containers. Then run:

```bash
URL=$(terraform -chdir=terraform output -raw frontend_url)
echo "$URL"
curl -fsS -i --connect-timeout 5 "$URL/health"
curl -fsS --connect-timeout 5 "$URL/api/products"
```

Open the printed URL in a browser. The observed deployment check was `GET /health` → `HTTP/1.1 200 OK` with `Frontend is Live`. The products request is a separate check of the product backend through Nginx; use the current Terraform output rather than an old IP address.

If SSH is enabled, verify all four backend container health statuses from the EC2 instance:

```bash
cd /opt/ecommerce
sudo docker compose ps
```

If the frontend isn’t ready after a few minutes, run `sudo tail -n 100 /var/log/cloud-init-output.log` on EC2. From `/opt/ecommerce`, use `sudo docker compose ps -a` and `sudo docker compose logs --tail=50` to identify a failed image pull or unhealthy service. Without SSH, check **EC2 → Instances → Actions → Monitor and troubleshoot → Get system log**. A public HTTPS endpoint is not configured; use only demo data.

## 5. Submit and clean up

Save this file as `README.md` in the repository root. Add the current frontend URL if the examiner requires live access, plus a browser screenshot and backend health evidence you captured. Review your staged files and push the README:

```bash
git add README.md
git diff --cached --stat
git commit -m "Document E-CommerceStore deployment and verification"
git push origin main
```

Submit the [GitHub repository](https://github.com/mithlesh008/E-CommerceStore) through the designated exam channel. Do not commit AWS credentials, Docker Hub tokens, private keys, `.env`, `terraform.tfvars`, or Terraform state. Commit the Terraform provider lock file.

After grading or when the deployment is no longer needed, review the destroy plan and confirm:

```bash
terraform -chdir=terraform destroy
```

Destroying the instance also removes its local demo database. EC2, EBS, and public IPv4 usage can consume credits or incur charges depending on the AWS plan.

*Co-authored with AI from Glean · gen:2b1aa649c26e493c89278637e844cefe.1 · 2026-12-19T15:55:40Z*