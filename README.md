# Spring Boot Microservices Project

A complete **e-commerce microservices architecture** implementation with Spring Boot, Spring Cloud, and Keycloak security. This project demonstrates modern microservices patterns including service discovery, API gateway, distributed security, and inter-service communication.

## 📖 Project Context

This is a **production-ready e-commerce platform** built using microservices architecture that handles:
- **Product Catalog Management** - Add, view, and manage products
- **Order Processing** - Place orders with inventory validation
- **Inventory Management** - Track product stock levels
- **User Authentication** - Secure access with JWT tokens
- **Service Discovery** - Automatic service registration and discovery

## 🔄 Complete Workflow

### 1. **User Authentication Flow**
```
1. User requests access to protected API
2. API Gateway redirects to Keycloak for authentication
3. User provides credentials to Keycloak
4. Keycloak validates and issues JWT token
5. User includes JWT token in API requests
6. API Gateway validates token with Keycloak
7. Valid requests are forwarded to microservices
```

### 2. **Order Processing Workflow**
```
1. User places order via API Gateway
2. Order Service receives order request
3. Order Service calls Inventory Service to check stock
4. If stock available:
   - Order Service saves order to database
   - Returns success response
5. If stock unavailable:
   - Returns "Product not in stock" error
```

### 3. **Service Discovery Workflow**
```
1. All services register with Eureka Discovery Server on startup
2. Services send heartbeats to maintain registration
3. API Gateway queries Eureka for service locations
4. Load balancing across multiple service instances
5. Automatic failover if service becomes unavailable
```

### 4. **Request Flow Example**
```
Client Request → API Gateway → Service Discovery → Target Service
     ↓              ↓              ↓              ↓
  JWT Token    Token Validation  Service Lookup  Business Logic
     ↓              ↓              ↓              ↓
  Authorized    Security Check   Load Balance   Database Operation
```

## 📊 Business Logic & Data Flow

### **Product Service**
- **Purpose**: Manages product catalog
- **Database**: MongoDB (H2 for demo)
- **Operations**: Create, Read, Update, Delete products
- **Security**: JWT token required for all operations

### **Order Service** 
- **Purpose**: Processes customer orders
- **Database**: H2 in-memory
- **Operations**: Place orders, validate inventory
- **Integration**: Calls Inventory Service via WebClient
- **Business Rule**: Orders only placed if items in stock

### **Inventory Service**
- **Purpose**: Tracks product stock levels
- **Database**: H2 in-memory
- **Operations**: Check stock availability
- **Data**: Pre-loaded with sample inventory (iPhone 13: 0, iPhone 14: 5)

### **API Gateway**
- **Purpose**: Single entry point for all client requests
- **Security**: OAuth2 JWT validation
- **Routing**: Routes requests to appropriate microservices
- **Load Balancing**: Distributes load across service instances

### **Discovery Server**
- **Purpose**: Service registry and discovery
- **Technology**: Netflix Eureka
- **Function**: Maintains service locations and health status

## 🏗️ Architecture

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Client    │───▶│ API Gateway │───▶│Microservices│
│ (Frontend)  │    │   (8080)    │    │             │
└─────────────┘    └─────────────┘    └─────────────┘
                          │
                   ┌─────────────┐
                   │  Keycloak   │
                   │   (8180)    │
                   └─────────────┘
