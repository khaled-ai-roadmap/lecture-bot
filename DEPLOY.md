# Deploying the lecture bot

The bot is a long-lived Python process (Telegram bot, ffmpeg, Groq API calls). It
does not run on GitHub Actions: Actions is for bounded tests and builds, and
running a 24/7 service on it is against GitHub's terms and risks the account that
also hosts the learning-platform site.

## Target: Render, free web service, Docker

Chosen because it is the only free option found that needs no payment method, can
build this repo's Dockerfile, and can hold a job that runs for minutes. Free plan
limits that shape the design:

- A free web service **spins down after 15 minutes without inbound traffic**, and
  its filesystem is wiped on spin-down. That is why the bot runs in **webhook
  mode**: every Telegram message is an inbound request that wakes the service, so
  idling costs nothing and loses nothing.
- **750 free instance hours per calendar month** per workspace. One service that
  sleeps when idle stays well under it. Exceeding it without a payment method
  suspends free services for the rest of the month.
- Cold start after a spin-down is tens of seconds, so the first message after a
  quiet spell is answered late; the bot replies as soon as it is awake.
- Small instance (about 0.1 CPU / 512 MB). Fine here: whisper runs at Groq, and
  ffmpeg only ever sees one 8-10 minute chunk at a time.

## Environment variables (Render dashboard)

| Variable | Value |
| --- | --- |
| `TELEGRAM_BOT_TOKEN` | the BotFather token (secret) |
| `GROQ_API_KEY` | the Groq key (secret) |
| `PUBLIC_URL` | `https://<service-name>.onrender.com`, no trailing slash |
| `WEBHOOK_SECRET` | any long random string (secret); Telegram sends it back on every call |
| `DAILY_LECTURE_LIMIT` | `3`; lectures one chat may submit per day. The bot is public, so this is what protects the free Groq quota. `0` disables it |
| `ALLOWED_CHAT_IDS` | leave empty for a public bot; a comma-separated list makes it private again |
| `PORT` | `10000` (Render's default, also set in the Dockerfile) |
| `DATA_DIR` | `/tmp/lecture-bot` |
| `ASR_CHAIN` | `groq` |
| `LLM_CHAIN` | `groq,pollinations` |
| `ASR_MODEL` | `whisper-large-v3` |
| `LLM_MODEL` | `openai/gpt-oss-120b` |

## Steps

1. Render dashboard, New, Web Service, connect the `khaled-ai-roadmap/lecture-bot`
   repo, Language: Docker, Instance type: Free.
2. Add the variables above, then create the service. The build runs the Dockerfile,
   which unpacks the code archive and installs `requests` and ffmpeg.
3. Read the log. Success looks like:
   `connected as @Faragaly_bot (id ...)`, `ready: asr=['groq'] llm=['groq', 'pollinations']`,
   `webhook set to https://.../tg`, `webhook server on :10000`.
4. The bot is public: anyone who finds it can send a lecture, and each chat gets
   `DAILY_LECTURE_LIMIT` lectures a day. The counter lives in memory and resets at
   midnight; a spin-down clears it early, which is acceptable because it only
   ever gives someone a fresh allowance.
5. Send a voice note and confirm the buttons, then the "all three" button.

## Fallbacks

- **Northflank Sandbox**: free, always on, no sleeping, 2 services, up to $20/mo of
  resources, and the same Dockerfile works. It requires a payment method on file,
  so it is only an option if the owner is willing to add one.
- **Oracle Cloud Always Free**: a real 24/7 VM (4 ARM cores / 24 GB), the most
  robust option, but card verification is required.
- **Long polling instead of webhooks**: leave `PUBLIC_URL` empty and the bot polls.
  That only works on a host that never sleeps.
