
:-dynamic posicao/3.
:-dynamic memory/3.
:-dynamic visitado/2.
:-dynamic certeza/2.
:-dynamic energia/1.
:-dynamic pontuacao/1.
:-dynamic tem_ouro/0.
:-dynamic ouros_coletados/1.

:-consult('mapa-dificil.pl').

delete([], _, []).
delete([Elem|Tail], Del, Result) :-
    (   \+ Elem \= Del
    ->  delete(Tail, Del, Result)
    ;   Result = [Elem|Rest],
        delete(Tail, Del, Rest)
    ).
	


reset_game :- retractall(tem_ouro), retractall(memory(_,_,_)),
			retractall(ouros_coletados(_)),
			assertz(ouros_coletados(0)),
			retractall(visitado(_,_)), 
			retractall(certeza(_,_)),
			retractall(energia(_)),
			retractall(pontuacao(_)),
			retractall(posicao(_,_,_)),
			assert(energia(100)),
			assert(pontuacao(0)),
			assert(posicao(1,1, norte)).


:-reset_game.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Controle de Status
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%atualiza pontuacao
atualiza_pontuacao(X):- pontuacao(P), retract(pontuacao(P)), NP is P + X, assert(pontuacao(NP)),!.

%atualiza energia
atualiza_energia(N):- energia(E), retract(energia(E)), NE is E + N, 
					(
					 (NE =<0, assert(energia(0)),posicao(X,Y,_),retract(posicao(_,_,_)), assert(posicao(X,Y,morto)),
					  (E > 0 -> atualiza_pontuacao(-1000) ; true),!);
					 (NE >100, assert(energia(100)),!);
					  (NE >0,assert(energia(NE)),!)
					 ).

%verifica situacao da nova posicao e atualiza energia e pontos
verifica_player :- posicao(X,Y,_), tile(X,Y,'P'), atualiza_energia(-100),!.
verifica_player :- posicao(X,Y,_), tile(X,Y,'D'), random_between(-80,-50,D), atualiza_energia(D),!.
verifica_player :- posicao(X,Y,_), tile(X,Y,'d'), random_between(-50,-25,D), atualiza_energia(D),!.
verifica_player :- posicao(X,Y,Z), tile(X,Y,'T'), 
					map_size(SX,SY), random_between(1,SX,NX), random_between(1,SY,NY),
				retract(posicao(X,Y,Z)), assert(posicao(NX,NY,Z)), atualiza_obs, verifica_player,!.
verifica_player :- true.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Comandos
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%virar direita
virar_direita :- posicao(X,Y, norte), retract(posicao(_,_,_)), assert(posicao(X, Y, leste)),atualiza_pontuacao(-1),!.
virar_direita :- posicao(X,Y, oeste), retract(posicao(_,_,_)), assert(posicao(X, Y, norte)),atualiza_pontuacao(-1),!.
virar_direita :- posicao(X,Y, sul), retract(posicao(_,_,_)), assert(posicao(X, Y, oeste)),atualiza_pontuacao(-1),!.
virar_direita :- posicao(X,Y, leste), retract(posicao(_,_,_)), assert(posicao(X, Y, sul)),atualiza_pontuacao(-1),!.

%virar esquerda
virar_esquerda :- posicao(X,Y, norte), retract(posicao(_,_,_)), assert(posicao(X, Y, oeste)),atualiza_pontuacao(-1),!.
virar_esquerda :- posicao(X,Y, oeste), retract(posicao(_,_,_)), assert(posicao(X, Y, sul)),atualiza_pontuacao(-1),!.
virar_esquerda :- posicao(X,Y, sul), retract(posicao(_,_,_)), assert(posicao(X, Y, leste)),atualiza_pontuacao(-1),!.
virar_esquerda :- posicao(X,Y, leste), retract(posicao(_,_,_)), assert(posicao(X, Y, norte)),atualiza_pontuacao(-1),!.

%andar
andar :- posicao(X,Y,P), P = norte, map_size(_,MAX_Y), Y < MAX_Y, YY is Y + 1, 
         retract(posicao(X,Y,_)), assert(posicao(X, YY, P)), 
		 %((retract(certeza(X,YY)), assert(certeza(X,YY))); assert(certeza(X,YY))),
		 set_real(X,YY),
		 ((retract(visitado(X,Y)), assert(visitado(X,Y))); assert(visitado(X,Y))),atualiza_pontuacao(-1),!.
		 
