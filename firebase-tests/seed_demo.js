// Creates (or resets) the public demo accounts used by the live web demo.
//
//   node firebase-tests/seed_demo.js
//
// Safe to run again at any time: it signs in to the existing demo accounts,
// restores the demo stall profile and menu, and leaves orders and reviews
// alone. Writes go through the normal security rules as the demo users, so
// the seeded data is guaranteed to pass the same validation as the app.
//
// The credentials must match AppConstants in lib/utils/constants.dart.

const API_KEY = "AIzaSyDOmj2GrVbuFryb0HfrYA8JGW1fint4IrY"; // web key from lib/firebase_options.dart
const DB_URL = "https://unimas-foodhub-default-rtdb.firebaseio.com";

const DEMO_PASSWORD = "FoodHubDemo2026";
const CUSTOMER_EMAIL = "demo.customer@example.com";
const SELLER_EMAIL = "demo.seller@example.com";

async function call(url, options) {
  const response = await fetch(url, {
    headers: { "Content-Type": "application/json" },
    ...options,
  });
  const body = await response.json().catch(() => null);
  if (!response.ok) {
    const message = body?.error?.message ?? body?.error ?? response.statusText;
    const error = new Error(`${options.method} ${url.split("?")[0]}: ${message}`);
    error.code = message;
    throw error;
  }
  return body;
}

async function signInOrCreate(email) {
  const auth = (action) =>
    call(
      `https://identitytoolkit.googleapis.com/v1/accounts:${action}?key=${API_KEY}`,
      {
        method: "POST",
        body: JSON.stringify({ email, password: DEMO_PASSWORD, returnSecureToken: true }),
      },
    );
  try {
    return await auth("signInWithPassword");
  } catch (error) {
    if (!["EMAIL_NOT_FOUND", "INVALID_LOGIN_CREDENTIALS"].includes(error.code)) {
      throw error;
    }
    try {
      const created = await auth("signUp");
      console.log(`Created account ${email}`);
      return created;
    } catch (signUpError) {
      if (signUpError.code === "EMAIL_EXISTS") {
        throw new Error(
          `${email} exists but the password is not the demo password. ` +
            "Reset it in the Firebase console (Authentication > Users).",
        );
      }
      throw signUpError;
    }
  }
}

function db(method, path, idToken, data) {
  return call(`${DB_URL}/${path}.json?auth=${idToken}`, {
    method,
    ...(data === undefined ? {} : { body: JSON.stringify(data) }),
  });
}

const fs = require("node:fs");
const path = require("node:path");

// Must match AppConstants.demoSellerUid in lib/utils/constants.dart.
const EXPECTED_SELLER_UID = "UH00P7kB3Xho6RcJrUzoH7jVOiC2";

// Generated photos for the demo stall, stored as base64 like the app does
// (ImageHelper). Missing files are skipped, leaving the item without a photo.
const IMAGE_DIR = path.join(__dirname, "demo-images");
function image(file) {
  const fullPath = path.join(IMAGE_DIR, file);
  return fs.existsSync(fullPath)
    ? fs.readFileSync(fullPath).toString("base64")
    : undefined;
}

const now = Date.now();

const menu = [
  ["nasi-lemak.jpg", "Nasi Lemak Ayam Goreng", "Coconut rice, sambal, egg, peanuts and crispy fried chicken.", 8.5, "Rice", true, 10, 750],
  ["nasi-goreng-kampung.jpg", "Nasi Goreng Kampung", "Village-style fried rice with anchovies and kangkung.", 7.0, "Rice", false, 12, 620],
  ["mee-goreng-mamak.jpg", "Mee Goreng Mamak", "Spicy stir-fried yellow noodles with tofu and egg.", 7.5, "Noodles", true, 10, 580],
  ["laksa-sarawak.jpg", "Laksa Sarawak", "Sarawak's famous laksa with prawns, chicken and omelette strips.", 9.0, "Noodles", true, 15, 520],
  ["roti-canai.jpg", "Roti Canai", "Flaky flatbread served with dhal curry.", 2.5, "Bread & Pastry", false, 5, 300],
  ["teh-tarik.jpg", "Teh Tarik", "Pulled milk tea, hot or iced.", 2.5, "Drinks", true, 3, 150],
  ["kuih-lapis.jpg", "Kuih Lapis", "Steamed layered rice-flour cake.", 1.5, "Desserts", false, 2, 120],
];

async function main() {
  const seller = await signInOrCreate(SELLER_EMAIL);
  const customer = await signInOrCreate(CUSTOMER_EMAIL);
  if (seller.localId !== EXPECTED_SELLER_UID) {
    console.warn(
      `WARNING: demo seller UID is ${seller.localId}. Update ` +
        "AppConstants.demoSellerUid and EXPECTED_SELLER_UID to match, or " +
        "the demo customer will not see the demo stall.",
    );
  }

  // Seller profile. PATCH keeps any reviews and the synced rating.
  const existingSeller =
    (await db("GET", `sellers/${seller.localId}`, seller.idToken)) ?? {};
  await db("PATCH", `sellers/${seller.localId}`, seller.idToken, {
    rating: existingSeller.rating ?? 0,
    createdAt: existingSeller.createdAt ?? now,
    stallName: "Demo Kopitiam",
    ownerName: "Demo Seller",
    email: SELLER_EMAIL,
    phone: "012-345 6789",
    description:
      "A demo stall for trying UNIMAS FoodHub. Place an order as the demo " +
      "customer, then manage it from the demo seller account.",
    isOpen: true,
    cuisineType: "Malay",
    location: "Demo stall, UNIMAS",
    operatingHours: null, // no schedule = open whenever isOpen is true
    role: "seller",
    imageUrl: image("stall.jpg") ?? null,
  });

  // Menu: replaced entirely so deleted or edited demo items come back.
  const items = {};
  menu.forEach(([imageFile, name, description, price, category, isPopular, prepTime, calories], i) => {
    items[`demo-item-${i + 1}`] = {
      stallName: "Demo Kopitiam",
      name,
      description,
      price,
      category,
      isAvailable: true,
      isPopular,
      prepTime,
      calories,
      createdAt: now,
      ...(image(imageFile) ? { imageUrl: image(imageFile) } : {}),
    };
  });
  await db("PUT", `menuItems/${seller.localId}`, seller.idToken, items);

  // Customer profile. PATCH keeps favourites.
  const existingCustomer =
    (await db("GET", `users/${customer.localId}`, customer.idToken)) ?? {};
  await db("PATCH", `users/${customer.localId}`, customer.idToken, {
    name: "Demo Customer",
    email: CUSTOMER_EMAIL,
    phone: "019-876 5432",
    role: "customer",
    createdAt: existingCustomer.createdAt ?? now,
  });

  console.log("Demo data is ready:");
  console.log(`  seller   ${SELLER_EMAIL}  (${seller.localId})`);
  console.log(`  customer ${CUSTOMER_EMAIL}  (${customer.localId})`);
  console.log(`  password ${DEMO_PASSWORD}`);
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
