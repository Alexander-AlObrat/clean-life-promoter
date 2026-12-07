-- 005_seed.sql: Master Data Seeding (Clean Life Products & Supermarkets)

-- 1. Clean Life Products
insert into products (id, name, sku, price, active) values
  ('a1111111-1111-1111-1111-111111111111', 'Clean Life Multi-Surface Botanical Spray 750ml', 'CL-SPR-750', 12.99, true),
  ('a2222222-2222-2222-2222-222222222222', 'Clean Life Ultra Probiotic Floor Wash 1000ml', 'CL-FLR-1000', 18.50, true),
  ('a3333333-3333-3333-3333-333333333333', 'Clean Life Eco Laundry Enzyme Pods (40 pcs)', 'CL-LND-40P', 24.50, true),
  ('a4444444-4444-4444-4444-444444444444', 'Clean Life Botanical Sanitizing Foam 250ml', 'CL-SAN-250', 6.99, true),
  ('a5555555-5555-5555-5555-555555555555', 'Clean Life Dishwashing Organic Gel 500ml', 'CL-DSH-500', 9.50, true),
  ('a6666666-6666-6666-6666-666666666666', 'Clean Life Glass & Window Crystal Shine 500ml', 'CL-GLS-500', 8.99, true),
  ('a7777777-7777-7777-7777-777777777777', 'Clean Life Degreaser Kitchen Power 750ml', 'CL-DEG-750', 14.50, true),
  ('a8888888-8888-8888-8888-888888888888', 'Clean Life Fabric Softener Lavender 1500ml', 'CL-SFT-1500', 16.00, true),
  ('a9999999-9999-9999-9999-999999999999', 'Clean Life Bathroom Descaler 750ml', 'CL-BTH-750', 11.50, true),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Clean Life Eco Trash Bags (30 pcs Heavy Duty)', 'CL-BAG-30P', 7.50, true)
on conflict (id) do update set name = excluded.name, price = excluded.price;

-- 2. Supermarkets
insert into supermarkets (id, name, chain, lat, lng, radius_m, active) values
  ('b1111111-1111-1111-1111-111111111111', 'Carrefour Hypermarket - Mall of the Emirates', 'Carrefour', 25.1181, 55.2006, 200, true),
  ('b2222222-2222-2222-2222-222222222222', 'Lulu Hypermarket - Al Barsha', 'Lulu', 25.1114, 55.2045, 150, true)
on conflict (id) do update set name = excluded.name, radius_m = excluded.radius_m;

-- Note on user accounts:
-- To seed auth.users in Supabase, create users via Supabase Dashboard / Admin API,
-- then assign profiles with matching UUIDs:
-- Promoter (role: 'promoter'), Supervisor (role: 'supervisor'),
-- Accountant (role: 'accountant'), Admin (role: 'admin').
