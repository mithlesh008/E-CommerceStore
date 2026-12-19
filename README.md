# E-Commerce Microservices Application

A full-stack MERN e-commerce application built with microservices architecture, featuring 4 separate Node.js backend services and a React frontend.

## 🏗️ Architecture Overview

This application demonstrates modern microservices architecture with the following components:

```
Frontend (React) → API Gateway → Microservices
                                    ├── User Service (3001)
                                    ├── Product Service (3002)
                                    ├── Cart Service (3003)
                                    └── Order Service (3004)
```

## 🔧 Technology Stack

### Backend
- **Runtime**: Node.js with Express.js
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT tokens
- **Architecture**: RESTful APIs with microservices

### Frontend
- **Framework**: React 18
- **Routing**: React Router
- **State Management**: React Query + Context API
- **HTTP Client**: Axios
- **Styling**: CSS3 with responsive design

## 📦 Microservices

### 1. User Service (Port 3001)
- User registration and authentication
- Profile management
- JWT token generation and validation
- User data persistence

**Endpoints:**
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User authentication
- `GET /api/auth/me` - Get current user
- `GET /api/users/profile` - Get user profile
- `PUT /api/users/profile` - Update user profile

### 2. Product Service (Port 3002)
- Product catalog management
- Category management
- Product search and filtering
- Inventory tracking

**Endpoints:**
- `GET /api/products` - Get products with filtering/pagination
- `GET /api/products/:id` - Get single product
- `POST /api/products` - Create product (admin)
- `PUT /api/products/:id` - Update product (admin)
- `DELETE /api/products/:id` - Soft delete product (admin)
- `GET /api/categories` - Get all categories
- `POST /api/categories` - Create category (admin)

### 3. Cart Service (Port 3003)
- Shopping cart management
- Add/remove/update cart items
- Cart validation
- Integration with Product Service

**Endpoints:**
- `GET /api/cart/:userId` - Get user's cart
- `POST /api/cart/:userId/items` - Add item to cart
- `PUT /api/cart/:userId/items/:productId` - Update cart item
- `DELETE /api/cart/:userId/items/:productId` - Remove cart item
- `DELETE /api/cart/:userId` - Clear entire cart
- `POST /api/cart/:userId/validate` - Validate cart items

### 4. Order Service (Port 3004)
- Order creation and management
- Payment processing simulation
- Order status tracking
- Integration with Cart and Product Services

**Endpoints:**
- `GET /api/orders/user/:userId` - Get user's orders
- `GET /api/orders/:id` - Get single order
- `POST /api/orders` - Create new order
- `PUT /api/orders/:id/status` - Update order status
- `DELETE /api/orders/:id` - Cancel order
- `POST /api/payments/process` - Process payment
- `POST /api/payments/refund` - Process refund

## 🚀 Getting Started

### Prerequisites
- Node.js 16+ and npm
- MongoDB (local or cloud instance)

## Terraform Based Installation

## E-CommerceStore: Docker and Terraform Deployment

