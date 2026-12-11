# Grill Arabia Staff + Owner ordering

Two separate GitHub Pages apps:
- Staff: /staff-order/
- Owner: /owner-dashboard/

## Required Firebase setup
1. Create a Firebase project and enable **Authentication → Email/Password**.
2. Create one owner user and staff users in Authentication.
3. Create a Realtime Database.
4. Copy the Firebase web app config into `firebase-config.js` and set `ownerEmail`.
5. Replace OWNER_EMAIL in `database.rules.json` with the owner's exact sign-in email, then publish these rules in Realtime Database → Rules.
6. Commit the config file to GitHub.

Staff users can submit orders; only the configured owner email can read the orders. Keep the Firebase rules restrictive. Do not publish service-account credentials.
