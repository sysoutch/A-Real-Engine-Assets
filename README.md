# Assets of A Real Engine

The free library of [A Real Engine](https://github.com/sysoutch/A-Real-Engine): things that already work,
such as a door that waits for its key, and models, figures, vehicles, effects, materials, sounds and music.

- **In the editor:** open the tab Library, search, and double-click what you like.
- **On the website:** [assets.arealengine.com](https://assets.arealengine.com) shows everything and gives it to you as a ZIP file.
- **Here:** each folder in `entries` is one thing, with its pictures and an `entry.ron` that says what it is.
  Copy it to `library/<its name>` in your project.

## Licenses

- Models, images, sounds and music: [CC0](LICENSE-CC0.txt). Use them for anything, also in games that you sell. Nobody has to be named.
- Scripts and shaders: [MIT](LICENSE-MIT.txt).
- An entry with another license says so in its `entry.ron`.

Nothing in here is made with an AI model whose license limits where a game may be released.

## How it is made

The entries are written by [scripts in the repository of the engine](https://github.com/sysoutch/A-Real-Engine/tree/main/games/tools/library),
and the editor takes the pictures and writes `index.json`, the list with the size and checksum of every file.

## Questions and ideas

Please open an issue in the [repository of the engine](https://github.com/sysoutch/A-Real-Engine/issues).
