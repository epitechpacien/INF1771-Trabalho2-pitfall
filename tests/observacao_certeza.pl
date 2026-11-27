:- use_module(library(plunit)).
:- consult('../main.pl').

:- begin_tests(observacao_certeza).

test(brisa_e_palmas_mantem_pocos_possiveis) :-
    snapshot((
        prepara_mapa([(2,3,'P'), (5,2,'P'), (2,1,'T')]),
        observa_em(2,2),
        observa_em(4,2),
        observa_em(2,2),
        memory(3,2,[brisa]),
        memory(2,3,[brisa,palmas]),
        \+ certeza(3,2)
    )).

test(unico_poco_possivel_substitui_memoria_mista) :-
    snapshot((
        prepara_mapa([(2,3,'P'), (2,1,'T')]),
        set_real(2,1),
        observa_em(1,1),
        observa_em(3,1),
        observa_em(2,2),
        certeza(2,3),
        memory(2,3,[brisa])
    )).

test(poco_conhecido_conta_como_fonte_da_brisa) :-
    snapshot((
        prepara_mapa([(1,2,'P')]),
        set_real(1,2),
        assertz(user:visitado(1,2)),
        observa_em(1,1),
        memory(2,1,[brisa]),
        \+ certeza(2,1),
        observa_em(3,1),
        observa_em(1,1),
        findall(poco, certeza(1,2), [poco])
    )).

prepara_mapa(Tiles) :-
    reset_game,
    retractall(user:tile(_,_,_)),
    forall(member((X,Y,Z), Tiles), assertz(user:tile(X,Y,Z))).

observa_em(X,Y) :-
    retractall(user:posicao(_,_,_)),
    assertz(user:posicao(X,Y,norte)),
    atualiza_obs.

:- end_tests(observacao_certeza).
