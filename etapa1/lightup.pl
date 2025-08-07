:- dynamic detailed_mode_disabled/0.
:- dynamic debug_moves/0.
:- ensure_loaded('files.pl').

% ETAPA 1

%% TODO
% set_empty_board/2
% set_empty_board(+Size, -BoardOut)
% Leagă Board la o tablă de joc goală, cu latura de dimensiune Size.
% Vedeți Hints din enunț legat de posibilitățile de reprezentare.
set_empty_board(Size, board(Size, [], [])) :- Size >= 0.


%% TODO, opțional
% set_pos/4
% set_pos(+BoardIn, +Pos, +Cell, -BoardOut)
% Aceasta este un predicat ajutător, opțional, care NU este testat
% și pe care nu este obligatoriu să îl implementați.
% Predicatul leagă BoardOut la o tablă identică cu BoardIn, dar care la
% poziția Pos conține informațiile date în Cell.
% Vedeți Hints din enunț legat de posibilitățile de reprezentare.
set_pos() :- false.


%% TODO
% set_walls/3
% set_walls(+BoardIn, +Walls, -BoardOut)
% Leagă BoardOut la o tablă de joc care conține toate elementele din
% BoardIn, și de aceeași dimensiune, la care se adaugă toți pereții
% din Walls.
% Walls este o listă de perechi Poziție - Număr (e.g. (Pos, Number)),
% unde Number poate fi un număr sau valoarea ''.
% Pentru a ști dacă o valoare este număr, folosiți predicatul number/1.
% Puteți presupune că BoardIn este o tablă goală sau conține doar
% pereți, pe alte poziții decât cele specificate în Walls.
set_walls(board(Size, Old, Lights), WallsIn, board(Size, NewWalls, Lights)) :-
    append(Old, WallsIn, All),
    sort(All, NewWalls).


%% TODO
% get_board_size(+Board, -Size)
% Leagă Size la dimensiunea laturii tablei Board.
get_board_size(board(Size, _, _), Size).


%% TODO, opțional
% get_pos/3
% get_pos(+Board, +Pos, -Cell)
% Aceasta este un predicat ajutător, opțional, care NU este testat
% și pe care nu este obligatoriu să îl implementați.
% Predicatul leagă Cell la informația legată de poziția Pos, în
% tabla BoardIn.
% Vedeți Hints din enunț legat de posibilitățile de reprezentare.
get_pos() :- false.


%% TODO
% is_wall/2
% is_wall(+Board, +Pos)
% Întoarce adevărat dacă la poziția Pos din tabla Board este un perete
% (indiferent dacă este cu număr sau fără). Întoarce fals dacă la
% poziția pos nu este un perete.
is_wall(board(_, Walls, _), (X,Y)) :-
    member(((X,Y), _), Walls).


%% TODO
% is_free/2
% is_free(+Board, +Pos)
% Întoarce adevărat dacă poziția Pos din tabla Board este liberă (nu
% este perete și nu este deja o lumină acolo). Întoarce fals dacă
% poziția nu este în interiorul tablei, dacă este un perete sau dacă
% este o lumină (un bec).
is_free(Board, Pos) :-
    is_pos(Board, Pos),
    \+ is_wall(Board, Pos),
    \+ is_light(Board, Pos).


%% TODO
% is_light/2
% is_light(+Board, +Pos)
% Întoarce adevărat dacă la poziția Pos din tabla Board este un bec (o
% lumină)
is_light(board(_, _, Lights), (X,Y)) :-
    member((X,Y), Lights).


%% TODO
% get_number/3
% get_number(+Board, +Pos, -Number)
% Leagă Number la numărul de pe peretele de la poziția Pos pe tabla
% Board.
% Întoarce false dacă la poziția Pos nu este un perete.
% Întoarce false dacă la poziția Pos este un perete fără număr.
get_number(board(_, Walls, _), (X,Y), N) :-
    member(((X,Y), N), Walls),
    number(N).


%% TODO
% add_light/3
% add_light(+BoardIn, +Pos, -BoardOut)
% Leagă BoardOut la o tablă identică cu BoardIn, doar că la poziția Pos
% se adaugă un bec (o lumină).
% Nu sunt necesare verificări aici dacă Pos este liberă sau dacă este o
% poziție legală pentru un bec.
add_light(board(Size, Walls, Lights), (X,Y), board(Size, Walls, [(X,Y)|Lights])).


%% TODO
% is_pos/2
% is_pos(+Board, ?Pos)
% Dacă Pos este o variabilă legată la o pereche de coordonate, atunci
% predicatul întoarce adevărat dacă poziția este o poziție din
% interiorul hărții (X și Y sunt între 0 și Size - 1, inclusiv).
% Dacă Pos este o variabilă nelegată, atunci predicatul leagă Pos la o
% poziție validă de pe tablă. Soluții succesive vor lega Pos la toate
% pozițiile de pe tablă (Size * Size poziții).
% Hint: predicatul between/3 predefinit în prolog.
is_pos(board(Size, _, _), (X,Y)) :-
    Max is Size - 1,
    between(0, Max, X),
    between(0, Max, Y).


%% TODO
% is_lit/2
% is_lit(+Board, +Pos)
% Întoarce adevărat dacă poziția Pos de pe tabla Board este luminată.
% O poziție Pos este luminată dacă se află pe acceași linie sau coloană
% cu un bec de pe hartă, și între Pos și bec nu se află niciun perete.
% Mai precis, nu există nicio poziție WP pe hartă, pe aceeași linie /
% coloană cu Pos și cu becul (două cazuri, aceeași linie și aceeași
% coloană), astfel încât poziția WP să fie între Pos și poziția becului,
% iar la poziția WP să fie un perete.
% Hint: predicatul sorted/4, din util.pl, și operatorul de
% negare din Prolog, \+
% true dacă de la (X,Y) spre o direcție anume există lumină fără perete între
is_lit(Board, Pos) :-
    is_light(Board, Pos).

is_lit(Board, Pos) :-
    is_pos(Board, Pos),
    \+ is_wall(Board, Pos),
    directions(Dirs),
    member(Dir, Dirs),
    lit_dir(Board, Pos, Dir).

lit_dir(Board, Pos, Dir) :-
    neighbor(Pos, Dir, NextPos),
    is_pos(Board, NextPos),
    \+ is_wall(Board, NextPos),
    ( is_light(Board, NextPos);
      lit_dir(Board, NextPos, Dir)
    ).
