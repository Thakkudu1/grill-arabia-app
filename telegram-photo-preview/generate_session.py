from telethon import TelegramClient
from telethon.sessions import StringSession
import asyncio
import getpass

async def main():
    api_id = int(input("Telegram API ID: ").strip())
    api_hash = input("Telegram API HASH: ").strip()
    client = TelegramClient(StringSession(), api_id, api_hash)
    await client.start()
    print("\nSESSION STRING (keep private; add directly as GitHub secret TELEGRAM_SESSION):\n")
    print(client.session.save())
    print("\nDo not paste this value into chat, issues, commits, or screenshots.")
    await client.disconnect()

if __name__ == "__main__":
    asyncio.run(main())
