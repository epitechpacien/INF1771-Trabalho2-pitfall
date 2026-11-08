# Technical Documentation – `main.pl`


## 1. Introduction

1. Python calls `executa_acao(X)` and keeps the **first** solution.
2. Prolog answers with one of `'pegar'`, `'andar'`, `'virar_direita'`, `'virar_esquerda'`, `''`.
3. Python executes the action, then calls `atualiza_obs` and `verifica_player`.

| Fact | Meaning |
|---|---|
| `memory(X,Y,Lista)` | percepts associated with cell (X,Y): a list of `brisa`, `palmas`, `passos`, `brilho`, `reflexo` |
| `certeza(X,Y)` | the agent is certain about the content of the cell |
| `visitado(X,Y)` | the agent has left this cell |
| `posicao(X,Y,Dir)` | current position and orientation |
| `energia(E)` | current energy |

`memory(X,Y,L)` is a hypothesis. The percepts felt from the visited cells around it. For example `[brisa]` means "a neighbour felt a breeze. So this cell may contain a pit". A cell with `certeza` and an empty list is known to be empty. This is why the risk computation uses `memory` of cells that are not yet certain.



## 2. Basics

```prolog
ja_visitado(X,Y) :- visitado(X,Y).
```


```prolog
case_segura(X,Y) :- certeza(X,Y), memory(X,Y,Lista),
    \+ member(brisa,Lista), \+ member(palmas,Lista), \+ member(passos,Lista).
```
A cell is safe when the agent is certain about it (`certeza`) and no dangerous percept (`brisa`, `palmas`, `passos`) is recorded for it.
`brilho` and `reflexo` are not dangerous, so a cell holding gold or an energy item is still safe.


```prolog
vizinho_seguro(X,Y) :- adjacente(X,Y), case_segura(X,Y), \+ ja_visitado(X,Y).
```
A direct neighbour of the agent's current position that is safe and not yet visited.


```prolog
adjacente_de(X,Y,NX,Y) :- map_size(MAX_X,_), X < MAX_X, NX is X + 1.
adjacente_de(X,Y,NX,Y) :- X > 1, NX is X - 1.
adjacente_de(X,Y,X,NY) :- map_size(_,MAX_Y), Y < MAX_Y, NY is Y + 1.
adjacente_de(X,Y,X,NY) :- Y > 1, NY is Y - 1.
```
Generates the up to 4 neighbours (east, west, north, south) of any cell (X,Y). This one does not depend on the player's position, which is what the BFS needs since it reasons about cells the agent is not standing on.


```prolog
potencial_perto_de(X,Y,NX,NY) :- adjacente_de(X,Y,NX,NY), case_potencialmente_perigosa(NX,NY), \+ ja_visitado(NX,NY).
```
(NX,NY) is a neighbour of (X,Y) that may be dangerous. It has a dangerous percept in memory but is not yet confirmed and has not been visited.


```prolog
posicao_com_potencial(X,Y) :- visitado(X,Y), case_segura(X,Y), potencial_perto_de(X,Y,_,_).
```
A visited safe cell with at least one unvisited potentially dangerous neighbour. It is the last place the agent can stand safely before stepping into the unknown.



## 3. Path planning: Breadth-First Search

```prolog
busca_caminho(Origem, Destino, Caminho) :- bfs([[Origem]], [Origem], Destino, Caminho).
```
It starts the search with a queue holding one path (`[Origem]`) and a visited list holding the origin. `Caminho` is the list of positions `(X,Y)` from origin to destination origin included.

- `Fila` is a list of reversed paths. The head is where the path currently ends which makes extending it cheap.
- `Visitados` is the list of cells already reached so no cell is expanded twice.

```prolog
bfs([[Destino|Resto]|_], _, Destino, Caminho) :- reverse([Destino|Resto], Caminho).
```
This is the base case. If the first path in the queue ends at the destination, reverse it and return it. Because the queue is processed in order of path length this is a shortest path.


```prolog
bfs([[Atual|Resto]|Fila], Visitados, Destino, Caminho) :-
    findall([Proximo,Atual|Resto], (Atual = (X,Y), adjacente_de(X,Y,NX,NY), Proximo = (NX,NY), case_segura(NX,NY), \+ member(Proximo, Visitados)), Novos),
    adicionar_visitados(Novos, Visitados, NovosVisitados),
    append(Fila, Novos, NovaFila),
    bfs(NovaFila, NovosVisitados, Destino, Caminho).
```
Recursive case for the first path in the queue:
1. `findall` builds one new path for each neighbour of its end cell that is safe and not already visited.
2. `adicionar_visitados` marks those new cells as visited.
3. The new paths are appended at the end of the queue.
4. The search continues on the updated queue.


If the queue becomes empty, no clause matches and it fails. This means the destination cannot be reached through safe cells only.

Without `visitados`, the same cell is reached through many different paths and the queue grows exponentially.

Only `case_segura` cells enter the queue. A returned path never crosses an unknown or dangerous cell.


```prolog
adicionar_visitados([], Visitados, Visitados).
adicionar_visitados([[Posicao|_]|Resto], Visitados, Resultado) :- adicionar_visitados(Resto, [Posicao|Visitados], Resultado).
```
Walks through the list of new paths and pushes the head of each one onto the visited list.



## 4. Exploration

