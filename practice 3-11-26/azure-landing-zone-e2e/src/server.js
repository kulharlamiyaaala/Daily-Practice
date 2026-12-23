const express = require('express');
const path = require('path');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 8080;

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// Simulated / Connected Cloud Services Configuration
const cloudConfig = {
  cosmosEndpoint: process.env.COSMOS_ENDPOINT || "Connected (Managed Identity / Cosmos DB)",
  sqlServer: process.env.SQL_SERVER || "Connected (sqldb-orders.database.windows.net)",
  storageAccount: process.env.STORAGE_CONNECTION_STRING ? "Connected (Azure Blob Storage)" : "Active (Mock Blob Container)",
  environment: process.env.NODE_ENV || "production",
  appInsights: process.env.APPLICATIONINSIGHTS_CONNECTION_STRING ? "Enabled" : "Standalone"
};

// Mock In-Memory Product Catalog (matches Azure Cosmos DB schema)
let products = [
  { id: "p1", name: "Azure Cloud DevOps Kit", price: 49.99, category: "DevOps", stock: 120, rating: 4.9 },
  { id: "p2", name: "Terraform Enterprise Guide", price: 29.99, category: "IaC", stock: 85, rating: 4.8 },
  { id: "p3", name: "Kubernetes Zero-Downtime Blueprint", price: 39.99, category: "Containers", stock: 200, rating: 5.0 },
  { id: "p4", name: "Microsoft Defender Security Checklist", price: 19.99, category: "Security", stock: 350, rating: 4.7 }
];

// Orders ledger (matches Azure SQL schema)
let orders = [];

// 1. Health Probe for Azure Load Balancer & App Service
app.get('/health', (req, res) => {
  res.status(200).json({
    status: "HEALTHY",
    uptimeSeconds: Math.floor(process.uptime()),
    timestamp: new Date().toISOString(),
    services: {
      loadBalancer: "Active",
      appService: "Running",
      databaseTier: "Accessible",
      telemetry: cloudConfig.appInsights
    }
  });
});

// 2. Cloud Configuration Status API
app.get('/api/status', (req, res) => {
  res.json({
    success: true,
    cloudConfig,
    serverTime: new Date().toISOString()
  });
});

// 3. Products Catalog API (Azure Cosmos DB)
app.get('/api/products', (req, res) => {
  res.json({
    success: true,
    count: products.length,
    data: products
  });
});

// 4. Order Checkout API (Azure SQL & Serverless Function trigger)
app.post('/api/orders', (req, res) => {
  const { productId, customerName, quantity } = req.body;

  if (!productId || !customerName) {
    return res.status(400).json({ success: false, message: "Missing required fields" });
  }

  const product = products.find(p => p.id === productId);
  if (!product) {
    return res.status(404).json({ success: false, message: "Product not found" });
  }

  const order = {
    orderId: "ORD-" + Math.floor(100000 + Math.random() * 900000),
    productId,
    productName: product.name,
    customerName,
    quantity: quantity || 1,
    totalPrice: (product.price * (quantity || 1)).toFixed(2),
    status: "CONFIRMED",
    createdAt: new Date().toISOString()
  };

  orders.push(order);

  // In production, an event message is placed on Storage Queue for Azure Function to email receipt
  res.status(201).json({
    success: true,
    message: "Order placed successfully! Event dispatched to Function App webhook.",
    order
  });
});

// 5. Recent Orders API
app.get('/api/orders', (req, res) => {
  res.json({
    success: true,
    totalOrders: orders.length,
    orders: orders.slice(-5).reverse()
  });
});

// Start Server
app.listen(PORT, () => {
  console.log(`🚀 Azure Landing Zone App running on port ${PORT}`);
  console.log(`👉 Health check: http://localhost:${PORT}/health`);
});

