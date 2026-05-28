/**
 * prisma/fixProductCategories.js
 *
 * Reassigns storeInventory and supplierProduct rows to their correct categories
 * based on the productCategoryMapping below.
 *
 * The mapping values are slug paths (e.g. "groceries/food-staples/grains").
 * Since ProductCategory has no slug field, the top-level path segment is resolved
 * to the canonical flat category name via SLUG_TO_CATEGORY_NAME.
 *
 * Run with:
 *   node prisma/fixProductCategories.js
 */

import "dotenv/config";
import { PrismaClient } from "@prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma  = new PrismaClient({ adapter });

// ── Product name → category slug path ─────────────────────────────────────────
const productCategoryMapping = {
  "Kemet Super Sembe (2kg)":            "groceries/food-staples/flour-meal",
  "Mbegu za Mboga (Vegetable Seeds)":   "agriculture/farm-inputs",
  "Mpunga (Paddy Rice) 1kg":            "groceries/food-staples/grains",
  "Natural Honey 500ml":                "groceries/food-staples/natural-products",
  "Sorghum (Mtama) 1kg":               "groceries/food-staples/grains",
  "Barley (Shairi) 1kg":               "groceries/food-staples/grains",
  "Wheat (Ngano) 1kg":                 "groceries/food-staples/grains",
  "Maize (Mahindi) 1kg":               "groceries/food-staples/grains",
  "Rice (Mchele) 1kg":                 "groceries/food-staples/grains",
  "Beans (Maharage) 1kg":              "groceries/food-staples/grains",
  "Kemet Animal Feed (50kg)":           "agriculture/livestock-supplies",
  "Kemet Poultry (Whole Chicken)":      "groceries/fresh-food",
  "Kemet Fresh Beef (1kg)":             "groceries/fresh-food",
  "Kemet Sembe (Maize Meal) 2kg":       "groceries/food-staples/flour-meal",
  "Kemet Unga (Maize Flour) 2kg":       "groceries/food-staples/flour-meal",
  "Kemet Supacola":                     "groceries/beverages",
  "Afya Mineral Water 12L":             "groceries/beverages",
  "Afya Mineral Water 1.5L":            "groceries/beverages",
  "Kemet Afya Juice (Orange)":          "groceries/beverages",
  "Kemet Afya Juice (Mixed Flavour)":   "groceries/beverages",
  "Kemet Gold Bracelet":                "fashion/jewelry",
  "Oral Rehydration Salts":             "health-beauty/medical-supplies",
};

// ── Slug prefix → flat category name (matches seeded category names exactly) ──
const SLUG_TO_CATEGORY_NAME = {
  "groceries":          "Groceries",
  "agriculture":        "Agriculture",
  "health-beauty":      "Health & Beauty",
  "fashion":            "Fashion",
  "electronics":        "Electronics",
  "home-living":        "Home & Living",
  "baby-kids":          "Baby & Kids",
  "sports-outdoors":    "Sports & Outdoors",
  "automotive":         "Automotive",
  "tools-industrial":   "Tools & Industrial",
  "books-stationery":   "Books & Stationery",
  "wholesale-bulk":     "Wholesale & Bulk",
  "local-products":     "Local Products",
  "services":           "Services",
};

// ── Resolve slug path → categoryId ────────────────────────────────────────────
// Cache category lookups to avoid repeated DB queries for the same name
const categoryCache = new Map();

async function resolveCategoryId(slugPath) {
  const topSegment    = slugPath.split("/")[0];
  const categoryName  = SLUG_TO_CATEGORY_NAME[topSegment];

  if (!categoryName) return null;

  if (categoryCache.has(categoryName)) return categoryCache.get(categoryName);

  const cat = await prisma.productCategory.findFirst({ where: { name: categoryName } });
  const id  = cat?.categoryId ?? null;
  categoryCache.set(categoryName, id);
  return id;
}

// ── Fix one table ──────────────────────────────────────────────────────────────
async function fixTable(model, label, idField) {
  const rows = await model.findMany({ select: { [idField]: true, productName: true, categoryId: true } });

  let updated  = 0;
  let skipped  = 0;
  let warnings = 0;

  for (const row of rows) {
    const name      = row.productName ?? "";
    const slugPath  = productCategoryMapping[name];

    if (!slugPath) {
      console.warn(`  [WARN] ${label} "${name}" — not in mapping, skipping`);
      warnings++;
      continue;
    }

    const categoryId = await resolveCategoryId(slugPath);

    if (!categoryId) {
      console.warn(`  [WARN] ${label} "${name}" — category for path "${slugPath}" not found in DB`);
      warnings++;
      continue;
    }

    if (row.categoryId === categoryId) {
      skipped++;
      continue; // already correct, no write needed
    }

    await model.update({
      where: { [idField]: row[idField] },
      data:  { categoryId },
    });

    const topSegment   = slugPath.split("/")[0];
    const categoryName = SLUG_TO_CATEGORY_NAME[topSegment];
    console.log(`  [OK]   ${label} "${name}" → ${categoryName} (${slugPath})`);
    updated++;
  }

  return { updated, skipped, warnings };
}

// ── Main ───────────────────────────────────────────────────────────────────────
async function main() {
  console.log("── Fixing product category assignments ──────────────────────────\n");

  console.log("StoreInventory:");
  const inv = await fixTable(prisma.storeInventory, "inventory", "inventoryId");

  console.log("\nSupplierProduct:");
  const sup = await fixTable(prisma.supplierProduct, "supplier-product", "supplierProductId");

  const totalUpdated  = inv.updated  + sup.updated;
  const totalSkipped  = inv.skipped  + sup.skipped;
  const totalWarnings = inv.warnings + sup.warnings;

  console.log(`
── Summary ──────────────────────────────────────────────────────
  Updated  : ${totalUpdated}
  Already correct (skipped) : ${totalSkipped}
  Warnings : ${totalWarnings}
─────────────────────────────────────────────────────────────────`);
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(() => prisma.$disconnect());
