// ============================================================
// Part 2.2 — MongoDB Operations for Product Catalog
// Student: Pranav Singhal | Student ID: BA2511208
// Database: ecommerce_db   Collection: products
// ============================================================

// ─────────────────────────────────────────────────────────────
// OP1: insertMany() — Insert all 3 documents from sample_documents.json
// ─────────────────────────────────────────────────────────────
db.products.insertMany([
  {
    _id: "prod_elec_001",
    name: "Sony WH-1000XM5 Wireless Headphones",
    category: "Electronics",
    brand: "Sony",
    sku: "SONY-WH1000XM5-BLK",
    price: 29990,
    currency: "INR",
    stock: 45,
    specs: {
      battery_life_hours: 30,
      noise_cancellation: true,
      connectivity: ["Bluetooth 5.2", "3.5mm jack", "USB-C"],
      driver_size_mm: 40,
      frequency_response: "4Hz-40,000Hz",
      weight_grams: 250,
      foldable: true
    },
    warranty: {
      duration_years: 1,
      type: "Manufacturer",
      covers: ["Manufacturing defects", "Battery issues"]
    },
    voltage: "5V DC (USB-C charging)",
    certifications: ["CE", "FCC", "BIS"],
    ratings: { average: 4.6, count: 3120 },
    tags: ["headphones", "wireless", "noise-cancelling", "premium"],
    in_stock: true,
    created_at: new Date("2024-01-15T10:30:00Z")
  },
  {
    _id: "prod_cloth_001",
    name: "Men's Slim-Fit Cotton Chinos",
    category: "Clothing",
    brand: "Fabindia",
    sku: "FAB-CHINO-KHK-32",
    price: 1299,
    currency: "INR",
    stock: 200,
    attributes: {
      material: "100% Cotton",
      fit: "Slim Fit",
      color: "Khaki",
      available_sizes: ["28", "30", "32", "34", "36", "38"],
      available_colors: ["Khaki", "Navy Blue", "Olive Green", "Black"],
      care_instructions: ["Machine wash cold", "Do not bleach", "Tumble dry low"],
      season: ["Spring", "Summer", "Autumn"]
    },
    gender: "Men",
    age_group: "Adult",
    country_of_origin: "India",
    certifications: ["GOTS Certified Organic Cotton"],
    ratings: { average: 4.2, count: 875 },
    tags: ["chinos", "cotton", "slim-fit", "casual", "workwear"],
    in_stock: true,
    created_at: new Date("2024-02-10T08:00:00Z")
  },
  {
    _id: "prod_groc_001",
    name: "Organic Rolled Oats 1kg",
    category: "Grocery",
    brand: "True Elements",
    sku: "TE-OATS-ORG-1KG",
    price: 349,
    currency: "INR",
    stock: 520,
    attributes: {
      weight_kg: 1.0,
      packaging: "Resealable zip pouch",
      form: "Rolled"
    },
    nutritional_info: {
      serving_size_grams: 40,
      calories_per_serving: 152,
      macros: {
        protein_g: 5.2,
        carbohydrates_g: 27.0,
        fat_g: 2.8,
        fiber_g: 3.9
      },
      allergens: ["Gluten", "May contain traces of nuts"]
    },
    expiry: {
      manufacture_date: "2025-01-01",
      best_before: "2025-12-31",
      shelf_life_months: 12
    },
    certifications: ["FSSAI Licensed", "Organic Certified", "Non-GMO"],
    storage_instructions: "Store in a cool, dry place away from direct sunlight",
    ratings: { average: 4.4, count: 2210 },
    tags: ["oats", "organic", "healthy", "breakfast"],
    in_stock: true,
    created_at: new Date("2025-01-10T06:00:00Z")
  }
]);


// ─────────────────────────────────────────────────────────────
// OP2: find() — Retrieve all Electronics products with price > 20000
// ─────────────────────────────────────────────────────────────
db.products.find(
  {
    category: "Electronics",
    price: { $gt: 20000 }
  },
  {
    name: 1,
    brand: 1,
    price: 1,
    category: 1,
    in_stock: 1
  }
);


// ─────────────────────────────────────────────────────────────
// OP3: find() — Retrieve all Groceries expiring before 2025-01-01
// Queries the nested expiry.best_before field
// ─────────────────────────────────────────────────────────────
db.products.find(
  {
    category: "Grocery",
    "expiry.best_before": { $lt: "2025-01-01" }
  },
  {
    name: 1,
    brand: 1,
    "expiry.best_before": 1,
    price: 1
  }
);


// ─────────────────────────────────────────────────────────────
// OP4: updateOne() — Add a "discount_percent" field to a specific product
// Adds 10% discount to the Sony Headphones (prod_elec_001)
// ─────────────────────────────────────────────────────────────
db.products.updateOne(
  { _id: "prod_elec_001" },
  {
    $set: {
      discount_percent: 10,
      discounted_price: 26991,
      discount_valid_until: new Date("2025-12-31T23:59:59Z")
    }
  }
);


// ─────────────────────────────────────────────────────────────
// OP5: createIndex() — Create an index on the category field
//
// WHY: The most common query pattern in a product catalog is filtering
// by category (e.g., "show all Electronics"). Without an index, MongoDB
// performs a full collection scan (O(n)) on every such query. A single-field
// index on `category` reduces this to O(log n) using a B-tree structure,
// significantly improving performance as the catalog grows to millions of
// documents. Category is also a low-cardinality field with high query frequency,
// making it an ideal candidate for indexing.
// ─────────────────────────────────────────────────────────────
db.products.createIndex(
  { category: 1 },
  { name: "idx_category", background: true }
);

// Optional: Compound index for category + price (common filter combination)
db.products.createIndex(
  { category: 1, price: -1 },
  { name: "idx_category_price_desc", background: true }
);
