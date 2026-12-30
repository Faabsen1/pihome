# BO1 Zombies auf dem Raspberry Pi 5

Stand: 30.12.2026. Geprüft: https://github.com/MisaDev4/bo1-zombies-decompiled, Commit `102f699`.
Es wurde bisher nichts gebaut, installiert oder gestartet. Grundlage sind der Quellcode und Abfragen auf dem Pi.

## Ergebnis

- **Nativ auf dem Pi: nein.** Das wäre eine Portierung der ganzen Engine, kein Kompilieren.
- **Über Emulation (Wine und Box64): Start ungewiss, flüssiges Spielen unwahrscheinlich.** Nicht getestet.
- **Empfehlung: auf dem Windows-PC spielen und das Bild auf den Pi streamen** (Moonlight). Auch nicht getestet.

## Was das Projekt braucht

- Es baut nur ein 32-Bit-Windows-Programm (`/machine:x86`, MSVC-Optionen in `CMakeLists.txt`).
- Es verwendet DirectX 9, DirectSound und XInput, teils Inline-Assembler, dazu fertige x86-Bibliotheken
  (Bink, Steam, NVAPI), für die im Repo keine ARM-Version liegt.
- Es braucht eine vorhandene Installation des Originalspiels (rund 11 GB). Der Code allein startet kein Spiel.

## Was der Pi bietet

| Punkt | Gemessen | Folge |
|---|---|---|
| Prozessor | ARM, 64 Bit | x86-Code muss übersetzt werden |
| RAM | 4 GB | knapp für Desktop, Wine und Spiel zusammen |
| Speicherseiten | 16 KB (`kernel_2712.img`) | Wine braucht laut Berichten den 4-KB-Kernel (`kernel8.img`, ist vorhanden) |
| Vulkan-Treiber | V3DV, Mesa 26.2.8 | `robustBufferAccess2 = false`, `textureCompressionBC = false` |
| Pakete | Wine 10.0, Box64 0.3.4, DXVK 2.6 | alle in den Debian-Quellen, nichts davon installiert |

DXVK (DirectX über Vulkan) verlangt laut [seiner Dokumentation](https://github.com/doitsujin/dxvk/wiki/Driver-support)
`robustBufferAccess2`. Das fehlt hier, also dürfte das aktuelle DXVK nicht starten. Übrig bleiben ältere oder
angepasste DXVK-Versionen oder der langsamere Weg über OpenGL (WineD3D).
Zum Vergleich: In einem [Beitrag auf der Wine-Liste](https://list.winehq.org/mailman3/hyperkitty/list/wine-gitlab@winehq.org/message/X4XPOP5MNWFLO6ZHE2NZS5B6TR3VMR36)
lief das ältere Call of Duty 2 auf einem Pi 5 über WOW64 und OpenGL mit etwa 1 fps, mit 32-Bit-Wine mit 20 bis 30 fps.

## Browser-Version (vel.gg)

Es gibt eine inoffizielle Browser-Version. Geprüft wurden nur ihre Startskripte, das Spiel wurde nicht geladen.

- Sie läuft mit WebAssembly und nutzt WebGPU, sonst WebGL2.
- Der Grafiktreiber des Pi erfüllt laut Abfrage alle WebGL2-Anforderungen des Startskripts. Ein Start ist also denkbar.
- Knapp wird der Speicher: Das Spiel reserviert bis zu 1,5 GB, dazu kommen Browser und Grafik, bei 4 GB RAM insgesamt.
- Die Karte "Five" lädt rund 1,1 GB. Wie flüssig es läuft, ist offen. Auf dem Pi ist noch kein Browser installiert.
- Rechtlich: Die Seite liefert die Spieldaten selbst aus. Die frühere Adresse antwortet mit HTTP 451
  (aus rechtlichen Gründen gesperrt). Deshalb wird sie hier nicht eingerichtet.

## Falls der Emulationsweg doch versucht wird

1. Das Spiel unter Windows bauen (braucht CMake und das DirectX SDK vom Juni 2010) und dort zuerst testen.
2. Auf dem Pi `kernel=kernel8.img` in `/boot/firmware/config.txt` setzen und neu starten.
3. Wine und Box64 installieren und mit einem kleinen DirectX-9-Programm testen.
4. Erst dann Spiel und Spieldateien auf die SSD kopieren.

## Regeln für dieses Repo

- Keine Spieldateien und keine gebauten Programme einchecken.
- Den dekompilierten Code nicht hierher kopieren: Das Projekt nennt keine Lizenz. Nur verlinken.
