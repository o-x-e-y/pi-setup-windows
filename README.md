# pi-setup-windows

**Model:** [unsloth/Muse-Glimmer-1.5-30B-GGUF, `UD-Q3_K_XL`](https://huggingface.co/unsloth/Muse-Glimmer-1.5-30B-GGUF?show_file_info=Muse-Glimmer-1.5-30B-UD-Q3_K_XL.gguf),
de quant die [Unsloths Glimmer-gids](https://unsloth.ai/docs/models/muse-glimmer) aanraadt
voor GPU's met 16 GB, zoals de RX 9070 XT.

Een lokale AI-assistent voor Windows 11: [pi](https://pi.dev) in een chatvenster,
met Muse Glimmer 1.5 30B die via llama.cpp op je eigen pc draait.

## Installeren

Je hebt ongeveer 20 GB vrij nodig op een SSD.

1. Klik op deze pagina op **Code → Download ZIP** en pak het bestand uit.
2. Dubbelklik op `install.cmd`. Als Windows waarschuwt, kies je **Uitvoeren**
   (**Run**). Beantwoord de vragen die het stelt met **Y**.
3. Er opent een venster met de modelserver, dat de eerste keer het model
   downloadt (ongeveer 16 GB). Wacht tot er staat dat hij luistert (*listening*).
4. Open **Pi** vanuit het Startmenu, kies een map en stel je vraag.

## Goed om te weten

- **Update Pi** in het Startmenu installeert de nieuwste versie van deze setup.
- De modelserver start als je inlogt en haalt het model na 10 minuten zonder
  gebruik uit het geheugen, dus het eerste antwoord na een pauze duurt langer.
- Het model vult bijna al het videogeheugen. Sluit het venster van de modelserver
  voordat je een game start; Pi start hem weer als je Pi opent. Is Pi ineens heel
  traag, sluit dan andere programma's die de videokaart gebruiken.
- De tekst is in het begin klein: stel de lettergrootte in onder **Settings** in
  Pi (15 werkt goed).
- Pi controleert wat het model wil doen voordat het gebeurt: wachtwoorden en
  sleutels lezen en vergelijkbare riskante dingen zijn geblokkeerd, en twijfelachtige
  acties beoordeelt het model eerst. Het is een vangrail, geen garantie, dus let op
  wat het doet.
- Verwijderde bestanden gaan naar de Prullenbak.
- Vraagt Windows om beheerdersrechten terwijl Pi bezig is, dan is dat Pi. Klik
  alleen op Ja als het past bij wat je vroeg. Start Pi niet als administrator.
- Opent Pi niet, dan staat het logboek in `%LOCALAPPDATA%\pi-web.log`. Draait het
  model slecht, dan staan de instellingen in `start-llama.ps1`.
