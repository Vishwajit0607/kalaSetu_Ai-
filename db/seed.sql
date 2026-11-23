-- Deterministic, rerunnable classroom sample records.
-- Password fields are intentionally non-login demo placeholders; never use them
-- as real credentials. The application stores bcrypt hashes for real accounts.
INSERT INTO "User" ("id", "name", "email", "password", "phone", "craft", "location") VALUES
 ('demo-user-meera', 'Meera Sharma', 'meera.demo@example.test', 'DEMO_ONLY_NOT_A_LOGIN_HASH', '+91-9000000001', 'Weaving', 'Varanasi, Uttar Pradesh'),
 ('demo-user-arjun', 'Arjun Patil', 'arjun.demo@example.test', 'DEMO_ONLY_NOT_A_LOGIN_HASH', '+91-9000000002', 'Pottery', 'Pune, Maharashtra')
ON CONFLICT ("id") DO UPDATE SET
  "name" = EXCLUDED."name", "email" = EXCLUDED."email", "password" = EXCLUDED."password",
  "phone" = EXCLUDED."phone", "craft" = EXCLUDED."craft", "location" = EXCLUDED."location";

INSERT INTO "Product" (
  "id", "userId", "name", "category", "rawDescription", "aiDescription",
  "descriptionHindi", "descriptionMarathi", "materialCost", "labourCost",
  "suggestedPrice", "marketingCaption", "isPublished"
) VALUES
 ('demo-product-dupatta', 'demo-user-meera', 'Banarasi Silk Dupatta', 'Textile', 'Handwoven silk dupatta with zari border.', 'A handwoven Banarasi silk dupatta finished with a traditional zari border.', 'पारंपरिक ज़री किनारे वाला हाथ से बुना बनारसी रेशम दुपट्टा।', NULL, 1200, 500, 2400, 'A little Banaras heritage in every thread.', TRUE),
 ('demo-product-stole', 'demo-user-meera', 'Indigo Cotton Stole', 'Textile', 'Soft cotton stole dyed by hand in indigo.', NULL, NULL, NULL, 450, 250, NULL, NULL, FALSE),
 ('demo-product-kurti', 'demo-user-meera', 'Zari Embroidered Kurti', 'Textile', 'Cotton kurti with hand embroidery and zari accents.', NULL, NULL, NULL, 850, 600, 1900, NULL, TRUE),
 ('demo-product-vase', 'demo-user-arjun', 'Terracotta Table Vase', 'Pottery', 'Wheel-thrown terracotta vase with a natural finish.', 'A wheel-thrown terracotta vase with a warm, natural finish.', NULL, 'नैसर्गिक फिनिश असलेली चाकावर घडवलेली टेराकोटाची फुलदाणी.', 300, 400, 1100, 'Grounded in craft, made for your home.', TRUE)
ON CONFLICT ("id") DO UPDATE SET
  "userId" = EXCLUDED."userId", "name" = EXCLUDED."name", "category" = EXCLUDED."category",
  "rawDescription" = EXCLUDED."rawDescription", "aiDescription" = EXCLUDED."aiDescription",
  "descriptionHindi" = EXCLUDED."descriptionHindi", "descriptionMarathi" = EXCLUDED."descriptionMarathi",
  "materialCost" = EXCLUDED."materialCost", "labourCost" = EXCLUDED."labourCost",
  "suggestedPrice" = EXCLUDED."suggestedPrice", "marketingCaption" = EXCLUDED."marketingCaption",
  "isPublished" = EXCLUDED."isPublished", "updatedAt" = CURRENT_TIMESTAMP;
