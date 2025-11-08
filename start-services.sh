#!/bin/bash

echo "Starting Microservices..."

# Kill any existing processes on our ports
echo "Cleaning up existing processes..."
lsof -ti:8761 | xargs kill -9 2>/dev/null || true
lsof -ti:8080 | xargs kill -9 2>/dev/null || true
lsof -ti:8081 | xargs kill -9 2>/dev/null || true
lsof -ti:8082 | xargs kill -9 2>/dev/null || true
lsof -ti:8084 | xargs kill -9 2>/dev/null || true

sleep 2

# Start Discovery Server first
echo "Starting Discovery Server on port 8761..."
cd discovery-server
nohup mvn spring-boot:run > ../logs/discovery-server.log 2>&1 &
cd ..

# Wait for Discovery Server to start
echo "Waiting for Discovery Server to start..."
sleep 15

# Start other services
echo "Starting Product Service on port 8081..."
cd product-service
nohup mvn spring-boot:run > ../logs/product-service.log 2>&1 &
cd ..

echo "Starting Order Service on port 8084..."
cd order-service
nohup mvn spring-boot:run > ../logs/order-service.log 2>&1 &
cd ..

echo "Starting Inventory Service on port 8082..."
cd inventory-service
nohup mvn spring-boot:run > ../logs/inventory-service.log 2>&1 &
cd ..

# Wait for services to register
sleep 10

echo "Starting API Gateway on port 8080..."
cd api-gateway
nohup mvn spring-boot:run > ../logs/api-gateway.log 2>&1 &
cd ..

echo ""
echo "All services are starting up..."
echo "Discovery Server: http://localhost:8761"
echo "API Gateway: http://localhost:8080"
echo "Product Service: http://localhost:8081"
echo "Order Service: http://localhost:8084"
echo "Inventory Service: http://localhost:8082"
echo ""
echo "Check logs in the 'logs' directory"
echo "To stop all services, run: ./stop-services.sh"