andar :- posicao(X,Y,P), P = sul,  Y > 1, YY is Y - 1, 
         retract(posicao(X,Y,_)), assert(posicao(X, YY, P)), 
		 %((retract(certeza(X,YY)), assert(certeza(X,YY))); assert(certeza(X,YY))),
		 set_real(X,YY),
		 ((retract(visitado(X,Y)), assert(visitado(X,Y))); assert(visitado(X,Y))),atualiza_pontuacao(-1),!.

andar :- posicao(X,Y,P), P = leste, map_size(MAX_X,_), X < MAX_X, XX is X + 1, 
         retract(posicao(X,Y,_)), assert(posicao(XX, Y, P)), 
		 %((retract(certeza(XX,Y)), assert(certeza(XX,Y))); assert(certeza(XX,Y))),
		 set_real(XX,Y),
		 ((retract(visitado(X,Y)), assert(visitado(X,Y))); assert(visitado(X,Y))),atualiza_pontuacao(-1),!.

andar :- posicao(X,Y,P), P = oeste,  X > 1, XX is X - 1, 
         retract(posicao(X,Y,_)), assert(posicao(XX, Y, P)), 
		 %((retract(certeza(XX,Y)), assert(certeza(XX,Y))); assert(certeza(XX,Y))),
		 set_real(XX,Y),
		 ((retract(visitado(X,Y)), assert(visitado(X,Y))); assert(visitado(X,Y))),atualiza_pontuacao(-1),!.
		 
%pegar	
pegar :- posicao(X,Y,_), tile(X,Y,'O'), retract(tile(X,Y,'O')), assert(tile(X,Y,'')), atualiza_pontuacao(-5), atualiza_pontuacao(500), registra_ouro, set_real(X,Y),!.
pegar :- posicao(X,Y,_), tile(X,Y,'U'), retract(tile(X,Y,'U')), assert(tile(X,Y,'')), atualiza_pontuacao(-5), atualiza_energia(50),set_real(X,Y),!. 
pegar :- atualiza_pontuacao(-5),!.

