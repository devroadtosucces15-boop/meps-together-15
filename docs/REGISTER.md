# Register your console (done by you, in the app)

This is the one step that cannot be automated, because it uses **your** PSN
account and a one-time code from **your** console. Do it inside chiaki-ng; do
not paste codes, tokens or account IDs into chats, issues or this repo.

1. Start the app: "chiaki-ng" in your app menu / Start menu.
2. Make sure the PS5 is on and has Remote Play enabled ([PS5_SETUP.md](PS5_SETUP.md)).
3. In chiaki-ng, choose the option to add or register your console. It should
   appear automatically if discovery works (the discovery tool (`linux/bin/discover.py` or `windows\bin\discover.ps1`) shows what is
   visible). If not, add it manually with its IP address.
4. **PSN login**: chiaki-ng walks you through signing in to PlayStation in its
   own window and stores the resulting account details locally in its config.
5. **Link code**: on the PS5 open Settings > System > Remote Play > *Link Device*.
   It shows an 8-digit code valid for a few minutes. Type it into the app.
6. Save. The console now appears in the main list; click it to start streaming.

Afterwards, the doctor script should report "a console is registered".

The result lives only in chiaki-ng's own settings (Linux:
`~/.var/app/io.github.streetpea.Chiaki4deck/config/Chiaki/Chiaki.conf`, mode 600;
Windows: normally the registry key `HKCU\Software\Chiaki`). Back it up privately if you like; never commit it.
