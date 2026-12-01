PROHLÍŽEČ 3D  (verze 1.1.1)
===========================

Spuštění
--------
Dvojklik na  Prohlizec3D.exe  (po instalaci asociací) nebo Prohlizec3D.bat  → otevře se samostatné okno (Microsoft Edge v režimu aplikace).
3D soubor lze také přetáhnout přímo na Prohlizec3D.bat.

Při PRVNÍM spuštění je potřeba internet – stáhne se 3D knihovna three.js
(z cdn.jsdelivr.net). Pak ji má prohlížeč v mezipaměti.

Otevírání dvojklikem (asociace přípon)
--------------------------------------
1. Složku s programem dej na trvalé místo (např. C:\Programy\Prohlizec3D).
2. Spusť  Instalovat_asociace.bat  (není potřeba správce).
   Zkompiluje malý spouštěč Prohlizec3D.exe (ze zdroje Prohlizec3D.cs, kompilátor
   je součástí Windows), zaregistruje .glb .gltf .fbx .obj .stl .ply pro tvůj účet
   a přidá zástupce „Prohlížeč 3D“ do nabídky Start.
3. Pokud skript vypíše přípony „napevno přiřazené jiné aplikaci“ (typicky .fbx/.glb
   → 3D Viewer, .stl → 3D Builder/Print 3D), u každé jednou:
   pravým na soubor → Otevřít v programu → Zvolit jinou aplikaci → Prohlížeč 3D → Vždy.
   Tuto volbu Windows z bezpečnostních důvodů nedovolí změnit skriptem.

Program se objeví i v nabídce „Otevřít v programu“ a v Nastavení → Výchozí aplikace.
Textury, .mtl a .bin ležící vedle modelu (nebo v podsložce textures) se načtou samy.
Po přesunutí složky spusť Instalovat_asociace.bat znovu.
Odebrání: Odinstalovat_asociace.bat.

Technická poznámka: okno prohlížeče běží s vlastním profilem
(%LOCALAPPDATA%\Prohlizec3D\EdgeProfil) a s povoleným čtením místních souborů,
aby mohlo načíst model podle cesty. Tvůj běžný Edge to neovlivní.

Podporované formáty
-------------------
GLB, GLTF, FBX, OBJ (+ MTL), STL, PLY (i mračna bodů), včetně animací (GLB/FBX)
a komprimovaných GLB (Draco, Meshopt, KTX2).

Ovládání
--------
Levé tlačítko ...... otáčení
Pravé tlačítko ..... posun
Kolečko ............ přiblížení / oddálení
Ctrl+O ............. otevřít soubor
F .................. vycentrovat model
W .................. přepínání sítě (wireframe)
1–6 ................ režimy: materiály, materiály+síť, hlína, hlína+síť, síť, normály
G / X / B .......... mřížka / osy / ohraničení
R .................. auto-rotace