```

## 🚀 Services

| Service | Port | Description |
|---------|------|-------------|
| **Discovery Server** | 8761 | Eureka service registry |
| **API Gateway** | 8080 | Gateway with OAuth2 security |
| **Product Service** | 8081 | Product management |
| **Order Service** | 8084 | Order processing |
| **Inventory Service** | 8082 | Inventory management |
| **Keycloak** | 8180 | Authentication server |

## 🔐 Security

- **OAuth2 + JWT** authentication
- **Keycloak** as identity provider
- **All APIs secured** with JWT tokens
- **Role-based access control**

## 🛠️ Tech Stack

- **Spring Boot 3.4.4**
- **Spring Cloud Gateway**
- **Spring Security**
- **Eureka Discovery**
- **Keycloak 26.4.4**
- **H2 Database**
- **Docker**

## 🚀 Quick Start

### 1. Start Keycloak
```bash
docker run -p 8180:8080 -e KC_BOOTSTRAP_ADMIN_USERNAME=admin -e KC_BOOTSTRAP_ADMIN_PASSWORD=admin quay.io/keycloak/keycloak:26.4.4 start-dev
```

### 2. Start All Services
```bash
./start-services.sh
```

### 3. Stop All Services
```bash
./stop-services.sh
```

## 🔧 Configuration

### Keycloak Setup
1. Access: http://localhost:8180
2. Login: admin/admin
3. Create realm: `microservices-realm`
4. Configure clients and users

### Service URLs
- **Eureka Dashboard**: http://localhost:8761
- **API Gateway**: http://localhost:8080
- **Keycloak Admin**: http://localhost:8180

## 📋 API Testing

### Get JWT Token (Keycloak)
```bash
curl -X POST http://localhost:8180/auth/realms/microservices-realm/protocol/openid-connect/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=your-client&client_secret=your-secret"
```

### Test Secured APIs
```bash
# Create Order (requires JWT)
curl -X POST http://localhost:8080/api/order \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"orderLineItemsDtoList":[{"skuCode":"iphone_14","price":1300,"quantity":1}]}'

# Get Products (requires JWT)
curl -H "Authorization: Bearer YOUR_JWT_TOKEN" http://localhost:8080/api/product

# Check Inventory (requires JWT)
curl -H "Authorization: Bearer YOUR_JWT_TOKEN" http://localhost:8080/api/inventory?skuCode=iphone_14
```

## 🏃‍♂️ Development

### Build Project
```bash
mvn clean compile
```

### Run Individual Service
```bash
cd product-service
mvn spring-boot:run
```

## 📁 Project Structure

```
microservices-new/
├── api-gateway/          # Spring Cloud Gateway + Security
├── discovery-server/     # Eureka Server
├── product-service/      # Product microservice
├── order-service/        # Order microservice
├── inventory-service/    # Inventory microservice
├── start-services.sh     # Start all services
├── stop-services.sh      # Stop all services
└── logs/                 # Service logs
```

## 🌍 Real-World Scenarios

### **Scenario 1: Customer Places Order**
1. Customer browses products via frontend app
2. Frontend gets JWT token from Keycloak
3. Customer adds iPhone 14 to cart and places order
4. API Gateway validates JWT token
5. Order Service checks inventory via Inventory Service
6. iPhone 14 is in stock (quantity: 5)
7. Order is created and saved to database
8. Customer receives "order placed successfully" confirmation

### **Scenario 2: Out of Stock Handling**
1. Customer tries to order iPhone 13
2. Order Service checks inventory
3. iPhone 13 has 0 quantity (out of stock)
4. Order Service returns "Product not in stock please try again later"
5. Customer is notified about unavailability

### **Scenario 3: Service Discovery in Action**
1. Order Service needs to call Inventory Service
2. Order Service queries Eureka for "inventory-service" location
3. Eureka returns available instances (e.g., localhost:8082)
4. Order Service makes HTTP call to inventory service
5. Load balancing if multiple inventory instances exist

### **Scenario 4: Security Breach Prevention**
1. Unauthorized user tries to access /api/order without token
2. API Gateway blocks request (401 Unauthorized)
3. User with expired token gets rejected
4. Only valid JWT tokens from Keycloak are accepted

## 🔒 Security Features

- **JWT Token Validation** on all API calls
- **OAuth2 Resource Server** configuration
- **Centralized Authentication** via Keycloak
- **Service-to-Service** security
- **Role-based Authorization**

## 🐳 Docker Support

- **Keycloak** runs in Docker container
- **Easy deployment** with Docker Compose
- **Scalable architecture**

## 📊 Monitoring

- **Eureka Dashboard** for service discovery
- **Centralized Logging** in logs/ directory
- **Health Checks** via Spring Actuator

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License.

---

**Built with ❤️ using Spring Boot Microservices Architecture**