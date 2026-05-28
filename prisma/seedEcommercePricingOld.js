/**
 * SEEDER — Ecommerce Pricing Engine
 * ────────────────────────────────────
 * Seeds default RoundingRule, EcommercePricingRule, and EcommerceDeliveryRule
 * records. Safe to run multiple times (upsert on unique code).
 *
 * Run:
 *   node prisma/seedEcommercePricing.js
 * Or import seedEcommercePricing() from your main seed file.
 */

import defaultPrisma from "../prisma/client.js"

export async function seedEcommercePricing(prisma = defaultPrisma) {
    console.log("  Seeding ecommerce pricing engine defaults...")

    // ── 1. Default Rounding Rule ─────────────────────────────────────────────────
    const roundingRule = await prisma.roundingRule.upsert({
        where:  { code: "500_up" },
        create: {
            name:             "500-step upward rounding",
            code:             "500_up",
            description:      "Round raw selling price UP to nearest 500 TZS. E.g. 2134 → 2500, 2501 → 3000.",
            roundingType:     "banded",
            roundingDirection: "UP",
            stepSize:         500,
            isDefault:        true,
            isActive:         true,
        },
        update: {
            // Update config if it already exists but values have drifted
            stepSize:         500,
            roundingDirection: "UP",
            roundingType:     "banded",
            isDefault:        true,
            isActive:         true,
        },
    })
    console.log(`    ✓ RoundingRule: "${roundingRule.name}" (step=${roundingRule.stepSize}, direction=${roundingRule.roundingDirection})`)

    // ── 2. Default Ecommerce Pricing Rule ────────────────────────────────────────
    //
    // Formula: sellingPriceRaw = (buyingPrice × 1.02) / 0.989
    // = buying price × (1 + 2%) / (1 − 1.1%)
    // Profit survives after platform deducts its 1.1%.
    //
    const pricingRule = await prisma.ecommercePricingRule.upsert({
        where:  { code: "default" },
        create: {
            name:                     "Default Ecommerce Pricing",
            code:                     "default",
            description:
                "2% target profit after 1.1% platform fee. " +
                "Selling price is rounded UP to nearest 500 TZS before transport is added.",
            targetProfitType:         "percent_of_buying",
            targetProfitRate:         2.0,
            platformFeeType:          "percent_of_selling",
            platformFeeRate:          1.1,
            includePlatformFeeInPrice: true,
            roundingEnabled:          true,
            roundingRuleId:           roundingRule.id,
            currency:                 "TZS",
            isDefault:                true,
            isActive:                 true,
        },
        update: {
            targetProfitRate:         2.0,
            platformFeeRate:          1.1,
            roundingEnabled:          true,
            roundingRuleId:           roundingRule.id,
            isDefault:                true,
            isActive:                 true,
        },
    })
    console.log(
        `    ✓ EcommercePricingRule: "${pricingRule.name}" ` +
        `(profit=${pricingRule.targetProfitRate}%, fee=${pricingRule.platformFeeRate}%, rounding=ON)`
    )

    // ── 3. Dar es Salaam Delivery Rule (default) ──────────────────────────────────
    const darRule = await prisma.ecommerceDeliveryRule.upsert({
        where:  { code: "dar_default" },
        create: {
            name:                          "Dar es Salaam Standard Delivery",
            code:                          "dar_default",
            description:                   "1% of selling price for Dar es Salaam deliveries. Computed after rounding, separate from product price.",
            region:                        "dar_es_salaam",
            city:                          "Dar es Salaam",
            zone:                          null,
            appliesToCustomerType:         null,    // all customer types
            appliesToFulfillmentType:      null,    // stocked + dropship
            appliesToProductType:          null,    // all product types
            ruleType:                      "percentage",
            ratePercent:                   1.0,
            fixedAmount:                   null,
            minOrderValue:                 null,
            maxOrderValue:                 null,
            shippingIncludedInSellingPrice: false,
            priority:                      10,
            isDefault:                     true,
            isActive:                      true,
        },
        update: {
            ruleType:    "percentage",
            ratePercent: 1.0,
            isDefault:   true,
            isActive:    true,
        },
    })
    console.log(
        `    ✓ EcommerceDeliveryRule: "${darRule.name}" ` +
        `(${darRule.ruleType}, rate=${darRule.ratePercent}%, city=${darRule.city})`
    )

    // ── 4. Free Delivery Rule (threshold example — inactive by default) ───────────
    // Admins can activate this to offer free delivery above a certain order value.
    await prisma.ecommerceDeliveryRule.upsert({
        where:  { code: "free_delivery_100k" },
        create: {
            name:                          "Free Delivery over TZS 100,000",
            code:                          "free_delivery_100k",
            description:                   "Free delivery for orders over TZS 100,000. Activate to enable.",
            region:                        null,
            city:                          null,
            zone:                          null,
            ruleType:                      "free",
            ratePercent:                   0,
            fixedAmount:                   0,
            minOrderValue:                 100000,
            maxOrderValue:                 null,
            shippingIncludedInSellingPrice: false,
            priority:                      20,    // higher priority than dar_default when active
            isDefault:                     false,
            isActive:                      false, // disabled by default
        },
        update: {},  // don't overwrite if admin has customised it
    })
    console.log("    ✓ EcommerceDeliveryRule: 'free_delivery_100k' (inactive — activate in admin to enable)")

    console.log("  Ecommerce pricing engine seeded successfully.")
    return { roundingRule, pricingRule, darRule }
}

// ── Standalone runner ─────────────────────────────────────────────────────────

const isMain =
    process.argv[1] &&
    (process.argv[1].endsWith("seedEcommercePricing.js") ||
        process.argv[1].includes("seedEcommercePricing"))

if (isMain) {
    seedEcommercePricing()
        .then(() => {
            console.log("Done.")
            process.exit(0)
        })
        .catch(err => {
            console.error("Seed failed:", err)
            process.exit(1)
        })
        .finally(() => prisma.$disconnect())
}