```prolog
seguir_para_case_segura(Acao) :- posicao(X,Y,Direcao), memory(DX,DY,_), (DX \= X ; DY \= Y),
    case_segura(DX,DY), \+ ja_visitado(DX,DY),
    busca_caminho((X,Y),(DX,DY),[_,Proximo|_]), Proximo = (NX,NY),
    direcao_vers(X,Y,NX,NY,DirecaoAlvo), precisa_virar(Direcao,DirecaoAlvo,Acao).
```
Goes to a safe unvisited cell that is not adjacent.
1. Take a safe, unvisited destination from `memory`;
2. Compute a safe path to it with `busca_caminho`;
3. Convert that step into an action of turn or walk.


If the BFS fails for one candidate it tries the next candidate in `memory`. The destination is the first reachable one in memory order not necessarily the nearest.

```prolog
existe_case_segura_nao_visitada :- posicao(PX,PY,_), memory(X,Y,_), (X \= PX ; Y \= PY), case_segura(X,Y), \+ ja_visitado(X,Y), !.
```
True if at least one safe unvisited cell exists other than the one under the agent. It decides when safe exploration is over and risk-taking begins.


```prolog
direcao_vers(X,Y,NX,NY,norte) :- NX = X, NY > Y.
direcao_vers(X,Y,NX,NY,sul)   :- NX = X, NY < Y.
direcao_vers(X,Y,NX,NY,leste) :- NX > X, NY = Y.
direcao_vers(X,Y,NX,NY,oeste) :- NX < X, NY = Y.
```
Direction to face to go from (X,Y) to the **adjacent** cell (NX,NY). It is only meant for adjacent cells.
The agent can rotate only 90° per action. For a 180° turn the predicate answers `'virar_direita'` two times.



## 5. Risk evaluation

```prolog
peso_risco(brisa, 1000).
peso_risco(palmas, 15).
peso_risco(passos, 50).
```
| Percept | Weight | Rationale |
|---|---|---|
| `brisa` | 1000 | possible pit: death and −1000 points |
| `passos` | 50 | possible enemy: energy loss 50|
| `palmas` | 15 | possible teleporter: random relocation, no direct damage |

This has been decided based on the order of severity.


```prolog
risco_observacao(Observacao, Risco) :- peso_risco(Observacao, Risco).
risco_lista([], 0).
risco_lista([Observacao|Resto], Risco) :- risco_observacao(Observacao, RiscoAtual), risco_lista(Resto, RiscoResto), Risco is RiscoAtual + RiscoResto.
```
`risco_lista` recursively sums the weights of every percept in a cell's list.


```prolog
candidato(R, (FX,FY), (NX,NY)) :- posicao_com_potencial(FX,FY), potencial_perto_de(FX,FY,NX,NY), memory(NX,NY,L), risco_lista(L,R).
```
A candidate is a pair of dangerous neighbour the agent would stand on the frontier `(FX,FY)` and step into `(NX,NY)`.


```prolog
lista_candidatos(Lista) :- findall(R-(FX,FY)-(NX,NY), candidato(R,(FX,FY),(NX,NY)), Lista).
```
Collects every candidate as `Risk-Frontier-Target`.


```prolog
melhor_alvo(FX,FY,NX,NY) :- lista_candidatos(Lista), Lista \= [], keysort(Lista, ListaOrdenada), ListaOrdenada = [_-(FX,FY)-(NX,NY)|_].
```
Fails if there is no candidate. Otherwise `keysort` orders them by increasing risk and the first one is returned.



## 6. Decision

The order of actions is the priority. It stops at the first one.

```prolog
executa_acao('pegar') :- posicao(X,Y,_), memory(X,Y,Lista), (member(brilho,Lista); (member(reflexo,Lista), energia(E), E < 100)),!.
```
**1.** Pick up the current cell item and set memory.


```prolog
executa_acao(Acao) :- posicao(X,Y,Dir), vizinho_seguro(NX,NY),direcao_vers(X,Y,NX,NY,DA), precisa_virar(Dir,DA,Acao),!.
```
**2.** Step or turn to a safe neighbour not yet visited.


```prolog
executa_acao(Acao) :- seguir_para_case_segura(Acao), !.
```
**3.** Travel to a farther safe unvisited cell with the BFS.


```prolog
executa_acao(Acao) :- \+ existe_case_segura_nao_visitada, posicao(X,Y,Dir),
    melhor_alvo(FX,FY,NX,NY),
    ( (FX,FY) == (X,Y) -> Next = (NX,NY) ; busca_caminho((X,Y),(FX,FY),[_,Next|_]) ),
    Next = (TX,TY), direcao_vers(X,Y,TX,TY,DA), precisa_virar(Dir,DA,Acao),!.
```
**4.** Take the lowest risk. The best candidate gives a frontier `(FX,FY)` and a dangerous target `(NX,NY)`:
- if the agent already stands on the frontier, the next step is the dangerous cell itself;
- otherwise the next step is the first step of the BFS path to the frontier.
The step is then converted into an action as in the previous clauses.


```prolog
executa_acao('').
```
**5.** Do nothing. It guarantees `executa_acao` never fails, so Python always receives an answer.



## 9. Limitations

There is no clause that brings the agent back. When nothing is left to explore it ends in clause 5 and stays where it is. The cell the agent has just entered is not yet "visited", so it cannot count as a frontier until the agent leaves and comes back. After a teleport the agent may be cut off from the known safe area so the BFS then fails everywhere. The weights do not depend on energy. A big enemy can kill an agent with low energy. The algorithm picks the first reachable cell in memory order, not the nearest. The agent might avoids cells that could actually be safe.