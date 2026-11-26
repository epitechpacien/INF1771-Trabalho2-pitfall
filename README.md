# INF1771
# Ana Luiza Pinto Marques
# Marcos Turo Fernandes
# Pacien Mugisha Ilikujije

## Running

```bash
python gmap.py
```

| Key | Action |
| --- | --- |
| `M` | show/hide map |

## The world
 
| Element | Effect |
|---|---|
| Pit (P) | death (energy set to 0, −1000 points) |
| Enemy d / D | energy loss (25–50 / 50–80) |
| Teleporter (T) | the agent reappears at a random location |
| Gold (O) | +500 points |
| Energy item (U) | +50 energy (max. 100) |

## The agent's logic
 
At each turn, `executa_acao/1` chooses **one** action according to this priority order:
 
1. Pick up. if there is gold on the cell or an energy item while energy is not full.
2. Explore an adjacent safe cell that has not been visited.
3. Go to a farther unvisited safe cell along a path of safe cells (BFS).
4. Take the lowest risk when no safe cell is left. Each percept has a risk weight (brisa = 1000, passos = 50 and palmas = 15) and the agent picks the least risky dangerous cell.
5. Otherwise, do nothing.
A cell is safe when the agent is certain about it and no dangerous percept is attached to it. Neighbours of a cell with no percept are deduced to be safe.

After collecting gold, the agent breaks ties between equally risky possible pits by preferring the cell with fewer visited neighbors. This uses only its memory.


## Tests
 
The automated game loop ran with Python 3.12.15, pygame 2.6.1, PySwip 0.3.3 and SWI-Prolog 9.0.4. Each layout ran with Prolog seeds 1–30 and a limit of 1,500 actions. The action count includes moves, turns and pickups, including the return trip. Victory requires collecting all three pieces of gold and returning alive to `[1,1]`.

| Map file | Final score | Gold collected | Survived | Actions | Victories |
|---|---:|---:|---:|---:|---:|
| `mapa-facil.pl` | 1184 | 3 | 30/30 | 304 | 30/30 |
| `mapa-medio.pl` | 1022 | 3 | 30/30 | 466 | 30/30 |
| `mapa-dificil.pl` | 1033 | 3 | 30/30 | 455 | 30/30 |

Every run for a given layout matched the values in the table. The agent stayed at 100 energy throughout. Each run was repeated with the real-map view toggled during play. The action sequence, position, energy and score matched at every turn in all 90 pairs.

### Isolated scenarios

Fourteen of 17 Prolog scenarios passed. They covered safety inference without hazard signals, an ambiguous breeze, pit inference by elimination, footsteps and claps, the map boundary, gold pickup, healing, pit death, nonfatal enemy damage, four teleport destinations and a decision under identical initial perceptions in two maps.

| Scenario | Observed result |
|---|---|
| Pits at `[2,3]` and `[5,2]`, teleporter at `[2,1]`, observations from `[2,2]`, `[4,2]` and `[2,2]` again | The agent incorrectly marked the empty cell `[3,2]` as a confirmed pit. |
| Enemy damage reduces energy to zero | The agent lost 1,000 additional points. The assignment's scoring description applies that penalty to pits. |
| A teleporter lands the agent on gold | The destination's sparkle was missing from memory, so the agent did not immediately choose to pick up the gold. |

With SWI-Prolog 11.0.0 and PySwip 0.3.3, launching `gmap.py` on the default hard map raised an `AttributeError` while reading the result of `executa_acao/1`. The completed game runs above used SWI-Prolog 9.0.4.

technical documentation: see `TECHNICAL_DOCUMENTATION.md`.
