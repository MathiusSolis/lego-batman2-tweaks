# lego-batman2-tweaks

> **Hecho con IA.** Todo lo técnico de este repositorio lo hizo Claude, el asistente de IA de Anthropic: la
> ingeniería inversa, el código y la documentación. Trabajamos juntos sobre el juego en vivo: yo probé cada paso y
> decidí cómo tenía que quedar, y el resultado es el que buscaba. No revisé el código en detalle; soy programador,
> pero no especialista en bajo nivel/x86 ni en modding de juegos. Por eso dejé aquí todo lo necesario para comprobar,
> recompilar o mejorar el trabajo, por si alguien con esa experiencia quiere revisarlo o llevarlo más lejos. Ver
> [docs/RESEARCH.md](docs/RESEARCH.md) (en inglés).

[English](README.md) · **Español**

**lego-batman2-tweaks** es un mod para **LEGO Batman 2: DC Super Heroes** (PC, versión de Steam, `LEGOBatman2.exe`).
Por ahora quita los **tirones del hub** (Gotham) cuando juegas a más de 30 FPS.

Es el comienzo del mod: más adelante se sumarán otras mejoras, como la corrección para pantallas panorámicas.

## Qué corrige

### Tirones (stuttering)

> [!NOTE]
> **Los tirones no tienen que ver con la tasa de FPS en sí**, sino con cómo trabaja el juego por dentro: su limitador
> de FPS baja el objetivo mientras se carga algo. Eso es lo que corrige el mod. Juegues a 60, a 200 o a 400 FPS,
> ocurren igual; solo que mientras más alta es la tasa, más se notan.
>
> Probado entre 60 y 120 FPS. A tasas mayores debería funcionar igual, siempre que el juego las soporte: no conocemos
> un límite documentado, y si alguna tasa muy alta da problemas, dependerá del juego y no de esta corrección.

#### Tirones en el hub

Mientras te mueves por Gotham, el juego va cargando partes de la ciudad. El problema está en el limitador de FPS del
propio juego: **mientras se está cargando algo, cambia su objetivo a 60 FPS, y en la práctica a 30**. Como en el hub
casi siempre hay algo cargándose, el juego cae a 30 una y otra vez, y vuelve a subir. Eso se siente como tirones
constantes y muy bruscos, y mientras más alta sea tu tasa de FPS, más se nota: si juegas a 120, por ejemplo, pasa de
120 a 30 de golpe.

lego-batman2-tweaks hace que el limitador ya no cambie su objetivo durante las cargas. La carga sigue igual; solo que el
juego ya no se frena mientras tanto.

Probado en el hub a 120 FPS: sin tirones, completamente fluido.

## Próximamente

- Corrección para pantallas panorámicas (de 16:9 a 32:9): en pantallas muy anchas se rompen el HUD y los menús.
- Un ajuste del **campo de visión (FOV)** de la cámara. En pantallas muy panorámicas el juego puede sentirse como
  con zoom; el ajuste de FOV aleja un poco la cámara para que veas más a tu alrededor.

## Versiones de las tiendas

El objetivo es que funcione con las versiones de **Steam** y de **GOG**. Por ahora solo está probado con la de Steam.
La de GOG suele traer el mismo juego sin la protección de Steam, pero su ejecutable no tiene por qué ser idéntico, así
que está pendiente de comprobar.

Para que eso no sea un problema, el mod **no usa posiciones fijas del ejecutable**: al arrancar busca el código que
tiene que corregir por su forma (su "huella" de bytes) y lo parchea esté donde esté. Si la huella no aparece, no toca
nada y el registro lo indica.

Para cualquier otra versión, el código está abierto: las direcciones y cómo se encontró cada una están en
[docs/RESEARCH.md](docs/RESEARCH.md) (en inglés), así que se puede adaptar, a mano o con ayuda de una IA.

## Instalación

