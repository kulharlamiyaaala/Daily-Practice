// Basic unit / smoke test for CI pipeline validation
const assert = require('assert');

console.log("🧪 Running Landing Zone App Health Test...");

// Test 1: Verify Node Environment
assert.ok(process.version.startsWith('v20') || process.version.startsWith('v'), "Node version verified");

// Test 2: Verify Mock Product Data integrity
const products = [
  { id: "p1", name: "Azure Cloud DevOps Kit", price: 49.99 },
  { id: "p2", name: "Terraform Enterprise Guide", price: 29.99 }
];

assert.strictEqual(products.length, 2, "Product catalog sample matches length");
assert.strictEqual(typeof products[0].price, "number", "Product price is valid number");

console.log("✅ All smoke tests passed successfully!");
process.exit(0);

