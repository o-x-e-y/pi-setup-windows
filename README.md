# pi-setup-windows

Een lokale AI-assistent voor Windows 11: [pi](https://pi.dev) in een chatvenster,
met een model dat via llama.cpp op je eigen pc draait. Gemaakt voor GPU's met
16 GB, zoals de RX 9070 XT.

## Installeren

Je hebt ongeveer 55 GB vrij nodig op een SSD.

1. [Download de ZIP](https://github.com/o-x-e-y/pi-setup-windows/archive/refs/heads/main.zip)
   en pak hem uit.
2. Dubbelklik op `install.cmd`. Waarschuwt Windows, kies dan **Uitvoeren**
   (**Run**). Beantwoord vragen met **Y**.
3. Er opent een venster dat de modellen downloadt (ongeveer 48 GB). Wacht tot er
   staat dat de server luistert (*listening*).
4. Open **Pi** vanuit het Startmenu, kies een map en stel je vraag.

**Had je deze setup al?** Open **Update Pi** in het Startmenu en ga verder bij
stap 3. Modellen die je al hebt, worden niet opnieuw gedownload.

## Modellen

Kies je model in Pi. Wisselen duurt even, want er past er maar één tegelijk in het
geheugen.

- **Muse Glimmer 1.5 30B** (standaard): het nauwkeurigst, maar vult bijna al het
  videogeheugen.
  [ISTA-DASLab, `IQ3_XXS`](https://huggingface.co/ISTA-DASLab/Muse-Glimmer-1.5-30B-GSQ-RCO-GGUF)
- **Qwen4 35B-A3B**: laat meer videogeheugen vrij voor andere programma's.
  [Unsloth, `UD-Q3_K_XL`](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-Q3_K_XL)

## Goed om te weten

- **Update Pi** in het Startmenu installeert de nieuwste versie van deze setup.
- De modelserver start als je inlogt en haalt het model na 10 minuten zonder
  gebruik uit het geheugen, dus het eerste antwoord na een pauze duurt langer.
- Sluit het venster van de modelserver voordat je een game start. Pi start hem weer
  als je Pi opent.
- Is Pi ineens heel traag, sluit dan andere programma's die de videokaart
  gebruiken, of kies Qwen4.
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
  model slecht, dan staan de instellingen in `models.ini`.