Por ahora no hay releases para descargar: hay que compilarlo (ver
[Compilar desde el código fuente](#compilar-desde-el-código-fuente)). Más adelante se publicarán releases listas para
usar.

Requisitos:
- La versión de **Steam** de LEGO Batman 2: DC Super Heroes.
- Un cargador de ASI: [Ultimate ASI Loader](https://github.com/ThirteenAG/Ultimate-ASI-Loader), compilación Win32,
  renombrado a **`dinput8.dll`** (el juego carga DirectInput 8).

Pasos:
1. Copia `dinput8.dll`, `Batman2Tweaks.asi` y `Batman2Tweaks.ini` a la carpeta del juego, junto a
   `LEGOBatman2.exe`.
2. **Linux / Steam Deck (Proton):** Wine solo usa un `dinput8.dll` nativo si se lo indicas. Agrega esto a las
   opciones de lanzamiento del juego en Steam:
   ```
   WINEDLLOVERRIDES="dinput8=n,b" %command%
   ```
3. Inicia el juego. `Batman2Tweaks.log` aparece junto al `.asi`, por ejemplo:
   ```
   Batman2Tweaks 0.1
   Stutter fix: on (frame limiter found at 0x0053B1B2)
   ```

Para desinstalar, borra `Batman2Tweaks.asi`.

## Configuración (`Batman2Tweaks.ini`)

```ini
[Batman2Tweaks]
FixStutter = on
```

| Clave | Significado |
|---|---|
| `FixStutter` | `on` (predeterminado): el juego ya no baja a 30 FPS mientras carga partes de la ciudad. `off`: como el juego original. |

## Compilar desde el código fuente

En Arch / CachyOS:

```sh
sudo pacman -S mingw-w64-gcc
make          # genera Batman2Tweaks.asi
```

En otros sistemas sirve cualquier toolchain MinGW-w64 i686 (`i686-w64-mingw32-gcc`).

## Cómo funciona (versión corta)

- Los archivos `.asi` son DLL normales de Windows con otra extensión. El juego carga el cargador de ASI
  (`dinput8.dll`) como si fuera DirectInput, y este carga todos los `.asi` de la carpeta.
- El ejecutable de Steam está protegido por SteamStub, que descifra el código al arrancar. El mod busca el limitador
  por su huella durante 60 segundos como mucho, hasta que el código está descifrado.
- En el limitador, el salto que se salta la regla de las cargas pasa a ser incondicional (un solo byte, `74` → `EB`).
  En el ejecutable de Steam está en `0x53B1B8`.

La historia completa está en [docs/RESEARCH.md](docs/RESEARCH.md) (en inglés).

## Errores y colaboración

Si encuentras un error, algo que no funciona bien o un problema nuevo del juego, por ejemplo a tasas de FPS altas, abre
un [issue](https://github.com/MathiusSolis/lego-batman2-tweaks/issues) en este repositorio. Ayuda mucho que indiques:
- en qué nivel y en qué momento ocurre;
- a cuántos FPS juegas, y si es en Windows o Linux;
- si también pasa sin el mod;
- el archivo de registro del mod (`Batman2Tweaks.log`).

Si quieres corregirlo tú, las pull requests son bienvenidas. La idea es reunir las mejoras aquí, para que les sirvan a
todos.

## Relacionado

El mismo tipo de correcciones para otros juegos LEGO:
- LEGO Indiana Jones 2: The Adventure Continues: [indy-adventures-tweaks](https://github.com/MathiusSolis/indy-adventures-tweaks).
- LEGO Indiana Jones: The Original Adventures: [indy-tweaks](https://github.com/MathiusSolis/indy-tweaks).
- LEGO Pirates of the Caribbean: [pirates-tweaks](https://github.com/MathiusSolis/pirates-tweaks).
- LEGO Star Wars: The Complete Saga: [complete-tweaks](https://github.com/MathiusSolis/complete-tweaks).
- LEGO Star Wars II: [trilogy-tweaks](https://github.com/MathiusSolis/trilogy-tweaks).
- LEGO Star Wars (2005): [lsw-tweaks](https://github.com/MathiusSolis/lsw-tweaks).
- The LEGO Movie Videogame: [lego-movie-tweaks](https://github.com/MathiusSolis/lego-movie-tweaks).
- LEGO Jurassic World: [lego-jurassic-world-tweaks](https://github.com/MathiusSolis/lego-jurassic-world-tweaks).
- LEGO Marvel's Avengers: [lego-marvel-avengers-tweaks](https://github.com/MathiusSolis/lego-marvel-avengers-tweaks).
- LEGO Marvel Super Heroes: [lego-marvel-super-heroes-tweaks](https://github.com/MathiusSolis/lego-marvel-super-heroes-tweaks).
- LEGO Harry Potter: Years 5-7: [lego-harry-potter-years-5-7-tweaks](https://github.com/MathiusSolis/lego-harry-potter-years-5-7-tweaks).
- LEGO Harry Potter Collection: [lego-harry-potter-collection-tweaks](https://github.com/MathiusSolis/lego-harry-potter-collection-tweaks).

## Créditos

- [PCGamingWiki](https://www.pcgamingwiki.com/wiki/Lego_Batman_2:_DC_Super_Heroes): la pista de que el juego carga
  casi todo en un solo núcleo y da tirones al entrar en zonas nuevas.
- [Ultimate ASI Loader](https://github.com/ThirteenAG/Ultimate-ASI-Loader) de ThirteenAG.
- Herramientas: Ghidra, capstone, gdb, Linux `perf`, GNU binutils / MinGW-w64.

## Licencia

GPL-3.0-only, ver [LICENSE](LICENSE). LEGO, Batman, DC y el juego pertenecen a sus respectivos propietarios. Este
repositorio no contiene archivos del juego.
