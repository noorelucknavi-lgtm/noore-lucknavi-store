# Noore Lucknavi — Chikankari storefront

A responsive premium storefront and private inventory dashboard for Noore Lucknavi. Designed for GitHub Pages + Supabase free-tier setup.

## Included

- `index.html` — storefront, product filters, product cards, WhatsApp enquiries
- `admin.html` — password-protected inventory dashboard; add/edit products and upload photos from phone or computer
- `styles.css`, `admin.css` — responsive emerald, champagne-gold and heritage-inspired design
- `config.js` — public Supabase URL/key and WhatsApp number settings
- `supabase-setup.sql` — database, row-level security and product image storage policies

## Inventory workflow

Open `https://YOUR-GITHUB-PAGES-URL/admin.html`, sign in, tap **Add product**, enter name/price/category/stock/sizes, choose a photo, and save. Products are saved to Supabase and appear on the public website automatically. Set stock to `0` to hide it from the public collection. Use **Hide** to remove a product from the website without deleting it.

## Free setup — Supabase

1. Create a project at https://supabase.com/ (free plan is sufficient for a small starter store; check current free-plan limits).
2. In **Authentication → Users**, add your own owner user with email/password. Do not enable public sign-ups.
3. Open **SQL Editor → New query**. In `supabase-setup.sql`, replace both occurrences of `OWNER_EMAIL_HERE` with your exact admin email. Run the entire script.
4. Go to **Project Settings → API**. Copy the Project URL and the `anon` / publishable public key.
5. Open `config.js` and set:
   - `supabaseUrl`: your Project URL
   - `supabaseAnonKey`: your anon/publishable key (safe for browser use with RLS enabled)
   - `whatsappNumber`: your WhatsApp number with country code, digits only (India example format: `91XXXXXXXXXX`)
6. Save `config.js`. Never put a Supabase `service_role` or secret key in this website.

## Publish with GitHub Pages

1. Open your GitHub repository `noore-lucknavi-store` (or create a new public repository with that name).
2. Upload all files from this folder to the repository root. Make sure `index.html` is at the root, not inside an extra nested folder.
3. In GitHub, open **Settings → Pages**.
4. Under build/deployment, choose **Deploy from a branch**, select `main` and `/ (root)`, then Save.
5. Wait for GitHub Pages to publish. Your public store URL will look like `https://YOUR-USERNAME.github.io/noore-lucknavi-store/`.
6. Admin URL: add `admin.html` to the end of the store URL.

## Important checks before launch

- Add your real product photos, descriptions, prices, available sizes and stock.
- Verify your WhatsApp number and test an enquiry from another phone.
- Test admin login and add/edit/hide product from mobile.
- Keep the owner email policy in the SQL aligned with your admin account. The public anon key is intended for the browser; database and storage RLS policies are what protect the inventory.
- This starter uses WhatsApp enquiry/order handoff. It does not take online payments, calculate shipping, or automatically reserve/decrement stock when a customer messages you. Confirm availability, delivery charges and payment with the customer.
- GitHub Pages and Supabase free plans have usage/feature limits and can change. Custom domain, if desired, is separate.
