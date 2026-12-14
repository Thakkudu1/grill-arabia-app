# Grill Arabia Online Store

Separate customer store and admin dashboard, added as a new folder in the existing GitHub Pages repository. Existing restaurant, menu, QR, and customer-order files are not edited.

- Storefront: `/grill-online-store/`
- Admin: `/grill-online-store/admin.html`
- Supabase project: `Grill Arabia Online Store` (India region)
- Features: live product catalogue, product image upload, admin login, stock field, delivery checkout, order tracking/status.
- Online payment is intentionally not included.

## One-time owner account activation
1. In Supabase Dashboard → Authentication → Users, create the owner's email/password account.
2. Copy that user's UUID.
3. In SQL Editor, run this (replace the UUID):
   ```sql
   insert into public.grill_store_admins (user_id)
   values ('PASTE_OWNER_AUTH_USER_UUID_HERE');
   ```
4. Sign in at `/grill-online-store/admin.html` with that account. Only UUIDs in `grill_store_admins` can access the dashboard.

The public storefront can read only active products and submit delivery orders. Admin product/order access is protected by Row Level Security. The browser uses only the publishable key; never put a service-role or secret key in GitHub.

## Notes
- Add actual products and prices from the Admin dashboard after owner access is activated.
- Customer checkout asks for name, phone and delivery address. Payment is not collected online.
- GitHub Pages publishes the new folder automatically after the repository commit.
