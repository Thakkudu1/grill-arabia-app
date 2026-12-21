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

- GitHub Actions is not an always-on server. Scheduled runs can be delayed; this workflow checks about every five minutes.
- A Telegram **user MTProto session** is required because a bot generally cannot read channel posts sent by another bot. A BotFather token alone is not enough.
- The preview is an additional channel message. It cannot force Telegram's own thumbnail cache or network to load faster, but it supplies a larger, clearer preview image. The original message remains untouched.
- Never put credentials in repository files, commits, issues, or chat messages. Add them only as GitHub Actions secrets.

## Create the Telegram API credentials

1. In your browser, open https://my.telegram.org and sign in with the Telegram account that can access the private ACloud channel.
2. Open **API development tools** and create an app if you do not already have API credentials.
3. Keep the numeric **API ID** and **API hash** private.

## Create the login session without Termux

Use GitHub Codespaces in your browser (if Codespaces is available for your GitHub account):

1. Open this repository on GitHub and choose **Code → Codespaces → Create codespace on main**.
2. In the Codespaces terminal, run:
   ```bash
   pip install -r telegram-photo-preview/requirements.txt
   python telegram-photo-preview/generate_session.py
   ```
3. Enter your API ID, API hash, phone number, Telegram login code, and two-step verification password if requested.
4. The terminal prints a **SESSION STRING**. Copy it directly into the GitHub secret named `TELEGRAM_SESSION`. Do not paste it here, into a file, or into a commit. Delete the Codespace when finished.

If Codespaces is not available, stop here and ask for another secure session-generation method; do not use an unknown third-party session generator.

## Add repository secrets

Open **Settings → Secrets and variables → Actions → New repository secret** and add:

- `TELEGRAM_API_ID` — numeric API ID from my.telegram.org
- `TELEGRAM_API_HASH` — API hash from my.telegram.org
- `TELEGRAM_SESSION` — the generated Telethon StringSession
- `TELEGRAM_CHANNEL` — private channel numeric ID, usually beginning with `-100`

The Telegram account used for the session must be able to view and post in the private channel.

## Enable

After all four secrets are saved, open **Actions → ACloud Smart Photo Preview → Run workflow** once. The first run only initializes the message cursor and skips old messages. Later scheduled runs create previews for newly uploaded images, including future uploads from the current Telephoto backup.

If the workflow fails, inspect the Actions run log. Never paste logs containing secrets into a public issue.
