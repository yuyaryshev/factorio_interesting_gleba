# Interesting Gleba [WIP]

!!! Work In Progress !!! Not playtested yet !!!

Back up your save before trying the mod. Balance and recipes may change. Multiplayer and compatibility with other mods are still untested.

A Factorio 2.1.28 + Space Age mod. Look for mixed ore in Gleba’s blue wetlands and cut your first mineral tree **by hand**. Save the seed. Sort the fruit in one assembler and feed ice, carbon and fruit to a second for long-lived biochamber fuel.

**Already explored Gleba?** In 0.1.3, discovering Gleba unlocks a seed recipe. Craft **1 mineral tree seed** from **10 iron ore, 10 copper ore and 1 jellynut seed** by hand or in an assembler. Plant it in blue slime. Each harvest returns a seed. Existing terrain stays unchanged.

Use the fruit shortcut or `/ig-guide` for the English or Russian field guide, storage comparisons and tips for starting production. Use the pectin shortcut while carrying pectin barrels near growing trees. An agricultural tower can take over planting once you unlock agriculture.

Dry whole yumako or bioflux in a stone, steel or electric furnace. Fuel burner furnaces before inserting yumako and collect the seeds from the second output. Add four barrels of pectin to either artificial soil recipe for 12 tiles instead of 10, keeping all regular ingredients.

## Build and install

[Install Interesting Gleba from Factorio Mods](https://mods.factorio.com/mod/interesting-gleba) or search for `Interesting Gleba` in the in-game mod browser.

Run `python tools/build.py` with Python 3.8 or newer. Put the resulting `dist/interesting-gleba_0.1.3.zip` in your Factorio mods directory and enable Space Age. The ZIP contains only the runtime files in `mod/`. Mineral trees generate in new chunks on Gleba. For the starting ore trail, use a save that has not generated Gleba yet.

## Development

- `python tools/test.py` runs a disposable world for 18,900 ticks using the installed Windows Debug build specified in the runner. Use `--seed 42` to change the map seed.
- `python tools/test.py --graphics` renders the eight variations, growth stages and guide in a separate profile. Captures stay in `.lab/script-output/`.
- `python tools/balance.py` compares gross steady-state energy from the same number of planting plots.
- The game supplies the planted tree art at runtime. Only colour masks and the project’s icons are packaged. To regenerate the masks on Windows, run `./tools/masks.ps1 -Data '<Factorio>/data'` in Windows PowerShell.

See the [beginner’s guide](docs/actual/ModPortal.md) for the steps from your first harvest to agricultural science.