This project deploys the [E-CommerceStore starter application](https://github.com/mithlesh008/E-CommerceStore) on a single Ubuntu 22.04 EC2 instance using Terraform and Docker Compose. 

The [Repository](https://github.com/mithlesh008/E-CommerceStore) contains the application source, five Dockerfiles, and infrastructure configuration. MongoDB runs on the private Compose network; only the Nginx frontend publishes a host port.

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
* AWS credentials authorized to provision EC2 and VPC resources in `REGION`.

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

**Images:**

```bash
docker images
REPOSITORY                                                        TAG                                        IMAGE ID       CREATED        SIZE
008kaurmithlesh/ecommerce-frontend                                exam-v1                                    5a0661ff6461   2 hours ago    70.1MB
008kaurmithlesh/ecommerce-order                                   exam-v1                                    b7f5cf279be9   2 hours ago    234MB
008kaurmithlesh/ecommerce-cart                                    exam-v1                                    083cd24f5023   2 hours ago    234MB
008kaurmithlesh/ecommerce-product                                 exam-v1                                    debdcf0a2607   2 hours ago    229MB
008kaurmithlesh/ecommerce-user                                    exam-v1                                    c03fce546d8c   2 hours ago    230MB
```

## 2. Test locally and publish

```bash
docker compose --env-file .env -f terraform/compose.yaml up -d --wait
curl -fsS http://127.0.0.1:8080/health
curl -fsS http://127.0.0.1:8080/api/products
docker compose --env-file .env -f terraform/compose.yaml ps
```

<img width="1901" height="758" alt="00-Local-Test-Done" src="https://github.com/user-attachments/assets/fa38dec4-2dbc-482d-9d23-02e5473934fd" />

The frontend health endpoint should return `Frontend is Live`. An empty product list is expected if no products have been loaded. Use `ps` to verify all four backends are healthy before stopping the local stack:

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

Edit `terraform/terraform.tfvars` and set your actual Docker Hub namespace and tag. Use `Any-Flavour` for this deployment. For example:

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
```

<img width="990" height="679" alt="01-Terraform-init" src="https://github.com/user-attachments/assets/184f47b8-e03b-4011-a0a5-01b5baba1548" />

Review the plan before applying. If a previous apply created networking but didn’t launch the instance, use the same Terraform state so it can reuse the existing resources.

```bash
terraform -chdir=terraform plan
```

```bash
terraform -chdir=terraform apply
```

<img width="1149" height="948" alt="02-terraform-apply" src="https://github.com/user-attachments/assets/dcc6f09a-1977-42ba-bbc6-77118116a2f2" />


## 4. Verify the deployment

Wait for EC2 user data to finish installing Docker and starting the containers. Then run:

```bash
URL=$(terraform -chdir=terraform output -raw frontend_url)
echo "$URL"
curl -fsS -i --connect-timeout 5 "$URL/health"
curl -fsS --connect-timeout 5 "$URL/api/products"
```

<img width="927" height="311" alt="03-Test-successful" src="https://github.com/user-attachments/assets/b85e56e2-b1ae-411f-9f0e-def92e3492a4" />


Open the printed URL in a browser.

<img width="1718" height="1028" alt="website_is_live" src="https://github.com/user-attachments/assets/cb4a49c6-0bc4-4c1a-a966-dc3fdbe77347" />

The observed deployment check was `GET /health` → `HTTP/1.1 200 OK` with `Frontend is Live`. The products request is a separate check of the product backend through Nginx; use the current Terraform output rather than an old IP address.

## Troubleshooting
If SSH is enabled, verify all four backend container health statuses from the EC2 instance:

```bash
cd /opt/ecommerce
sudo docker compose ps
```

If the frontend isn’t ready after a few minutes, run `sudo tail -n 100 /var/log/cloud-init-output.log` on EC2. From `/opt/ecommerce`, use `sudo docker compose ps -a` and `sudo docker compose logs --tail=50` to identify a failed image pull or unhealthy service. Without SSH, check **EC2 → Instances → Actions → Monitor and troubleshoot → Get system log**. A public HTTPS endpoint is not configured; use only demo data.

## Clean-up Guide
When the deployment is no longer needed, review the destroy plan and confirm:

```bash
terraform -chdir=terraform destroy
```

Destroying the instance also removes its local demo database. EC2, EBS, and public IPv4 usage can consume credits or incur charges depending on the AWS plan.

The application will be available at:
- Frontend: http://localhost:3000
- User Service: http://localhost:3001
- Product Service: http://localhost:3002
- Cart Service: http://localhost:3003
- Order Service: http://localhost:3004

## 🎯 Features

### User Features
- **Authentication**: Register and login with JWT tokens
- **Product Browsing**: View products with search, filtering, and pagination
- **Shopping Cart**: Add, update, and remove items
- **Checkout Process**: Complete order placement with shipping and payment
- **Order Management**: View order history and track status
- **Profile Management**: Update personal information and addresses

### Admin Features (Future Enhancement)
- Product and category management
- Order status updates
- Inventory management
- User management

### Technical Features
- **Microservices Architecture**: Loosely coupled services
- **RESTful APIs**: Standard HTTP methods and status codes
- **Data Validation**: Input validation and error handling
- **Cross-Service Communication**: HTTP-based service interactions
- **Responsive Design**: Mobile-friendly user interface
- **Error Handling**: Comprehensive error management
- **Loading States**: User-friendly loading indicators

## 📁 Project Structure

```
E-CommerceStore
├── LICENSE
├── README.md
├── backend
│   ├── cart-service
│   │   ├── Dockerfile
│   │   ├── models
│   │   ├── package.json
│   │   ├── routes
│   │   └── server.js
│   ├── order-service
│   │   ├── Dockerfile
│   │   ├── models
│   │   ├── package.json
│   │   ├── routes
│   │   └── server.js
│   ├── product-service
│   │   ├── Dockerfile
│   │   ├── models
│   │   ├── package.json
│   │   ├── routes
│   │   └── server.js
│   └── user-service
│       ├── Dockerfile
│       ├── middleware
│       ├── models
│       ├── package.json
│       ├── routes
│       └── server.js
├── frontend
│   ├── Dockerfile
│   ├── nginx.conf
│   ├── package.json
│   ├── public
│   │   └── index.html
│   └── src
│       ├── App.js
│       ├── components
│       ├── contexts
│       ├── index.css
│       ├── index.js
│       ├── pages
│       └── services
└── terraform
    ├── compose.yaml
    ├── main.tf
    ├── outputs.tf
    ├── providers.tf
    ├── terraform.tfstate
    ├── terraform.tfstate.backup
    ├── terraform.tfvars
    ├── terraform.tfvars.example
    ├── user_data.sh.tftpl
    ├── variables.tf
    └── versions.tf
└── README.md
```

## 🔧 API Testing

You can test the APIs using tools like Postman or curl:

```bash
# Health check for all services
curl http://localhost:3001/health
curl http://localhost:3002/health
curl http://localhost:3003/health
curl http://localhost:3004/health

# Register a new user
curl -X POST http://localhost:3001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"firstName":"John","lastName":"Doe","email":"john@example.com","password":"password123"}'

# Get products
curl http://localhost:3002/api/products

# Get categories
curl http://localhost:3002/api/categories
```

## 🚀 Deployment

### Production Considerations

1. **Environment Variables**: Use proper environment variable management
2. **Database**: Use MongoDB Atlas or other managed database services
3. **Process Management**: Use PM2 or similar for process management
4. **Load Balancing**: Implement load balancing for high availability
5. **Monitoring**: Add logging and monitoring solutions
6. **Security**: Implement rate limiting, CORS, and other security measures

### Docker Deployment:

Each service can be containerized with Docker:

```dockerfile
# Example Dockerfile for a service
FROM node:16-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install --production
COPY . .
EXPOSE 3001
CMD ["npm", "start"]
```

## 📝 License

This project is licensed under the MIT License.

n**: Real payment gateway integration