registra_ouro :-
    retract(ouros_coletados(N)),
    Total is N + 1,
    assertz(ouros_coletados(Total)),
    (tem_ouro -> true ; assertz(tem_ouro)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Funcoes Auxiliares de navegação e observação
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
		 
%Define as 4 adjacencias		 
adjacente(X, Y) :- posicao(PX, Y, _), map_size(MAX_X,_),PX < MAX_X, X is PX + 1.  
adjacente(X, Y) :- posicao(PX, Y, _), PX > 1, X is PX - 1.  
adjacente(X, Y) :- posicao(X, PY, _), map_size(_,MAX_Y),PY < MAX_Y, Y is PY + 1.  
adjacente(X, Y) :- posicao(X, PY, _), PY > 1, Y is PY - 1.  

adjacente_de(X,Y,NX,Y) :- map_size(MAX_X,_), X < MAX_X, NX is X + 1.
adjacente_de(X,Y,NX,Y) :- X > 1, NX is X - 1.
adjacente_de(X,Y,X,NY) :- map_size(_,MAX_Y), Y < MAX_Y, NY is Y + 1.
adjacente_de(X,Y,X,NY) :- Y > 1, NY is Y - 1.

potencial_perto_de(X,Y,NX,NY) :- adjacente_de(X,Y,NX,NY), case_potencialmente_perigosa(NX,NY), \+ ja_visitado(NX,NY).
posicao_com_potencial(X,Y) :- visitado(X,Y), case_segura(X,Y), potencial_perto_de(X,Y,_,_).

%busca em largura so por casas seguras
busca_caminho(Origem, Destino, Caminho) :- bfs([[Origem]], [Origem], Destino, Caminho).

bfs([[Destino|Resto]|_], _, Destino, Caminho) :- reverse([Destino|Resto], Caminho).

bfs([[Atual|Resto]|Fila], Visitados, Destino, Caminho) :-
    findall([Proximo,Atual|Resto], (Atual = (X,Y), adjacente_de(X,Y,NX,NY), Proximo = (NX,NY), case_segura(NX,NY), \+ member(Proximo, Visitados)), Novos),
    adicionar_visitados(Novos, Visitados, NovosVisitados),
    append(Fila, Novos, NovaFila),
    bfs(NovaFila, NovosVisitados, Destino, Caminho).

adicionar_visitados([], Visitados, Visitados).
adicionar_visitados([[Posicao|_]|Resto], Visitados, Resultado) :- adicionar_visitados(Resto, [Posicao|Visitados], Resultado).

seguir_para_case_segura(Acao) :- posicao(X,Y,Direcao), memory(DX,DY,_), (DX \= X ; DY \= Y),
    case_segura(DX,DY), \+ ja_visitado(DX,DY),
    busca_caminho((X,Y),(DX,DY),[_,Proximo|_]), Proximo = (NX,NY),
    direcao_vers(X,Y,NX,NY,DirecaoAlvo), precisa_virar(Direcao,DirecaoAlvo,Acao).

existe_case_segura_nao_visitada :- posicao(PX,PY,_), memory(X,Y,_), (X \= PX ; Y \= PY), case_segura(X,Y), \+ ja_visitado(X,Y), !.

%cria lista com a adjacencias
adjacentes(L) :- findall(Z,(adjacente(X,Y),tile(X,Y,Z)),L).

%define observacoes locais
observacao_loc(brilho,L) :- member('O',L).
observacao_loc(reflexo,L) :- member('U',L).

%define observacoes adjacentes
observacao_adj(brisa,L) :- member('P',L).
observacao_adj(palmas,L) :- member('T',L).
observacao_adj(passos,L) :- member('D',L).
observacao_adj(passos,L) :- member('d',L).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Tratamento de KB e observações
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%consulta e processa observações
atualiza_obs:-adj_cand_obs(LP), observacoes(LO), iter_pos_list(LP,LO), observacao_certeza, observacao_vazia.

%adjacencias candidatas p/ a observacao (aquelas não visitadas)
adj_cand_obs(L) :- findall((X,Y), (adjacente(X, Y), \+visitado(X,Y)), L).

%cria lista de observacoes
observacoes(X) :- adjacentes(L), findall(Y, observacao_adj(Y,L), X).

%itera posicoes da lista para adicionar observacoes
iter_pos_list([], _) :- !.
iter_pos_list([H|T], LO) :- H=(X,Y), 
							((corrige_observacoes_antigas(X, Y, LO),!);
							adiciona_observacoes(X, Y, LO)),
							iter_pos_list(T, LO).							 

%Corrige observacoes antigas na memoria que ficaram com apenas uma adjacencia
corrige_observacoes_antigas(X, Y, []):- \+certeza(X,Y), memory(X,Y,[]).
corrige_observacoes_antigas(X, Y, LO):-
	\+certeza(X,Y), \+ memory(X,Y,[]), memory(X, Y, LM), intersection(LO, LM, L), 
	retract(memory(X, Y, LM)), assert(memory(X, Y, L)).

%Adiciona observacoes na memoria
adiciona_observacoes(X, Y, _) :- certeza(X,Y),!.
adiciona_observacoes(X, Y, LO) :- \+certeza(X,Y), \+ memory(X,Y,_), assert(memory(X, Y, LO)).

%Quando há apenas uma observação e uma unica posição incerta, deduz que a observação está na casa incerta
%e marca como certeza
%observacao_certeza:- findall((X,Y), (adjacente(X, Y), 
%						((\+visitado(X,Y), \+certeza(X,Y));(certeza(X,Y),memory(X,Y,ZZ),ZZ\=[])),
%						memory(X,Y,Z), Z\=[]), L), ((length(L,1),L=[(XX,YY)], assert(certeza(XX,YY)),!);true).
						
observacao_certeza:- observacao_certeza('brisa'),
						observacao_certeza('palmas'),
						observacao_certeza('passos').
						
observacao_certeza(Z):- findall((X,Y), (adjacente(X, Y), 
						((\+visitado(X,Y), \+certeza(X,Y));(certeza(X,Y),memory(X,Y,[Z]))),
						memory(X,Y,[Z])), L), ((length(L,1),L=[(XX,YY)], assert(certeza(XX,YY)),!);true).						

%Quando posição não tem observações
observacao_vazia:- adj_cand_obs(LP), observacao_vazia(LP).
observacao_vazia([]) :- !.
observacao_vazia([H|T]) :- H=(X,Y), ((memory(X,Y,[]), \+certeza(X,Y),assert(certeza(X,Y)),!);true), observacao_vazia(T).

case_perigosa(X,Y) :- certeza(X,Y), memory(X,Y,Lista), (member(brisa,Lista); member(palmas,Lista); member(passos,Lista)).

case_potencialmente_perigosa(X,Y) :- memory(X,Y,Lista), (member(brisa,Lista); member(palmas,Lista); member(passos,Lista)), \+ case_perigosa(X,Y).

%Quando posicao é visitada, atualiza memoria de posicao com a informação real do mapa 
set_real(X,Y):- ((retract(certeza(X,Y)), assert(certeza(X,Y)),!); assert(certeza(X,Y))), set_real2(X,Y),!.
set_real2(X,Y):- tile(X,Y,'P'), ((retract(memory(X,Y,_)),assert(memory(X,Y,[brisa])),!);assert(memory(X,Y,[brisa]))),!.
set_real2(X,Y):- tile(X,Y,'O'), ((retract(memory(X,Y,_)),assert(memory(X,Y,[brilho])),!);assert(memory(X,Y,[brilho]))),!.
set_real2(X,Y):- tile(X,Y,'T'), ((retract(memory(X,Y,_)),assert(memory(X,Y,[palmas])),!);assert(memory(X,Y,[palmas]))),!.
set_real2(X,Y):- ((tile(X,Y,'D'),!); tile(X,Y,'d')), ((retract(memory(X,Y,_)),assert(memory(X,Y,[passos])),!);assert(memory(X,Y,[passos]))),!.
set_real2(X,Y):- tile(X,Y,'U'), ((retract(memory(X,Y,_)),assert(memory(X,Y,[reflexo])),!);assert(memory(X,Y,[reflexo]))),!.
set_real2(X,Y):- tile(X,Y,''), ((retract(memory(X,Y,_)),assert(memory(X,Y,[])),!);assert(memory(X,Y,[]))),!.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Mostra mapa real
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
show_player(X,Y) :- posicao(X,Y, norte), write('^'),!.
show_player(X,Y) :- posicao(X,Y, oeste), write('<'),!.
show_player(X,Y) :- posicao(X,Y, leste), write('>'),!.
show_player(X,Y) :- posicao(X,Y, sul), write('v'),!.
show_player(X,Y) :- posicao(X,Y, morto), write('+'),!.

%show_position(X,Y) :- show_player(X,Y),!.
show_position(X,Y) :- (show_player(X,Y); write(' ')), tile(X,Y,Z), ((Z='', write(' '));write(Z)),!.

show_map :- map_size(_,MAX_Y), show_map(1,MAX_Y),!.
show_map(X,Y) :- Y >= 1, map_size(MAX_X,_), X =< MAX_X, show_position(X,Y), write(' | '), XX is X + 1, show_map(XX, Y),!.
show_map(X,Y) :- Y >= 1, map_size(X,_),YY is Y - 1, write(Y), nl, show_map(1, YY),!.
show_map(_,0) :- energia(E), pontuacao(P), write('E: '), write(E), write('   P: '), write(P),!.



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Mostra mapa conhecido
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

show_mem_info(X,Y) :- memory(X,Y,Z), 
		((visitado(X,Y), write('.'),!); (\+certeza(X,Y), write('?'),!); (certeza(X,Y), write('!'))),
		((member(brisa, Z), write('P'));write(' ')),
		((member(palmas, Z), write('T'));write(' ')),
		((member(brilho, Z), write('O'));write(' ')),
		((member(passos, Z), write('D'));write(' ')),
		((member(reflexo, Z), write('U'));write(' ')),!.

show_mem_info(X,Y) :- \+memory(X,Y,[]), 
			((visitado(X,Y), write('.'),!); (\+certeza(X,Y), write('?'),!); (certeza(X,Y), write('!'))),
			write('     '),!.		
		
		

show_mem_position(X,Y) :- posicao(X,Y,_), 
		((visitado(X,Y), write('.'),!); (certeza(X,Y), write('!'),!); write(' ')),
		write(' '), show_player(X,Y),
		((memory(X,Y,Z),
		((member(brilho, Z), write('O'));write(' ')),
		((member(passos, Z), write('D'));write(' ')),
		((member(reflexo, Z), write('U'));write(' ')),!);
		(write('   '),!)).

		
show_mem_position(X,Y) :- show_mem_info(X,Y),!.


show_mem :- map_size(_,MAX_Y), show_mem(1,MAX_Y),!.
show_mem(X,Y) :- Y >= 1, map_size(MAX_X,_), X =< MAX_X, show_mem_position(X,Y), write('|'), XX is X + 1, show_mem(XX, Y),!.
show_mem(X,Y) :- Y >= 1, map_size(X,_),YY is Y - 1, write(Y), nl, show_mem(1, YY),!.
show_mem(_,0) :- energia(E), pontuacao(P), write('E: '), write(E), write('   P: '), write(P),!.


ja_visitado(X,Y) :- visitado(X,Y).

case_segura(X,Y) :- certeza(X,Y), memory(X,Y,Lista), \+ member(brisa,Lista), \+ member(palmas,Lista), \+ member(passos,Lista).

%vizinho seguro que ainda nao visitei
vizinho_seguro(X,Y) :- adjacente(X,Y), case_segura(X,Y), \+ ja_visitado(X,Y).

%%direcao de uma posicao em relacao a outra
direcao_vers(X,Y,NX,NY,norte) :- NX = X, NY > Y.
direcao_vers(X,Y,NX,NY,sul) :- NX = X, NY < Y.
direcao_vers(X,Y,NX,NY,leste) :- NX > X, NY = Y.
direcao_vers(X,Y,NX,NY,oeste) :- NX < X, NY = Y.

%% Determina a acao necessaria para chegar a uma direcao
precisa_virar(Direcao, DirecaoAlvo, 'andar') :- Direcao = DirecaoAlvo.
precisa_virar(norte, leste, 'virar_direita').
precisa_virar(leste, sul, 'virar_direita').
precisa_virar(sul, oeste, 'virar_direita').
precisa_virar(oeste, norte, 'virar_direita').
precisa_virar(norte, oeste, 'virar_esquerda').
precisa_virar(oeste, sul, 'virar_esquerda').
precisa_virar(sul, leste, 'virar_esquerda').
precisa_virar(leste, norte, 'virar_esquerda').
precisa_virar(norte, sul, 'virar_direita').
precisa_virar(sul, norte, 'virar_direita').
precisa_virar(leste, oeste, 'virar_direita').
precisa_virar(oeste, leste, 'virar_direita').


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Define o risco associado a cada observacao
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
peso_risco(brisa, 1000).
peso_risco(palmas, 15).
peso_risco(passos, 50).


risco_observacao(Observacao, Risco) :- peso_risco(Observacao, Risco).
risco_lista([], 0).
risco_lista([Observacao|Resto], Risco) :- risco_observacao(Observacao, RiscoAtual), risco_lista(Resto, RiscoResto), Risco is RiscoAtual + RiscoResto.

% Com ouro para preservar, desempata possíveis poços pelo número de vizinhos
% visitados. Mais vizinhos compatíveis com brisa sugerem maior risco.
desempate(L, X, Y, N) :- tem_ouro, memberchk(brisa,L), !,
    aggregate_all(count, (adjacente_de(X,Y,A,B), visitado(A,B)), N).
desempate(_, _, _, 0).

candidato(chave(R,N), (FX,FY), (NX,NY)) :- posicao_com_potencial(FX,FY), potencial_perto_de(FX,FY,NX,NY), memory(NX,NY,L), risco_lista(L,R), desempate(L,NX,NY,N).

% Cria a lista de candidatos
lista_candidatos(Lista) :- findall(R-(FX,FY)-(NX,NY), candidato(R,(FX,FY),(NX,NY)), Lista).
melhor_alvo(FX,FY,NX,NY) :- lista_candidatos(Lista), Lista \= [], keysort(Lista, ListaOrdenada), ListaOrdenada = [_-(FX,FY)-(NX,NY)|_].

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% decisão
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
executa_acao(volta) :- ouros_coletados(N), N >= 3, !.
executa_acao('pegar') :- posicao(X,Y,_), memory(X,Y,Lista), (member(brilho,Lista); (member(reflexo,Lista), energia(E), E < 100)),!.

executa_acao(Acao) :- posicao(X,Y,Dir), vizinho_seguro(NX,NY), direcao_vers(X,Y,NX,NY,DA), precisa_virar(Dir,DA,Acao),!.
executa_acao(Acao) :- seguir_para_case_segura(Acao), !.
executa_acao(Acao) :- \+ existe_case_segura_nao_visitada, posicao(X,Y,Dir),
    melhor_alvo(FX,FY,NX,NY),
    ( (FX,FY) == (X,Y) -> Next = (NX,NY) ; busca_caminho((X,Y),(FX,FY),[_,Next|_]) ),
    Next = (TX,TY), direcao_vers(X,Y,TX,TY,DA), precisa_virar(Dir,DA,Acao),!.
executa_acao('').
