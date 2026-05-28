import "dotenv/config";
import { PrismaClient } from "@prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";
import bcrypt from "bcrypt";
import { readFile } from "node:fs/promises";
import vm from "node:vm";
import { seedEcommercePricing } from "./seedEcommercePricing.js";

const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });

function parseCountriesFromSeeder(source) {
    const match = source.match(/const\s+countries\s*=\s*\[([\s\S]*?)\]\s*;/m);
    if (!match) throw new Error("Could not find `const countries = [...]` in seeder.");
    const arrayBody = match[1];
    const countries = vm.runInNewContext(`[${arrayBody}]`, {});
    if (!Array.isArray(countries)) throw new Error("Parsed countries is not an array.");
    return countries;
}

async function setSequence(table, column) {
    await prisma.$executeRawUnsafe(
        `SELECT setval(pg_get_serial_sequence('${table}', '${column}'), (SELECT COALESCE(MAX("${column}"), 1) FROM "${table}"))`
    );
}

// Returns the categoryId for a given category name, or null if not found
async function getCatId(name) {
    const cat = await prisma.productCategory.findFirst({ where: { name } });
    return cat?.categoryId ?? null;
}

async function main() {
    await prisma.status.createMany({
        data: [
            { statusId: 1, name: "active" },
            { statusId: 2, name: "inActive" },
        ],
        skipDuplicates: true,
    });
    await setSequence("status", "statusId");

    await prisma.gender.createMany({
        data: [
            { genderId: 1, description: "Male" },
            { genderId: 2, description: "Female" },
        ],
        skipDuplicates: true,
    });
    await setSequence("gender", "genderId");

    for (const description of [
        "Single",
        "Married",
        "Divorced",
        "Widowed",
        "Separated",
        "Domestic Partnership",
        "Civil Union",
    ]) {
        const exists = await prisma.maritalStatus.findFirst({ where: { description } });
        if (!exists) await prisma.maritalStatus.create({ data: { description } });
    }

    await prisma.transactionEndPoint.createMany({
        data: [{ description: "Store" }, { description: "Shop" }],
        skipDuplicates: true,
    });

    await prisma.transactionType.createMany({
        data: [
            { transactionTypeId: 1, name: "buy" },
            { transactionTypeId: 2, name: "sell" },
        ],
        skipDuplicates: true,
    });
    await setSequence("transaction_type", "transactionTypeId");

    const countrySeederPath = new URL("../seeders2/20240325120542-country_seeder.cjs", import.meta.url);
    const countrySeederSource = await readFile(countrySeederPath, "utf8");
    const countries = parseCountriesFromSeeder(countrySeederSource);

    await prisma.country.createMany({
        data: countries.map((c) => ({
            countryId: c.country_id,
            countryCode: c.country_code,
            countryValue: c.country_value,
            countryName: c.country_name,
        })),
        skipDuplicates: true,
    });
    await setSequence("countries", "country_id");

    await prisma.role.createMany({
        data: [
            { roleId: 1, description: "Admin" },
            { roleId: 2, description: "Employee" },
        ],
        skipDuplicates: true,
    });
    await setSequence("role", "roleId");

    const permissionsData = {
        "User Management": ["Create User", "Edit User", "Delete User"],
        "Product Management": ["Create Product", "Edit Product", "Delete Product"],
        Orders: ["View Orders", "Update Orders"],
    };

    for (const [groupName, actions] of Object.entries(permissionsData)) {
        let group = await prisma.permissionGroup.findFirst({ where: { name: groupName } });
        if (!group) {
            group = await prisma.permissionGroup.create({
                data: { name: groupName, description: `${groupName} permissions` },
            });
        }

        for (const action of actions) {
            const existing = await prisma.permission.findFirst({
                where: { name: action, permissionGroupId: group.permissionGroupId },
            });
            if (!existing) {
                await prisma.permission.create({
                    data: {
                        name: action,
                        description: action,
                        status: "active",
                        permissionGroupId: group.permissionGroupId,
                    },
                });
            }
        }
    }

    const allPermissions = await prisma.permission.findMany({ select: { permissionId: true } });
    await prisma.rolePermission.createMany({
        data: allPermissions.map((p) => ({ roleId: 1, permissionId: p.permissionId })),
        skipDuplicates: true,
    });

    const employees = [
        { fname: "Admin", lname: "One", emp_id: "EMP001", email: "admin1@example.com", password: "password", country_id: 218, genderId: 1, location: "Dar es Salaam", phone: "1234567890", statusId: 1, roleId: 1 },

        { fname: "Admin", lname: "Two", emp_id: "EMP002", email: "admin2@example.com", password: "password", country_id: 218, genderId: 1, location: "Arusha", phone: "0987654321", statusId: 1, roleId: 1 },

        { fname: "Admin", lname: "Three", emp_id: "EMP003", email: "admin3@example.com", password: "secret123", country_id: 218, genderId: 1, location: "Dodoma", phone: "1112223333", statusId: 1, roleId: 1 },

        { fname: "Admin", lname: "Four", emp_id: "EMP004", email: "admin4@example.com", password: "password", country_id: 218, genderId: 1, location: "Mwanza", phone: "4445556666", statusId: 1, roleId: 1 },

        { fname: "Admin", lname: "Five", emp_id: "EMP005", email: "admin5@example.com", password: "password", country_id: 218, genderId: 1, location: "Zanzibar", phone: "7778889999", statusId: 1, roleId: 1 }
    ]

    for (const e of employees) {
        const hashed = await bcrypt.hash(e.password, await bcrypt.genSalt());
        await prisma.employee.upsert({
            where: { email: e.email },
            update: {
                empId: e.emp_id,
                firstName: e.fname,
                lastName: e.lname,
                password: hashed,
                location: e.location,
                phone: e.phone,
                countryId: e.country_id,
                genderId: e.genderId,
                statusId: e.statusId,
                roleId: e.roleId,
            },
            create: {
                empId: e.emp_id,
                firstName: e.fname,
                lastName: e.lname,
                email: e.email,
                password: hashed,
                location: e.location,
                phone: e.phone,
                countryId: e.country_id,
                genderId: e.genderId,
                statusId: e.statusId,
                roleId: e.roleId,
            },
        });
    }

    const unitStrings = [
        "Box", "Kg", "Kg 50", "Kg 20", "Kg 25", "Carton", "Mifuko",
        "Ml 50", "G 200", "G 100", "G 50", "G 25", "Ml 100", "G 70", "G 450", "Kg 70",
    ];

    for (const u of unitStrings) {
        const exists = await prisma.unitGroup.findFirst({ where: { unit: u } });
        if (!exists) {
            const parts = u.split(" ");
            const unitType = parts.length >= 1 ? parts[0] : null;
            const unitCount = parts.length >= 2 && Number.isFinite(Number(parts[1])) ? Number(parts[1]) : null;
            await prisma.unitGroup.create({ data: { unit: u, unitType, unitCount, userID: 1 } });
        }
    }

    const categories = [
        { name: "Electronics",        description: "Phones, computers, TVs, and electronic accessories" },
        { name: "Fashion",            description: "Clothing, footwear, and accessories for all ages" },
        { name: "Home & Living",      description: "Furniture, kitchenware, and household essentials" },
        { name: "Groceries",          description: "Food, beverages, and everyday consumables" },
        { name: "Health & Beauty",    description: "Personal care, cosmetics, and wellness products" },
        { name: "Baby & Kids",        description: "Products for infants, toddlers, and children" },
        { name: "Sports & Outdoors",  description: "Sporting equipment, fitness gear, and outdoor supplies" },
        { name: "Automotive",         description: "Car parts, accessories, and vehicle care products" },
        { name: "Tools & Industrial", description: "Hand tools, power tools, and industrial equipment" },
        { name: "Books & Stationery", description: "Books, office supplies, and educational materials" },
        { name: "Agriculture",        description: "Seeds, fertilizers, farm tools, and agrochemicals" },
        { name: "Wholesale & Bulk",   description: "Bulk purchases and wholesale product listings" },
        { name: "Local Products",     description: "Locally made and region-specific products" },
        { name: "Services",           description: "Service offerings and professional services listings" },
    ];

    for (const c of categories) {
        const exists = await prisma.productCategory.findFirst({ where: { name: c.name } });
        if (!exists) await prisma.productCategory.create({ data: c });
    }

    // ── Deduplicate legacy categories → migrate linked records then delete ────────
    const legacyMigrations = {
        "Food":                 "Groceries",
        "Personal Care":        "Health & Beauty",
        "Beauty and Cosmetics": "Health & Beauty",
        "Household Essentials": "Home & Living",
    };
    for (const [oldName, newName] of Object.entries(legacyMigrations)) {
        const oldCat = await prisma.productCategory.findFirst({ where: { name: oldName } });
        if (!oldCat) continue;
        const newCat = await prisma.productCategory.findFirst({ where: { name: newName } });
        if (!newCat) continue;
        await prisma.storeInventory.updateMany({
            where: { categoryId: oldCat.categoryId },
            data:  { categoryId: newCat.categoryId },
        });
        await prisma.supplierProduct.updateMany({
            where: { categoryId: oldCat.categoryId },
            data:  { categoryId: newCat.categoryId },
        });
        await prisma.pricingModel.updateMany({
            where: { categoryId: oldCat.categoryId },
            data:  { categoryId: newCat.categoryId },
        });
        await prisma.productCategory.delete({ where: { categoryId: oldCat.categoryId } });
        console.log(`  Merged category "${oldName}" → "${newName}"`);
    }

    const suppliers = [
        { name: "Supplier 1", location: "Location 1", email: "supplier1@example.com", phone: "123-456-7890" },
        { name: "Supplier 2", location: "Location 2", email: "supplier2@example.com", phone: "987-654-3210" },
        { name: "Supplier 3", location: "Location 3", email: "supplier3@example.com", phone: "555-555-5555" },
        { name: "Supplier 4", location: "Location 4", email: "supplier4@example.com", phone: "777-777-7777" },
        { name: "Supplier 5", location: "Location 5", email: "supplier5@example.com", phone: "999-999-9999" },
    ];

    for (const s of suppliers) {
        const exists = await prisma.supplier.findFirst({ where: { email: s.email } });
        if (!exists) await prisma.supplier.create({ data: { ...s, userID: 1, statusId: 1 } });
    }

    const stores = [
        { name: "Store 1", location: "Location 1" },
        { name: "Store 2", location: "Location 2" },
        { name: "Store 3", location: "Location 3" },
        { name: "Store 4", location: "Location 4" },
        { name: "Store 5", location: "Location 5" },
    ];

    for (const s of stores) {
        const exists = await prisma.store.findFirst({ where: { name: s.name } });
        if (!exists) await prisma.store.create({ data: { ...s, userID: 1, endPointId: 1 } });
    }

    const shops = [
        { name: "Shop 1", shopDescription: "Description for Shop 1" },
        { name: "Shop 2", shopDescription: "Description for Shop 2" },
        { name: "Shop 3", shopDescription: "Description for Shop 3" },
        { name: "Shop 4", shopDescription: "Description for Shop 4" },
        { name: "Shop 5", shopDescription: "Description for Shop 5" },
    ];

    for (const s of shops) {
        const exists = await prisma.shop.findFirst({ where: { name: s.name } });
        if (!exists) await prisma.shop.create({ data: { ...s, userID: 1, statusId: 1, endPointId: 2 } });
    }

    // ── Supplier Products ────────────────────────────────────────────────────────
    const firstSupplier  = await prisma.supplier.findFirst({ orderBy: { supplierId: "asc" } });
    const secondSupplier = await prisma.supplier.findFirst({ orderBy: { supplierId: "asc" }, skip: 1 });
    const unit           = await prisma.unitGroup.findFirst({ orderBy: { unitId: "asc" } });
    const healthBeautyId = await getCatId("Health & Beauty");

    if (firstSupplier && unit) {
        const supplierProducts = [
            {
                productName: "Paracetamol 500mg",
                description: "Standard over-the-counter analgesic tablet",
                sku: "SUP-PARA-500",
                sellingPrice: 2500.00,
                buyingPrice: 1800.00,
                fulfillmentType: "stocked",
                supplierStock: 1000,
                isAvailableAtSupplier: true,
                minimumOrderQty: 10,
                leadTimeDays: 2,
                weight: 0.05,
                dimensions: "8x4x2 cm",
                supplierId: firstSupplier.supplierId,
                categoryId: healthBeautyId,
                unitId: unit.unitId,
                statusId: 1,
            },
            {
                productName: "Vitamin C 1000mg",
                description: "High-dose immune support supplement",
                sku: "SUP-VITC-1000",
                sellingPrice: 5500.00,
                buyingPrice: 3800.00,
                fulfillmentType: "stocked",
                supplierStock: 500,
                isAvailableAtSupplier: true,
                minimumOrderQty: 5,
                leadTimeDays: 3,
                weight: 0.12,
                dimensions: "10x6x4 cm",
                supplierId: firstSupplier.supplierId,
                categoryId: healthBeautyId,
                unitId: unit.unitId,
                statusId: 1,
            },
            {
                productName: "Antiseptic Hand Gel 500ml",
                description: "70% alcohol hand sanitizer gel",
                sku: "SUP-HGEL-500",
                sellingPrice: 3200.00,
                buyingPrice: 2100.00,
                fulfillmentType: "dropship",
                supplierStock: 200,
                isAvailableAtSupplier: true,
                minimumOrderQty: 1,
                leadTimeDays: 5,
                weight: 0.55,
                dimensions: "20x8x5 cm",
                supplierId: secondSupplier ? secondSupplier.supplierId : firstSupplier.supplierId,
                categoryId: healthBeautyId,
                unitId: unit.unitId,
                statusId: 1,
            },
            {
                productName: "Surgical Gloves (Box of 100)",
                description: "Latex-free disposable examination gloves — Medium",
                sku: "SUP-GLVS-M100",
                sellingPrice: 18000.00,
                buyingPrice: 13000.00,
                fulfillmentType: "stocked",
                supplierStock: 80,
                isAvailableAtSupplier: true,
                minimumOrderQty: 2,
                leadTimeDays: 4,
                weight: 0.80,
                dimensions: "25x15x10 cm",
                supplierId: secondSupplier ? secondSupplier.supplierId : firstSupplier.supplierId,
                categoryId: healthBeautyId,
                unitId: unit.unitId,
                statusId: 1,
            },
            {
                productName: "Ibuprofen 400mg",
                description: "Anti-inflammatory pain relief tablet",
                sku: "SUP-IBUP-400",
                sellingPrice: 3000.00,
                buyingPrice: 2000.00,
                fulfillmentType: "dropship",
                supplierStock: 0,
                isAvailableAtSupplier: false,
                minimumOrderQty: 20,
                leadTimeDays: 7,
                weight: 0.06,
                dimensions: "8x4x2 cm",
                supplierId: firstSupplier.supplierId,
                categoryId: healthBeautyId,
                unitId: unit.unitId,
                statusId: 1,
            },
        ];

        for (const sp of supplierProducts) {
            const exists = await prisma.supplierProduct.findFirst({ where: { sku: sp.sku } });
            if (!exists) await prisma.supplierProduct.create({ data: sp });
        }
    }

    // ── Batches ──────────────────────────────────────────────────────────────────
    const batchData = [
        { batchNumber: "BATCH-2025-001", description: "Q1 2025 import batch", productionDate: new Date("2025-01-10"), expiryDate: new Date("2027-01-10") },
        { batchNumber: "BATCH-2025-002", description: "Q2 2025 import batch", productionDate: new Date("2025-04-01"), expiryDate: new Date("2027-04-01") },
    ];
    for (const b of batchData) {
        const exists = await prisma.batch.findFirst({ where: { batchNumber: b.batchNumber } });
        if (!exists) await prisma.batch.create({ data: b });
    }

    // ── StoreInventory ────────────────────────────────────────────────────────────
    const store    = await prisma.store.findFirst({ orderBy: { storeId: "asc" } });
    const supplier = await prisma.supplier.findFirst({ orderBy: { supplierId: "asc" } });
    const unitGrp  = await prisma.unitGroup.findFirst({ orderBy: { unitId: "asc" } });
    const batch    = await prisma.batch.findFirst({ orderBy: { batchId: "asc" } });

    if (store && supplier && unitGrp) {
        const inventoryItems = [
            { productName: "Paracetamol 500mg",         sku: "INV-PARA-001", quantity: 250,  buyingPrice: 1800,  sellingPrice: 2800,  batchNumber: "BATCH-2025-001", categoryId: healthBeautyId },
            { productName: "Vitamin C 1000mg",           sku: "INV-VITC-001", quantity: 120,  buyingPrice: 3800,  sellingPrice: 6000,  batchNumber: "BATCH-2025-001", categoryId: healthBeautyId },
            { productName: "Antiseptic Hand Gel 500ml",  sku: "INV-HGEL-001", quantity: 45,   buyingPrice: 2100,  sellingPrice: 3500,  batchNumber: "BATCH-2025-002", categoryId: healthBeautyId },
            { productName: "Surgical Gloves (Box 100)",  sku: "INV-GLVS-001", quantity: 30,   buyingPrice: 13000, sellingPrice: 20000, batchNumber: "BATCH-2025-002", categoryId: healthBeautyId },
            { productName: "Ibuprofen 400mg",            sku: "INV-IBUP-001", quantity: 8,    buyingPrice: 2000,  sellingPrice: 3200,  batchNumber: "BATCH-2025-001", categoryId: healthBeautyId },
            { productName: "Oral Rehydration Salts",     sku: "INV-ORS-001",  quantity: 200,  buyingPrice: 800,   sellingPrice: 1400,  batchNumber: "BATCH-2025-002", categoryId: healthBeautyId },
            { productName: "Disposable Masks (Box 50)",  sku: "INV-MASK-001", quantity: 60,   buyingPrice: 5500,  sellingPrice: 9000,  batchNumber: "BATCH-2025-001", categoryId: healthBeautyId },
        ];

        for (const item of inventoryItems) {
            const exists = await prisma.storeInventory.findFirst({ where: { sku: item.sku } });
            if (!exists) {
                await prisma.storeInventory.create({
                    data: {
                        productName:  item.productName,
                        sku:          item.sku,
                        uniqueKey:    `${item.sku}-${store.storeId}`,
                        quantity:     item.quantity,
                        buyingPrice:  item.buyingPrice,
                        sellingPrice: item.sellingPrice,
                        batchNumber:  item.batchNumber,
                        storeId:      store.storeId,
                        categoryId:   item.categoryId,
                        supplierId:   supplier.supplierId,
                        unitId:       unitGrp.unitId,
                        batchId:      batch?.batchId ?? null,
                        statusId:     1,
                    },
                });
            }
        }
    }

    // ── Pricing Models ─────────────────────────────────────────────────────────
    const pricingModels = [
        {
            name:        "Global Markup 20%",
            strategy:    "markup_percent",
            value:       20,
            applyTo:     "all",
            isActive:    true,
            priority:    0,
            description: "Apply 20% markup on buying price for all products",
        },
        {
            name:        "Stocked Products Markup 25%",
            strategy:    "markup_percent",
            value:       25,
            applyTo:     "stocked",
            isActive:    true,
            priority:    10,
            description: "Higher margin on stocked items we carry in house",
        },
        {
            name:        "Dropship Products Markup 15%",
            strategy:    "markup_percent",
            value:       15,
            applyTo:     "dropship",
            isActive:    true,
            priority:    10,
            description: "Lower margin on dropship items fulfilled by supplier",
            deliveryCost:     500,
            deliveryCostType: "per_order",
        },
    ];

    for (const pm of pricingModels) {
        const exists = await prisma.pricingModel.findFirst({ where: { name: pm.name } });
        if (!exists) await prisma.pricingModel.create({ data: pm });
    }

    // ── Ecommerce Pricing Engine defaults ─────────────────────────────────────
    await seedEcommercePricing(prisma);

    // ── Customers ─────────────────────────────────────────────────────────────
    const customers = [
        { firstName: "Ahmed",   lastName: "Hassan",   email: "ahmed.hassan@example.com",   phone: "+20 100 123 4567", city: "Cairo" },
        { firstName: "Fatima",  lastName: "Al-Nour",  email: "fatima.alnour@example.com",  phone: "+20 101 234 5678", city: "Alexandria" },
        { firstName: "Karim",   lastName: "Mostafa",  email: "karim.mostafa@example.com",  phone: "+20 102 345 6789", city: "Giza" },
        { firstName: "Nour",    lastName: "Ibrahim",  email: "nour.ibrahim@example.com",   phone: "+20 103 456 7890", city: "Luxor" },
        { firstName: "Omar",    lastName: "Samir",    email: "omar.samir@example.com",     phone: "+20 104 567 8901", city: "Aswan" },
    ];
    for (const c of customers) {
        const exists = await prisma.customer.findFirst({ where: { email: c.email } });
        if (!exists) await prisma.customer.create({ data: c });
    }
}

main()
    .then(async () => {
        await prisma.$disconnect();
        console.log("Seed completed");
    })
    .catch(async (e) => {
        console.error(e);
        await prisma.$disconnect();
        process.exit(1);
    });