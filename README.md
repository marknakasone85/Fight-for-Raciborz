# The Fight for Racibórz

A first-person game about one real Polish town that wouldn't give in: **Racibórz**, on the Oder, from the Mongols in 1241 to a war that
hasn't happened yet. You walk its real streets and fight with the weapons of each age, many of them made in Poland: the hussar's lance, the
war scythe, the Vis, the Błyskawica, the Grot.

Made with [Godot](https://godotengine.org) 4.8. **It's early days:** right now it's a town to walk around in, with eight weapons to try.

![The Rynek, with a Polish sabre](previews/town-rynek.jpg)

| | |
|---|---|
| ![The old town](previews/town-roofs.jpg) | ![The old hospital](previews/town-hospital.jpg) |

## Play

Double-click **Play Racibórz.command**, or run `godot --path .` in this folder. Both need Godot 4.8.

| | | | |
|---|---|---|---|
| **W A S D** | walk | **Mouse** | look |
| **Shift** | run | **Click** | use your weapon |
| **Space** | jump | **Mouse wheel**, **Q E** | change it |
| **1 to 9** | go to a place | **F** | fly, to look from above |
| **H** | hide the buttons | **Esc** | free the mouse; again to quit |

The straw men on the Rynek are there to be hit. Each one you knock down is worth a gold złoty.

## What's real

3,345 buildings in their real places with their real roofs, 173 streets with their real names, the river, the railway, and most of the
trees. The plaster, the windows and the doors are made up for now: they'll be done by hand from photos, street by street.

## What's coming

- Playing together on the same Wi-Fi
- The first real level: 1241, the Mongols at the castle, and what comes out of the river
- Shops, food, and the same gold złoty in every century

The plans are in [ERAS.md](ERAS.md), [STORY.md](STORY.md) and [DESIGN.md](DESIGN.md).

## The map

Built by `tools/build_map.py` from open data of the Polish national mapping agency, GUGiK
([geoportal.gov.pl](https://www.geoportal.gov.pl)).

## Free to use

A family game, made for fun, still being built. The code is under the [MIT License](LICENSE): play it, change it, share it. The history is loose, the people are
made up, and the armies in it are armies in a story.
