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


## Tests
 
After collecting gold, the agent breaks ties between equally risky possible pits by preferring the cell with fewer visited neighbors. This uses only its memory.

Each run is repeated with the real-map view enabled and toggled during play. The test compares the action sequence, position, energy, and score at every turn.

| Layout | Final score | Gold | Survived | Actions |
|---|---:|---:|---:|---:|
| Easy | 1184 | 3 | 10/10 | 304 |
| Medium | 1022 | 3 | 10/10 | 466 |
| Hard | 1033 | 3 | 10/10 | 455 |

technical documentation: see `TECHNICAL_DOCUMENTATION.md`.
