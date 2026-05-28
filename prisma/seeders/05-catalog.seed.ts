import type { PrismaClient } from '@prisma/client'
import { logStep, resetSerialSequence } from '../utils/seed-helpers'

type CategorySpec = { id: number; name: string; parentId: number | null }

// ── Parent categories (id 1–16) ───────────────────────────────────────────────
// ── Subcategories     (id 17+)  ───────────────────────────────────────────────
const CATEGORY_SPECS: CategorySpec[] = [

  // Parent categories
  { id:  1, name: 'Electronics',                parentId: null },
  { id:  2, name: 'Computers & Accessories',    parentId: null },
  { id:  3, name: 'Automotive',                 parentId: null },
  { id:  4, name: 'Groceries',                  parentId: null },
  { id:  5, name: 'Food & Fresh Produce',       parentId: null },
  { id:  6, name: 'Beverages',                  parentId: null },
  { id:  7, name: 'Home & Household Items',     parentId: null },
  { id:  8, name: 'Detergents & Cleaning Supplies', parentId: null },
  { id:  9, name: 'Packaging',                  parentId: null },
  { id: 10, name: 'Health & Pharmacy',          parentId: null },
  { id: 11, name: 'Personal Care & Beauty',     parentId: null },
  { id: 12, name: 'Baby Care',                  parentId: null },
  { id: 13, name: 'Office & Stationery',        parentId: null },
  { id: 14, name: 'Industrial & Hardware',      parentId: null },
  { id: 15, name: 'Agriculture & Animal Feed',  parentId: null },
  { id: 16, name: 'General Merchandise',        parentId: null },

  // Electronics subcategories
  { id: 17, name: 'Mobile Phones',              parentId:  1 },
  { id: 18, name: 'Batteries',                  parentId:  1 },

  // Groceries subcategories
  { id: 19, name: 'Pasta & Baking',             parentId:  4 },
  { id: 20, name: 'Snacks & Confectionery',     parentId:  4 },
  { id: 21, name: 'Spices',                     parentId:  4 },
  { id: 22, name: 'Dairy',                      parentId:  4 },
  { id: 23, name: 'Flour, Grains & Feed',       parentId:  4 },
  { id: 24, name: 'Edible Oils',                parentId:  4 },

  // Food & Fresh Produce subcategories
  { id: 25, name: 'Fruits & Vegetables',        parentId:  5 },
  { id: 26, name: 'Meat',                       parentId:  5 },

  // Beverages subcategories
  { id: 27, name: 'Water',                      parentId:  6 },
  { id: 28, name: 'Soft Drinks',                parentId:  6 },

  // Home & Household Items subcategories
  { id: 29, name: 'General Household Products', parentId:  7 },

  // Detergents & Cleaning Supplies subcategories
  { id: 30, name: 'Laundry Detergents',         parentId:  8 },
  { id: 31, name: 'Cleaning Products',          parentId:  8 },

  // Health & Pharmacy subcategories
  { id: 32, name: 'Health & OTC',               parentId: 10 },

  // Personal Care & Beauty subcategories
  { id: 33, name: 'Soap & Personal Care',       parentId: 11 },
  { id: 34, name: 'Body Care',                  parentId: 11 },

  // Office & Stationery subcategories
  { id: 35, name: 'Stationery',                 parentId: 13 },

  // Agriculture & Animal Feed subcategories
  { id: 36, name: 'Animal Feed',                parentId: 15 },

  // Detergents subcategories (user business categories)
  { id: 37, name: 'Detergent',                  parentId:  8 },
  { id: 38, name: 'Soap Bar',                   parentId: 11 },
  { id: 39, name: 'Edible Oil',                 parentId:  4 },
  { id: 40, name: 'Cooking Fat',                parentId:  4 },
  { id: 41, name: 'Margarine',                  parentId:  4 },
  { id: 42, name: 'Wheat Flour',                parentId:  4 },
  { id: 43, name: 'Sundries',                   parentId: 16 },
  { id: 44, name: 'Others Commodity',           parentId: 16 },
]

export async function seedCatalog(prisma: PrismaClient) {
  logStep('05 catalog')

  const unitSeeds = [
    { unit: 'Ctn', unitType: 'standard', unitCount: 1 },
    { unit: 'Kg', unitType: 'standard', unitCount: 1 },
    { unit: 'Pcs', unitType: 'standard', unitCount: 1 },
    { unit: 'Ltr', unitType: 'standard', unitCount: 1 },
    { unit: 'Pack', unitType: 'standard', unitCount: 1 },
    { unit: 'Unit', unitType: 'standard', unitCount: 1 },
  ]

  for (const u of unitSeeds) {
    const existing = await prisma.unitGroup.findFirst({ where: { unit: u.unit } })
    if (!existing) {
      await prisma.unitGroup.create({ data: { unit: u.unit, unitType: u.unitType, unitCount: u.unitCount } })
    } else {
      await prisma.unitGroup.update({
        where: { unitId: existing.unitId },
        data: {
          unit: existing.unit || u.unit,
          unitType: existing.unitType || u.unitType,
          unitCount: existing.unitCount ?? u.unitCount,
        },
      })
    }
  }

  const parents = CATEGORY_SPECS.filter(c => c.parentId === null)
  const children = CATEGORY_SPECS.filter(c => c.parentId !== null)

  await prisma.$transaction(async (tx) => {
    for (const cat of parents) {
      await tx.productCategory.upsert({
        where: { categoryId: cat.id },
        update: { name: cat.name, parentCategoryId: null, description: `${cat.name} category` },
        create: { categoryId: cat.id, name: cat.name, parentCategoryId: null, description: `${cat.name} category` },
      })
    }
    for (const cat of children) {
      await tx.productCategory.upsert({
        where: { categoryId: cat.id },
        update: { name: cat.name, parentCategoryId: cat.parentId, description: `${cat.name} category` },
        create: { categoryId: cat.id, name: cat.name, parentCategoryId: cat.parentId, description: `${cat.name} category` },
      })
    }
  })

  await resetSerialSequence(prisma, 'productCategory', 'categoryId')
}
