# Owner: get pinged when someone needs the link code

First-time registration needs the 8-digit code from the PS5 (Settings > System >
Remote Play > Link Device), generated while the new person's profile is signed in.
That has to be you. This lets them ping your phone instead of texting you.

How it works: they run `ask-owner-for-code` (or answer *y* when the installer offers).
It sends one push notification through [ntfy.sh](https://ntfy.sh) containing a fixed
message and the first name they typed. Nothing else leaves their PC.

## One-time setup (owner)

1. Install the **ntfy** app on your phone (iOS or Android).
2. Pick a long random topic name, e.g. run `openssl rand -hex 12` and prefix it with `ps5kit-`.
3. In the app, **subscribe** to that topic on the default server (ntfy.sh).
4. Copy `notify.conf.example` to `notify.conf`, set `NTFY_TOPIC=` to your topic.
5. Send `notify.conf` **privately** (message or email) to your brother. He saves it in the
   repo's top folder, next to `install.sh`.

`notify.conf` is in `.gitignore`: never commit it, and never paste the topic anywhere public.

## Good to know

- The topic name is the only "password". Anyone who knows it can read or send on it,
  so treat it like a private link. If it leaks, make a new topic and resend the file.
- Messages are rate-limited to one per 5 minutes on the sender's side.
- The code itself still travels by you telling him. The kit cannot read it from the
  PS5 or type it into chiaki-ng for him.
- Test it: on any machine with `notify.conf`, run
  `bash linux/bin/ask-owner-for-code.sh --dry-run` (shows the message, sends nothing),
  then run it without `--dry-run` and watch your phone.
