import asyncio
import json
import os
import tempfile
from pathlib import Path

from PIL import Image
from telethon import TelegramClient
from telethon.sessions import StringSession

ROOT = Path(__file__).resolve().parent
STATE_FILE = ROOT / "state.json"
MARKER = "ACLOUD_PREVIEW:"
PREVIEW_MAX = 1600
JPEG_QUALITY = 90

def load_state():
    if STATE_FILE.exists():
        try:
            return json.loads(STATE_FILE.read_text())
        except Exception:
            pass
    return {"last_seen_id": 0, "initialized": False}

def save_state(state):
    STATE_FILE.write_text(json.dumps(state, indent=2) + "\n")

def make_preview(source, destination):
    with Image.open(source) as image:
        image = image.convert("RGB")
        image.thumbnail((PREVIEW_MAX, PREVIEW_MAX), Image.Resampling.LANCZOS)
        image.save(destination, "JPEG", quality=JPEG_QUALITY, optimize=True, progressive=True)

async def main():
    api_id = int(os.environ["TELEGRAM_API_ID"])
    api_hash = os.environ["TELEGRAM_API_HASH"]
    session = os.environ["TELEGRAM_SESSION"]
    channel_value = os.environ["TELEGRAM_CHANNEL"]

    client = TelegramClient(StringSession(session), api_id, api_hash)
    await client.start()
    channel = await client.get_entity(int(channel_value) if channel_value.lstrip("-").isdigit() else channel_value)
    state = load_state()

    # First run sets a safe starting point. It does not re-process thousands of old backups.
    if not state.get("initialized"):
        latest = await client.get_messages(channel, limit=1)
        state["last_seen_id"] = latest[0].id if latest else 0
        state["initialized"] = True
        save_state(state)
        print(f"Initialized at message {state['last_seen_id']}; future photos will receive previews.")
        await client.disconnect()
        return

    last_seen = int(state.get("last_seen_id", 0))
    newest_seen = last_seen
    async for message in client.iter_messages(channel, min_id=last_seen, reverse=True):
        newest_seen = max(newest_seen, message.id)
        caption = message.message or ""
        if MARKER in caption:
            continue

        media = message.photo
        if not media and message.document:
            mime = getattr(message.document, "mime_type", "") or ""
            if not mime.startswith("image/"):
                continue
        elif not media:
            continue

        with tempfile.TemporaryDirectory() as tmp:
            original_path = await client.download_media(message, file=tmp)
            if not original_path:
                continue
            preview_path = str(Path(tmp) / "preview.jpg")
            try:
                make_preview(original_path, preview_path)
                await client.send_file(
                    channel,
                    preview_path,
                    force_document=False,
                    caption=f"{MARKER} Original backup message #{message.id}",
                    reply_to=message.id,
                )
                print(f"Preview sent for source message {message.id}")
            except Exception as exc:
                print(f"Could not create preview for message {message.id}: {exc}")

    state["last_seen_id"] = newest_seen
    save_state(state)
    await client.disconnect()

if __name__ == "__main__":
    asyncio.run(main())
