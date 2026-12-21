# ACloud Smart Photo Preview

This add-on is isolated in its own folder. It does not modify the Grill Arabia ordering pages or the existing Telephoto upload configuration.

## What it does

- Watches the selected private Telegram channel using a Telegram **user session**.
- For each newly arriving image, creates one high-quality JPEG preview (maximum 1600 × 1600, quality 90).
- Posts that preview as a normal Telegram photo, replying to the original backup message.
- Leaves the original backup message untouched.
- Skips its own preview posts and stores the last processed message ID in `state.json`.

The first run records the latest channel message as a starting point and does not re-process the thousands of existing backup photos. Photos uploaded after initialization (including the remaining Telephoto uploads) will be handled on later runs.

## Important limitations

- GitHub Actions scheduled workflows are not an always-on server. Scheduled runs can be delayed; the workflow is configured to check about every five minutes.
- This requires a Telegram **user MTProto session** because Telegram bots generally cannot read channel posts sent by another bot. A BotFather token alone is not sufficient for this watcher.
- The preview is an additional channel message. It cannot force Telegram's client-side thumbnail cache or network to load faster, but it provides a larger, clearer preview image. The original remains in its original message.
- Do not put credentials in this repository. Add them only as GitHub Actions repository secrets.

## Required GitHub Actions secrets

In the repository, open **Settings → Secrets and variables → Actions → New repository secret** and add:

- `TELEGRAM_API_ID` — numeric API ID from https://my.telegram.org
- `TELEGRAM_API_HASH` — API hash from https://my.telegram.org
- `TELEGRAM_SESSION` — Telethon StringSession for the Telegram account that can view and post in the private channel
- `TELEGRAM_CHANNEL` — private channel numeric ID, usually beginning with `-100`

Never share the session string or API hash in chat or commit them to GitHub.

## Enable

After all four secrets are saved, open **Actions → ACloud Smart Photo Preview → Run workflow** once. The first run only initializes the message cursor. Later scheduled runs create previews for newly uploaded images.

If the workflow fails, open the failed run and inspect its log. Never paste logs containing secrets into a public issue.
