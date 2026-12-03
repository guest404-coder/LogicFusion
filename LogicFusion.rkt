#lang eopl


;; Sergio Andre Sánchez Ortiz - 2178692-3743 - github: sergioso22
;; Wilson Camilo Garces Zuñiga - 2310105-3743 - github: CamilinGarces
;; Nicolas Felipe Mosorongo Duarte - 2610121-3743 - github: Ninfemo
;; Igino Valencia Mateus - 2110308-3743 - github: guest404-coder


;; ============================================================================
;; GRAMATICA BNF DEL LENGUAJE
;; ============================================================================
;;
;; <programa> ::= <un-programa>
;;
;; <un-programa> ::= GLOBALS "{" {<declaracion>}* "}" PROGRAM "{" proc main "(" ")" "{" <cuerpo-proc> "}" "}"
;;
;;
;; <declaracion> ::= <dec-variable>
;;               ::= <dec-constante>
;;
;; <dec-variable> ::= <tipo> <identificador> = <expresion> <fin-declaracion>
;;
;; <dec-constante> ::= const <tipo> <identificador> = <expresion> <fin-declaracion>
;;
;;
;; <fin-declaracion> ::= <declaracion-con-punto-y-coma>
;;                   ::= <declaracion-sin-punto-y-coma>
;;
;; <declaracion-con-punto-y-coma> ::= ;
;;
;; <declaracion-sin-punto-y-coma> ::=
;;
;;
;; <tipo> ::= <tipo-entero>
;;        ::= <tipo-flotante>
;;        ::= <tipo-cadena>
;;        ::= <tipo-booleano>
;;        ::= <tipo-void>
;;        ::= <tipo-sat>
;;        ::= <tipo-proc>
;;        ::= <tipo-lista>
;;        ::= <tipo-vector>
;;        ::= <tipo-diccionario>
;;
;; <tipo-entero> ::= int
;;
;; <tipo-flotante> ::= float
;;
;; <tipo-cadena> ::= string
;;
;; <tipo-booleano> ::= bool
;;
;; <tipo-void> ::= void
;;
;; <tipo-sat> ::= sat
;;
;; <tipo-proc> ::= proc
;;
;; <tipo-lista> ::= list "<" <tipo> ">"
;;
;; <tipo-vector> ::= vector "<" <tipo> ">"
;;
;; <tipo-diccionario> ::= dict "<" <tipo> , <tipo> ">"
;;
;;
;; <expresion> ::= <exp-operacion>
;;
;; <exp-operacion> ::= <suma> {<primitiva-relacional> <suma>}* <resto-asignacion>
;;
;; <resto-asignacion> ::= <sin-asignacion>
;;                    ::= <con-asignacion>
;;
;; <sin-asignacion> ::=
;;
;; <con-asignacion> ::= <operador-asignacion> <expresion>
;;
;; <operador-asignacion> ::= <asignacion-flecha>
;;                       ::= <asignacion-igual>
;;
;; <asignacion-flecha> ::= ->
;;
;; <asignacion-igual> ::= =
;;
;; <suma> ::= <una-suma>
;;
;; <una-suma> ::= <producto> {<primitiva-aditiva> <producto>}*
;;
;; <producto> ::= <un-producto>
;;
;; <un-producto> ::= <factor> {<primitiva-multiplicativa> <factor>}*
;;
;;
;; <factor> ::= <exp-numero>
;;          ::= <exp-negativo>
;;          ::= <exp-cadena>
;;          ::= <exp-verdadero>
;;          ::= <exp-falso>
;;          ::= <exp-variable>
;;          ::= <exp-parentesis>
;;          ::= <exp-vacia>
;;          ::= <exp-primitiva-unaria>
;;          ::= <exp-primitiva-dos-argumentos>
;;          ::= <exp-vector>
;;          ::= <exp-primitiva-tres-argumentos>
;;          ::= <exp-diccionario>
;;          ::= <exp-create-dict>
;;          ::= <exp-condicional>
;;          ::= <exp-procedimiento>
;;          ::= <exp-locals>
;;          ::= <exp-block>
;;          ::= <exp-print>
;;          ::= <exp-switch>
;;          ::= <exp-fnc>
;;
;; <exp-numero> ::= <numero>
;;
;; <exp-negativo> ::= - <factor>
;;
;; <exp-cadena> ::= <texto>
;;
;; <exp-verdadero> ::= True
;;
;; <exp-falso> ::= False
;;
;; <exp-variable> ::= <identificador> { ( {<expresion>}*(,) ) }*
;;
;; <exp-parentesis> ::= ( <expresion> <resto-parentesis>
;;
;; <exp-vacia> ::= empty
;;
;; <exp-primitiva-unaria> ::= <primitiva-unaria> ( <expresion> )
;;
;; <exp-primitiva-dos-argumentos> ::= <primitiva-dos-argumentos> ( <expresion> , <expresion> )
;;
;; <exp-vector> ::= "[" {<expresion>}*(,) "]"
;;
;; <exp-primitiva-tres-argumentos> ::= <primitiva-tres-argumentos> ( <expresion> , <expresion> , <expresion> )
;;
;; <exp-diccionario> ::= "{" {<expresion> : <expresion>}*(,) "}"
;;
;; <exp-create-dict> ::= create-dict ( )
;;
;; <exp-condicional> ::= if ( <expresion> ) <rama> else <rama>
;;
;; <exp-procedimiento> ::= lambda ( {<tipo> <identificador>}*(,) ) "{" <cuerpo-proc> "}"
;;
;; <exp-locals> ::= LOCALS "{" {<declaracion>}* "}" "{" <instruccion> {<instruccion>}* "}"
;;
;; <exp-block> ::= BLOCK "{" <instruccion> {<instruccion>}* "}"
;;
;; <exp-print> ::= print ( <expresion> {, <expresion>}* )
;;
;; <exp-switch> ::= switch <expresion> "{" {case <expresion> : <rama>}* default : <rama> "}"
;;
;; <exp-fnc> ::= FNC <numero> ( <clausula> {and <clausula>}* )
;;
;;
;; <clausula> ::= <una-clausula>
;;
;; <una-clausula> ::= ( <literal> {or <literal>}* )
;;
;; <literal> ::= <literal-positivo>
;;           ::= <literal-negativo>
;;
;; <literal-positivo> ::= <numero>
;;
;; <literal-negativo> ::= - <numero>
;;
;;
;; <instruccion> ::= <instruccion-while>
;;               ::= <instruccion-for>
;;               ::= <instruccion-expresion>
;;
;; <instruccion-while> ::= while ( <expresion> ) "{" <instruccion> {<instruccion>}* "}" <fin-ciclo>
;;
;; <instruccion-for> ::= for ( <expresion> ; <expresion> ; <expresion> ) "{" <instruccion> {<instruccion>}* "}" <fin-ciclo>
;;
;; <instruccion-expresion> ::= <expresion> ;
;;
;; <fin-ciclo> ::= <con-punto-y-coma>
;;             ::= <sin-punto-y-coma>
;;
;; <con-punto-y-coma> ::= ;
;;
;; <sin-punto-y-coma> ::=
;;
;;
;; <fin-return> ::= <return-con-punto-y-coma>
;;              ::= <return-sin-punto-y-coma>
;;
;; <return-con-punto-y-coma> ::= ;
;;
;; <return-sin-punto-y-coma> ::=
;;
;;
;; <cuerpo-proc> ::= <cuerpo-return>
;;               ::= <cuerpo-if>
;;
;; <cuerpo-return> ::= return <expresion> <fin-return>
;;
;; <cuerpo-if> ::= if ( <expresion> ) "{" <cuerpo-proc> "}" else "{" <cuerpo-proc> "}"
;;
;;
;; <rama> ::= <una-rama>
;;
;; <una-rama> ::= "{" <expresion> <resto-rama> "}"
;;
;; <resto-rama> ::= <rama-con-punto-y-coma>
;;              ::= <rama-terminada>
;;
;; <rama-con-punto-y-coma> ::= ; <despues-de-punto-y-coma>
;;
;; <rama-terminada> ::=
;;
;; <despues-de-punto-y-coma> ::= <rama-otra-expresion>
;;                           ::= <rama-sin-mas>
;;
;; <rama-otra-expresion> ::= <expresion> <resto-rama>
;;
;; <rama-sin-mas> ::=
;;
;;
;; <resto-parentesis> ::= <resto-agrupacion>
;;                    ::= <resto-lista>
;;
;; <resto-agrupacion> ::= )
;;
;; <resto-lista> ::= , <expresion> {, <expresion>}* )
;;
;;
;; <primitiva-aditiva> ::= <primitiva-suma>
;;                     ::= <primitiva-resta>
;;
;; <primitiva-suma> ::= +
;;
;; <primitiva-resta> ::= -
;;
;;
;; <primitiva-multiplicativa> ::= <primitiva-multiplicacion>
;;                            ::= <primitiva-division>
;;
;; <primitiva-multiplicacion> ::= *
;;
;; <primitiva-division> ::= /
;;
;;
;; <primitiva-relacional> ::= <primitiva-igual>
;;                        ::= <primitiva-diferente>
;;                        ::= <primitiva-mayor>
;;                        ::= <primitiva-menor>
;;                        ::= <primitiva-mayor-igual>
;;                        ::= <primitiva-menor-igual>
;;
;; <primitiva-igual> ::= ==
;;
;; <primitiva-diferente> ::= !=
;;
;; <primitiva-mayor> ::= >
;;
;; <primitiva-menor> ::= <
;;
;; <primitiva-mayor-igual> ::= >=
;;
;; <primitiva-menor-igual> ::= <=
;;
;;
;; <primitiva-unaria> ::= <primitiva-add1>
;;                    ::= <primitiva-sub1>
;;                    ::= <primitiva-longitud>
;;                    ::= <primitiva-negacion>
;;                    ::= <primitiva-solve>
;;                    ::= <primitiva-vacia?>
;;                    ::= <primitiva-lista?>
;;                    ::= <primitiva-head>
;;                    ::= <primitiva-tail>
;;                    ::= <primitiva-length>
;;                    ::= <primitiva-vector?>
;;                    ::= <primitiva-make-vector>
;;                    ::= <primitiva-diccionario?>
;;                    ::= <primitiva-keys-dict>
;;                    ::= <primitiva-values-dict>
;;
;; <primitiva-add1> ::= add1
;;
;; <primitiva-sub1> ::= sub1
;;
;; <primitiva-longitud> ::= longitud
;;
;; <primitiva-negacion> ::= neg
;;
;; <primitiva-solve> ::= solve
;;
;; <primitiva-vacia?> ::= empty?
;;
;; <primitiva-lista?> ::= list?
;;
;; <primitiva-head> ::= head
;;
;; <primitiva-tail> ::= tail
;;
;; <primitiva-length> ::= length
;;
;; <primitiva-vector?> ::= vector?
;;
;; <primitiva-make-vector> ::= make-vector
;;
;; <primitiva-diccionario?> ::= dict?
;;
;; <primitiva-keys-dict> ::= keys-dict
;;
;; <primitiva-values-dict> ::= values-dict
;;
;;
;; <primitiva-dos-argumentos> ::= <primitiva-make-list>
;;                            ::= <primitiva-append>
;;                            ::= <primitiva-ref-list>
;;                            ::= <primitiva-ref-vector>
;;                            ::= <primitiva-append-vector>
;;                            ::= <primitiva-delete-val-vector>
;;                            ::= <primitiva-ref-dict>
;;                            ::= <primitiva-make-dict>
;;                            ::= <primitiva-concatenar>
;;
;; <primitiva-make-list> ::= make-list
;;
;; <primitiva-append> ::= append
;;
;; <primitiva-ref-list> ::= ref-list
;;
;; <primitiva-ref-vector> ::= ref-vector
;;
;; <primitiva-append-vector> ::= append-vector
;;
;; <primitiva-delete-val-vector> ::= delete-val-vector
;;
;; <primitiva-ref-dict> ::= ref-dict
;;
;; <primitiva-make-dict> ::= make-dict
;;
;; <primitiva-concatenar> ::= concatenar
;;
;;
;; <primitiva-tres-argumentos> ::= <primitiva-set-vector>
;;                             ::= <primitiva-insert-val-vector>
;;                             ::= <primitiva-set-dict>
;;                             ::= <primitiva-append-dict>
;;
;; <primitiva-set-vector> ::= set-vector
;;
;; <primitiva-insert-val-vector> ::= insert-val-vector
;;
;; <primitiva-set-dict> ::= set-dict
;;
;; <primitiva-append-dict> ::= append-dict
;;
;;
;; <identificador> ::= <letra> {<letra> | <digito> | _ | ?}*
;;
;; <numero> ::= <entero>
;;          ::= <flotante>
;;
;; <entero> ::= <digito> {<digito>}*
;;
;; <flotante> ::= <digito> {<digito>}* . <digito> {<digito>}*
;;
;; <texto> ::= " {<caracter>}* "
;;
;; <comentario> ::= % {<caracter>}*     (hasta el final de la linea)
;; ============================================================================





;; ============================================================================
;;  ESPECIFICACION LEXICA
;; ============================================================================
;; Con el escaner partimos el texto en tokens sin entender que significan.
;; Ej:  int a = 10;  lo partimos en  int  a  =  10  ;

;; lexica :
;; Proposito:
;; Lista de reglas del escaner para sllgen (con la comilla la volvemos datos).
(define lexica

  '(

    ;; ------------------------ ESPACIOS Y COMENTARIOS ------------------------

    ; Espacios, tabs y saltos de linea: con "whitespace" los reconocemos y con "skip" los botamos.
    (espacio-blanco (whitespace) skip)

    ; Comentario: desde % hasta el fin de la linea. Ej:  %End of Globals
    (comentario ("%" (arbno (not #\newline))) skip)

    ;; ---------------------------- IDENTIFICADORES ----------------------------

    ; Letra seguida de letras, digitos, _ o ?; con "symbol" lo volvemos simbolo. Ej: max_num
    (identificador (letter (arbno (or letter digit "_" "?"))) symbol)

    ;; ---------------------------- VALORES: NUMEROS ---------------------------

    ; Un entero; con "number" lo volvemos numero de Racket. Ej: 2024
    (numero (digit (arbno digit)) number)

    ; Un flotante, con digitos a los dos lados del punto. Ej: 3.1415
    (numero (digit (arbno digit) "." digit (arbno digit)) number)

    ; Aqui no ponemos negativos: el guion siempre es token aparte (resta o menos
    ; unario en la gramatica), asi podemos escribir  n - 1. Ej: -2.5 es - 2.5

    ;; ---------------------------- VALORES: CADENAS ---------------------------

    ; Todo lo que este entre comillas dobles; (not #\") es cualquier caracter menos ". Ej: "Hola"
    (texto ("\"" (arbno (not #\")) "\"") string)

    )
  )


;; ============================================================================
;;  ESPECIFICACION GRAMATICAL
;; ============================================================================
;; Como combinamos los tokens; cada regla termina con el nombre del constructor.
;; sllgen es LL(1): con el primer token decide la regla, por eso hicimos que casi todas
;; arranquen con palabra reservada.

;; gramatica :
;; Proposito:
;; Lista de producciones del lenguaje que le damos a sllgen para armar el arbol.
(define gramatica

  '(

    ;; ------------------------------- PROGRAMA --------------------------------

    ; GLOBALS con declaraciones (cero o mas, cualquier orden) y PROGRAM con main,
    ; cuyo cuerpo es un cuerpo-proc.
    ; Ej: GLOBALS { int a = 10; } PROGRAM { proc main () { return a; } }
    (programa ("GLOBALS" "{" (arbno declaracion) "}"
               "PROGRAM" "{" "proc" "main" "(" ")" "{" cuerpo-proc "}" "}")
              un-programa)

    ;; ------------------------------- VARIABLES -------------------------------

    ; Variable mutable: tipo nombre = valor. Los proc tambien (proc es un tipo). Ej: int a = 10;
    ; Todo el bloque comparte ambiente (como letrec), asi logramos la recursion mutua.
    (declaracion (tipo identificador "=" expresion fin-declaracion)
                 dec-variable)

    ;; ------------------------------- CONSTANTES ------------------------------

    ; Constante: igual pero con const adelante. Ej: const float pi = 3.1415;
    (declaracion ("const" tipo identificador "=" expresion fin-declaracion)
                 dec-constante)

    ;; ------------------------- FIN DE UNA DECLARACION ------------------------

    ; Dejamos el ";" final opcional (el proc con lambda no lo lleva); sin choque LL(1).
    (fin-declaracion (";")
                     declaracion-con-punto-y-coma)

    (fin-declaracion ()
                     declaracion-sin-punto-y-coma)

    ;; --------------------------------- TIPOS ---------------------------------

    ; Enteros. Ej: int a = 10;
    (tipo ("int") tipo-entero)

    ; Decimales. Ej: float pi = 3.1415;
    (tipo ("float") tipo-flotante)

    ; Texto. Ej: string nombre = "Robinson";
    (tipo ("string") tipo-cadena)

    ; True o False. Ej: bool docente = True;
    (tipo ("bool") tipo-booleano)

    ; Sin tipo fijo, no validamos nada. Ej: void sinTipo = 5;
    (tipo ("void") tipo-void)

    ; Instancia SAT. Ej: sat problema = FNC 3 ((1 or -2) and (2));
    (tipo ("sat") tipo-sat)

    ; Procedimiento, "como un tipo de dato mas". Ej: proc g = f;
    (tipo ("proc") tipo-proc)

    ;; --------------------------- TIPOS COMPUESTOS ----------------------------

    ; Adentro de < > va otro tipo, asi que podemos anidarlos: list<list<int>>.

    ; Lista inmutable de T. Ej: list<int> nums = ...;
    (tipo ("list" "<" tipo ">") tipo-lista)

    ; Vector mutable de T. Ej: vector<float> values = ...;
    (tipo ("vector" "<" tipo ">") tipo-vector)

    ; Diccionario con claves T y valores U. Ej: dict<string, int> edades = ...;
    (tipo ("dict" "<" tipo "," tipo ">") tipo-diccionario)

    ;; ----------------------- OPERACIONES Y PRECEDENCIA -----------------------

    ; Ponemos el operador en la mitad, por niveles para la precedencia (2 + 3 * 4 da 14):
    ; relacionales > suma (+ -) > producto (* /) > factor; de izquierda a derecha.

    ; Operacion y, si sigue "->" o "=", asignacion (la factorizamos por LL(1)). Ej: a -> 9
    (expresion (suma (arbno primitiva-relacional suma) resto-asignacion)
               exp-operacion)

    ; Sin asignacion: solo la operacion. Ej: count + 1
    (resto-asignacion ()
                      sin-asignacion)

    ; Con asignacion: operador y el valor nuevo. Ej: en a -> 9 es -> 9
    (resto-asignacion (operador-asignacion expresion)
                      con-asignacion)

    ; Asignamos con "->" o con "=" (adendo 5); hacen lo mismo. Ej: nums = make-list(2, nums)
    (operador-asignacion ("->")
                         asignacion-flecha)

    (operador-asignacion ("=")
                         asignacion-igual)

    ; Nivel de suma y resta. Ej: n - 1 + 2
    (suma (producto (arbno primitiva-aditiva producto))
          una-suma)

    ; Nivel de multiplicacion y division. Ej: base * height / 2
    (producto (factor (arbno primitiva-multiplicativa factor))
              un-producto)

    ;; -------------------------------- VALORES --------------------------------

    ; Desde aqui ponemos los factores: lo que puede ir como operando.

    ; Un numero entero o flotante. Ej: 10
    (factor (numero) exp-numero)

    ; Menos unario: le cambiamos el signo al factor. Ej: -5   -x   -(a + b)
    (factor ("-" factor) exp-negativo)

    ; Una cadena. Ej: "Robinson"
    (factor (texto) exp-cadena)

    ; Booleano verdadero. Ej: bool activo = True;
    (factor ("True") exp-verdadero)

    ; Booleano falso. Ej: bool activo = False;
    (factor ("False") exp-falso)

    ;; ------------------------------- VARIABLES -------------------------------
    ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

    ; Variable o invocacion (factorizamos el identificador): cero listas de args
    ; es variable, una o mas son llamadas encadenadas. Ej: a   cuadrado(4)   sumador(10)(5)
    (factor (identificador (arbno "(" (separated-list expresion ",") ")"))
            exp-variable)

    ;; ------------------------------- ASIGNACION ------------------------------

    ; La asignacion la pusimos arriba en resto-asignacion (empieza con identificador).

    ;; ------------------------ PARENTESIS Y LISTAS ----------------------------

    ; Agrupacion (a + b) o lista (1, 2, 3); comparten "(" expresion y el resto decide.
    (factor ("(" expresion resto-parentesis)
            exp-parentesis)

    ; Agrupacion: solo falta el ")". Ej: en (2 + 3) es )
    (resto-parentesis (")")
                      resto-agrupacion)

    ; Lista: dos o mas elementos con comas, (5) es agrupacion. Ej: en (1, 2, 3) es , 2 , 3 )
    (resto-parentesis ("," expresion (arbno "," expresion) ")")
                      resto-lista)

    ;; -------------------------------- LISTAS ---------------------------------

    ; La lista vacia. Ej: list<int> nums = empty;
    (factor ("empty") exp-vacia)

    ; Primitiva de dos argumentos en prefijo. Ej: append(a, b)
    (factor (primitiva-dos-argumentos "(" expresion "," expresion ")")
            exp-primitiva-dos-argumentos)

    ;; ------------------------------- VECTORES --------------------------------

    ; Vector literal entre corchetes, puede ser []. Ej: [1, 2, 3]
    (factor ("[" (separated-list expresion ",") "]")
            exp-vector)

    ; Primitiva de tres argumentos en prefijo. Ej: set-vector(v, 1, 50)
    (factor (primitiva-tres-argumentos "(" expresion "," expresion "," expresion ")")
            exp-primitiva-tres-argumentos)

    ;; ----------------------------- DICCIONARIOS ------------------------------

    ; Pares clave : valor entre llaves (dos listas paralelas), puede ser {}.
    ; Ninguna otra expresion empieza con "{". Ej: {"Juan": 25, "Ana": 30}
    (factor ("{" (separated-list expresion ":" expresion ",") "}")
            exp-diccionario)

    ; Creamos un diccionario vacio. Ej: create-dict()
    (factor ("create-dict" "(" ")")
            exp-create-dict)

    ;; --------------------------- PRIMITIVAS UNARIAS --------------------------

    ; Primitiva de un argumento en prefijo. Ej: add1(x)   longitud(nombre)
    (factor (primitiva-unaria "(" expresion ")")
            exp-primitiva-unaria)

    ;; --------------------------------- PRINT ---------------------------------

    ; print con uno o mas argumentos separados por coma. Ej: print("Cuenta : ", count)
    (factor ("print" "(" expresion (arbno "," expresion) ")")
            exp-print)

    ;; ----------------------------- CONDICIONALES -----------------------------

    ; if con las dos ramas obligatorias. Ej: if (edad >= 18) { "Mayor" } else { "Menor" }
    (factor ("if" "(" expresion ")" rama "else" rama)
            exp-condicional)

    ;; ----------------------- RAMAS DEL IF Y DEL SWITCH -----------------------

    ; Bloque de expresiones separadas por ";" (el ultimo es opcional); vale la ultima.
    ; La partimos en dos reglas para que sea LL(1). Ej: { print("si"); "Mayor" }
    (rama ("{" expresion resto-rama "}")
          una-rama)

    ; Viene un ";" y lo que sigue.
    (resto-rama (";" despues-de-punto-y-coma)
                rama-con-punto-y-coma)
    ; Viene la } que cierra la rama.
    (resto-rama ()
                rama-terminada)

    ; Despues del ";" viene otra expresion.
    (despues-de-punto-y-coma (expresion resto-rama)
                             rama-otra-expresion)
    ; Despues del ";" viene la }. Ej: { "Mayor"; }
    (despues-de-punto-y-coma ()
                             rama-sin-mas)

    ;; ----------------------------- PROCEDIMIENTOS ----------------------------

    ; lambda con parametros tipados (dos listas paralelas) y un cuerpo-proc.
    ; Ej: lambda (int x) { return (x * x); }
    (factor ("lambda" "(" (separated-list tipo identificador ",") ")"
             "{" cuerpo-proc "}")
            exp-procedimiento)

    ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

    ; La invocacion la pusimos arriba en exp-variable (empieza con identificador).

    ;; -------------------------------- LOCALS ---------------------------------

    ; Declaraciones locales (como en GLOBALS) y un cuerpo de una o mas instrucciones.
    ; Ej: LOCALS { int x = 2; int y = 3; } { print(x); (x * y); }
    (factor ("LOCALS" "{" (arbno declaracion) "}"
             "{" instruccion (arbno instruccion) "}")
            exp-locals)

    ;; -------------------------------- BLOCK ----------------------------------

    ; Secuencia de una o mas instrucciones, devolvemos la ultima (como el begin de clase).
    ; Ej: BLOCK { print("Funcion square"); (x * x); }
    (factor ("BLOCK" "{" instruccion (arbno instruccion) "}")
            exp-block)

    ;; ----------------------------- INSTRUCCIONES -----------------------------

    ; Cuerpo de BLOCK, LOCALS, while y for. Hicimos while y for instrucciones para que
    ; solo despues de ellos el ";" sea opcional sin romper LL(1).

    ;; -------------------------------- WHILE ----------------------------------

    ; Ciclo while con condicion entre parentesis y cuerpo entre llaves.
    ; Ej: while (count <= max_num) { count -> count + 1; }
    (instruccion ("while" "(" expresion ")" "{" instruccion (arbno instruccion) "}" fin-ciclo)
                 instruccion-while)

    ;; --------------------------------- FOR -----------------------------------

    ; Ciclo for: inicializacion; condicion; actualizacion, y el cuerpo.
    ; Ej: for (i -> 1; i <= num; i -> i + 1) { result -> result * i; }
    (instruccion ("for" "(" expresion ";" expresion ";" expresion ")"
                  "{" instruccion (arbno instruccion) "}" fin-ciclo)
                 instruccion-for)

    ;; ------------------------- EXPRESION CON PUNTO Y COMA --------------------

    ; Cualquier otra instruccion: una expresion con ";". Ej: count -> count + 1;
    (instruccion (expresion ";")
                 instruccion-expresion)

    ;; ---------------------------- FIN DE UN CICLO ----------------------------

    ; El ";" despues de la } del while o for es opcional.
    (fin-ciclo (";")
               con-punto-y-coma)
    (fin-ciclo ()
               sin-punto-y-coma)

    ;; ------------------------- CUERPO DE UN PROCEDIMIENTO --------------------

    ; Cuerpo de proc, lambda o main: un return. Ej: { return x * x; }
    (cuerpo-proc ("return" expresion fin-return)
                 cuerpo-return)

    ; O un if con un cuerpo-proc en cada rama (cada una con su return).
    ; Ej: { if (n <= 1) { return 1; } else { return n * factorial(n - 1); } }
    (cuerpo-proc ("if" "(" expresion ")" "{" cuerpo-proc "}"
                  "else" "{" cuerpo-proc "}")
                 cuerpo-if)

    ;; ---------------------------- FIN DE UN RETURN ---------------------------

    ; El ";" despues del return es opcional (el proyecto lo usa de las dos formas).
    (fin-return (";")
                return-con-punto-y-coma)
    (fin-return ()
                return-sin-punto-y-coma)

    ;; -------------------------------- SWITCH ---------------------------------

    ; switch con case (dos listas: valores y ramas) y default obligatorio al final.
    ; Ej: switch color { case "rojo": { "Detente" } default: { "Otro" } }
    (factor ("switch" expresion "{"
             (arbno "case" expresion ":" rama)
             "default" ":" rama
             "}")
            exp-switch)

    ;; ---------------------------- INSTANCIAS SAT -----------------------------

    ; Instancia SAT en FNC: numero de variables y clausulas unidas con and.
    ; Ej: FNC 4 ((1 or -2) and (-2 or 3) and (2))
    (factor ("FNC" numero "(" clausula (arbno "and" clausula) ")")
            exp-fnc)

    ; Clausula: literales unidos con or entre parentesis. Ej: (1 or -2 or 3)
    (clausula ("(" literal (arbno "or" literal) ")")
              una-clausula)

    ; Literal: numero positivo (la variable) o con guion (su negacion). Ej: 3   -2
    (literal (numero) literal-positivo)
    (literal ("-" numero) literal-negativo)

    ;; -------------------------- PRIMITIVAS BINARIAS --------------------------
    ; Los operadores, en los tres niveles de precedencia.

    ;; ---------------------- PRIMITIVAS BINARIAS: ADITIVAS --------------------

    ; Suma. Ej: count + 1
    (primitiva-aditiva ("+") primitiva-suma)

    ; Resta. Ej: n - 1
    (primitiva-aditiva ("-") primitiva-resta)

    ;; ------------------ PRIMITIVAS BINARIAS: MULTIPLICATIVAS -----------------

    ; Multiplicacion. Ej: x * x
    (primitiva-multiplicativa ("*") primitiva-multiplicacion)

    ; Division. Ej: area / 2
    (primitiva-multiplicativa ("/") primitiva-division)

    ;; -------------------- PRIMITIVAS BINARIAS: RELACIONALES ------------------

    ; Iguales. Ej: edad == 18
    (primitiva-relacional ("==") primitiva-igual)

    ; Distintos. Ej: color != "rojo"
    (primitiva-relacional ("!=") primitiva-diferente)

    ; Mayor. Ej: count > 0
    (primitiva-relacional (">") primitiva-mayor)

    ; Menor. Ej: edad < 13
    (primitiva-relacional ("<") primitiva-menor)

    ; Mayor o igual. Ej: edad >= 18
    (primitiva-relacional (">=") primitiva-mayor-igual)

    ; Menor o igual. Ej: count <= max_num
    (primitiva-relacional ("<=") primitiva-menor-igual)

    ;; --------------------------- PRIMITIVAS UNARIAS --------------------------

    ; Sumamos uno. Ej: add1(count)
    (primitiva-unaria ("add1") primitiva-add1)

    ; Restamos uno. Ej: sub1(count)
    (primitiva-unaria ("sub1") primitiva-sub1)

    ; Cantidad de caracteres de una cadena. Ej: longitud(nombre)
    (primitiva-unaria ("longitud") primitiva-longitud)

    ; Invertimos un booleano. Ej: neg(activo)
    (primitiva-unaria ("neg") primitiva-negacion)

    ; Resolvemos una instancia SAT, como pide el proyecto. Ej: solve(x)
    (primitiva-unaria ("solve") primitiva-solve)

    ;; --------------------- PRIMITIVAS UNARIAS DE LISTAS ----------------------
    ; Primitivas de listas de un argumento; empty? y list? son palabras reservadas.

    ; True si la lista esta vacia. Ej: empty?(nums)
    (primitiva-unaria ("empty?") primitiva-vacia?)

    ; True si el valor es lista. Ej: list?(nums)
    (primitiva-unaria ("list?") primitiva-lista?)

    ; Primer elemento. Ej: head(nums)
    (primitiva-unaria ("head") primitiva-head)

    ; La lista sin el primero. Ej: tail(nums)
    (primitiva-unaria ("tail") primitiva-tail)

    ; Cantidad de elementos. Ej: length(nums)
    (primitiva-unaria ("length") primitiva-length)

    ;; ----------------- PRIMITIVAS DE DOS ARGUMENTOS (LISTAS) -----------------

    ; Lista nueva con elem al inicio. Ej: make-list(1, empty)
    (primitiva-dos-argumentos ("make-list") primitiva-make-list)

    ; Lista nueva con los elementos de las dos. Ej: append(a, b)
    (primitiva-dos-argumentos ("append") primitiva-append)

    ; Elemento de la posicion pos, desde 0. Ej: ref-list(nums, 1)
    (primitiva-dos-argumentos ("ref-list") primitiva-ref-list)

    ;; ---------------- PRIMITIVAS DE DOS ARGUMENTOS (CADENAS) -----------------

    ; Cadena nueva con c2 pegada al final de c1. Ej: concatenar("Hola ", nombre)
    (primitiva-dos-argumentos ("concatenar") primitiva-concatenar)

    ;; -------------------- PRIMITIVAS DE VECTORES (adendo 7) ------------------

    ; True si el valor es vector. Ej: vector?(v)
    (primitiva-unaria ("vector?") primitiva-vector?)

    ; Vector de tamano n. Ej: make-vector(3)
    (primitiva-unaria ("make-vector") primitiva-make-vector)

    ; Elemento de la posicion pos. Ej: ref-vector(v, 1)
    (primitiva-dos-argumentos ("ref-vector") primitiva-ref-vector)

    ; Agregamos un valor al final. Ej: append-vector(v, 40)
    (primitiva-dos-argumentos ("append-vector") primitiva-append-vector)

    ; Eliminamos el de la posicion pos. Ej: delete-val-vector(v, 1)
    (primitiva-dos-argumentos ("delete-val-vector") primitiva-delete-val-vector)

    ; Cambiamos el de la posicion pos. Ej: set-vector(v, 1, 50)
    (primitiva-tres-argumentos ("set-vector") primitiva-set-vector)

    ; Insertamos un valor en la posicion pos. Ej: insert-val-vector(v, 1, -5)
    (primitiva-tres-argumentos ("insert-val-vector") primitiva-insert-val-vector)

    ;; ------------------ PRIMITIVAS DE DICCIONARIOS (adendo 6) ----------------

    ; True si el valor es diccionario. Ej: dict?(d)
    (primitiva-unaria ("dict?") primitiva-diccionario?)

    ; Lista de claves y de valores. keys y values no son reservadas (values lo usamos
    ; como variable); las pusimos en el ambiente-inicial. Ej: keys-dict(d)   values-dict(d)
    (primitiva-unaria ("keys-dict") primitiva-keys-dict)
    (primitiva-unaria ("values-dict") primitiva-values-dict)

    ; Valor de la clave. Ej: ref-dict(d, "edad")
    (primitiva-dos-argumentos ("ref-dict") primitiva-ref-dict)

    ; Diccionario desde una lista de claves y una de valores. Ej: make-dict(("Juan", "Ana"), (25, 30))
    (primitiva-dos-argumentos ("make-dict") primitiva-make-dict)

    ; Insertamos o cambiamos el valor de la clave. Ej: set-dict(d, "edad", 34)
    (primitiva-tres-argumentos ("set-dict") primitiva-set-dict)

    ; Agregamos un par nuevo. Ej: append-dict(d, "Luis", 18)
    (primitiva-tres-argumentos ("append-dict") primitiva-append-dict)

    )
  )


;; ============================================================================
;; TIPOS DE DATO DE LA SINTAXIS ABSTRACTA
;; ============================================================================

; Le pedimos a sllgen que construya todos los datatypes del lenguaje.
(sllgen:make-define-datatypes lexica gramatica)

;; mostrar-los-tipos :
;; Proposito:
;; -> lista : Mostramos los datatypes que arma sllgen, para ver el orden de los campos.
(define mostrar-los-tipos
  (lambda () (sllgen:list-define-datatypes lexica gramatica)))



;; ============================================================================
;;  SCANNER Y PARSER
;; ============================================================================
;; Aqui conectamos la lexica con la gramatica para poder usarlas.

;; scan&parse :
;; Proposito:
;; Recibimos el programa como cadena y devolvemos su arbol de sintaxis abstracta.
;; Ejemplo: (scan&parse "GLOBALS { } PROGRAM { proc main () { return 10; } }").
(define scan&parse
  (sllgen:make-string-parser lexica gramatica))

;; just-scan :
;; Proposito:
;; Solo partimos el texto en tokens, sin revisar la gramatica.
;; Ejemplo: (just-scan "int a = 10;") da ((int "int") (identificador a) ...).
(define just-scan
  (sllgen:make-string-scanner lexica gramatica))




;; ============================================================================
;;  VALORES DENOTADOS: REFERENCIAS
;; ============================================================================
;; Valores denotados = Ref(valores expresados): una referencia dice en que
;; posicion de que vector esta el valor de una variable (clase 16).

;; referencia :
;; Proposito:
;; Tipo de dato referencia: una posicion y el vector donde esta el valor.
(define-datatype referencia referencia?

  ; Unica variante: la posicion (desde 0) y el vector.
  (a-ref

   (posicion integer?)

   (vec vector?))

  )


;; deref :
;; Proposito:
;; ref -> valor : Devolvemos el valor guardado donde apunta la referencia.
;; Ejemplo: (deref (a-ref 1 (vector 10 4))) da 4.
(define deref

  (lambda (ref)

    (cases referencia ref

      ; Con vector-ref leemos la casilla de esa posicion.
      (a-ref (posicion vec)
             (vector-ref vec posicion))

      )

    )

  )


;; setref! :
;; Proposito:
;; ref x valor -> void : Cambiamos el valor guardado donde apunta la referencia.
;; La usamos en la asignacion ->.
;; Ejemplo: (setref! (a-ref 1 v) 99) deja v = (vector 10 99).
(define setref!

  (lambda (ref valor)

    (cases referencia ref

      ; Con vector-set! cambiamos la casilla de esa posicion.
      (a-ref (posicion vec)
             (vector-set! vec posicion valor))

      )

    )

  )




;; ============================================================================
;;  AMBIENTES
;; ============================================================================
;; Aqui guardamos las variables y los procedimientos recursivos. En cada nivel guardamos
;; sus valores en un vector y al buscar una variable devolvemos su referencia.

;; ambiente :
;; Proposito:
;; Tipo de dato ambiente: la memoria donde viven las variables del programa.
(define-datatype ambiente ambiente?

  ;; ------------------------------- VARIABLES -------------------------------

  ; El ambiente vacio, sin variables.
  (vacio)

  ; Variables encima de otro ambiente, con su tipo y si son const, porque el
  ; proyecto pide validar el tipo y no dejar modificar una const.
  (extendido

   ; Nombres de las variables. Ej: '(a b)
   (variables (list-of symbol?))

   ; Tipo declarado de cada una, en el mismo orden.
   (tipos (list-of tipo?))

   ; #t si es const, #f si la podemos modificar.
   (constantes (list-of boolean?))

   ; Los valores en un vector, para cambiarlos con setref!.
   (valores vector?)

   ; El ambiente de abajo, donde seguimos buscando.
   (ambiente-anterior ambiente?))

  )


;; ------------------------------- VARIABLES -------------------------------

;; extender-ambiente :
;; Proposito:
;; vars x tipos x consts x valores x amb -> amb : Creamos un ambiente extendido
;; con los valores pasados a vector, como el extend-env de la clase 16.
;; Ejemplo: (extender-ambiente '(a b) tipos '(#f #t) '(10 4) (vacio)).
(define extender-ambiente

  (lambda (variables tipos constantes valores amb)

    ; Con list->vector pasamos la lista de valores a un vector.
    (extendido variables tipos constantes (list->vector valores) amb)

    )

  )


;; >>>>>>>>>>>>>>>> INICIO: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<

;; extender-ambiente-recursivo :
;; Proposito:
;; declaraciones x amb -> amb : Creamos el ambiente de un bloque (GLOBALS o
;; LOCALS) como el extend-env-recursively de clase: cada closure guarda ese
;; mismo ambiente (recursion y recursion mutua). Dejamos casilla para todas las
;; declaraciones porque pueden ir en cualquier orden; las que no son
;; proc con lambda quedan con 'sin-valor y las llenamos despues en orden.
;; Ejemplo: proc cuadrado = lambda (int x) {...}  int r = cuadrado(4);
(define extender-ambiente-recursivo

  (lambda (declaraciones amb-anterior)

    ; Con make-vector creamos el vector del tamano dado, todo con 'sin-valor.
    (let ((vec (make-vector (tamano-lista declaraciones) 'sin-valor)))

      ; El ambiente nuevo; con map sacamos nombres, tipos y marcas de const.
      (let ((amb (extendido (map nombre-declaracion declaraciones)
                            (map tipo-declaracion declaraciones)
                            (map constante-declaracion? declaraciones)
                            vec
                            amb-anterior)))

        ; A cada proc con lambda le damos su closure, que guarda amb.
        (for-each

         (lambda (posicion dec)

           (if (proc-con-lambda? dec)

               ; Al evaluar el lambda en amb obtenemos la closure.
               (vector-set! vec posicion (evaluar-expresion (expresion-declaracion dec) amb))

               ; Lo demas lo llenamos en ambiente-de-declaraciones.
               #t

               ))

         ; Juntamos las posiciones 0, 1, 2, ... con las declaraciones.
         (iota (tamano-lista declaraciones)) declaraciones)

        amb

        )

      )

    )

  )


;; nombre-declaracion :
;; Proposito:
;; declaracion -> simbolo : Devolvemos el nombre que declara.
;; Ejemplo: int a = 10;  da a.
(define nombre-declaracion

  (lambda (dec)

    (cases declaracion dec
      (dec-variable (tipo-declarado nombre exp fin) nombre)
      (dec-constante (tipo-declarado nombre exp fin) nombre)
      )

    )

  )


;; tipo-declaracion :
;; Proposito:
;; declaracion -> tipo : Devolvemos el tipo declarado.
;; Ejemplo: int a = 10;  da (tipo-entero).
(define tipo-declaracion

  (lambda (dec)

    (cases declaracion dec
      (dec-variable (tipo-declarado nombre exp fin) tipo-declarado)
      (dec-constante (tipo-declarado nombre exp fin) tipo-declarado)
      )

    )

  )


;; expresion-declaracion :
;; Proposito:
;; declaracion -> exp : Devolvemos la expresion que da su valor.
;; Ejemplo: proc g = f;  da f.
(define expresion-declaracion

  (lambda (dec)

    (cases declaracion dec
      (dec-variable (tipo-declarado nombre exp fin) exp)
      (dec-constante (tipo-declarado nombre exp fin) exp)
      )

    )

  )


;; proc-con-lambda? :
;; Proposito:
;; declaracion -> bool : Revisamos si es de tipo proc y su valor es un lambda solo.
;; Esos los ponemos en el ambiente desde el comienzo, como el letrec de clase.
;; Ejemplo: proc f = lambda (int x) {...}  da #t y  proc g = f;  da #f.
(define proc-con-lambda?

  (lambda (dec)

    (and (tipo-proc? (tipo-declaracion dec))
         (lambda-sola? (expresion-declaracion dec)))

    )

  )


;; tipo-proc? :
;; Proposito:
;; tipo -> bool : Revisamos si un tipo es proc.
;; Ejemplo: (tipo-proc? (tipo-proc)) da #t.
(define tipo-proc?

  (lambda (t)

    (cases tipo t
      (tipo-proc () #t)
      (else #f)
      )

    )

  )


;; lambda-sola? :
;; Proposito:
;; exp -> bool : Revisamos si la expresion es solo un lambda, sin operadores ni
;; asignacion.
;; Ejemplo: lambda (int x) { return x; }  da #t y  sumador(10)  da #f.
(define lambda-sola?

  (lambda (exp)

    (cases expresion exp

      (exp-operacion (primera-suma prims sumas resto)

                     ; Con factor-solo sacamos el factor, o #f si hay operadores.
                     (let ((un-factor (factor-solo primera-suma prims)))

                       (if (or (eqv? un-factor #f) (con-asignacion? resto))

                           #f

                           ; Solo exp-procedimiento es un lambda.
                           (cases factor un-factor
                             (exp-procedimiento (tipos parametros cuerpo) #t)
                             (else #f)
                             )

                           )

                       )

                     )

      )

    )

  )


;; con-asignacion? :
;; Proposito:
;; resto -> bool : Revisamos si despues de la operacion viene una asignacion.
;; Ejemplo: en a -> 9 da #t y en a da #f.
(define con-asignacion?

  (lambda (resto)

    (cases resto-asignacion resto
      (con-asignacion (operador valor) #t)
      (sin-asignacion () #f)
      )

    )

  )


;; constante-declaracion? :
;; Proposito:
;; declaracion -> bool : Revisamos si la declaracion es const.
;; Ejemplo: const int MAX = 100;  da #t.
(define constante-declaracion?

  (lambda (dec)

    (cases declaracion dec
      (dec-constante (tipo-declarado nombre exp fin) #t)
      (else #f)
      )

    )

  )


;; iota :
;; Proposito:
;; N -> L : Devolvemos la lista de 0 hasta N - 1, como en la clase 16.
;; Ejemplo: (iota 3) da (0 1 2).
(define iota

  (lambda (fin)

    ; Con loop contamos desde 0 sumando 1 hasta llegar a fin.
    (let loop ((siguiente 0))

      (if (>= siguiente fin)
          '()
          (cons siguiente (loop (+ 1 siguiente))))

      )

    )

  )

;; >>>>>>>>>>>>>>>> FIN: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<<<<


;; valor? :
;; Proposito:
;; x -> bool : Revisamos si podemos guardar algo en un ambiente: siempre #t.
;; Ejemplo: (valor? "hola") da #t.
(define valor?
  (lambda (x)
    #t))


;; ------------------ VARIABLES Y PROCEDIMIENTOS RECURSIVOS ------------------

;; buscar-posicion :
;; Proposito:
;; S x L x N -> N : Buscamos en que posicion esta el simbolo S en la lista
;; de simbolos L, contando desde N. Si no esta, devolvemos #f.
;; Ejemplo: (buscar-posicion 'c '(a b c d e) 0) da 2.
(define buscar-posicion

  (lambda (simbolo lst_simbolos posicion)

    (cond

      ; Llegamos al final de la lista: no esta.
      [(null? lst_simbolos) #f]

      [else

       ; Con eqv? comparamos el primero con el simbolo buscado.
       (if (eqv? (car lst_simbolos) simbolo)

           posicion

           ; Si no es, seguimos con el resto sumando 1.
           (buscar-posicion simbolo (cdr lst_simbolos) (+ posicion 1))

           )

       ]

      )

    )

  )


;; posicion-en-nivel :
;; Proposito:
;; S x vars x valores -> N : Damos la posicion de la variable S en este nivel si YA
;; tiene valor; si sigue con 'sin-valor devolvemos #f, como si no estuviera. Asi
;; en LOCALS { int a = a + 10; } usamos la a de afuera.
;; Ejemplo: con (f r) y (vector <closure> 'sin-valor), f da 0 y r da #f.
(define posicion-en-nivel

  (lambda (simbolo variables valores)

    (let ((posicion (buscar-posicion simbolo variables 0)))

      ; La encontramos en el nivel y con vector-ref vemos que ya tiene valor.
      (if (and (number? posicion)
               (not (eqv? (vector-ref valores posicion) 'sin-valor)))

          posicion

          #f

          )

      )

    )

  )


;; apply-env-ref :
;; Proposito:
;; amb x simbolo -> ref : Buscamos la variable de arriba hacia abajo y devolvemos
;; su referencia (apply-env-ref de la clase 16).
;; Ejemplo: con a = 10 y b = 4, (apply-env-ref amb 'b) da (a-ref 1 (vector 10 4)).
(define apply-env-ref

  (lambda (amb simbolo)

    (cases ambiente amb

      ; Llegamos al vacio: la variable no existe.
      (vacio ()
             (eopl:error 'apply-env "Error, la variable no existe: ~s" simbolo))

      (extendido (variables tipos constantes valores ambiente-anterior)

                 ; Si esta en este nivel, devolvemos la referencia a su casilla.
                 (if (number? (posicion-en-nivel simbolo variables valores))

                     (a-ref (posicion-en-nivel simbolo variables valores) valores)

                     ; Si no, seguimos en el ambiente de abajo.
                     (apply-env-ref ambiente-anterior simbolo)

                     )

                 )

      )

    )

  )


;; apply-env :
;; Proposito:
;; amb x simbolo -> valor : Buscamos el valor de una variable: sacamos su
;; referencia y la leemos con deref (apply-env de la clase 16).
;; Ejemplo: con a = 10 y b = 4, (apply-env amb 'b) da 4.
(define apply-env

  (lambda (amb simbolo)

    (deref (apply-env-ref amb simbolo))

    )

  )


;; apply-env-tipo :
;; Proposito:
;; amb x simbolo -> tipo : Buscamos el tipo declarado de una variable. Lo usamos
;; en la asignacion -> para validar el tipo del valor nuevo.
;; Ejemplo: con int a = 10;  (apply-env-tipo amb 'a) da (tipo-entero).
(define apply-env-tipo

  (lambda (amb simbolo)

    (cases ambiente amb

      ; Llegamos al vacio: la variable no existe.
      (vacio ()
             (eopl:error 'apply-env "Error, la variable no existe: ~s" simbolo))

      (extendido (variables tipos constantes valores ambiente-anterior)

                 (if (number? (posicion-en-nivel simbolo variables valores))

                     ; Con list-ref sacamos el tipo de esa misma posicion.
                     (list-ref tipos (posicion-en-nivel simbolo variables valores))

                     ; Si no, seguimos en el ambiente de abajo.
                     (apply-env-tipo ambiente-anterior simbolo)

                     )

                 )

      )

    )

  )


;; apply-env-constante? :
;; Proposito:
;; amb x simbolo -> bool : Revisamos si la variable es const. Lo usamos en la
;; asignacion -> para dar error al modificar una const.
;; Ejemplo: con const float pi = 3.1415;  (apply-env-constante? amb 'pi) da #t.
(define apply-env-constante?

  (lambda (amb simbolo)

    (cases ambiente amb

      ; Llegamos al vacio: la variable no existe.
      (vacio ()
             (eopl:error 'apply-env "Error, la variable no existe: ~s" simbolo))

      (extendido (variables tipos constantes valores ambiente-anterior)

                 (if (number? (posicion-en-nivel simbolo variables valores))

                     ; Con list-ref sacamos la marca de esa misma posicion.
                     (list-ref constantes (posicion-en-nivel simbolo variables valores))

                     ; Si no, seguimos en el ambiente de abajo.
                     (apply-env-constante? ambiente-anterior simbolo)

                     )

                 )

      )

    )

  )




;; ============================================================================
;;  CONDICIONALES: VALOR DE VERDAD
;; ============================================================================

;; valor-verdadero? :
;; Proposito:
;; valor -> bool : Revisamos si una condicion (if, while, for) es verdadera. El
;; adendo 8: el 0 es falso y cualquier otro numero verdadero. True y False
;; tambien sirven; con otro valor damos error.
;; Ejemplo: (valor-verdadero? 0) da #f y (valor-verdadero? "hola") da error.
(define valor-verdadero?

  (lambda (x)

    (cond

      ; Un booleano lo usamos tal cual.
      [(boolean? x) x]

      ; Un numero es verdadero si no es cero; con zero? revisamos si es cero.
      [(number? x) (not (zero? x))]

      ; Otra cosa no es numerica, damos error.
      [else (eopl:error 'valor-verdadero?
                        "La condicion debe dar un numero o un booleano, pero dio ~a"
                        (describir-valor x))]

      )

    )

  )


;; describir-valor :
;; Proposito:
;; valor -> cadena : Decimos con palabras que clase de valor es, para los
;; mensajes de error. De vectores, diccionarios y procs solo decimos la clase.
;; Ejemplo: (describir-valor 20) da "un numero: 20".
(define describir-valor

  (lambda (valor)

    (cond

      ; Con string-append pegamos cadenas; la cadena va con sus comillas.
      [(string? valor) (string-append "una cadena: \"" valor "\"")]

      ; Con number->string volvemos el numero cadena.
      [(number? valor) (string-append "un numero: " (number->string valor))]

      ; El booleano lo mostramos como True o False.
      [(boolean? valor) (if valor "un booleano: True" "un booleano: False")]

      [(null? valor) "una lista vacia"]

      [(list? valor) "una lista"]

      [(vector-lf? valor) "un vector"]

      [(diccionario? valor) "un diccionario"]

      [(procval? valor) "un procedimiento"]

      [(instancia-sat? valor) "una instancia SAT"]

      [else "un valor que no es numero"]

      )

    )

  )


;; revisar-numero :
;; Proposito:
;; prim x valor -> num : Devolvemos el valor si es numero; si no, damos un error
;; propio con el nombre de la operacion ("Soportadas para int y float").
;; Ejemplo: (revisar-numero 'suma 4) da 4 y (revisar-numero 'suma "a") da error.
(define revisar-numero

  (lambda (primitiva valor)

    (if (number? valor)
        valor
        (eopl:error primitiva
                    "Solo se aplica a numeros (int o float) y recibio ~a"
                    (describir-valor valor)))

    )

  )


;; revisar-cadena :
;; Proposito:
;; prim x valor -> cadena : Devolvemos el valor si es cadena; si no, damos un
;; error propio. Lo usamos en longitud y concatenar.
;; Ejemplo: (revisar-cadena 'concatenar 20) da error.
(define revisar-cadena

  (lambda (primitiva valor)

    (if (string? valor)
        valor
        (eopl:error primitiva
                    "Solo recibe cadenas y recibio ~a"
                    (describir-valor valor)))

    )

  )


;; ============================================================================
;;  PRIMITIVAS BINARIAS
;; ============================================================================

;; Las hicimos en tres grupos, uno por nivel de la gramatica; los dos valores ya vienen
;; evaluados.

;; ---------------------- PRIMITIVAS BINARIAS: ADITIVAS --------------------

;; aplicar-primitiva-aditiva :
;; Proposito:
;; prim x valor1 x valor2 -> num : Hacemos la suma o la resta, revisando que
;; los dos sean numeros.
;; Ejemplo: (aplicar-primitiva-aditiva (primitiva-suma) 4 5) da 9.
(define aplicar-primitiva-aditiva

  (lambda (prim valor1 valor2)

    (cases primitiva-aditiva prim

      ; Suma. Ej: 2.5 + 1 da 3.5
      (primitiva-suma () (+ (revisar-numero 'suma valor1)
                            (revisar-numero 'suma valor2)))

      ; Resta. Ej: 4 - -5 da 9
      (primitiva-resta () (- (revisar-numero 'resta valor1)
                             (revisar-numero 'resta valor2)))

      )

    )

  )


;; ------------------ PRIMITIVAS BINARIAS: MULTIPLICATIVAS -----------------

;; aplicar-primitiva-multiplicativa :
;; Proposito:
;; prim x valor1 x valor2 -> num : Hacemos la multiplicacion o la division.
;; Ejemplo: (aplicar-primitiva-multiplicativa (primitiva-multiplicacion) 3 7) da 21.
(define aplicar-primitiva-multiplicativa

  (lambda (prim valor1 valor2)

    (cases primitiva-multiplicativa prim

      ; Multiplicacion. Ej: 3 * 7 da 21
      (primitiva-multiplicacion () (* (revisar-numero 'multiplicacion valor1)
                                      (revisar-numero 'multiplicacion valor2)))

      ; Division. Ej: 10 / 4 da 2.5
      (primitiva-division ()

                          (let ((dividendo (revisar-numero 'division valor1))
                                (divisor (revisar-numero 'division valor2)))

                            ; Con zero? vemos si el divisor es cero y damos error propio.
                            (if (zero? divisor)

                                (eopl:error 'division
                                            "No se puede dividir entre cero: ~s / ~s"
                                            dividendo divisor)

                                ; Si da exacta, devolvemos el entero.
                                (if (integer? (/ dividendo divisor))

                                    (/ dividendo divisor)

                                    ; Con exact->inexact pasamos la fraccion a decimal (5/2 -> 2.5).
                                    (exact->inexact (/ dividendo divisor))

                                    )

                                )

                            )

                          )

      )

    )

  )


;; -------------------- PRIMITIVAS BINARIAS: RELACIONALES ------------------

;; aplicar-primitiva-relacional :
;; Proposito:
;; prim x valor1 x valor2 -> bool : Hacemos una comparacion y damos True o False.
;; Tambien la usamos en los diccionarios y en el switch con primitiva-igual.
;; Ejemplo: (aplicar-primitiva-relacional (primitiva-menor) 5 9) da #t.
(define aplicar-primitiva-relacional

  (lambda (prim valor1 valor2)

    (cases primitiva-relacional prim

      ; Igual. Ej: 2 == 2.0 da #t
      (primitiva-igual ()

                       (if (and (number? valor1) (number? valor2))

                           ; Con = comparamos numeros: 2 y 2.0 son iguales.
                           (= valor1 valor2)

                           ; Con equal? comparamos cadenas o booleanos.
                           (equal? valor1 valor2)

                           )

                       )

      ; Diferente: con not invertimos el resultado de igual.
      (primitiva-diferente ()

                           (if (and (number? valor1) (number? valor2))

                               (not (= valor1 valor2))

                               (not (equal? valor1 valor2))

                               )

                           )

      ; > < >= <= funcionan con int, float y bool: con bool-a-numero volvemos
      ; False 0 y True 1 antes de comparar.

      ; Mayor. Ej: True > False da #t
      (primitiva-mayor () (> (bool-a-numero 'mayor valor1) (bool-a-numero 'mayor valor2)))

      ; Menor. Ej: 5 < 9 da #t
      (primitiva-menor () (< (bool-a-numero 'menor valor1) (bool-a-numero 'menor valor2)))

      ; Mayor o igual. Ej: 18 >= 18 da #t
      (primitiva-mayor-igual () (>= (bool-a-numero 'mayor-igual valor1) (bool-a-numero 'mayor-igual valor2)))

      ; Menor o igual. Ej: False <= 0.5 da #t
      (primitiva-menor-igual () (<= (bool-a-numero 'menor-igual valor1) (bool-a-numero 'menor-igual valor2)))

      )

    )

  )


;; bool-a-numero :
;; Proposito:
;; prim x valor -> num : Volvemos True 1 y False 0 y dejamos los numeros igual.
;; Con otro valor damos error, porque solo comparamos int, bool y float.
;; Ejemplo: (bool-a-numero 'mayor #t) da 1 y (bool-a-numero 'menor "a") da error.
(define bool-a-numero

  (lambda (primitiva valor)

    (cond

      [(boolean? valor) (if valor 1 0)]

      [(number? valor) valor]

      ; Otro valor no lo podemos comparar.
      [else (eopl:error primitiva
                        "Solo compara int, float y bool y recibio ~a"
                        (describir-valor valor))]

      )

    )

  )


;; ============================================================================
;;  PRIMITIVAS UNARIAS
;; ============================================================================

;; aplicar-primitiva-unaria :
;; Proposito:
;; prim x valor -> valor : Aplicamos una primitiva unaria a un valor ya evaluado.
;; Ejemplo: (aplicar-primitiva-unaria (primitiva-add1) 4) da 5.
(define aplicar-primitiva-unaria

  (lambda (prim valor)

    ; Con cases miramos cual primitiva unaria llego.
    (cases primitiva-unaria prim

      ; add1: le sumamos 1 al numero.
      (primitiva-add1 () (+ (revisar-numero 'add1 valor) 1))

      ; sub1: le restamos 1 al numero.
      (primitiva-sub1 () (- (revisar-numero 'sub1 valor) 1))

      ; longitud: contamos los caracteres de la cadena (string-length).
      (primitiva-longitud () (string-length (revisar-cadena 'longitud valor)))

      ; neg: invertimos el valor de verdad con la regla de valor-verdadero?.
      (primitiva-negacion () (not (valor-verdadero? valor)))

      ; solve: resolvemos la instancia SAT; con otro tipo de valor damos error.
      (primitiva-solve ()

                       ; Con instancia-sat? vemos si el valor es una instancia SAT.
                       (if (instancia-sat? valor)

                           (resolver-sat valor)

                           (eopl:error 'solve
                                       "solve debe recibir una instancia SAT y recibio ~a" (valor->texto valor))

                           )

                       )

      ;; --------------------------------- LISTAS --------------------------------

      ; empty?: True si es la lista vacia (con list? vemos si es lista, con null? si esta vacia).
      (primitiva-vacia? () (and (list? valor) (null? valor)))

      ; list?: True si el valor es una lista.
      (primitiva-lista? () (list? valor))

      ; head: devolvemos el primer elemento (car); damos error si la lista esta vacia.
      (primitiva-head ()
                      (if (null? (revisar-lista 'head valor))
                          (eopl:error 'head "La lista esta vacia")
                          (car valor)))

      ; tail: devolvemos todos menos el primero (cdr); damos error si esta vacia.
      (primitiva-tail ()
                      (if (null? (revisar-lista 'tail valor))
                          (eopl:error 'tail "La lista esta vacia")
                          (cdr valor)))

      ; length: contamos los elementos con tamano-lista.
      (primitiva-length () (tamano-lista (revisar-lista 'length valor)))

      ;; -------------------------------- VECTORES -------------------------------

      ; vector?: True si el valor es un vector de LogicFusion.
      (primitiva-vector? () (vector-lf? valor))

      ; make-vector: vector de tamano n en 'sin-inicializar (lo llenamos al guardarlo en vector<T>).
      (primitiva-make-vector ()
                             (if (and (integer? valor) (exact? valor) (>= valor 0))
                                 (crear-vector-de-racket (make-vector valor 'sin-inicializar))
                                 (eopl:error 'make-vector
                                             "El tamano debe ser un entero mayor o igual que 0 y recibio ~a"
                                             (valor->texto valor))))

      ;; ------------------------------ DICCIONARIOS -----------------------------

      ; dict?: True si el valor es un diccionario.
      (primitiva-diccionario? () (diccionario? valor))

      ; keys-dict: lista de claves; con map y car sacamos la clave de cada par.
      (primitiva-keys-dict () (map car (pares-diccionario (revisar-diccionario 'keys-dict valor))))

      ; values-dict: lista de valores; con cadr sacamos el segundo de cada par.
      (primitiva-values-dict () (map cadr (pares-diccionario (revisar-diccionario 'values-dict valor))))

      )

    )

  )


;; ============================================================================
;;  DICCIONARIOS
;; ============================================================================
;; En un diccionario guardamos una lista de pares (clave valor) en una casilla
;; mutable. Las claves son unicas y las comparamos como en == (2 = 2.0).

;; revisar-diccionario :
;; Proposito:
;; simbolo x valor -> diccionario : Devolvemos el valor si es diccionario o damos error.
;; Ejemplo: (revisar-diccionario 'keys-dict 5) da error.
(define revisar-diccionario

  (lambda (primitiva valor)

    (if (diccionario? valor)
        valor
        (eopl:error primitiva "Debe recibir un diccionario y recibio ~a" (valor->texto valor)))

    )

  )


;; misma-clave? :
;; Proposito:
;; valor x valor -> bool : Revisamos si dos claves son iguales con la regla de ==.
;; Ejemplo: (misma-clave? 2 2.0) da #t.
(define misma-clave?

  (lambda (clave1 clave2)

    (aplicar-primitiva-relacional (primitiva-igual) clave1 clave2)

    )

  )


;; buscar-par :
;; Proposito:
;; valor x L -> par o #f : Buscamos el par de la clave en la lista de pares L.
;; Ejemplo: (buscar-par "Ana" '(("Juan" 25) ("Ana" 30))) da ("Ana" 30).
(define buscar-par

  (lambda (clave pares)

    (cond

      ; No quedan pares: la clave no esta.
      [(null? pares) #f]

      ; El primer par tiene la clave: lo devolvemos.
      [(misma-clave? (car (car pares)) clave) (car pares)]

      ; Si no, buscamos en los demas.
      [else (buscar-par clave (cdr pares))]

      )

    )

  )


;; poner-par :
;; Proposito:
;; valor x valor x L -> L : Ponemos el par: si la clave estaba la cambiamos, si no va al final.
;; Ejemplo: (poner-par "Ana" 31 '(("Juan" 25) ("Ana" 30))) da (("Juan" 25) ("Ana" 31)).
(define poner-par

  (lambda (clave valor pares)

    (cond

      ; No estaba: lo agregamos al final.
      [(null? pares) (list (list clave valor))]

      ; Estaba: cambiamos su valor.
      [(misma-clave? (car (car pares)) clave) (cons (list clave valor) (cdr pares))]

      ; Si no, dejamos el primero y seguimos.
      [else (cons (car pares) (poner-par clave valor (cdr pares)))]

      )

    )

  )


;; armar-pares :
;; Proposito:
;; L x L x L -> L : Armamos los pares de claves y valores; las claves deben ser unicas.
;; Ejemplo: (armar-pares '("Juan" "Ana") '(25 30) '()) da (("Juan" 25) ("Ana" 30)).
(define armar-pares

  (lambda (claves valores pares)

    (cond

      ; No quedan claves: los pares estan listos.
      [(null? claves) pares]

      ; La clave ya estaba: damos error por repetida.
      [(not (eqv? (buscar-par (car claves) pares) #f))
       (eopl:error 'diccionario "Las claves deben ser unicas y ~a esta repetida" (valor->texto (car claves)))]

      ; Si no, agregamos el par al final y seguimos.
      [else (armar-pares (cdr claves) (cdr valores)
                         (append pares (list (list (car claves) (car valores)))))]

      )

    )

  )


;; revisar-par-diccionario :
;; Proposito:
;; simbolo x dic x valor x valor -> bool : Revisamos que la clave y el valor sean
;; de los tipos T y U del diccionario; sin tipos guardados no revisamos.
;; Ejemplo: con dict<string, int> d, (revisar-par-diccionario 'set-dict d "edad" "x") da error.
(define revisar-par-diccionario

  (lambda (primitiva d clave valor)

    (cond

      ; Sin tipos guardados: lo aceptamos.
      [(eqv? (tipo-de-diccionario d 1) #f) #t]

      ; La clave no es de tipo T: damos error.
      [(not (tipo-coincide? (tipo-de-diccionario d 1) clave))
       (eopl:error primitiva "El diccionario es dict<~a,~a> y la clave ~a no es de tipo ~a"
                   (nombre-tipo (tipo-de-diccionario d 1)) (nombre-tipo (tipo-de-diccionario d 2))
                   (valor->texto clave) (nombre-tipo (tipo-de-diccionario d 1)))]

      ; El valor no es de tipo U: damos error.
      [(not (tipo-coincide? (tipo-de-diccionario d 2) valor))
       (eopl:error primitiva "El diccionario es dict<~a,~a> y el valor ~a no es de tipo ~a"
                   (nombre-tipo (tipo-de-diccionario d 1)) (nombre-tipo (tipo-de-diccionario d 2))
                   (valor->texto valor) (nombre-tipo (tipo-de-diccionario d 2)))]

      ; Los dos coinciden: lo aceptamos.
      [else #t]

      )

    )

  )


;; ============================================================================
;;  VECTORES
;; ============================================================================
;; En un vector de LogicFusion guardamos los elementos en una casilla mutable,
;; asi que lo modificamos directamente en cada operacion. Posiciones desde 0.

;; revisar-vector :
;; Proposito:
;; simbolo x valor -> vector : Devolvemos el valor si es vector o damos error.
;; Ejemplo: (revisar-vector 'ref-vector 5) da error.
(define revisar-vector

  (lambda (primitiva valor)

    (if (vector-lf? valor)
        valor
        (eopl:error primitiva "Debe recibir un vector y recibio ~a" (valor->texto valor)))

    )

  )


;; revisar-posicion :
;; Proposito:
;; simbolo x N x N -> N : Devolvemos la posicion si esta entre 0 y el maximo o damos error.
;; Ejemplo: (revisar-posicion 'ref-vector 3 2) da error.
(define revisar-posicion

  (lambda (primitiva pos maximo)

    (if (and (integer? pos) (exact? pos) (>= pos 0) (<= pos maximo))
        pos
        (eopl:error primitiva "La posicion ~s esta fuera de rango: debe estar entre 0 y ~s"
                    pos maximo))

    )

  )


;; revisar-valor-vector :
;; Proposito:
;; simbolo x vector x valor -> valor : Revisamos que el valor respete el tipo T
;; del vector (void acepta todo); sin tipo guardado no revisamos.
;; Ejemplo: con vector<int> v, (revisar-valor-vector 'set-vector v "hola") da error.
(define revisar-valor-vector

  (lambda (primitiva v valor)

    (cond

      ; Sin tipo guardado: lo aceptamos.
      [(eqv? (tipo-de-vector v) #f) valor]

      ; El valor es de tipo T: lo aceptamos.
      [(tipo-coincide? (tipo-de-vector v) valor) valor]

      ; Si no, damos error con el tipo del vector.
      [else (eopl:error primitiva "El vector es vector<~a> y no puede guardar ~a"
                        (nombre-tipo (tipo-de-vector v)) (valor->texto valor))]

      )

    )

  )


;; lista-repetida :
;; Proposito:
;; valor x N -> L : Armamos una lista con N veces el mismo valor.
;; Ejemplo: (lista-repetida 0 3) da (0 0 0).
(define lista-repetida

  (lambda (valor n)

    (if (= n 0)
        '()
        (cons valor (lista-repetida valor (- n 1))))

    )

  )


;; reemplazar-posicion :
;; Proposito:
;; L x N x valor -> L : Armamos una lista nueva con el valor en la posicion N.
;; Ejemplo: (reemplazar-posicion '(10 20 30) 1 50) da (10 50 30).
(define reemplazar-posicion

  (lambda (lista pos valor)

    (if (= pos 0)
        (cons valor (cdr lista))
        (cons (car lista) (reemplazar-posicion (cdr lista) (- pos 1) valor)))

    )

  )


;; quitar-posicion :
;; Proposito:
;; L x N -> L : Armamos una lista nueva sin el elemento de la posicion N.
;; Ejemplo: (quitar-posicion '(10 20 30 40) 1) da (10 30 40).
(define quitar-posicion

  (lambda (lista pos)

    (if (= pos 0)
        (cdr lista)
        (cons (car lista) (quitar-posicion (cdr lista) (- pos 1))))

    )

  )


;; insertar-posicion :
;; Proposito:
;; L x N x valor -> L : Armamos una lista nueva con el valor metido en la posicion N.
;; Ejemplo: (insertar-posicion '(10 20 30 40) 1 -5) da (10 -5 20 30 40).
(define insertar-posicion

  (lambda (lista pos valor)

    (if (= pos 0)
        (cons valor lista)
        (cons (car lista) (insertar-posicion (cdr lista) (- pos 1) valor)))

    )

  )


;; aplicar-primitiva-tres-argumentos :
;; Proposito:
;; prim x valor1 x valor2 x valor3 -> valor : Cambiamos el vector o diccionario y lo devolvemos.
;; Ejemplo: con v = [10, 20, 30],
;; (aplicar-primitiva-tres-argumentos (primitiva-set-vector) v 1 50) deja [10, 50, 30].
(define aplicar-primitiva-tres-argumentos

  (lambda (prim valor1 valor2 valor3)

    (cases primitiva-tres-argumentos prim

      ; set-vector: cambiamos el elemento de pos (0 a tamano - 1) revisando el tipo.
      (primitiva-set-vector ()
                            (let ((v (revisar-vector 'set-vector valor1)))
                              (let ((pos (revisar-posicion 'set-vector valor2
                                                           (- (tamano-vector v) 1)))
                                    (nuevo (revisar-valor-vector 'set-vector v valor3)))
                                (let ((cambio (cambiar-elemento-vector! v pos nuevo)))
                                  v))))

      ; insert-val-vector: metemos val en pos y corremos los demas; armamos un vector nuevo.
      (primitiva-insert-val-vector ()
                                   (let ((v (revisar-vector 'insert-val-vector valor1)))
                                     (let ((pos (revisar-posicion 'insert-val-vector valor2
                                                                  (tamano-vector v)))
                                           (nuevo (revisar-valor-vector 'insert-val-vector v valor3)))
                                       (let ((cambio (cambiar-elementos-vector!
                                                      v
                                                      (vector-con-insertado (elementos-vector v) pos nuevo))))
                                         v))))

      ;; ------------------------------ DICCIONARIOS -----------------------------

      ; set-dict: agregamos el par o cambiamos el valor de la clave, revisando tipos.
      (primitiva-set-dict ()
                          (let ((revisado (revisar-par-diccionario 'set-dict
                                                                   (revisar-diccionario 'set-dict valor1)
                                                                   valor2 valor3)))
                            (let ((cambio (cambiar-pares-diccionario!
                                           valor1
                                           (poner-par valor2 valor3 (pares-diccionario valor1)))))
                              valor1)))

      ; append-dict: agregamos un par nuevo; si la clave ya existe damos error.
      (primitiva-append-dict ()
                             (let ((revisado (revisar-par-diccionario 'append-dict
                                                                      (revisar-diccionario 'append-dict valor1)
                                                                      valor2 valor3)))
                               (if (eqv? (buscar-par valor2 (pares-diccionario valor1)) #f)
                                   (let ((cambio (cambiar-pares-diccionario!
                                                  valor1
                                                  (poner-par valor2 valor3 (pares-diccionario valor1)))))
                                     valor1)
                                   (eopl:error 'append-dict
                                               "La clave ~a ya existe; para cambiar su valor se usa set-dict"
                                               (valor->texto valor2)))))

      )

    )

  )


;; ============================================================================
;;  LISTAS
;; ============================================================================
;; Usamos listas de Racket: con make-list, tail y append creamos listas
;; nuevas sin modificar las originales, como pide el proyecto.

;; revisar-lista :
;; Proposito:
;; simbolo x valor -> L : Devolvemos el valor si es lista (list?) o damos error.
;; Ejemplo: (revisar-lista 'head 5) da error.
(define revisar-lista

  (lambda (primitiva valor)

    (if (list? valor)
        valor
        (eopl:error primitiva "Debe recibir una lista y recibio ~a" (valor->texto valor)))

    )

  )


;; tipo-de-elementos :
;; Proposito:
;; L -> tipo : Averiguamos el tipo de los elementos mirando el contenido, en el
;; orden int, float, string, bool. Vacia o mezclada da void.
;; Ejemplo: (tipo-de-elementos '(1 2.5)) da (tipo-flotante).
(define tipo-de-elementos

  (lambda (lst)

    (cond

      ; Lista vacia: devolvemos void.
      [(null? lst) (tipo-void)]

      ; Todos enteros.
      [(todos-coinciden? (tipo-entero) lst) (tipo-entero)]

      ; Todos numeros con algun decimal (float acepta enteros).
      [(todos-coinciden? (tipo-flotante) lst) (tipo-flotante)]

      ; Todas cadenas.
      [(todos-coinciden? (tipo-cadena) lst) (tipo-cadena)]

      ; Todos booleanos.
      [(todos-coinciden? (tipo-booleano) lst) (tipo-booleano)]

      ; Tipos mezclados u otros: devolvemos void, que acepta todo.
      [else (tipo-void)]

      )

    )

  )


;; tipo-para-revisar :
;; Proposito:
;; L x tipo -> tipo : Usamos el tipo declarado list<T> o, si es #f, tipo-de-elementos.
;; Ejemplo: (tipo-para-revisar '(1 2) #f) da (tipo-entero).
(define tipo-para-revisar

  (lambda (lst tipo-declarado)

    (if (eqv? tipo-declarado #f)

        (tipo-de-elementos lst)

        tipo-declarado

        )

    )

  )


;; revisar-make-list :
;; Proposito:
;; valor x L x tipo -> L : Revisamos que el elemento sea del tipo de la lista,
;; porque "Ambos deben tener elementos del mismo tipo". Si no, damos error.
;; Ejemplo: (revisar-make-list "a" '(1 2) #f) da error.
(define revisar-make-list

  (lambda (elem lst tipo-declarado)

    ; Con let guardamos el tipo de la lista para usarlo dos veces.
    (let ((tipo-lista (tipo-para-revisar (revisar-lista 'make-list lst) tipo-declarado)))

      (if (tipo-coincide? tipo-lista elem)

          lst

          ; Con nombre-tipo escribimos el tipo como en el lenguaje.
          (eopl:error 'make-list
                      "El elemento ~a no es de tipo ~a como los elementos de ~a"
                      (valor->texto elem) (nombre-tipo tipo-lista) (valor->texto lst))

          )

      )

    )

  )


;; revisar-append :
;; Proposito:
;; L1 x L2 x tipo1 x tipo2 -> L1 : Revisamos que las listas tengan el mismo tipo
;; de elementos (en un sentido o en el otro, float acepta int). Si no, damos error.
;; Ejemplo: (revisar-append '(1 2) '("x") #f #f) da error.
(define revisar-append

  (lambda (lst1 lst2 tipo-declarado1 tipo-declarado2)

    ; Con let guardamos el tipo de cada lista.
    (let ((tipo1 (tipo-para-revisar (revisar-lista 'append lst1) tipo-declarado1))
          (tipo2 (tipo-para-revisar (revisar-lista 'append lst2) tipo-declarado2)))

      ; Aceptamos si una lista coincide con el tipo de la otra (void siempre da #t).
      (if (or (todos-coinciden? tipo1 lst2)
              (todos-coinciden? tipo2 lst1))

          lst1

          (eopl:error 'append
                      "Las listas ~a y ~a no tienen el mismo tipo de elementos: ~a y ~a"
                      (valor->texto lst1) (valor->texto lst2) (nombre-tipo tipo1) (nombre-tipo tipo2))

          )

      )

    )

  )


;; aplicar-primitiva-dos-argumentos :
;; Proposito:
;; prim x valor1 x valor2 x tipo1 x tipo2 -> valor : Aplicamos una primitiva de
;; dos argumentos. tipo1 y tipo2 (o #f) solo los usamos en make-list y append.
;; Ejemplo: (aplicar-primitiva-dos-argumentos (primitiva-ref-list) '(10 20 30) 1 #f #f) da 20.
(define aplicar-primitiva-dos-argumentos

  (lambda (prim valor1 valor2 tipo1 tipo2)

    ; Con cases miramos cual primitiva de dos argumentos llego.
    (cases primitiva-dos-argumentos prim

      ; make-list: ponemos elem al inicio de la lista con cons, revisando el tipo.
      (primitiva-make-list () (cons valor1 (revisar-make-list valor1 valor2 tipo2)))

      ; append: unimos las dos listas (append de Racket), revisando los tipos.
      (primitiva-append () (append (revisar-append valor1 valor2 tipo1 tipo2)
                                   valor2))

      ; concatenar: pegamos dos cadenas con string-append.
      (primitiva-concatenar () (string-append (revisar-cadena 'concatenar valor1)
                                              (revisar-cadena 'concatenar valor2)))

      ; ref-list: sacamos el elemento de pos con list-ref; damos error si esta fuera de rango.
      (primitiva-ref-list ()
                          (if (and (integer? valor2)
                                   (exact? valor2)
                                   (>= valor2 0)
                                   (< valor2 (tamano-lista (revisar-lista 'ref-list valor1))))
                              (list-ref valor1 valor2)
                              (eopl:error 'ref-list
                                          "La posicion ~s esta fuera de rango: la lista tiene ~s elementos"
                                          valor2 (tamano-lista (revisar-lista 'ref-list valor1)))))

      ;; -------------------------------- VECTORES -------------------------------

      ; ref-vector: sacamos el elemento de la posicion pos (0 a tamano - 1).
      (primitiva-ref-vector ()
                            (let ((v (revisar-vector 'ref-vector valor1)))
                              (elemento-vector v
                                               (revisar-posicion 'ref-vector valor2
                                                                 (- (tamano-vector v) 1)))))

      ; append-vector: agregamos el valor al final revisando el tipo; armamos un vector nuevo.
      (primitiva-append-vector ()
                               (let ((v (revisar-vector 'append-vector valor1)))
                                 (let ((nuevo (revisar-valor-vector 'append-vector v valor2)))
                                   (let ((cambio (cambiar-elementos-vector!
                                                  v
                                                  (vector-con-final (elementos-vector v) nuevo))))
                                     v))))

      ; delete-val-vector: quitamos el de pos y corremos los demas; armamos un vector nuevo.
      (primitiva-delete-val-vector ()
                                   (let ((v (revisar-vector 'delete-val-vector valor1)))
                                     (let ((pos (revisar-posicion 'delete-val-vector valor2
                                                                  (- (tamano-vector v) 1))))
                                       (let ((cambio (cambiar-elementos-vector!
                                                      v
                                                      (vector-sin-posicion (elementos-vector v) pos))))
                                         v))))

      ;; ------------------------------ DICCIONARIOS -----------------------------

      ; ref-dict: sacamos el valor de la clave (cadr del par); damos error si no existe.
      (primitiva-ref-dict ()
                          (let ((par (buscar-par valor2 (pares-diccionario (revisar-diccionario 'ref-dict valor1)))))
                            (if (eqv? par #f)
                                (eopl:error 'ref-dict "La clave ~a no existe en el diccionario" (valor->texto valor2))
                                (cadr par))))

      ; make-dict: armamos el diccionario con la lista de claves y la de valores (mismo tamano).
      (primitiva-make-dict ()
                           (if (= (tamano-lista (revisar-lista 'make-dict valor1))
                                  (tamano-lista (revisar-lista 'make-dict valor2)))
                               (crear-diccionario (armar-pares valor1 valor2 '()))
                               (eopl:error 'make-dict
                                           "Las claves y los valores deben ser del mismo tamano: ~s claves y ~s valores"
                                           (tamano-lista valor1) (tamano-lista valor2))))

      )

    )

  )




;; ============================================================================
;;  PRINT
;; ============================================================================
;; Con print mostramos uno o varios valores en una linea, saltamos y devolvemos
;; el ultimo valor. Ej: print("Cuenta : ", 3) escribe Cuenta : 3 y da 3.

;; mostrar-valor :
;; Proposito:
;; valor -> void : Escribimos un valor sin saltar de linea. Una cadena sola sale
;; sin comillas, asi print("Hola") escribe Hola; los demas valores los
;; escribimos con el texto que arma valor->texto.
;; Ejemplo: (mostrar-valor #t) escribe True y (mostrar-valor "hola") escribe hola.
(define mostrar-valor

  (lambda (valor)

    (if (string? valor)

        ; Cadena sola: la escribimos tal cual, sin comillas.
        (display valor)

        ; Otro valor: con display escribimos su texto.
        (display (valor->texto valor))

        )

    )

  )


;; valor->texto :
;; Proposito:
;; valor -> cadena : Armamos el texto de un valor como se escribe en LogicFusion:
;; los booleanos True/False, las listas (), los vectores [], los diccionarios {}
;; y las instancias SAT con FNC. Las cadenas van con comillas, asi un vector de
;; cadenas vacias sale ["", ""] y no [, ]. Tambien lo usamos en los mensajes de
;; error para no mostrar las estructuras de Racket.
;; Ejemplo: (valor->texto (list "a" #t)) da "(\"a\" True)".
(define valor->texto

  (lambda (valor)

    (cond

      ; Cadena: entre comillas; con string-append pegamos cadenas.
      [(string? valor) (string-append "\"" valor "\"")]

      ; Numero: con number->string lo volvemos cadena.
      [(number? valor) (number->string valor)]

      ; Booleano: True o False.
      [(boolean? valor) (if valor "True" "False")]

      ; Simbolo, como satisfactible en el resultado de solve: con symbol->string.
      [(symbol? valor) (symbol->string valor)]

      ; Lista vacia: ().
      [(null? valor) "()"]

      ; Lista: entre parentesis y separada por espacios.
      [(pair? valor) (string-append "(" (elementos->texto valor " ") ")")]

      ; Vector: entre corchetes y separado por comas.
      [(vector-lf? valor)
       (string-append "[" (elementos->texto (lista-de-vector valor) ", ") "]")]

      ; Diccionario: entre llaves, cada par como clave: valor.
      [(diccionario? valor)
       (string-append "{" (pares->texto (pares-diccionario valor)) "}")]

      ; Instancia SAT: como la escribimos con FNC.
      [(instancia-sat? valor) (instancia->texto valor)]

      ; Procedimiento: no mostramos la closure por dentro.
      [(procval? valor) "<proc>"]

      ; Otro valor: no deberia pasar.
      [else "<valor>"]

      )

    )

  )


;; elementos->texto :
;; Proposito:
;; L x cadena -> cadena : Pegamos el texto de cada elemento con el separador
;; entre ellos. Con una lista vacia damos "".
;; Ejemplo: (elementos->texto (list #f #t) " ") da "False True".
(define elementos->texto

  (lambda (lista separador)

    (cond

      ; No hay elementos.
      [(null? lista) ""]

      ; Es el ultimo: sin separador.
      [(null? (cdr lista)) (valor->texto (car lista))]

      ; Quedan mas: el primero, el separador y el resto.
      [else (string-append (valor->texto (car lista))
                           separador
                           (elementos->texto (cdr lista) separador))]

      )

    )

  )


;; pares->texto :
;; Proposito:
;; L -> cadena : Pegamos los pares como clave: valor, separados por ", ".
;; Ejemplo: (pares->texto '(("Juan" 25) ("Ana" 30))) da "\"Juan\": 25, \"Ana\": 30".
(define pares->texto

  (lambda (pares)

    (cond

      ; No hay pares.
      [(null? pares) ""]

      ; Armamos el primer par y, si quedan mas, ponemos coma y seguimos.
      [else (let ((par (string-append (valor->texto (car (car pares)))
                                      ": "
                                      (valor->texto (cadr (car pares))))))
              (if (null? (cdr pares))
                  par
                  (string-append par ", " (pares->texto (cdr pares)))))]

      )

    )

  )


;; instancia->texto :
;; Proposito:
;; instancia -> cadena : Escribimos la instancia SAT como en el proyecto, con
;; FNC, el numero de variables y las clausulas unidas con and.
;; Ejemplo: (una-instancia-sat 2 '((1 -2) (2))) da "FNC 2 ((1 or -2) and (2))".
(define instancia->texto

  (lambda (instancia)

    (cases instancia-sat instancia

      (una-instancia-sat (num-variables clausulas)
                         (string-append "FNC " (number->string num-variables)
                                        " (" (clausulas->texto clausulas) ")"))

      )

    )

  )


;; clausulas->texto :
;; Proposito:
;; L -> cadena : Cada clausula va entre parentesis con sus literales unidos con
;; or (usamos elementos->texto) y las clausulas van unidas con and.
;; Ejemplo: (clausulas->texto '((1 -2) (2))) da "(1 or -2) and (2)".
(define clausulas->texto

  (lambda (clausulas)

    ; La primera clausula entre parentesis.
    (let ((primera (string-append "(" (elementos->texto (car clausulas) " or ") ")")))

      (if (null? (cdr clausulas))

          ; Era la ultima.
          primera

          ; Quedan mas: las unimos con and.
          (string-append primera " and " (clausulas->texto (cdr clausulas)))

          )

      )

    )

  )


;; imprimir-valores :
;; Proposito:
;; L -> valor : Mostramos los valores en una linea, saltamos y devolvemos el ultimo.
;; Ejemplo: (imprimir-valores (list "Cuenta : " 3)) escribe Cuenta : 3 y da 3.
(define imprimir-valores

  (lambda (valores)

    ; Con let hacemos las cosas en orden: primero mostramos el primer valor.
    (let ((mostrado (mostrar-valor (car valores))))

      ; Si era el ultimo, saltamos de linea y lo devolvemos.
      (if (null? (cdr valores))

          ; Con (display "\n") saltamos de linea.
          (let ((salto (display "\n")))

            (car valores)

            )

          ; Si quedan mas, los seguimos mostrando en la misma linea.
          (imprimir-valores (cdr valores))

          )

      )

    )

  )



;; ============================================================================
;;  PROCEDIMIENTOS: CLOSURES
;; ============================================================================

;; procval :
;; Proposito:
;; Valor que guardamos al crear un lambda: una closure.
;; Ejemplo: proc doble = lambda (int x) { return (x * 2); } guarda una closure.
(define-datatype procval procval?

  ; closure: guardamos tipos, parametros, cuerpo y el ambiente donde nace el lambda.
  (closure

   ; Tipos de los parametros, en orden, para ponerlos en el ambiente al invocar.
   (tipos (list-of tipo?))

   ; Nombres de los parametros.
   (parametros (list-of symbol?))

   ; Cuerpo sin evaluar: un return o un if con un return en cada rama.
   (cuerpo cuerpo-proc?)

   ; Ambiente que existia cuando creamos el lambda.
   (amb ambiente?)))
;; ============================================================================
;;  TIPOS COMPUESTOS: COMO SE GUARDAN LAS LISTAS, VECTORES Y DICCIONARIOS
;; ============================================================================
;; Para list<T> usamos la lista de Racket (inmutable). vector<T> es un vector de Racket
;; dentro de una casilla (mutable y de tamano fijo). dict<T,U> es una lista de
;; pares (clave valor) en una casilla. A cada uno le damos su tipo para distinguirlos.

;; vector-lf :
;; Proposito:
;; Un vector de LogicFusion (lo llamamos asi para no confundirlo con los de Racket).
;; Ejemplo: (un-vector (vector (vector 10 20 30) #f)).
(define-datatype vector-lf vector-lf?

  ; Casilla de 2 posiciones: 0 = vector de Racket con los elementos, 1 = tipo T
  ; o #f. Guardamos T porque los elementos deben respetar el tipo declarado.
  (un-vector

   (casilla vector?)))


;; diccionario :
;; Proposito:
;; Un diccionario de LogicFusion.
;; Ejemplo: (un-diccionario (list->vector (list '(("Juan" 25) ("Ana" 30))))).
(define-datatype diccionario diccionario?

  ; Casilla de 3 posiciones: 0 = lista de pares, 1 = tipo T de las claves y
  ; 2 = tipo U de los valores (o #f si todavia no los sabemos).
  (un-diccionario

   (casilla vector?)))


;; crear-vector-de-racket :
;; Proposito:
;; vec -> vector-lf : Armamos un vector de LogicFusion con un vector de Racket,
;; todavia sin tipo (#f). Con vector armamos la casilla de dos posiciones.
;; Ejemplo: (crear-vector-de-racket #(10 20 30)) da (un-vector #(#(10 20 30) #f)).
(define crear-vector-de-racket

  (lambda (elementos)

    (un-vector (vector elementos #f))

    )

  )


;; crear-vector :
;; Proposito:
;; L -> vector-lf : Armamos un vector de LogicFusion con la lista L de elementos.
;; Con list->vector de Racket pasamos la lista a un vector.
;; Ejemplo: (crear-vector '(10 20 30)) da (un-vector #(#(10 20 30) #f)).
(define crear-vector

  (lambda (elementos)

    (crear-vector-de-racket (list->vector elementos))

    )

  )


;; cambiar-elementos-vector! :
;; Proposito:
;; v x vec -> void : Ponemos un vector de Racket nuevo en la casilla de v. Solo
;; en append, insert y delete, que cambian el tamano. Con vector-set! cambiamos una posicion.
;; Ejemplo: con v = [10, 20], (cambiar-elementos-vector! v #(10 20 30)) deja v = [10, 20, 30].
(define cambiar-elementos-vector!

  (lambda (v elementos)

    (cases vector-lf v

      (un-vector (casilla) (vector-set! casilla 0 elementos))

      )

    )

  )


;; tipo-de-vector :
;; Proposito:
;; v -> tipo : Devolvemos el tipo T guardado en v, o #f si todavia no tiene.
;; Ejemplo: con vector<int> v = [1, 2];  da (tipo-entero).
(define tipo-de-vector

  (lambda (v)

    (cases vector-lf v

      (un-vector (casilla) (vector-ref casilla 1))

      )

    )

  )


;; guardar-tipo-vector! :
;; Proposito:
;; v x t -> void : Guardamos el tipo t en v si todavia no tiene; si ya tiene, lo dejamos.
;; Ejemplo: en vector<int> v = [1, 2];  queda guardado (tipo-entero).
(define guardar-tipo-vector!

  (lambda (v t)

    (cases vector-lf v

      (un-vector (casilla)
                 (if (eqv? (vector-ref casilla 1) #f)
                     (vector-set! casilla 1 t)
                     #t))

      )

    )

  )


;; elementos-vector :
;; Proposito:
;; v -> vec : Devolvemos el vector de Racket con los elementos de v.
;; Con vector-ref sacamos lo que hay en una posicion (aqui la 0).
;; Ejemplo: (elementos-vector (crear-vector '(10 20 30))) da #(10 20 30).
(define elementos-vector

  (lambda (v)

    (cases vector-lf v

      (un-vector (casilla) (vector-ref casilla 0))

      )

    )

  )


;; tamano-vector :
;; Proposito:
;; v -> N : Contamos los elementos de v con vector-length.
;; Ejemplo: (tamano-vector (crear-vector '(10 20 30))) da 3.
(define tamano-vector

  (lambda (v)

    (vector-length (elementos-vector v))

    )

  )


;; elemento-vector :
;; Proposito:
;; v x pos -> valor : Sacamos el elemento de la posicion pos (empieza en 0).
;; Ejemplo: (elemento-vector v 1) con v = [10, 20, 30] da 20.
(define elemento-vector

  (lambda (v pos)

    (vector-ref (elementos-vector v) pos)

    )

  )


;; cambiar-elemento-vector! :
;; Proposito:
;; v x pos x valor -> void : Cambiamos el elemento de la posicion pos escribiendo
;; directo en el vector, asi el cambio lo ven todas las variables que lo apuntan.
;; Ejemplo: con v = [10, 20, 30], (cambiar-elemento-vector! v 1 50) deja v = [10, 50, 30].
(define cambiar-elemento-vector!

  (lambda (v pos valor)

    (vector-set! (elementos-vector v) pos valor)

    )

  )


;; lista-de-vector :
;; Proposito:
;; v -> L : Pasamos los elementos de v a una lista, para mostrarlo y revisar tipos.
;; Con vector->list pasamos un vector a lista.
;; Ejemplo: (lista-de-vector (crear-vector '(10 20))) da (10 20).
(define lista-de-vector

  (lambda (v)

    (vector->list (elementos-vector v))

    )

  )


;; copiar-posiciones! :
;; Proposito:
;; origen x desde x destino x hasta x cuantos -> bool : Copiamos "cuantos"
;; elementos leyendo desde "desde" y escribiendo desde "hasta".
;; Ejemplo: copiar 2 de #(10 20 30) desde 1 a destino en 0 deja 20 y 30 al inicio.
(define copiar-posiciones!

  (lambda (origen desde destino hasta cuantos)

    (if (= cuantos 0)

        ; No quedan por copiar.
        #t

        ; Copiamos uno y seguimos con el siguiente.
        (let ((copia (vector-set! destino hasta (vector-ref origen desde))))
          (copiar-posiciones! origen (+ desde 1) destino (+ hasta 1) (- cuantos 1))))

    )

  )


;; vector-con-final :
;; Proposito:
;; vec x valor -> vec : Damos un vector nuevo con valor al final. Con make-vector
;; lo creamos lleno con valor, asi que solo copiamos los anteriores.
;; Ejemplo: (vector-con-final #(10 20) 30) da #(10 20 30).
(define vector-con-final

  (lambda (vec valor)

    (let ((n (vector-length vec)))

      (let ((nuevo (make-vector (+ n 1) valor)))

        (let ((copia (copiar-posiciones! vec 0 nuevo 0 n)))

          nuevo)))

    )

  )


;; vector-con-insertado :
;; Proposito:
;; vec x pos x valor -> vec : Damos un vector nuevo con valor en pos; los que
;; estaban desde pos los corremos a la derecha.
;; Ejemplo: (vector-con-insertado #(10 20 30) 1 -5) da #(10 -5 20 30).
(define vector-con-insertado

  (lambda (vec pos valor)

    (let ((n (vector-length vec)))

      (let ((nuevo (make-vector (+ n 1) valor)))

        ; Los de la izquierda quedan igual.
        (let ((izquierda (copiar-posiciones! vec 0 nuevo 0 pos)))

          ; Los de pos en adelante los corremos a la derecha.
          (let ((derecha (copiar-posiciones! vec pos nuevo (+ pos 1) (- n pos))))

            nuevo))))

    )

  )


;; vector-sin-posicion :
;; Proposito:
;; vec x pos -> vec : Damos un vector nuevo sin el elemento de pos; los de la
;; derecha los corremos a la izquierda.
;; Ejemplo: (vector-sin-posicion #(10 20 30 40) 1) da #(10 30 40).
(define vector-sin-posicion

  (lambda (vec pos)

    (let ((n (vector-length vec)))

      ; Un elemento menos, lleno con 0, y luego copiamos encima.
      (let ((nuevo (make-vector (- n 1) 0)))

        ; Los de la izquierda quedan igual.
        (let ((izquierda (copiar-posiciones! vec 0 nuevo 0 pos)))

          ; Los de la derecha los corremos a la izquierda.
          (let ((derecha (copiar-posiciones! vec (+ pos 1) nuevo pos (- n pos 1))))

            nuevo))))

    )

  )


;; llenar-sin-inicializar! :
;; Proposito:
;; vec x pos x valor -> bool : Ponemos el valor inicial de T en cada posicion
;; que make-vector dejo sin valor, desde pos, sobre el mismo vector.
;; Ejemplo: en vector<int> v = make-vector(3);  deja #(0 0 0).
(define llenar-sin-inicializar!

  (lambda (vec pos valor)

    (if (= pos (vector-length vec))

        ; Ya recorrimos todas las posiciones.
        #t

        ; Si quedo sin valor le ponemos el inicial, y seguimos con la siguiente.
        (let ((cambio (if (eqv? (vector-ref vec pos) 'sin-inicializar)
                          (vector-set! vec pos valor)
                          #t)))
          (llenar-sin-inicializar! vec (+ pos 1) valor)))

    )

  )


;; crear-diccionario :
;; Proposito:
;; pares -> diccionario : Armamos un diccionario con la lista de pares, todavia
;; sin tipos (#f).
;; Ejemplo: (crear-diccionario '(("Juan" 25))) da (un-diccionario #((("Juan" 25)) #f #f)).
(define crear-diccionario

  (lambda (pares)

    (un-diccionario (list->vector (list pares #f #f)))

    )

  )


;; cambiar-pares-diccionario! :
;; Proposito:
;; d x pares -> void : Cambiamos la lista de pares de d (asi es mutable).
;; Con vector-set! cambiamos lo que hay en una posicion.
;; Ejemplo: (cambiar-pares-diccionario! d '(("Juan" 26))) deja d = {"Juan": 26}.
(define cambiar-pares-diccionario!

  (lambda (d pares)

    (cases diccionario d

      (un-diccionario (casilla) (vector-set! casilla 0 pares))

      )

    )

  )


;; tipo-de-diccionario :
;; Proposito:
;; d x posicion -> tipo : Devolvemos el tipo de las claves (1) o de los valores
;; (2) guardado en d, o #f si todavia no tiene.
;; Ejemplo: con dict<string, int> d,  (tipo-de-diccionario d 2) da (tipo-entero).
(define tipo-de-diccionario

  (lambda (d posicion)

    (cases diccionario d

      (un-diccionario (casilla) (vector-ref casilla posicion))

      )

    )

  )


;; guardar-tipos-diccionario! :
;; Proposito:
;; d x tipo-claves x tipo-valores -> void : Guardamos los tipos T y U en d si
;; todavia no tiene; si ya tiene, lo dejamos.
;; Ejemplo: en dict<string, int> d = {"Juan": 25};  quedan string e int.
(define guardar-tipos-diccionario!

  (lambda (d tipo-claves tipo-valores)

    (cases diccionario d

      (un-diccionario (casilla)
                      (if (eqv? (vector-ref casilla 1) #f)
                          (let ((claves (vector-set! casilla 1 tipo-claves)))
                            (vector-set! casilla 2 tipo-valores))
                          #t))

      )

    )

  )


;; pares-diccionario :
;; Proposito:
;; d -> pares : Devolvemos la lista de pares (clave valor) de d.
;; Ejemplo: (pares-diccionario (crear-diccionario '(("Juan" 25)))) da (("Juan" 25)).
(define pares-diccionario

  (lambda (d)

    (cases diccionario d

      (un-diccionario (casilla) (vector-ref casilla 0))

      )

    )

  )




;; ============================================================================
;;  INSTANCIAS SAT: ESTRUCTURA DE DATOS
;; ============================================================================
;; El proyecto pide una estructura propia para las instancias SAT, no cadenas.
;; Por eso les hicimos su define-datatype, como procval para los procedimientos.

;; instancia-sat :
;; Proposito:
;; El valor de un FNC: numero de variables y clausulas como listas de enteros
;; (positivo es la variable, negativo su negacion).
;; Ejemplo: FNC 2 ((1 or 2) and (-1) and (-2)) da (una-instancia-sat 2 '((1 2) (-1) (-2))).
(define-datatype instancia-sat instancia-sat?

  ; Unica variante: numero de variables y lista de clausulas.
  (una-instancia-sat

   ; Cuantas variables booleanas tiene.
   (num-variables number?)

   ; Una lista de literales por clausula.
   (clausulas (list-of (list-of number?)))))


;; clausula->literales :
;; Proposito:
;; c -> L : Pasamos una clausula del arbol de sintaxis a la lista de sus literales.
;; Ejemplo: la clausula de (1 or -2 or 3) da (1 -2 3).
(define clausula->literales

  (lambda (c)

    (cases clausula c

      ; Con cons juntamos los literales y con map pasamos cada uno a numero.
      (una-clausula (primer-literal resto-literales)
                    (map literal->numero (cons primer-literal resto-literales)))

      )

    )

  )


;; literal->numero :
;; Proposito:
;; l -> N : Pasamos un literal del arbol a numero: positivo o negativo si es negado.
;; Ejemplo: (literal->numero (literal-negativo 2)) da -2.
(define literal->numero

  (lambda (l)

    (cases literal l

      ; Positivo: el mismo numero.
      (literal-positivo (numero) numero)

      ; Negativo: le cambiamos el signo.
      (literal-negativo (numero) (- numero))

      )

    )

  )


;; ---------------------- INSTANCIAS SAT: VALIDACIONES ---------------------

;; validar-instancia-sat :
;; Proposito:
;; instancia -> instancia : Revisamos que n sea entero positivo y que los indices
;; esten entre 1 y n; si todo esta bien, devolvemos la misma instancia.
;; Ejemplo: FNC 2 ((1 or -2)) pasa; FNC 0 ((1)) y FNC 2 ((1 or 3)) dan error.
(define validar-instancia-sat

  (lambda (instancia)

    (cases instancia-sat instancia

      (una-instancia-sat (num-variables clausulas)

                         ; n debe ser entero exacto mayor que 0.
                         (if (and (integer? num-variables) (exact? num-variables) (> num-variables 0))

                             ; Revisamos los literales de todas las clausulas.
                             (let ((revisadas (validar-clausulas-sat clausulas num-variables)))

                               instancia

                               )

                             (eopl:error 'evaluar-expresion
                                         "El numero de variables de la instancia SAT debe ser un entero positivo: ~s"
                                         num-variables)

                             )

                         )

      )

    )

  )


;; validar-clausulas-sat :
;; Proposito:
;; clausulas x n -> bool : Revisamos que todos los literales de todas las
;; clausulas esten en el rango 1..n.
;; Ejemplo: (validar-clausulas-sat '((1 -2) (2)) 2) da #t.
(define validar-clausulas-sat

  (lambda (clausulas n)

    (if (null? clausulas)

        ; No quedan clausulas: todas bien.
        #t

        ; Revisamos la primera y luego las demas.
        (let ((primera (validar-literales-sat (car clausulas) n)))

          (validar-clausulas-sat (cdr clausulas) n)

          )

        )

    )

  )


;; validar-literales-sat :
;; Proposito:
;; literales x n -> bool : Revisamos que cada literal sea entero con indice (sin
;; signo) entre 1 y n; si no, damos error.
;; Ejemplo: con n = 2, (1 -2) pasa y (1 3) da error.
(define validar-literales-sat

  (lambda (literales n)

    (cond

      ; No quedan literales: todos bien.
      [(null? literales) #t]

      ; Entero con indice entre 1 y n: seguimos.
      [(and (integer? (car literales))
            (exact? (car literales))
            (>= (valor-absoluto (car literales)) 1)
            (<= (valor-absoluto (car literales)) n))
       (validar-literales-sat (cdr literales) n)]

      ; Fuera de rango: damos error.
      [else (eopl:error 'evaluar-expresion
                        "El literal ~s esta fuera de rango: los indices de las variables deben estar entre 1 y ~s"
                        (car literales) n)]

      )

    )

  )


;; valor-absoluto :
;; Proposito:
;; x -> N : Calculamos el valor absoluto de x (el indice de la variable de un literal).
;; Ejemplo: (valor-absoluto -2) da 2.
(define valor-absoluto

  (lambda (x)

    ; Si es negativo, lo restamos de 0.
    (if (< x 0) (- 0 x) x)

    )

  )


;; ----------------------- INSTANCIAS SAT: solve -----------------------------

;; resolver-sat :
;; Proposito:
;; instancia -> L : Hacemos busqueda exhaustiva y paramos en la primera asignacion que
;; sirve. Damos (satisfactible (valores)) o (insatisfactible ()). No usamos setref!.
;; Ejemplo: FNC 2 ((1 or 2) and (-1)) da (satisfactible (#f #t)).
(define resolver-sat

  (lambda (instancia)

    (cases instancia-sat instancia

      (una-instancia-sat (num-variables clausulas)

                         ; La primera asignacion que sirve, o #f.
                         (let ((asignacion (buscar-asignacion clausulas '() num-variables)))

                           (if (eqv? asignacion #f)

                               ; Ninguna sirvio.
                               (list 'insatisfactible '())

                               ; Encontramos una.
                               (list 'satisfactible asignacion)

                               )

                           )

                         )

      )

    )

  )


;; buscar-asignacion :
;; Proposito:
;; clausulas x asignacion x faltan -> L : Probamos las 2^n asignaciones dando
;; valor a las variables en orden, primero True y luego False. Damos #f si ninguna sirve.
;; Ejemplo: con n = 1 probamos (#t) y despues (#f).
(define buscar-asignacion

  (lambda (clausulas asignacion faltan)

    (if (= faltan 0)

        ; Ya estan todas: revisamos si la formula se cumple.
        (if (formula-verdadera? clausulas asignacion)
            asignacion
            #f)

        ; Probamos la siguiente con True; con append la ponemos al final.
        (let ((con-verdadero (buscar-asignacion clausulas
                                                (append asignacion (list #t))
                                                (- faltan 1))))

          ; Si con True no sirvio, probamos con False.
          (if (eqv? con-verdadero #f)
              (buscar-asignacion clausulas (append asignacion (list #f)) (- faltan 1))
              con-verdadero)

          )

        )

    )

  )


;; formula-verdadera? :
;; Proposito:
;; clausulas x asignacion -> bool : Decimos que es verdadera si TODAS las clausulas lo son.
;; Ejemplo: con (#f #t), ((1 2) (-1)) es verdadera.
(define formula-verdadera?

  (lambda (clausulas asignacion)

    (cond

      ; No quedan clausulas: todas verdaderas.
      [(null? clausulas) #t]

      ; La primera es verdadera: revisamos las demas.
      [(clausula-verdadera? (car clausulas) asignacion)
       (formula-verdadera? (cdr clausulas) asignacion)]

      ; Una falsa: la formula es falsa.
      [else #f]

      )

    )

  )


;; clausula-verdadera? :
;; Proposito:
;; literales x asignacion -> bool : Decimos que es verdadera si AL MENOS UN literal lo es.
;; Ejemplo: con (#f #t), (1 2) es verdadera.
(define clausula-verdadera?

  (lambda (literales asignacion)

    (cond

      ; No quedan literales: ninguno fue verdadero.
      [(null? literales) #f]

      ; El primero es verdadero: la clausula tambien.
      [(literal-verdadero? (car literales) asignacion) #t]

      ; Si no, revisamos los demas.
      [else (clausula-verdadera? (cdr literales) asignacion)]

      )

    )

  )


;; literal-verdadero? :
;; Proposito:
;; literal x asignacion -> bool : Al positivo le damos lo de su variable y al negativo lo
;; contrario. La variable k esta en la posicion k - 1; con list-ref la sacamos.
;; Ejemplo: con (#f #t), el literal 2 da #t y el literal -1 da #t.
(define literal-verdadero?

  (lambda (literal asignacion)

    ; El valor de la variable del literal.
    (let ((valor-variable (list-ref asignacion (- (valor-absoluto literal) 1))))

      (if (> literal 0)
          valor-variable
          (not valor-variable))

      )

    )

  )
;; ============================================================================
;;  EVALUAR EXPRESIONES
;; ============================================================================

;; ----------------------- OPERACIONES Y PRECEDENCIA -----------------------

;; evaluar-expresion :
;; Proposito:
;; exp x amb -> valor : Evaluamos una expresion buscando las variables en amb.
;; Hacemos el nivel relacional; las sumas, productos y factores van aparte.
;; Ejemplo: (evaluar-expresion <el arbol de 2 + 3 * 4> (vacio)) da 14.
(define evaluar-expresion

  (lambda (exp amb)

    (cases expresion exp

      ; Primera suma, operadores relacionales, sumas siguientes y el resto (-> o nada).
      (exp-operacion (primera-suma prims sumas resto)

                     ; Con cases miramos si despues venia un "->".
                     (cases resto-asignacion resto

                       ; Sin asignacion: hacemos las comparaciones de izquierda a derecha.
                       (sin-asignacion ()

                                       (evaluar-operaciones (evaluar-suma primera-suma amb)
                                                            prims
                                                            sumas
                                                            evaluar-suma
                                                            aplicar-primitiva-relacional
                                                            amb)

                                       )

                       ; Con asignacion (-> o =, hacen lo mismo): sacamos y cambiamos la variable.
                       (con-asignacion (operador exp-derecha)

                                       (evaluar-asignacion (variable-de-asignacion primera-suma prims)
                                                           exp-derecha
                                                           amb)

                                       )

                       )

                     )

      )

    )

  )


;; evaluar-suma :
;; Proposito:
;; suma x amb -> valor : Evaluamos el nivel de las sumas y restas.
;; Ejemplo: (evaluar-suma <el arbol de 10 - 4 - 3> (vacio)) da 3.
(define evaluar-suma

  (lambda (s amb)

    (cases suma s

      ; Primer producto, operadores (+ o -) y los productos que siguen.
      (una-suma (primer-producto prims productos)

                (evaluar-operaciones (evaluar-producto primer-producto amb)
                                     prims
                                     productos
                                     evaluar-producto
                                     aplicar-primitiva-aditiva
                                     amb)

                )

      )

    )

  )


;; evaluar-producto :
;; Proposito:
;; producto x amb -> valor : Evaluamos el nivel de las multiplicaciones y divisiones.
;; Ejemplo: (evaluar-producto <el arbol de 10 * 3 / 2> (vacio)) da 15.
(define evaluar-producto

  (lambda (p amb)

    (cases producto p

      ; Primer factor, operadores (* o /) y los factores que siguen.
      (un-producto (primer-factor prims factores)

                   (evaluar-operaciones (evaluar-factor primer-factor amb)
                                        prims
                                        factores
                                        evaluar-factor
                                        aplicar-primitiva-multiplicativa
                                        amb)

                   )

      )

    )

  )


;; evaluar-operaciones :
;; Proposito:
;; acumulado x prims x operandos x evaluar x aplicar x amb -> valor : Hacemos las
;; operaciones de un nivel de izquierda a derecha. Recibimos como argumentos las
;; funciones que evaluan y aplican, porque en Racket los procedimientos son valores.
;; Ejemplo: 10 - 4 - 3 con acumulado = 10 hace 10 - 4 = 6 y 6 - 3 = 3.
(define evaluar-operaciones

  (lambda (acumulado prims operandos evaluar-operando aplicar amb)

    ; Sin operadores, devolvemos el acumulado.
    (if (null? prims)

        acumulado

        ; Aplicamos el primer operador y seguimos; con cdr quitamos los ya usados.
        (evaluar-operaciones (aplicar (car prims)
                                      acumulado
                                      (evaluar-operando (car operandos) amb))
                             (cdr prims)
                             (cdr operandos)
                             evaluar-operando
                             aplicar
                             amb)

        )

    )

  )


;; ------------------------------- ASIGNACION ------------------------------

;; factor-solo :
;; Proposito:
;; suma x prims -> factor o #f : Si la operacion es un solo factor (sin
;; operadores de ningun nivel) devolvemos ese factor; si no, #f.
;; Ejemplo: en a da el factor a; en a + 1 da #f.
(define factor-solo

  (lambda (primera-suma prims)

    ; Con un operador relacional no es un solo factor.
    (if (null? prims)

        ; Con cases abrimos la suma para mirar sus operadores.
        (cases suma primera-suma

          (una-suma (primer-producto prims-aditivas productos)

                    ; Con un + o un -, tampoco.
                    (if (null? prims-aditivas)

                        ; Con cases abrimos el producto para mirar sus operadores.
                        (cases producto primer-producto

                          (un-producto (primer-factor prims-multiplicativas factores)

                                       ; Con un * o un /, tampoco.
                                       (if (null? prims-multiplicativas)

                                           ; Lo que queda es el factor.
                                           primer-factor

                                           #f

                                           )

                                       )

                          )

                        #f

                        )

                    )

          )

        #f

        )

    )

  )


;; variable-sola :
;; Proposito:
;; suma x prims -> simbolo o #f : Si la operacion es solo el nombre de una
;; variable (sin argumentos) devolvemos el nombre; si no, #f.
;; Ejemplo: en a da a; en a + 1, en f(2) y en 5 da #f.
(define variable-sola

  (lambda (primera-suma prims)

    ; Con let guardamos el factor, o #f si hay operadores.
    (let ((un-factor (factor-solo primera-suma prims)))

      (if (eqv? un-factor #f)

          #f

          (cases factor un-factor

            ; Con una variable sin argumentos devolvemos su nombre; f(2) da #f.
            (exp-variable (identificador lista-argumentos)

                          (if (null? lista-argumentos)
                              identificador
                              #f)

                          )

            ; Cualquier otro factor no es una variable.
            (else #f)

            )

          )

      )

    )

  )


;; variable-de-asignacion :
;; Proposito:
;; suma x prims -> simbolo : Sacamos el nombre de la variable a la izquierda del ->.
;; Como leemos el -> despues de una operacion (para seguir LL(1)), aqui
;; revisamos que sea solo un identificador; si no, damos error.
;; Ejemplo: en a -> 9 da a; en a + 1 -> 9 da error.
(define variable-de-asignacion

  (lambda (primera-suma prims)

    ; Con let guardamos el nombre para no buscarlo dos veces.
    (let ((nombre (variable-sola primera-suma prims)))

      (if (eqv? nombre #f)

          (eopl:error 'evaluar-asignacion
                      "A la izquierda de -> o de = solo puede ir el nombre de una variable")

          nombre

          )

      )

    )

  )


;; factor-de-expresion :
;; Proposito:
;; exp -> factor o #f : Si la expresion completa es un solo factor, sin
;; asignacion, devolvemos el factor; si no, #f.
;; Ejemplo: en l da el factor l; en l -> (1, 2) y en l + 1 da #f.
(define factor-de-expresion

  (lambda (exp)

    (cases expresion exp

      (exp-operacion (primera-suma prims sumas resto)

                     ; Con -> (o =) es una asignacion, no un solo factor.
                     (cases resto-asignacion resto

                       (sin-asignacion () (factor-solo primera-suma prims))

                       (con-asignacion (operador exp-derecha) #f)

                       )

                     )

      )

    )

  )


;; tipo-declarado-lista :
;; Proposito:
;; exp x amb -> tipo o #f : Buscamos con apply-env-tipo el tipo de elementos con
;; que se declaro una lista, para make-list y append. Una variable list<T> da
;; T, una void da void (sin validacion, como dice el proyecto); en make-list y
;; append lo sacamos de sus listas; lo demas da #f y miramos los elementos.
;; Ejemplo: con list<void> l, <l> y <make-list(1, l)> dan (tipo-void); <(1, 2)> da #f.
(define tipo-declarado-lista

  (lambda (exp amb)

    ; Con let guardamos el factor, o #f si la expresion tiene operadores.
    (let ((un-factor (factor-de-expresion exp)))

      (if (eqv? un-factor #f)

          #f

          (cases factor un-factor

            ; Una variable sin argumentos: buscamos su tipo declarado.
            (exp-variable (identificador lista-argumentos)

                          (if (null? lista-argumentos)

                              ; Con cases miramos con que tipo se declaro la variable.
                              (cases tipo (apply-env-tipo amb identificador)

                                ; list<T> da T.
                                (tipo-lista (tipo-elementos) tipo-elementos)

                                ; void da void.
                                (tipo-void () (tipo-void))

                                ; Otro tipo no es una lista.
                                (else #f)

                                )

                              ; Un llamado f(x): miramos el valor que da.
                              #f

                              )

                          )

            ; make-list o append: sacamos el tipo de sus listas.
            (exp-primitiva-dos-argumentos (prim exp-1 exp-2)

                                          (cases primitiva-dos-argumentos prim

                                            ; make-list(elem, lst): el tipo de lst.
                                            (primitiva-make-list () (tipo-declarado-lista exp-2 amb))

                                            ; append(lst1, lst2): el de lst1 y, si no hay, el de lst2.
                                            (primitiva-append ()
                                                              (let ((tipo1 (tipo-declarado-lista exp-1 amb)))
                                                                (if (eqv? tipo1 #f)
                                                                    (tipo-declarado-lista exp-2 amb)
                                                                    tipo1)))

                                            ; Las demas no dan una lista con tipo conocido.
                                            (else #f)

                                            )

                                          )

            ; Cualquier otro factor: miramos el valor.
            (else #f)

            )

          )

      )

    )

  )


;; evaluar-asignacion :
;; Proposito:
;; simbolo x exp x amb -> 1 : Hacemos <variable> -> <expresion>, como el set-exp de
;; la clase 16: cambiamos con setref! la casilla de la variable. Antes revisamos que
;; no sea const y que el tipo coincida (validar-tipo). Devolvemos 1.
;; Ejemplo: a -> 9 con int a = 5 deja a = 9 y da 1; a -> True da error.
(define evaluar-asignacion

  (lambda (identificador exp-derecha amb)

    ; Una variable const no se puede modificar: damos error.
    (if (apply-env-constante? amb identificador)

        (eopl:error 'evaluar-expresion
                    "La variable ~s es const y no se puede modificar" identificador)

        ; Con let primero validamos el tipo y guardamos con setref!; despues damos 1.
        (let ((cambio (setref! (apply-env-ref amb identificador)
                               (validar-tipo (apply-env-tipo amb identificador)
                                             (evaluar-expresion exp-derecha amb)
                                             identificador))))

          1

          )

        )

    )

  )


;; ------------------------------- FACTORES --------------------------------

;; evaluar-factor :
;; Proposito:
;; factor x amb -> valor : Evaluamos los operandos de abajo del todo: numeros,
;; variables, invocaciones, parentesis, if, lambda, LOCALS, FNC, etc.
;; Ejemplo: (evaluar-factor (exp-numero 5) (vacio)) da 5.
(define evaluar-factor

  (lambda (exp amb)

    (cases factor exp

      ;; -------------------------------- VALORES --------------------------------

      ; Un numero lo devolvemos tal cual.
      (exp-numero (numero) numero)

      ; Menos unario: le cambiamos el signo al factor, solo si es numero.
      (exp-negativo (exp-operando)

                    (let ((valor (evaluar-factor exp-operando amb)))

                      ; Con el - de Racket y un solo argumento cambiamos el signo.
                      (if (number? valor)
                          (- valor)
                          (eopl:error 'evaluar-expresion
                                      "El menos unario solo se aplica a numeros y recibio ~a" (valor->texto valor)))

                      )

                    )

      ; La cadena llega con comillas; con substring se las quitamos.
      (exp-cadena (texto) (substring texto 1 (- (string-length texto) 1)))

      ; True es el #t de Racket.
      (exp-verdadero () #t)

      ; False es el #f de Racket.
      (exp-falso () #f)

      ;; ------------------------------- VARIABLES -------------------------------
      ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

      ; La buscamos con apply-env; si trae argumentos, la invocamos con evaluar-invocaciones.
      (exp-variable (identificador lista-argumentos)

                    (evaluar-invocaciones (apply-env amb identificador)
                                          lista-argumentos
                                          amb)

                    )

      ;; ------------------------------- ASIGNACION ------------------------------

      ; La asignacion la hacemos en evaluar-expresion con evaluar-asignacion.

      ;; ------------------------ PARENTESIS Y LISTAS ----------------------------

      ; "(" <expresion> <resto>: el resto dice si es agrupacion o lista.
      (exp-parentesis (exp-primera resto)

                      (cases resto-parentesis resto

                        ; Agrupacion: devolvemos el valor de la expresion de adentro.
                        (resto-agrupacion ()

                                          (evaluar-expresion exp-primera amb)

                                          )

                        ; Lista: juntamos los elementos con cons y evaluamos cada uno con map.
                        (resto-lista (exp-segunda resto-exps)

                                     (map (lambda (elemento) (evaluar-expresion elemento amb))
                                          (cons exp-primera (cons exp-segunda resto-exps)))

                                     )

                        )

                      )


      ;; --------------------------- PRIMITIVAS UNARIAS --------------------------

      ; Evaluamos el operando y le aplicamos la primitiva.
      (exp-primitiva-unaria (prim exp-operando)

                            (aplicar-primitiva-unaria prim (evaluar-expresion exp-operando amb))

                            )

      ;; -------------------------------- LISTAS ---------------------------------

      ; empty: la lista vacia de Racket.
      (exp-vacia () '())

      ; Evaluamos los dos argumentos y pasamos su tipo declarado (para make-list y append).
      (exp-primitiva-dos-argumentos (prim exp-1 exp-2)

                                    (let ((valor1 (evaluar-expresion exp-1 amb))
                                          (valor2 (evaluar-expresion exp-2 amb)))

                                      (aplicar-primitiva-dos-argumentos prim valor1 valor2
                                                                        (tipo-declarado-lista exp-1 amb)
                                                                        (tipo-declarado-lista exp-2 amb))

                                      )

                                    )

      ;; ------------------------------- VECTORES --------------------------------

      ; [<exp>, ...]: con map evaluamos cada elemento y armamos un vector nuevo.
      (exp-vector (elementos)

                  (crear-vector (map (lambda (elemento) (evaluar-expresion elemento amb))
                                     elementos))

                  )

      ; Evaluamos los tres argumentos y aplicamos la primitiva.
      (exp-primitiva-tres-argumentos (prim exp-1 exp-2 exp-3)

                                     (let ((valor1 (evaluar-expresion exp-1 amb))
                                           (valor2 (evaluar-expresion exp-2 amb))
                                           (valor3 (evaluar-expresion exp-3 amb)))

                                       (aplicar-primitiva-tres-argumentos prim valor1 valor2 valor3)

                                       )

                                     )

      ;; ----------------------------- DICCIONARIOS ------------------------------

      ; {<clave>: <valor>, ...}: los evaluamos con map y los juntamos con armar-pares.
      (exp-diccionario (claves valores)

                       (crear-diccionario
                        (armar-pares (map (lambda (clave) (evaluar-expresion clave amb)) claves)
                                     (map (lambda (valor) (evaluar-expresion valor amb)) valores)
                                     '()))

                       )

      ; create-dict(): un diccionario vacio.
      (exp-create-dict () (crear-diccionario '()))

      ;; ----------------------------- CONDICIONALES -----------------------------

      ; if: evaluamos la condicion y solo la rama escogida.
      (exp-condicional (condicion rama-verdadera rama-falsa)

                       ; Con valor-verdadero? decidimos si la condicion es verdadera.
                       (if (valor-verdadero? (evaluar-expresion condicion amb))

                           (evaluar-rama rama-verdadera amb)

                           (evaluar-rama rama-falsa amb)

                           )

                       )

      ;; ----------------------------- PROCEDIMIENTOS ----------------------------

      ; lambda: no ejecutamos nada, armamos la closure con el ambiente actual.
      (exp-procedimiento (tipos parametros cuerpo)

                         (closure tipos parametros cuerpo amb)

                         )

      ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

      ; La invocacion llega como exp-variable (arriba en VARIABLES).

      ;; -------------------------------- LOCALS ---------------------------------

      ; LOCALS { <declaraciones> } { <exp>; ... }
      (exp-locals (declaraciones primera-exp resto-exps)

                  ; El proyecto pide "por lo menos una declaracion local".
                  (if (null? declaraciones)

                      (eopl:error 'evaluar-expresion
                                  "LOCALS debe tener por lo menos una declaracion local")

                      ; Evaluamos el cuerpo en orden en el ambiente local.
                      (evaluar-secuencia

                       ; Con cons juntamos la primera expresion con las demas.
                       (cons primera-exp resto-exps)

                       ;; >>>>>>>>>>>>>>>> INICIO: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<

                       ; Ambiente como en GLOBALS (tipo letrec): los proc son recursivos.
                       (ambiente-de-declaraciones declaraciones amb)

                       ;; >>>>>>>>>>>>>>>> FIN: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<<<<

                       )

                      )

                  )

      ;; -------------------------------- BLOCK ----------------------------------

      ; BLOCK { <exp>; ... }, como begin-exp: en orden, en el mismo amb, damos la ultima.
      (exp-block (primera-exp resto-exps)

                 (evaluar-secuencia (cons primera-exp resto-exps) amb)

                 )

      ;; --------------------------------- PRINT ---------------------------------

      ; print(...): evaluamos los argumentos con map y los mostramos con imprimir-valores.
      (exp-print (primera-exp resto-exps)

                 (imprimir-valores
                  (map (lambda (argumento) (evaluar-expresion argumento amb))
                       (cons primera-exp resto-exps)))

                 )

      ; El while y el for estan en evaluar-instruccion.

      ;; -------------------------------- SWITCH ---------------------------------

      ; switch: evaluamos la expresion una vez y buscamos el case con evaluar-switch.
      (exp-switch (exp valores-case cuerpos-case cuerpo-default)

                  (evaluar-switch (evaluar-expresion exp amb)
                                  valores-case cuerpos-case cuerpo-default amb)

                  )

      ;; ---------------------------- INSTANCIAS SAT -----------------------------

      ; FNC n (...): armamos la instancia-sat con sus clausulas como listas de literales.
      (exp-fnc (num-variables primera-clausula resto-clausulas)

               ; Con map pasamos cada clausula; con validar-instancia-sat revisamos n y literales.
               (validar-instancia-sat
                (una-instancia-sat num-variables
                                   (map clausula->literales
                                        (cons primera-clausula resto-clausulas))))

               )

      )

    )

  )


;; ----------------------------- INSTRUCCIONES -----------------------------

;; evaluar-instruccion :
;; Proposito:
;; ins x amb -> valor : Evaluamos una instruccion de BLOCK, LOCALS, while o for.
;; El fin-ciclo (el ";" opcional) no cambia nada, asi que no lo usamos.
;; Ejemplo: count -> count + 1;  deja count una unidad mas grande y da 1.
(define evaluar-instruccion

  (lambda (ins amb)

    (cases instruccion ins

      ;; -------------------------------- WHILE ----------------------------------

      ; while: con cons juntamos el cuerpo y con evaluar-while hacemos el ciclo en el mismo amb.
      (instruccion-while (condicion primera-ins resto-ins fin)

                         (evaluar-while condicion (cons primera-ins resto-ins) amb)

                         )

      ;; --------------------------------- FOR -----------------------------------

      ; for (<inicializacion>; <condicion>; <actualizacion>) { ... }
      (instruccion-for (inicializacion condicion actualizacion primera-ins resto-ins fin)

                       ; Paso 1: con let hacemos la inicializacion una sola vez.
                       (let ((inicio (evaluar-expresion inicializacion amb)))

                         ; Despues con evaluar-for hacemos el ciclo con el cuerpo.
                         (evaluar-for condicion actualizacion (cons primera-ins resto-ins) amb)

                         )

                       )

      ;; ------------------------- EXPRESION CON PUNTO Y COMA --------------------

      ; <expresion> ; : evaluamos la expresion.
      (instruccion-expresion (exp)

                             (evaluar-expresion exp amb)

                             )

      )

    )

  )


;; -------------------------------- WHILE ----------------------------------

;; evaluar-while :
;; Proposito:
;; condicion x cuerpo x amb -> 1 : Hacemos el while con recursion: evaluamos la
;; condicion antes de cada vuelta y, si es verdadera, el cuerpo. Solo causa
;; efectos, asi que al terminar devolvemos 1.
;; Ejemplo: con count = 1, (evaluar-while (count <= 3) (count -> count + 1) amb) deja count = 4.
(define evaluar-while

  (lambda (condicion cuerpo amb)

    ; Con valor-verdadero? usamos la misma regla del if.
    (if (valor-verdadero? (evaluar-expresion condicion amb))

        ; Con let ejecutamos el cuerpo y despues volvemos a empezar.
        (let ((vuelta (evaluar-secuencia cuerpo amb)))

          (evaluar-while condicion cuerpo amb)

          )

        ; Si es falsa, termina y da 1.
        1

        )

    )

  )


;; --------------------------------- FOR -----------------------------------

;; evaluar-for :
;; Proposito:
;; condicion x actualizacion x cuerpo x amb -> 1 : Hacemos el for con recursion,
;; con los pasos 2 a 4 del proyecto (condicion, cuerpo, actualizacion y
;; volver). Al terminar devolvemos 1.
;; Ejemplo: con i = 1, (evaluar-for (i <= 3) (i -> i + 1) cuerpo amb) deja i = 4.
(define evaluar-for

  (lambda (condicion actualizacion cuerpo amb)

    ; Paso 2: evaluamos la condicion.
    (if (valor-verdadero? (evaluar-expresion condicion amb))

        ; Si es verdadera, con let ejecutamos el cuerpo.
        (let ((vuelta (evaluar-secuencia cuerpo amb)))

          ; Paso 3: la actualizacion.
          (let ((paso (evaluar-expresion actualizacion amb)))

            ; Paso 4: volvemos a la condicion.
            (evaluar-for condicion actualizacion cuerpo amb)

            )

          )

        ; Si es falsa, termina y da 1.
        1

        )

    )

  )


;; -------------------------------- SWITCH ---------------------------------

;; evaluar-rama :
;; Proposito:
;; rama x amb -> valor : Evaluamos una rama del if o del switch. Cada rama es un
;; bloque de expresiones (adendo 8): las evaluamos en orden y damos la ultima.
;; Ejemplo: { print("rama si"); "Mayor de edad" } da "Mayor de edad".
(define evaluar-rama

  ; La llamamos una-rama-dada para no tapar el nombre del tipo rama.
  (lambda (una-rama-dada amb)

    (cases rama una-rama-dada

      ; Evaluamos la primera expresion y seguimos con el resto.
      (una-rama (exp resto)
                (evaluar-resto-rama (evaluar-expresion exp amb) resto amb))

      )

    )

  )


;; evaluar-resto-rama :
;; Proposito:
;; valor x resto x amb -> valor : Seguimos con lo que queda de una rama; si ya no
;; hay mas expresiones, damos el valor de la ultima.
;; Ejemplo: con valor = 1 y resto = "; 2" da 2.
(define evaluar-resto-rama

  (lambda (valor resto amb)

    (cases resto-rama resto

      ; Sin punto y coma: la rama termino.
      (rama-terminada () valor)

      ; Con punto y coma: puede venir otra expresion o el cierre.
      (rama-con-punto-y-coma (despues)

                             (cases despues-de-punto-y-coma despues

                               ; El ; era el ultimo: damos el ultimo valor.
                               (rama-sin-mas () valor)

                               ; Otra expresion: la evaluamos y seguimos.
                               (rama-otra-expresion (exp resto2)
                                                    (evaluar-resto-rama (evaluar-expresion exp amb) resto2 amb))

                               )

                             )

      )

    )

  )


;; evaluar-switch :
;; Proposito:
;; valor x valores x cuerpos x default x amb -> valor : Ejecutamos la rama del
;; primer case que coincide, o la del default si ninguno. Comparamos con la
;; primitiva == del lenguaje (2 y 2.0 coinciden).
;; Ejemplo: con "verde" y los case ("rojo" "verde") da la rama de "verde".
(define evaluar-switch

  (lambda (valor valores cuerpos cuerpo-default amb)

    (cond

      ; Sin case que coincida: el default.
      [(null? valores) (evaluar-rama cuerpo-default amb)]

      ; El primer case coincide: SOLO su rama.
      [(aplicar-primitiva-relacional (primitiva-igual) valor (evaluar-expresion (car valores) amb))
       (evaluar-rama (car cuerpos) amb)]

      ; Si no, seguimos con los demas (cdr).
      [else (evaluar-switch valor (cdr valores) (cdr cuerpos) cuerpo-default amb)]

      )

    )

  )


;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

;; evaluar-invocaciones :
;; Proposito:
;; valor x listas-args x amb -> valor : Invocamos el valor con cada lista de
;; argumentos, de izquierda a derecha, como el app-exp de clase.
;; Ejemplo: (evaluar-invocaciones <closure de sumador> '((10) (5)) amb) da 15.
(define evaluar-invocaciones

  (lambda (valor lista-argumentos amb)

    ; Si no quedan listas de argumentos, devolvemos el valor.
    (if (null? lista-argumentos)

        valor

        ; Con let guardamos los argumentos de la primera lista (car) ya evaluados.
        (let

            (

             ; Con map evaluamos cada argumento, como el eval-rands de clase.
             (args (map (lambda (operando) (evaluar-expresion operando amb))
                        (car lista-argumentos)))

             )

          ; Con procval? revisamos que sea un procedimiento.
          (if (procval? valor)

              ; Lo aplicamos e invocamos lo que da con las listas que quedan (cdr).
              (evaluar-invocaciones (aplicar-procedimiento valor args)
                                    (cdr lista-argumentos)
                                    amb)

              ; Si no es procedimiento, damos error.
              (eopl:error 'evaluar-invocaciones
                          "No se puede invocar porque no es un procedimiento: ~a" (valor->texto valor))

              )

          )

        )

    )

  )


;; validar-argumentos :
;; Proposito:
;; tipos x args x parametros -> args : Revisamos que cada argumento coincida con
;; el tipo de su parametro, como pide el proyecto al crear variables y como
;; el type-of-application de la Clase19. Usamos validar-tipo.
;; Ejemplo: (validar-argumentos (list (tipo-entero)) '(21) '(x)) da (21).
(define validar-argumentos

  (lambda (tipos args parametros)

    ; Con map recorremos las tres listas a la vez, como el for-each de clase.
    (map validar-tipo tipos args parametros)

    )

  )


;; evaluar-cuerpo :
;; Proposito:
;; cuerpo x amb -> valor : Evaluamos el cuerpo de un proc, lambda o main (un
;; return o un if con un return en cada rama).
;; Ejemplo: return x * x;  con x = 4 da 16.
(define evaluar-cuerpo

  (lambda (cuerpo amb)

    (cases cuerpo-proc cuerpo

      ; return <exp>: damos el valor de la expresion (fin no lo usamos).
      (cuerpo-return (exp fin)

                     (evaluar-expresion exp amb)

                     )

      ; if: como exp-condicional, pero las ramas son cuerpos.
      (cuerpo-if (condicion cuerpo-verdadero cuerpo-falso)

                 ; Con valor-verdadero? decidimos si la condicion es verdadera.
                 (if (valor-verdadero? (evaluar-expresion condicion amb))

                     (evaluar-cuerpo cuerpo-verdadero amb)

                     (evaluar-cuerpo cuerpo-falso amb)

                     )

                 )

      )

    )

  )


;; aplicar-procedimiento :
;; Proposito:
;; closure x args -> valor : Ejecutamos una closure con los argumentos ya evaluados.
;; Ejemplo: la closure de doble con args = (21) da 42.
(define aplicar-procedimiento

  (lambda (proc args)

    ; Con cases abrimos la closure para sacar sus cuatro casillas.
    (cases procval proc

      (closure (tipos parametros cuerpo amb)

               ; Revisamos que haya tantos argumentos como parametros.
               (if (= (tamano-lista parametros) (tamano-lista args))

                   ; Cuerpo en el amb de la closure, con los parametros validados y no const.
                   (evaluar-cuerpo cuerpo
                                   (extender-ambiente parametros
                                                      tipos
                                                      (map (lambda (parametro) #f) parametros)
                                                      (validar-argumentos tipos args parametros)
                                                      amb))

                   ; Si no coinciden, damos error, como en el Taller III.
                   (eopl:error 'aplicar-procedimiento
                               "El procedimiento espera ~s argumentos y recibio ~s"
                               (tamano-lista parametros) (tamano-lista args))

                   )

               )

      )

    )

  )


;; tamano-lista :
;; Proposito:
;; L -> N : Contamos los elementos de la lista L, como en el Taller III.
;; Ejemplo: (tamano-lista '(x y z)) da 3.
(define tamano-lista

  (lambda (lst)

    ; La lista vacia tiene 0.
    (if (null? lst)

        0

        ; Si no, 1 mas lo que tenga el resto (cdr).
        (+ 1 (tamano-lista (cdr lst)))

        )

    )

  )



;; ============================================================================
;;  TIPOS: VALIDACION DE TIPOS
;; ============================================================================

;; validar-tipo :
;; Proposito:
;; tipo x valor x nombre -> valor : Si el valor es del tipo declarado lo
;; devolvemos; si no, damos error. La usamos al declarar, al asignar con -> y
;; al pasar argumentos a un proc.
;; Ejemplo: int a = 10;  pasa, pero  int a = "hola";  da error.
(define validar-tipo

  (lambda (tipo-declarado valor nombre)

    ; Con cases miramos cual de los nueve tipos tiene la declaracion.
    (cases tipo tipo-declarado

      ;; ---------------------------------- int ---------------------------------

      ; int: entero exacto, sin parte decimal.
      (tipo-entero ()

                   ; Con integer? vemos si es entero y con exact? que no sea decimal como 5.0.
                   (if (and (integer? valor) (exact? valor))

                       valor

                       (eopl:error 'validar-tipo "La variable ~s es int y no puede guardar ~a" nombre (valor->texto valor))

                       )

                   )

      ;; --------------------------------- float --------------------------------

      ; float: cualquier numero, con o sin decimales.
      (tipo-flotante ()

                     ; Con number? vemos si es un numero.
                     (if (number? valor)

                         valor

                         (eopl:error 'validar-tipo "La variable ~s es float y no puede guardar ~a" nombre (valor->texto valor))

                         )

                     )

      ;; -------------------------------- string --------------------------------

      ; string: una cadena.
      (tipo-cadena ()

                   ; Con string? vemos si es una cadena.
                   (if (string? valor)

                       valor

                       (eopl:error 'validar-tipo "La variable ~s es string y no puede guardar ~a" nombre (valor->texto valor))

                       )

                   )

      ;; --------------------------------- bool ---------------------------------

      ; bool: True o False (1 no pasa).
      (tipo-booleano ()

                     ; Con boolean? vemos si es #t o #f.
                     (if (boolean? valor)

                         valor

                         (eopl:error 'validar-tipo "La variable ~s es bool y no puede guardar ~a" nombre (valor->texto valor))

                         )

                     )

      ;; --------------------------------- void ---------------------------------

      ; void: aceptamos cualquier valor, como dice el proyecto.
      (tipo-void () valor)

      ;; ---------------------------------- sat ---------------------------------

      ; sat: una instancia SAT, lo que da un FNC al evaluarse.
      (tipo-sat ()

                ; Usamos instancia-sat?, el predicado que crea define-datatype.
                (if (instancia-sat? valor)

                    valor

                    (eopl:error 'validar-tipo "La variable ~s es sat y no puede guardar ~a" nombre (valor->texto valor))

                    )

                )

      ;; --------------------------------- proc ---------------------------------

      ; proc: un procedimiento (la closure que da un lambda).
      (tipo-proc ()

                 ; Usamos procval?, el predicado que crea define-datatype.
                 (if (procval? valor)

                     valor

                     (eopl:error 'validar-tipo "La variable ~s es proc y no puede guardar ~a" nombre (valor->texto valor))

                     )

                 )

      ;; ---------------------------- tipos compuestos --------------------------

      ; list<T>, vector<T> y dict<T,U> los revisamos en validar-tipo-compuesto.
      (tipo-lista (tipo-elementos)
                  (validar-tipo-compuesto tipo-declarado valor nombre))

      (tipo-vector (tipo-elementos)
                   (validar-tipo-compuesto tipo-declarado valor nombre))

      (tipo-diccionario (tipo-claves tipo-valores)
                        (validar-tipo-compuesto tipo-declarado valor nombre))

      )

    )

  )


;; --------------------------- TIPOS COMPUESTOS ----------------------------

;; validar-tipo-compuesto :
;; Proposito:
;; tipo x valor x nombre -> valor : Validamos un valor contra list<T>, vector<T>
;; o dict<T,U>; si no coincide, en el error mostramos el tipo completo.
;; Ejemplo: (validar-tipo-compuesto (tipo-lista (tipo-entero)) '(1 2) 'nums) da (1 2).
(define validar-tipo-compuesto

  (lambda (tipo-declarado valor nombre)

    ; Con let hacemos las cosas en orden: primero preparamos el vector (si lo es).
    (let ((preparado (preparar-vector tipo-declarado valor)))

      (if (tipo-coincide? tipo-declarado valor)

          ; Si coincide, guardamos el tipo en el vector o diccionario y lo devolvemos.
          (let ((guardado (guardar-tipo-si-es-vector tipo-declarado valor)))
            valor)

          ; Con ~a escribimos la cadena sin comillas, asi sale list<int>.
          (eopl:error 'validar-tipo "La variable ~s es ~a y no puede guardar ~a"
                      nombre (nombre-tipo tipo-declarado) (valor->texto valor))

          )

      )

    )

  )


;; preparar-vector :
;; Proposito:
;; tipo x valor -> bool : En un vector<T>, llenamos las posiciones que dejo
;; make-vector sin valor con el valor inicial de T, como pide el proyecto.
;; Ejemplo: vector<int> v = make-vector(3);  deja v = [0, 0, 0].
(define preparar-vector

  (lambda (t valor)

    (cases tipo t

      (tipo-vector (tipo-elementos)
                   (if (vector-lf? valor)
                       ; Escribimos el valor inicial en el mismo vector.
                       (llenar-sin-inicializar! (elementos-vector valor)
                                                0
                                                (valor-inicial tipo-elementos))
                       #t))

      (else #t)

      )

    )

  )


;; guardar-tipo-si-es-vector :
;; Proposito:
;; tipo x valor -> bool : Guardamos T en un vector<T>, o T y U en un dict<T,U>,
;; para revisar el tipo en las operaciones de despues.
;; Ejemplo: vector<int> v = [1, 2];  deja guardado int en v.
(define guardar-tipo-si-es-vector

  (lambda (t valor)

    (cases tipo t

      (tipo-vector (tipo-elementos)
                   (if (vector-lf? valor)
                       (guardar-tipo-vector! valor tipo-elementos)
                       #t))

      ; En dict<T,U> guardamos T y U.
      (tipo-diccionario (tipo-claves tipo-valores)
                        (if (diccionario? valor)
                            (guardar-tipos-diccionario! valor tipo-claves tipo-valores)
                            #t))

      (else #t)

      )

    )

  )


;; valor-inicial :
;; Proposito:
;; tipo -> valor : Devolvemos el valor con que make-vector llena cada posicion
;; segun T: 0, 0.0, "", False, 0 para void y vacios para los compuestos.
;; Ejemplo: (valor-inicial (tipo-booleano)) da #f.
(define valor-inicial

  (lambda (t)

    (cases tipo t

      (tipo-entero () 0)

      (tipo-flotante () 0.0)

      (tipo-cadena () "")

      (tipo-booleano () #f)

      (tipo-void () 0)

      ; sat y proc no tienen un valor inicial natural.
      (tipo-sat () (eopl:error 'make-vector "No se puede inicializar un vector<sat> con make-vector"))

      (tipo-proc () (eopl:error 'make-vector "No se puede inicializar un vector<proc> con make-vector"))

      (tipo-lista (tipo-elementos) '())

      (tipo-vector (tipo-elementos) (crear-vector '()))

      (tipo-diccionario (tipo-claves tipo-valores) (crear-diccionario '()))

      )

    )

  )


;; tipo-coincide? :
;; Proposito:
;; tipo x valor -> bool : Decimos si el valor es del tipo, sin dar error. La
;; usamos para los elementos de listas, vectores y diccionarios.
;; Ejemplo: (tipo-coincide? (tipo-entero) 5) da #t y con 2.5 da #f.
(define tipo-coincide?

  (lambda (t valor)

    ; Usamos las mismas reglas de validar-tipo.
    (cases tipo t

      (tipo-entero () (and (integer? valor) (exact? valor)))

      (tipo-flotante () (number? valor))

      (tipo-cadena () (string? valor))

      (tipo-booleano () (boolean? valor))

      (tipo-void () #t)

      (tipo-sat () (instancia-sat? valor))

      (tipo-proc () (procval? valor))

      ; list<T>: con list? vemos si es una lista; cada elemento debe ser T.
      (tipo-lista (tipo-elementos)
                  (and (list? valor)
                       (todos-coinciden? tipo-elementos valor)))

      ; vector<T>: un vector de LogicFusion con elementos de tipo T.
      (tipo-vector (tipo-elementos)
                   (and (vector-lf? valor)
                        (todos-coinciden? tipo-elementos (lista-de-vector valor))))

      ; dict<T,U>: un diccionario con claves de tipo T y valores de tipo U.
      (tipo-diccionario (tipo-claves tipo-valores)
                        (and (diccionario? valor)
                             (pares-coinciden? tipo-claves tipo-valores (pares-diccionario valor))))

      )

    )

  )


;; todos-coinciden? :
;; Proposito:
;; tipo x L -> bool : Decimos si todos los elementos de la lista L son del tipo.
;; Ejemplo: (todos-coinciden? (tipo-entero) '(1 2 3)) da #t y con '(1 "x") da #f.
(define todos-coinciden?

  (lambda (t elementos)

    (cond

      ; Lista vacia: todos coincidieron.
      [(null? elementos) #t]

      ; Si el primero coincide, revisamos los demas.
      [(tipo-coincide? t (car elementos)) (todos-coinciden? t (cdr elementos))]

      [else #f]

      )

    )

  )


;; pares-coinciden? :
;; Proposito:
;; tipo x tipo x L -> bool : Decimos si en todos los pares (clave valor) de L la
;; clave es del primer tipo y el valor del segundo.
;; Ejemplo: (pares-coinciden? (tipo-cadena) (tipo-entero) '(("Juan" 25))) da #t.
(define pares-coinciden?

  (lambda (tipo-claves tipo-valores pares)

    (cond

      [(null? pares) #t]

      ; Con car sacamos la clave del par y con cadr (el segundo elemento) el valor.
      [(and (tipo-coincide? tipo-claves (car (car pares)))
            (tipo-coincide? tipo-valores (cadr (car pares))))
       (pares-coinciden? tipo-claves tipo-valores (cdr pares))]

      [else #f]

      )

    )

  )


;; nombre-tipo :
;; Proposito:
;; tipo -> string : Escribimos el tipo como texto, para los mensajes de error.
;; Con string-append pegamos varias cadenas en una.
;; Ejemplo: (nombre-tipo (tipo-diccionario (tipo-cadena) (tipo-entero))) da "dict<string,int>".
(define nombre-tipo

  (lambda (t)

    (cases tipo t

      (tipo-entero () "int")

      (tipo-flotante () "float")

      (tipo-cadena () "string")

      (tipo-booleano () "bool")

      (tipo-void () "void")

      (tipo-sat () "sat")

      (tipo-proc () "proc")

      (tipo-lista (tipo-elementos)
                  (string-append "list<" (nombre-tipo tipo-elementos) ">"))

      (tipo-vector (tipo-elementos)
                   (string-append "vector<" (nombre-tipo tipo-elementos) ">"))

      (tipo-diccionario (tipo-claves tipo-valores)
                        (string-append "dict<" (nombre-tipo tipo-claves) ","
                                       (nombre-tipo tipo-valores) ">"))

      )

    )

  )


;; ============================================================================
;;  PROGRAMA: EVALUAR PROGRAMAS
;; ============================================================================

;; evaluar-declaracion :
;; Proposito:
;; dec x N x amb -> void : Evaluamos una declaracion del bloque y guardamos su
;; valor con setref! en la casilla N que ya le reservo extender-ambiente-recursivo.
;; Ejemplo: int a = 10;  deja a = 10 en la casilla de a.
(define evaluar-declaracion

  (lambda (dec posicion amb)

    ; Un proc con lambda ya tiene su closure en la casilla: no lo evaluamos.
    (if (proc-con-lambda? dec)

        #t

    ; Con cases miramos si es variable o constante.
    (cases declaracion dec

      ;; ------------------------------- VARIABLES -------------------------------

      ; Variable (o proc sin lambda): la evaluamos, validamos el tipo y la guardamos.
      ; En ella podemos llamar un proc del mismo bloque.
      (dec-variable (tipo-declarado nombre exp fin)

                    ; Con setref! cambiamos lo que hay en la casilla.
                    (setref!

                     ; La casilla de esta declaracion (apply-env-ref la saltaria
                     ; porque todavia no tiene valor).
                     (casilla-del-bloque amb posicion)

                     ; El valor ya evaluado y revisado.
                     (validar-tipo tipo-declarado (evaluar-expresion exp amb) nombre))

                    )

      ;; ------------------------------- CONSTANTES ------------------------------

      ; Constante: igual que una variable; la marca de const ya esta en el ambiente.
      (dec-constante (tipo-declarado nombre exp fin)

                     (setref! (casilla-del-bloque amb posicion)
                              (validar-tipo tipo-declarado (evaluar-expresion exp amb) nombre))

                     )

      )

        )

    )

  )


;; casilla-del-bloque :
;; Proposito:
;; amb x N -> ref : Damos la referencia a la casilla N del nivel de arriba del
;; ambiente, la que le reservamos a una declaracion del bloque.
;; Ejemplo: (casilla-del-bloque amb 1) da (a-ref 1 valores).
(define casilla-del-bloque

  (lambda (amb posicion)

    ; Con cases abrimos el ambiente para sacar su vector de valores.
    (cases ambiente amb

      ; Un bloque nunca deja el ambiente vacio; si pasa, damos error.
      (vacio ()
             (eopl:error 'casilla-del-bloque "El bloque no tiene declaraciones"))

      ; Devolvemos la referencia a esa posicion del vector, como en apply-env-ref.
      (extendido (variables tipos constantes valores ambiente-anterior)
                 (a-ref posicion valores))

      )

    )

  )


;; ------------------------------- PROGRAMA --------------------------------

;; evaluar-declaraciones :
;; Proposito:
;; L x N x amb -> amb : Evaluamos en orden las declaraciones de L, desde la
;; posicion N, y devolvemos el ambiente del bloque.
;; Ejemplo: GLOBALS { int a = 10; int b = (a * 2); }  deja a = 10 y b = 20.
(define evaluar-declaraciones

  (lambda (declaraciones posicion amb)

    (cond

      ; Si no quedan declaraciones, devolvemos el ambiente completo.
      [(null? declaraciones) amb]

      ; Con begin evaluamos la primera y despues seguimos con las demas.
      [else

       (begin
         (evaluar-declaracion (car declaraciones) posicion amb)
         (evaluar-declaraciones (cdr declaraciones) (+ posicion 1) amb))

       ]

      )

    )

  )


;; revisar-nombres-repetidos :
;; Proposito:
;; L -> bool : Damos error si un nombre aparece dos veces en el bloque, porque
;; la segunda no tendria casilla propia.
;; Ejemplo: (revisar-nombres-repetidos '(a b a)) da error con a.
(define revisar-nombres-repetidos

  (lambda (nombres)

    (cond

      [(null? nombres) #t]

      ; Si el primero esta en el resto (buscar-posicion da numero), damos error.
      [(number? (buscar-posicion (car nombres) (cdr nombres) 0))
       (eopl:error 'ambiente-de-declaraciones
                   "~s se declara dos veces en el mismo bloque" (car nombres))]

      [else (revisar-nombres-repetidos (cdr nombres))]

      )

    )

  )


;; >>>>>>>>>>>>>>>> INICIO: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<

;; ambiente-de-declaraciones :
;; Proposito:
;; L x amb -> amb : Armamos el ambiente de un bloque (GLOBALS o LOCALS) como el
;; letrec de clase: primero las closures de todos los proc (recursion y
;; recursion mutua) y despues las variables en orden.
;; Ejemplo: proc cuadrado = lambda (int x) { return x * x; }  int r = cuadrado(4);  deja r = 16.
(define ambiente-de-declaraciones

  (lambda (declaraciones amb)

    ; Primero revisamos que no haya nombres repetidos.
    (revisar-nombres-repetidos (map nombre-declaracion declaraciones))

    ; Armamos el ambiente con las closures y despues las variables en orden.
    (evaluar-declaraciones declaraciones 0
                           (extender-ambiente-recursivo declaraciones amb))

    )

  )

;; >>>>>>>>>>>>>>>> FIN: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<<<<


;; -------------------------------- LOCALS ---------------------------------

;; evaluar-secuencia :
;; Proposito:
;; L x amb -> valor : Evaluamos en orden las instrucciones de L y devolvemos el
;; valor de la ultima, como pide el proyecto. La usamos en LOCALS, BLOCK, while y for.
;; Ejemplo: (print("hola"); (2 + 3);) escribe hola y da 5.
(define evaluar-secuencia

  (lambda (exps amb)

    ; Si queda una sola instruccion, devolvemos su valor.
    (if (null? (cdr exps))

        (evaluar-instruccion (car exps) amb)

        ; Con let ejecutamos primero la primera instruccion y despues seguimos con las demas.
        (let ((primera (evaluar-instruccion (car exps) amb)))

          (evaluar-secuencia (cdr exps) amb)

          )

        )

    )

  )


;; ---------------------------- AMBIENTE INICIAL ---------------------------

;; ambiente-inicial :
;; Proposito:
;; Armamos el ambiente con que arranca todo programa, con los proc keys y values
;; del adendo 6. No son palabras de la gramatica porque tambien usamos values
;; como nombre de variable; una variable values los tapa.
(define ambiente-inicial

  (cases programa
    (scan&parse "GLOBALS { proc keys = lambda (void dic) { return keys-dict(dic) } proc values = lambda (void dic) { return values-dict(dic) } } PROGRAM { proc main () { return 0 } }")

    ; Solo usamos las declaraciones; el main no lo evaluamos.
    (un-programa (declaraciones cuerpo)
                 (ambiente-de-declaraciones declaraciones (vacio)))

    )

  )


;; ------------------------------- PROGRAMA --------------------------------

;; evaluar-programa :
;; Proposito:
;; programa -> valor : Armamos el ambiente de GLOBALS sobre el ambiente-inicial
;; y evaluamos el cuerpo de main en el.
;; Ejemplo: GLOBALS { int a = 2; } PROGRAM { proc main () { return (a + 3); } }  da 5.
(define evaluar-programa

  (lambda (pgm)

    ; Con cases abrimos el programa; solo existe un-programa.
    (cases programa pgm

      ; Sacamos las declaraciones de GLOBALS y el cuerpo de main.
      (un-programa (declaraciones cuerpo)

                   ; Evaluamos el cuerpo de main como el de cualquier proc.
                   (evaluar-cuerpo cuerpo

                                   ; El ambiente con todas las declaraciones de GLOBALS.
                                   (ambiente-de-declaraciones declaraciones ambiente-inicial)

                                   )

                   )

      )

    )

  )


;; ============================================================================
;;  EJEMPLOS DE CADA PRODUCCION USANDO scan&parse
;; ============================================================================
;; Mostramos un ejemplo por cada produccion de la gramatica: 1 de <programa>,
;; 2 de <declaracion> (dec-variable en E03 y E05, dec-constante en E04), 2
;; de <fin-declaracion> (declaracion-con-punto-y-coma en E03 y
;; declaracion-sin-punto-y-coma en E05), 10 de <tipo> (tipo-proc en E05 y
;; E105, tipo-sat en E54, tipo-lista en
;; E56, tipo-vector en E57 y tipo-diccionario en E58), 1 de <expresion>
;; (exp-operacion en E88), 2 de <resto-asignacion> (sin-asignacion en E88 y
;; con-asignacion en E47 y E93), 2 de <operador-asignacion>
;; (asignacion-flecha en E47 y asignacion-igual en E106), 1 de <suma> (una-suma en E89), 1 de <producto> (un-producto en
;; E90), 21 de <factor> (exp-negativo en E12, exp-print en E41, exp-locals en
;; E45 y E46, exp-block en E48, exp-switch
;; en E51, exp-fnc en E52 y E53, exp-vacia en E60,
;; exp-primitiva-dos-argumentos en E66-E68, exp-vector en E69,
;; exp-primitiva-tres-argumentos en E75-E76, exp-diccionario en E77 y
;; exp-create-dict en E78), 2 de <resto-parentesis> (resto-agrupacion en E17
;; y E18 y resto-lista en E59), 1 de <clausula> (una-clausula, en E52 y E53),
;; 2 de <literal> (literal-positivo y literal-negativo, en E52), 2 de
;; <primitiva-aditiva> (E26-E27), 2 de <primitiva-multiplicativa> (E28-E29),
;; 6 de <primitiva-relacional> (E31-E36), 15 de <primitiva-unaria>
;; (primitiva-solve en E55, las de listas en E61-E65, las de vectores en
;; E70-E71 y las de diccionarios en E79 y E82-E83), 9 de <primitiva-dos-argumentos>
;; (primitiva-concatenar en E30, E66-E68, E72-E74 y E84-E85) y 4 de
;; <primitiva-tres-argumentos> (E75-E76 y E86-E87), 3 de <instruccion>
;; (instruccion-while en E49, instruccion-for en E50 e instruccion-expresion
;; en E94) y 2 de <fin-ciclo> (sin-punto-y-coma en E95 y con-punto-y-coma en
;; E96), 2 de <fin-return> (return-sin-punto-y-coma en E97 y
;; return-con-punto-y-coma en E98) y 2 de <cuerpo-proc> (cuerpo-return en E97
;; y E98 y cuerpo-if en E99 y E100), 1 de <rama> (una-rama en E102-E104),
;; 2 de <resto-rama> (rama-con-punto-y-coma y rama-terminada en E102) y 2
;; de <despues-de-punto-y-coma> (rama-otra-expresion en E102 y rama-sin-mas
;; en E103). En E101 mezclamos un proc y una variable que lo llama y en E105 usamos proc
;; como tipo de un parametro y de una variable. En E91 y E92
;; mostramos la precedencia y el menos unario.
;; Al lado de cada ejemplo ponemos la etiqueta de la caracteristica que probamos.


;; ---------------------------------------------------------------------------
;;  PROGRAMA: produccion <programa>
;; ---------------------------------------------------------------------------

; E01 - <programa> -> un-programa                                  [PROGRAMA]
; Probamos GLOBALS vacio: con el (arbno declaracion) obtenemos la lista '().
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 10; } }"))
(display "\n")

; E02 - <programa> -> un-programa, con varias declaraciones        [PROGRAMA]
; Con el arbno las acumulamos en una lista, en el orden en que las escribimos.
(display (scan&parse "GLOBALS { int a = 1; int b = 2; } PROGRAM { proc main () { return (a + b); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  VARIABLES, CONSTANTES Y PROCEDIMIENTOS: <declaracion> y procs de <programa>
;; ---------------------------------------------------------------------------

; E03 - <declaracion> -> dec-variable                              [VARIABLES]
; Guardamos tres cosas en el arbol: el tipo, el nombre y la expresion inicial.
(display (scan&parse "GLOBALS { int edad = 21; } PROGRAM { proc main () { return edad; } }"))
(display "\n")

; E04 - <declaracion> -> dec-constante                             [CONSTANTES]
; Con la palabra "const" le decimos al parser en cual regla esta.
(display (scan&parse "GLOBALS { const int MAX = 100; } PROGRAM { proc main () { return MAX; } }"))
(display "\n")

; E05 - <declaracion> -> dec-variable con el tipo proc              [PROCEDIMIENTOS]
; Declaramos el proc como otra declaracion de GLOBALS, con el tipo proc y un lambda como
; valor. No lo terminamos en ";" porque el cuerpo del lambda ya cierra con "}"
; (declaracion-sin-punto-y-coma). En el arbol vemos (dec-variable (tipo-proc)
; doble <lambda> (declaracion-sin-punto-y-coma)), en la lista de declaraciones
; junto a la de a; el cuerpo es un cuerpo-return, igual que el de main.
(display (scan&parse "GLOBALS { int a = 5; proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(a); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  TIPOS: producciones de <tipo>
;; ---------------------------------------------------------------------------

; E06 - <tipo> -> tipo-entero                                      [TIPOS]
(display (scan&parse "GLOBALS { int a = 10; } PROGRAM { proc main () { return a; } }"))
(display "\n")

; E07 - <tipo> -> tipo-flotante                                    [TIPOS]
(display (scan&parse "GLOBALS { float pi = 3.14; } PROGRAM { proc main () { return pi; } }"))
(display "\n")

; E08 - <tipo> -> tipo-cadena                                      [TIPOS]
(display (scan&parse "GLOBALS { string nombre = \"Robinson Duque\"; } PROGRAM { proc main () { return nombre; } }"))
(display "\n")

; E09 - <tipo> -> tipo-booleano                                    [TIPOS]
(display (scan&parse "GLOBALS { bool activo = True; } PROGRAM { proc main () { return activo; } }"))
(display "\n")

; E10 - <tipo> -> tipo-void                                        [TIPOS]
(display (scan&parse "GLOBALS { void x = 0; } PROGRAM { proc main () { return x; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  EXPRESIONES: producciones de <factor>
;; ---------------------------------------------------------------------------

; E11 - <factor> -> exp-numero                                     [VALORES]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 42; } }"))
(display "\n")

; E12 - <factor> -> exp-negativo: el menos unario                   [VALORES]
; Mostramos que el guion no es parte del numero: -7 da exp-negativo con el 7 adentro.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return -7; } }"))
(display "\n")

; E13 - <factor> -> exp-cadena                                     [VALORES]
; Vemos que el texto llega al arbol con las comillas incluidas.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return \"hola mundo\"; } }"))
(display "\n")

; E14 - <factor> -> exp-verdadero                                  [VALORES]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return True; } }"))
(display "\n")

; E15 - <factor> -> exp-falso                                      [VALORES]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return False; } }"))
(display "\n")

; E16 - <factor> -> exp-variable                                   [VARIABLES]
(display (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return a; } }"))
(display "\n")

; E17 - <factor> -> exp-parentesis con <resto-parentesis> -> resto-agrupacion   [PRIMITIVAS BINARIAS]
; Probamos los parentesis que agrupan, como en el return del factorial del proyecto.
; Lo vemos como exp-parentesis con la expresion de adentro y (resto-agrupacion).
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 + 3); } }"))
(display "\n")

; E18 - <factor> -> exp-parentesis con resto-agrupacion, como operando   [PRIMITIVAS BINARIAS]
; (2 + 3) * 4: usamos la agrupacion como primer factor del producto, asi que hacemos la
; suma antes que la multiplicacion.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 + 3) * 4; } }"))
(display "\n")

; E19 - <factor> -> exp-primitiva-unaria                           [PRIMITIVAS UNARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return add1(10); } }"))
(display "\n")

; E20 - <factor> -> exp-condicional                                [CONDICIONALES]
; Ponemos la condicion entre los parentesis del "if", sin parentesis propios.
(display (scan&parse "GLOBALS { int a = 3; } PROGRAM { proc main () { return if (a > 0) { 1 } else { 0 }; } }"))
(display "\n")

; E21 - <factor> -> exp-procedimiento                              [PROCEDIMIENTOS]
; Con el separated-list armamos dos listas paralelas: una de tipos y otra de nombres.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return lambda (int x, int y) { return (x + y); }; } }"))
(display "\n")

; E22 - <factor> -> exp-procedimiento, sin parametros              [PROCEDIMIENTOS]
; Probamos que la lista separada por comas tambien puede quedar vacia.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return lambda () { return 7; }; } }"))
(display "\n")

; E23 - <factor> -> exp-variable con una lista de argumentos       [INVOCACION DE PROCEDIMIENTOS]
; Como en el proyecto, escribimos el nombre del procedimiento y los argumentos entre
; parentesis. Lo vemos como exp-variable con una lista que tiene los argumentos.
(display (scan&parse "GLOBALS { proc suma = lambda (int x, int y) { return (x + y); } } PROGRAM { proc main () { return suma(3, 4); } }"))
(display "\n")

; E24 - <factor> -> exp-variable con una lista de argumentos vacia      [INVOCACION DE PROCEDIMIENTOS]
(display (scan&parse "GLOBALS { proc siete = lambda () { return 7; } } PROGRAM { proc main () { return siete(); } }"))
(display "\n")

; E25 - <factor> -> exp-variable con dos listas de argumentos      [INVOCACION DE PROCEDIMIENTOS]
; sumador(10) nos devuelve un procedimiento y con el (5) lo invocamos. Lo vemos como
; exp-variable con dos listas: ((10) (5)).
(display (scan&parse "GLOBALS { proc sumador = lambda (int n) { return lambda (int m) { return (n + m); }; } } PROGRAM { proc main () { return sumador(10)(5); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS BINARIAS: producciones de <primitiva-aditiva>,
;;  <primitiva-multiplicativa> y <primitiva-relacional>
;; ---------------------------------------------------------------------------

; E26 - <primitiva-aditiva> -> primitiva-suma                      [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 + 2; } }"))
(display "\n")

; E27 - <primitiva-aditiva> -> primitiva-resta                     [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 - 2; } }"))
(display "\n")

; E28 - <primitiva-multiplicativa> -> primitiva-multiplicacion   [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 * 2; } }"))
(display "\n")

; E29 - <primitiva-multiplicativa> -> primitiva-division         [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 8 / 2; } }"))
(display "\n")

; E30 - <primitiva-dos-argumentos> -> primitiva-concatenar         [PRIMITIVAS DE CADENAS]
; concatenar no es un operador: lo escribimos como longitud, en notacion prefija.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return concatenar(\"hola \", \"mundo\"); } }"))
(display "\n")

; E31 - <primitiva-relacional> -> primitiva-igual                [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 == 2; } }"))
(display "\n")

; E32 - <primitiva-relacional> -> primitiva-diferente            [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 != 2; } }"))
(display "\n")

; E33 - <primitiva-relacional> -> primitiva-mayor                [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 > 2; } }"))
(display "\n")

; E34 - <primitiva-relacional> -> primitiva-menor                [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 < 2; } }"))
(display "\n")

; E35 - <primitiva-relacional> -> primitiva-mayor-igual          [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 >= 2; } }"))
(display "\n")

; E36 - <primitiva-relacional> -> primitiva-menor-igual          [PRIMITIVAS BINARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 <= 2; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS UNARIAS: producciones de <primitiva-unaria>
;; ---------------------------------------------------------------------------

; E37 - <primitiva-unaria> -> primitiva-add1                       [PRIMITIVAS UNARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return add1(5); } }"))
(display "\n")

; E38 - <primitiva-unaria> -> primitiva-sub1                       [PRIMITIVAS UNARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return sub1(5); } }"))
(display "\n")

; E39 - <primitiva-unaria> -> primitiva-longitud                   [PRIMITIVAS UNARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return longitud(\"hola\"); } }"))
(display "\n")

; E40 - <primitiva-unaria> -> primitiva-negacion                   [PRIMITIVAS UNARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return neg(True); } }"))
(display "\n")

; E41 - <factor> -> exp-print, con varios argumentos              [PRINT]
; print ya no es una primitiva unaria: en el arbol vemos exp-print con el
; primer argumento y la lista con los demas.
(display (scan&parse "GLOBALS { int count = 1; } PROGRAM { proc main () { return print(\"Cuenta : \", count); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ESPACIOS Y COMENTARIOS E IDENTIFICADORES: just-scan, para ver los tokens
;; ---------------------------------------------------------------------------

; E42 - mostramos los tokens en que partimos el texto, antes de que la
; gramatica opine nada.                                            [IDENTIFICADORES]
(display (just-scan "GLOBALS { int a = 10; } PROGRAM { proc main () { return a+1; } }"))
(display "\n")

; E43 - los comentarios con "%" los borramos en el escaner con la regla "skip",
; por eso no aparece ningun token del comentario.                  [ESPACIOS Y COMENTARIOS]
(display (just-scan "% esto es un comentario
GLOBALS { } PROGRAM { proc main () { return 1; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROGRAMA: un programa completo
;; ---------------------------------------------------------------------------

; E44 - probamos variables, constante, procedimiento, condicional e invocacion juntos.  [PROGRAMA]
(display (scan&parse "
% Programa de prueba de LogicFusion
GLOBALS {
  int a = 10;
  int b = 4;
  const string saludo = \"resultado: \";
  proc mayor = lambda (int x, int y) { return if (x > y) { x } else { y }; }
}
PROGRAM {
  proc main () {
    return concatenar(saludo, print(mayor(a, b)));
  }
}"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  LOCALS: produccion <factor> -> exp-locals
;; ---------------------------------------------------------------------------

; E45 - <factor> -> exp-locals, con variables                      [LOCALS]
; En el arbol vemos la lista de declaraciones,
; la primera expresion del cuerpo y la lista con las demas.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = 2; int y = 3; } { print(x); x * y; }; } }"))
(display "\n")

; E46 - <factor> -> exp-locals, con un procedimiento recursivo      [LOCALS] [PROCEDIMIENTOS RECURSIVOS]
; Los proc de LOCALS los vemos como dec-variable con tipo-proc en la lista de
; declaraciones, igual que en GLOBALS.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } } { fact(5); }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ASIGNACION: produccion <resto-asignacion> -> con-asignacion
;; ---------------------------------------------------------------------------

; E47 - <resto-asignacion> -> con-asignacion                       [ASIGNACION]
; a -> a + b lo vemos como exp-operacion con la variable a (envuelta en una-suma
; y un-producto) y (con-asignacion (asignacion-flecha) <a + b>).
(display (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return LOCALS { int b = 2; } { a -> a + b; a; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  BLOCK: produccion <factor> -> exp-block
;; ---------------------------------------------------------------------------

; E48 - <factor> -> exp-block                                      [BLOCK]
; En el arbol vemos la primera expresion y la lista con las demas; la palabra
; BLOCK, las llaves y los ";" no los guardamos.
(display (scan&parse "GLOBALS { int a = 10; } PROGRAM { proc main () { return BLOCK { print(\"Bienvenidos a LogicFusion\"); a * a; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  WHILE: produccion <instruccion> -> instruccion-while
;; ---------------------------------------------------------------------------

; E49 - <instruccion> -> instruccion-while                         [WHILE]
; En el arbol vemos la condicion, la primera instruccion del cuerpo, la lista
; con las demas y el fin-ciclo; la palabra while, los parentesis, las llaves
; y los ";" no los guardamos. Ponemos el while dentro de un BLOCK porque es una
; instruccion.
(display (scan&parse "GLOBALS { int count = 1; } PROGRAM { proc main () { return BLOCK { while (count <= 5) { print(\"Cuenta : \", count); count -> count + 1; } count; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  FOR: produccion <instruccion> -> instruccion-for
;; ---------------------------------------------------------------------------

; E50 - <instruccion> -> instruccion-for                           [FOR]
; En el arbol vemos la inicializacion, la condicion, la actualizacion, la
; primera instruccion del cuerpo, la lista con las demas y el fin-ciclo.
(display (scan&parse "GLOBALS { int i = 0; int resultado = 1; } PROGRAM { proc main () { return BLOCK { for (i -> 1; i <= 5; i -> i + 1) { resultado -> resultado * i; } resultado; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  SWITCH: produccion <factor> -> exp-switch
;; ---------------------------------------------------------------------------

; E51 - <factor> -> exp-switch                                     [SWITCH]
; En el arbol vemos la expresion, la lista de valores de los case, la lista
; de sus cuerpos y el cuerpo del default.
(display (scan&parse "GLOBALS { string color = \"rojo\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { \"Detente\" } case \"amarillo\": { \"Precaucion\" } case \"verde\": { \"Sigue\" } default: { \"Color desconocido\" } }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  INSTANCIAS SAT: producciones <factor> -> exp-fnc, <clausula> -> una-clausula y <literal>
;; ---------------------------------------------------------------------------

; E52 - <factor> -> exp-fnc, <clausula> -> una-clausula y <literal>   [INSTANCIAS SAT]
; Probamos la instancia satisfactible del proyecto, con 4 variables y 5 clausulas.
; En el arbol vemos el numero de variables, la primera clausula y la lista
; con las demas; cada clausula con su primer literal y la lista de los
; demas, y cada literal como literal-positivo o literal-negativo con su
; numero. Las palabras FNC, and, or, el guion y los parentesis no las guardamos.
(display (scan&parse "GLOBALS { void x = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main () { return 0; } }"))
(display "\n")

; E53 - <factor> -> exp-fnc, con clausulas de un solo literal      [INSTANCIAS SAT]
; Probamos la instancia insatisfactible del proyecto: (x or y) and (no x) and (no y).
(display (scan&parse "GLOBALS { void x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return 0; } }"))
(display "\n")

; E54 - <tipo> -> tipo-sat                                         [TIPOS] [INSTANCIAS SAT]
; Probamos el tipo sat del proyecto: sat problema = FNC 3 ((1 or -2) and (2));
(display (scan&parse "GLOBALS { sat problema = FNC 3 ((1 or -2) and (2)); } PROGRAM { proc main () { return problema; } }"))
(display "\n")

; E55 - <primitiva-unaria> -> primitiva-solve                      [PRIMITIVAS UNARIAS] [INSTANCIAS SAT]
; solve(x) del proyecto: lo vemos como una primitiva unaria aplicada a x.
(display (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return solve(x); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  TIPOS COMPUESTOS: producciones de <tipo> -> tipo-lista, tipo-vector y tipo-diccionario
;; ---------------------------------------------------------------------------
;; Los literales (1, 2, 3), [1, 2, 3] y {"Juan": 25} todavia no estan, asi que
;; los tipos los mostramos en los parametros de un lambda.

; E56 - <tipo> -> tipo-lista                                       [TIPOS COMPUESTOS]
(display (scan&parse "GLOBALS { proc primero = lambda (list<int> nums) { return nums; } } PROGRAM { proc main () { return 0; } }"))
(display "\n")

; E57 - <tipo> -> tipo-vector                                      [TIPOS COMPUESTOS]
(display (scan&parse "GLOBALS { proc tomar = lambda (vector<float> valores) { return valores; } } PROGRAM { proc main () { return 0; } }"))
(display "\n")

; E58 - <tipo> -> tipo-diccionario, con un tipo compuesto adentro  [TIPOS COMPUESTOS]
(display (scan&parse "GLOBALS { proc tomar = lambda (dict<string, list<int>> notas) { return notas; } } PROGRAM { proc main () { return 0; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  LISTAS: literal, empty y primitivas de listas
;; ---------------------------------------------------------------------------

; E59 - <resto-parentesis> -> resto-lista: el literal (1, 2, 3)     [LISTAS]
; Lo vemos como exp-parentesis con el primer elemento y (resto-lista <el segundo> (los demas)).
(display (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return nums; } }"))
(display "\n")

; E60 - <factor> -> exp-vacia                                       [LISTAS]
(display (scan&parse "GLOBALS { list<int> nums = empty; } PROGRAM { proc main () { return nums; } }"))
(display "\n")

; E61 - <primitiva-unaria> -> primitiva-vacia?                      [LISTAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return empty?(empty); } }"))
(display "\n")

; E62 - <primitiva-unaria> -> primitiva-lista?                      [LISTAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return list?(42); } }"))
(display "\n")

; E63 - <primitiva-unaria> -> primitiva-head                        [LISTAS]
(display (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return head(nums); } }"))
(display "\n")

; E64 - <primitiva-unaria> -> primitiva-tail                        [LISTAS]
(display (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return tail(nums); } }"))
(display "\n")

; E65 - <primitiva-unaria> -> primitiva-length                      [LISTAS]
(display (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return length(nums); } }"))
(display "\n")

; E66 - <factor> -> exp-primitiva-dos-argumentos y <primitiva-dos-argumentos> -> primitiva-make-list      [LISTAS]
(display (scan&parse "GLOBALS { list<int> nums = make-list(1, empty); } PROGRAM { proc main () { return nums; } }"))
(display "\n")

; E67 - <primitiva-dos-argumentos> -> primitiva-append              [LISTAS]
(display (scan&parse "GLOBALS { list<int> a = (1, 2); list<int> b = (3, 4); } PROGRAM { proc main () { return append(a, b); } }"))
(display "\n")

; E68 - <primitiva-dos-argumentos> -> primitiva-ref-list            [LISTAS]
(display (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return ref-list(nums, 1); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  VECTORES: literal y primitivas de vectores
;; ---------------------------------------------------------------------------

; E69 - <factor> -> exp-vector: el literal [1, 2, 3]                [VECTORES]
(display (scan&parse "GLOBALS { vector<int> nums3 = [1, 2, 3]; } PROGRAM { proc main () { return nums3; } }"))
(display "\n")

; E70 - <primitiva-unaria> -> primitiva-vector?                     [VECTORES]
(display (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return vector?(v); } }"))
(display "\n")

; E71 - <primitiva-unaria> -> primitiva-make-vector                 [VECTORES]
(display (scan&parse "GLOBALS { vector<int> v = make-vector(3); } PROGRAM { proc main () { return v; } }"))
(display "\n")

; E72 - <primitiva-dos-argumentos> -> primitiva-ref-vector          [VECTORES]
(display (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return ref-vector(v, 1); } }"))
(display "\n")

; E73 - <primitiva-dos-argumentos> -> primitiva-append-vector       [VECTORES]
(display (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return append-vector(v, 40); } }"))
(display "\n")

; E74 - <primitiva-dos-argumentos> -> primitiva-delete-val-vector   [VECTORES]
(display (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return delete-val-vector(v, 1); } }"))
(display "\n")

; E75 - <factor> -> exp-primitiva-tres-argumentos y <primitiva-tres-argumentos> -> primitiva-set-vector      [VECTORES]
(display (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return set-vector(v, 1, 50); } }"))
(display "\n")

; E76 - <primitiva-tres-argumentos> -> primitiva-insert-val-vector  [VECTORES]
(display (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return insert-val-vector(v, 1, -5); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  DICCIONARIOS: literal, create-dict y primitivas de diccionarios
;; ---------------------------------------------------------------------------

; E77 - <factor> -> exp-diccionario: el literal {"Juan": 25, "Ana": 30}      [DICCIONARIOS]
; En el arbol vemos dos listas paralelas: las claves y los valores.
(display (scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return edades; } }"))
(display "\n")

; E78 - <factor> -> exp-create-dict                                [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return d; } }"))
(display "\n")

; E79 - <primitiva-unaria> -> primitiva-diccionario?               [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return dict?(d); } }"))
(display "\n")

; E80 - keys(d) del adendo 6: ya no lo tratamos como primitiva de la gramatica
; sino como invocacion (exp-variable) del procedimiento keys que tenemos en el
; ambiente-inicial.                                                 [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return keys(d); } }"))
(display "\n")

; E81 - values(d) del adendo 6: tambien lo tratamos como invocacion del
; procedimiento values del ambiente-inicial.                         [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return values(d); } }"))
(display "\n")

; E82 - <primitiva-unaria> -> primitiva-keys-dict                  [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return keys-dict(d); } }"))
(display "\n")

; E83 - <primitiva-unaria> -> primitiva-values-dict                [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return values-dict(d); } }"))
(display "\n")

; E84 - <primitiva-dos-argumentos> -> primitiva-ref-dict           [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = {\"edad\": 34}; } PROGRAM { proc main () { return ref-dict(d, \"edad\"); } }"))
(display "\n")

; E85 - <primitiva-dos-argumentos> -> primitiva-make-dict          [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = make-dict((\"Juan\", \"Ana\"), (25, 30)); } PROGRAM { proc main () { return d; } }"))
(display "\n")

; E86 - <primitiva-tres-argumentos> -> primitiva-set-dict          [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return set-dict(d, \"edad\", 34); } }"))
(display "\n")

; E87 - <primitiva-tres-argumentos> -> primitiva-append-dict       [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25}; } PROGRAM { proc main () { return append-dict(d, \"Ana\", 30); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  OPERACIONES Y PRECEDENCIA: producciones <expresion> -> exp-operacion,
;;  <resto-asignacion> -> sin-asignacion, <suma> -> una-suma y
;;  <producto> -> un-producto
;; ---------------------------------------------------------------------------

; E88 - <expresion> -> exp-operacion y <resto-asignacion> -> sin-asignacion   [PRIMITIVAS BINARIAS]
; Toda expresion la vemos como exp-operacion. Con un relacional, como la
; condicion del while del proyecto, vemos la primera suma, la lista (<=),
; la lista con la otra suma y (sin-asignacion), porque no hay "->".
(display (scan&parse "GLOBALS { int count = 1; int max_num = 5; } PROGRAM { proc main () { return count <= max_num; } }"))
(display "\n")

; E89 - <suma> -> una-suma, con varios operadores                   [PRIMITIVAS BINARIAS]
; n - 1 + 2: una-suma con el producto n, los operadores (- +) y los
; productos (1 2), que operamos de izquierda a derecha.
(display (scan&parse "GLOBALS { int n = 5; } PROGRAM { proc main () { return n - 1 + 2; } }"))
(display "\n")

; E90 - <producto> -> un-producto, el area del proyecto              [PRIMITIVAS BINARIAS]
; base * height / 2: un-producto con el factor base, los operadores (* /) y
; los factores (height 2).
(display (scan&parse "GLOBALS { float base = 10.5; float height = 6.4; } PROGRAM { proc main () { return base * height / 2; } }"))
(display "\n")

; E91 - probamos la precedencia: 2 + 3 * 4                          [PRIMITIVAS BINARIAS]
; El 3 * 4 lo vemos adentro de un un-producto, que es el segundo operando de la
; suma: la multiplicacion la hacemos primero.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 2 + 3 * 4; } }"))
(display "\n")

; E92 - probamos la resta y el menos unario en la misma expresion  [PRIMITIVAS BINARIAS] [VALORES]
; 4-5 sin espacios sigue siendo una resta, y en 4 - -5 el segundo guion es
; el menos unario (exp-negativo) del factor de la derecha.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 4-5 + (4 - -5); } }"))
(display "\n")

; E93 - <resto-asignacion> -> con-asignacion, escrita como en el proyecto:
; a ->9; b->True   Con el escaner separamos "->" del identificador aunque no haya
; espacios.                                                         [ASIGNACION]
(display (scan&parse "GLOBALS { int a = 5; bool b = False; } PROGRAM { proc main () { return BLOCK { a ->9; b->True; }; } }"))
(display "\n")

; E94 - <instruccion> -> instruccion-expresion                    [BLOCK]
; Cada expresion del cuerpo con su ";" la dejamos como instruccion-expresion.
(display (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { a -> 2; a; }; } }"))
(display "\n")

; E95 - <fin-ciclo> -> sin-punto-y-coma, escrito como en el proyecto:
; despues de la } del while no ponemos ";".                        [WHILE]
(display (scan&parse "GLOBALS { int c = 0; } PROGRAM { proc main () { return BLOCK { while (c < 3) { c -> c + 1; } c; }; } }"))
(display "\n")

; E96 - <fin-ciclo> -> con-punto-y-coma: el ";" despues de la } tambien lo
; aceptamos.                                                        [FOR]
(display (scan&parse "GLOBALS { int i = 0; } PROGRAM { proc main () { return BLOCK { for (i -> 1; i <= 3; i -> i + 1) { print(i); }; i; }; } }"))
(display "\n")

; E97 - <fin-return> -> return-sin-punto-y-coma, escrito como la forma
; general del proyecto:  { return <cuerpo> }  sin ";" antes de la }.   [RETURN]
(display (scan&parse "GLOBALS { proc cuadrado = lambda (int x) { return x * x } } PROGRAM { proc main () { return cuadrado(3) } }"))
(display "\n")

; E98 - <fin-return> -> return-con-punto-y-coma: el ";" despues del return
; tambien lo aceptamos, como en  return x * x;                       [RETURN]
(display (scan&parse "GLOBALS { proc cuadrado = lambda (int x) { return x * x; } } PROGRAM { proc main () { return cuadrado(3); } }"))
(display "\n")

; E99 - <cuerpo-proc> -> cuerpo-if, con el factorial recursivo del adendo
; (pag. 11): el cuerpo es un if y cada rama tiene su propio return.  [RETURN] [CONDICIONALES]
(display (scan&parse "GLOBALS { proc factorial = lambda (int n) { if (n <= 1) { return 1; } else { return (n * factorial(n - 1)); } } } PROGRAM { proc main () { return factorial(5); } }"))
(display "\n")

; E100 - <cuerpo-proc> -> cuerpo-if anidado: la rama del else es otro
; cuerpo-if. Tambien lo usamos en main.                             [RETURN] [CONDICIONALES]
(display (scan&parse "GLOBALS { int n = 0; } PROGRAM { proc main () { if (n > 0) { return 1; } else { if (n == 0) { return 0; } else { return -1; } } } }"))
(display "\n")

; E101 - <declaracion> -> un proc y una variable mezclados, como en el
; adendo (pag. 11): ponemos la variable despues del proc y lo llamamos. [PROCEDIMIENTOS] [VARIABLES]
(display (scan&parse "GLOBALS { proc cuadrado = lambda (int x) { return x * x; } int resultado = cuadrado(4); } PROGRAM { proc main () { return resultado; } }"))
(display "\n")

; E102 - <rama> -> una-rama con varias expresiones: rama-con-punto-y-coma,
; rama-otra-expresion y al final rama-terminada (sin ";" antes de la }).
; El adendo dice que "Cada rama contiene un bloque de expresiones". [CONDICIONALES]
(display (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { return if (edad >= 18) { print(\"rama si\"); \"Mayor de edad\" } else { \"Menor de edad\" }; } }"))
(display "\n")

; E103 - <despues-de-punto-y-coma> -> rama-sin-mas: la ultima expresion de
; la rama tambien puede terminar en ";".                            [CONDICIONALES]
(display (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { return if (edad >= 18) { print(\"rama si\"); \"Mayor de edad\"; } else { \"Menor de edad\"; }; } }"))
(display "\n")

; E104 - En el switch usamos las mismas <rama> del if: un case y el
; default con varias expresiones.                                   [SWITCH]
(display (scan&parse "GLOBALS { string color = \"rojo\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { print(\"caso rojo\"); \"Detente\" } default: { print(\"sin caso\"); \"Color desconocido\"; } }; } }"))
(display "\n")

; E105 - <tipo> -> tipo-proc: un parametro de tipo proc y un proc que vale
; otro proc. El proyecto pide usar las funciones "como un tipo de dato mas".
; proc g = doble; lo terminamos en ";" (declaracion-con-punto-y-coma).  [PROCEDIMIENTOS] [TIPOS]
(display (scan&parse "GLOBALS { proc doble = lambda (int x) { return x * 2; } proc aplicar = lambda (proc h, int y) { return h(y); } proc g = doble; } PROGRAM { proc main () { return aplicar(g, 4); } }"))
(display "\n")

; E106 - <operador-asignacion> -> asignacion-igual: la asignacion con "=",
; como en el adendo 5 (pag. 7): nums = make-list(2, nums);           [ASIGNACION] [LISTAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { list<int> nums = make-list(1, empty); } { nums = make-list(2, nums); nums; }; } }"))
(display "\n")





;; ============================================================================
;;  INTERPRETADOR
;; ============================================================================

;; interpretador :
;; Proposito:
;; () -> bool : Ciclo en el que leemos un programa, lo evaluamos y mostramos el
;; resultado, una y otra vez. Lo armamos a mano porque sllgen:make-rep-loop usa
;; write y mostraria #t y #f en vez de True y False.
;; Ejemplo: (interpretador) y luego
;; GLOBALS { int a = 2; } PROGRAM { proc main () { return (a + 3); } }  muestra 5.
(define interpretador

  (lambda ()

    ; Mostramos el prompt; con flush-output lo sacamos en pantalla antes de leer.
    (let ((prompt (display "LogicFusion --> ")))
      (let ((salida (flush-output)))

        ; Leemos el texto del programa (puede ocupar varias lineas).
        (let ((texto (leer-programa '() 0 0 #f)))

          ; Si ya no hay nada mas que leer, terminamos el ciclo.
          (if (eof-object? texto)

              #t

              ; Parseamos, evaluamos, mostramos con mostrar-valor y volvemos a empezar.
              (let ((mostrado (mostrar-valor (evaluar-programa (scan&parse texto)))))
                (let ((salto (display "\n")))
                  (interpretador)))

              )

          )

        )

      )

    )

  )


;; leer-programa :
;; Proposito:
;; L x N x N x modo -> string : Leemos el programa caracter por caracter con
;; read-char hasta cerrar las llaves de GLOBALS y de PROGRAM. Las llaves
;; dentro de una cadena o de un comentario (%) no las contamos.
;; L son los caracteres leidos al reves, luego los bloques cerrados, las
;; llaves abiertas y el modo (#f, 'cadena o 'comentario).
;; Ejemplo: GLOBALS { int a = 2; } PROGRAM { proc main () { return a; } }  termina en la ultima }.
(define leer-programa

  (lambda (leidos bloques profundidad modo)

    (let ((c (read-char)))

      (cond

        ; Fin de la entrada: lo devolvemos para que el ciclo termine.
        [(eof-object? c) c]

        ; Dentro de una cadena solo importa la comilla que la cierra.
        [(eqv? modo 'cadena)
         (leer-programa (cons c leidos) bloques profundidad
                        (if (char=? c #\") #f 'cadena))]

        ; Un comentario llega hasta el salto de linea.
        [(eqv? modo 'comentario)
         (leer-programa (cons c leidos) bloques profundidad
                        (if (char=? c #\newline) #f 'comentario))]

        ; Empieza una cadena.
        [(char=? c #\")
         (leer-programa (cons c leidos) bloques profundidad 'cadena)]

        ; Empieza un comentario.
        [(char=? c #\%)
         (leer-programa (cons c leidos) bloques profundidad 'comentario)]

        ; Una llave que abre: subimos la profundidad.
        [(char=? c #\{)
         (leer-programa (cons c leidos) bloques (+ profundidad 1) #f)]

        ; Una llave que cierra: si era de afuera contamos el bloque; con el
        ; segundo, con reverse y list->string devolvemos el texto en orden.
        [(char=? c #\})
         (if (= profundidad 1)
             (if (= bloques 1)
                 (list->string (reverse (cons c leidos)))
                 (leer-programa (cons c leidos) (+ bloques 1) 0 #f))
             (leer-programa (cons c leidos) bloques (- profundidad 1) #f))]

        ; Otro caracter: lo guardamos y seguimos leyendo.
        [else (leer-programa (cons c leidos) bloques profundidad #f)]

        )

      )

    )

  )



;; ============================================================================
;;  PRUEBAS DE LA SEMANTICA
;; ============================================================================
;; En cada prueba ejecutamos un programa completo con evaluar-programa y
;; mostramos el resultado con mostrar-valor, la misma funcion de print, para que
;; salga como en el proyecto: True y False, [10, 20] y {"Juan": 25}. Encima de
;; cada una ponemos el resultado que debe salir.


;; ---------------------------------------------------------------------------
;;  VALORES: numeros, cadenas y booleanos
;; ---------------------------------------------------------------------------

; P01 - Probamos que un numero se evalua a si mismo.
; Resultado: 42
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 42; } }")))
(display "\n")

; P02 - Revisamos que una cadena pierde las comillas que deja el escaner.
; Resultado: hola mundo
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return \"hola mundo\"; } }")))
(display "\n")

; P03 - Guardamos True como el booleano verdadero de Racket (#t) y lo
; mostramos True, como en el proyecto.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return True; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  VARIABLES, CONSTANTES Y TIPOS
;; ---------------------------------------------------------------------------

; P04 - Probamos una variable int declarada en GLOBALS y usada en PROGRAM.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; } PROGRAM { proc main () { return a; } }")))
(display "\n")

; P05 - Revisamos que una variable float puede guardar un entero.
; Resultado: 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float r = 2; } PROGRAM { proc main () { return r; } }")))
(display "\n")

; P06 - Declaramos y usamos una constante igual que una variable.
; Resultado: 3.1415
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { const float pi = 3.1415; } PROGRAM { proc main () { return pi; } }")))
(display "\n")

; P07 - Usamos una variable string con concatenar, una primitiva de cadenas del proyecto.
; Resultado: Hola Robinson
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { proc main () { return concatenar(\"Hola \", nombre); } }")))
(display "\n")

; P08 - Usamos una variable bool como condicion del if.
; Resultado: si
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { bool docente = True; } PROGRAM { proc main () { return if (docente) { \"si\" } else { \"no\" }; } }")))
(display "\n")

; P09 - Probamos que una variable void acepta cualquier valor, aqui una cadena.
; Resultado: cualquier cosa
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { void x = \"cualquier cosa\"; } PROGRAM { proc main () { return x; } }")))
(display "\n")

; P10 - Revisamos que cada declaracion ve las anteriores: b usa el valor de a.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; int b = (a * 2); } PROGRAM { proc main () { return b; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS BINARIAS
;; ---------------------------------------------------------------------------

; P11 - Usamos parentesis para que la suma se haga antes: (2 + 3) * 4.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 + 3) * 4; } }")))
(display "\n")

; P12 - Probamos la resta con el guion, como en el proyecto: 10 - 4.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 10 - 4; } }")))
(display "\n")

; P13 - Probamos una division que no da exacta: queda en decimal.
; Resultado: 2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (10 / 4); } }")))
(display "\n")

; P14 - Con == comparamos un entero y un flotante del mismo valor.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 == 2.0); } }")))
(display "\n")

; P15 - Probamos != entre dos cadenas distintas.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (\"rojo\" != \"verde\"); } }")))
(display "\n")

; P16 - Probamos un relacional con variables: 18 >= 18.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 18; } PROGRAM { proc main () { return (edad >= 18); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS UNARIAS
;; ---------------------------------------------------------------------------

; P17 - Anidamos add1 y sub1: sub1(5) da 4 y add1(4) da 5.
; Resultado: 5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return add1(sub1(5)); } }")))
(display "\n")

; P18 - Probamos longitud con una variable string.
; Resultado: 8
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { proc main () { return longitud(nombre); } }")))
(display "\n")

; P19 - Con neg invertimos False.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return neg(False); } }")))
(display "\n")

; P20 - Con print mostramos el valor y ademas lo devolvemos, por eso sale dos veces.
; Resultado: Bienvenidos a LogicFusion  (dos veces)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return print(\"Bienvenidos a LogicFusion\"); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  CONDICIONALES
;; ---------------------------------------------------------------------------

; P21 - Con la condicion verdadera tomamos la rama del if.
; Resultado: Mayor
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { return if (edad >= 18) { \"Mayor\" } else { \"Menor\" }; } }")))
(display "\n")

; P22 - Con la condicion numerica en 0, que es falsa, tomamos el else.
; Resultado: 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (4 - 4) { 1 } else { 2 }; } }")))
(display "\n")

; P23 - Probamos un if anidado dentro de otro if.
; Resultado: Adolescente
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 15; } PROGRAM { proc main () { return if (edad < 13) { \"Nino\" } else { if (edad < 18) { \"Adolescente\" } else { \"Adulto\" } }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS E INVOCACION DE PROCEDIMIENTOS
;; ---------------------------------------------------------------------------

; P24 - Probamos un procedimiento de un parametro declarado con proc.
; Resultado: 42
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(21); } }")))
(display "\n")

; P25 - Probamos un procedimiento de dos parametros con variables como argumentos.
; Resultado: 14
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; int b = 4; proc suma = lambda (int x, int y) { return (x + y); } } PROGRAM { proc main () { return suma(a, b); } }")))
(display "\n")

; P26 - Probamos un procedimiento sin parametros.
; Resultado: 7
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc siete = lambda () { return 7; } } PROGRAM { proc main () { return siete(); } }")))
(display "\n")

; P27 - Guardamos un lambda en una variable void y luego lo invocamos por su nombre.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { void f = lambda (int x) { return add1(x); }; } { f(9); }; } }")))
(display "\n")

; P28 - Usamos el if dentro de un procedimiento: el mayor de dos numeros.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc mayor = lambda (int x, int y) { return if (x > y) { x } else { y }; } } PROGRAM { proc main () { return mayor(10, 4); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS: CLOSURES Y ALCANCE ESTATICO
;; ---------------------------------------------------------------------------

; P29 - Revisamos que la closure recuerda la variable n de GLOBALS.
; Resultado: 15
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int n = 10; proc sumarN = lambda (int x) { return (x + n); } } PROGRAM { proc main () { return sumarN(5); } }")))
(display "\n")

; P30 - Probamos un procedimiento que devuelve otro: sumador recuerda n = 10.
; sumador(10) da el procedimiento de adentro y con el (5) lo invocamos.
; Resultado: 15
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumador = lambda (int n) { return lambda (int m) { return (n + m); }; } } PROGRAM { proc main () { return sumador(10)(5); } }")))
(display "\n")

; P31 - Pasamos un procedimiento como argumento de otro procedimiento.
; Resultado: 21
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc aplicar = lambda (void f, int x) { return f(x); } proc triple = lambda (int m) { return (m * 3); } } PROGRAM { proc main () { return aplicar(triple, 7); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROGRAMA: un programa completo
;; ---------------------------------------------------------------------------

; P32 - Usamos juntos variables, constante, procedimiento, if e invocacion.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "
% Programa de ejemplo del README
GLOBALS {
  int a = 10;
  int b = 4;
  const int c = 2;
  proc mayor = lambda (int x, int y) { return if (x > y) { x } else { y }; }
}
PROGRAM {
  proc main () {
    return (mayor(a, b) * c);
  }
}")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS RECURSIVOS
;; ---------------------------------------------------------------------------

; P33 - Probamos el factorial recursivo: 5 * 4 * 3 * 2 * 1.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } } PROGRAM { proc main () { return fact(5); } }")))
(display "\n")

; P34 - Probamos Fibonacci recursivo, que se llama a si mismo dos veces.
; Resultado: 55
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc fib = lambda (int n) { return if (n < 2) { n } else { fib(n - 1) + fib(n - 2) }; } } PROGRAM { proc main () { return fib(10); } }")))
(display "\n")

; P35 - Sumamos de 1 hasta 100 con recursion.
; Resultado: 5050
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumatoria = lambda (int n) { return if (n == 0) { 0 } else { n + sumatoria(sub1(n)) }; } } PROGRAM { proc main () { return sumatoria(100); } }")))
(display "\n")

; P36 - Probamos recursion con dos parametros: 2 elevado a la 10.
; Resultado: 1024
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc potencia = lambda (int b, int e) { return if (e == 0) { 1 } else { b * potencia(b, e - 1) }; } } PROGRAM { proc main () { return potencia(2, 10); } }")))
(display "\n")

; P37 - Probamos recursion con cadenas usando una variable de GLOBALS.
; Resultado: *****
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string estrella = \"*\"; proc repetir = lambda (int n) { return if (n == 0) { \"\" } else { concatenar(estrella, repetir(sub1(n))) }; } } PROGRAM { proc main () { return repetir(5); } }")))
(display "\n")

; P38 - Usamos un procedimiento recursivo dentro de otro: combinaciones de 5 en 2.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } proc combinaciones = lambda (int n, int k) { return (fact(n) / (fact(k) * fact(n - k))); } } PROGRAM { proc main () { return combinaciones(5, 2); } }")))
(display "\n")

; P39 - Calculamos el maximo comun divisor de 48 y 18, restando el menor al mayor.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc mcd = lambda (int a, int b) { return if (a == b) { a } else { if (a > b) { mcd(a - b, b) } else { mcd(a, b - a) } }; } } PROGRAM { proc main () { return mcd(48, 18); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS RECURSIVOS: RECURSION MUTUA
;; ---------------------------------------------------------------------------

; P40 - Probamos que par llama a impar e impar llama a par: 4 es par.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc par = lambda (int n) { return if (n == 0) { True } else { impar(n - 1) }; } proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; } } PROGRAM { proc main () { return par(4); } }")))
(display "\n")

; P41 - Usamos el mismo grupo y le preguntamos a impar: 7 es impar.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc par = lambda (int n) { return if (n == 0) { True } else { impar(n - 1) }; } proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; } } PROGRAM { proc main () { return impar(7); } }")))
(display "\n")

; P42 - Probamos un procedimiento que usa a otro declarado DESPUES de el, en el mismo grupo.
; Resultado: 30
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc triple_doble = lambda (int x) { return doble(x * 3); } proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return triple_doble(5); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROGRAMA: FUNCION PRINCIPAL main
;; ---------------------------------------------------------------------------

; P43 - Escribimos main en varias lineas, como en el proyecto, con un if en su return.
; Resultado: Mayor de edad
(mostrar-valor (evaluar-programa (scan&parse "
GLOBALS {
  int edad = 20;
}
PROGRAM {
  proc main () {
    return if (edad >= 18) { \"Mayor de edad\" } else { \"Menor de edad\" };
  }
}")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  LOCALS
;; ---------------------------------------------------------------------------

; P44 - Usamos LOCALS dentro de main: variables locales y un cuerpo de una expresion.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = 2; int y = 3; } { x * y; }; } }")))
(display "\n")

; P45 - Ejecutamos en orden el cuerpo de LOCALS y devolvemos la ultima expresion.
; Resultado: primera, segunda y despues hola mundo
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { string s = \"hola\"; } { print(\"primera\"); print(\"segunda\"); concatenar(s, \" mundo\"); }; } }")))
(display "\n")

; P46 - Usamos LOCALS dentro de una funcion, como el ejemplo triangle del proyecto.
; Resultado: Calculando el area y despues 33.6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float base = 10.5; proc triangulo = lambda (float b, float h) { return LOCALS { float bb = b; float hh = h; } { print(\"Calculando el area\"); (bb * hh) / 2; }; } } PROGRAM { proc main () { return triangulo(base, 6.4); } }")))
(display "\n")

; P47 - Alcance: primero buscamos en el LOCALS de adentro, despues en el de
; afuera y por ultimo en GLOBALS. a = 3 del LOCALS interno y b = 10 del externo.
; Resultado: 13
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return LOCALS { int a = 2; int b = 10; } { LOCALS { int a = 3; } { a + b; }; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS RECURSIVOS DENTRO DE LOCALS
;; ---------------------------------------------------------------------------

; P48 - Declaramos en LOCALS un procedimiento recursivo que usa una variable local.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int n = 5; proc fact = lambda (int k) { return if (k == 0) { 1 } else { k * fact(k - 1) }; } } { fact(n); }; } }")))
(display "\n")

; P49 - Probamos recursion mutua dentro de LOCALS: par e impar en el mismo grupo.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc par = lambda (int n) { return if (n == 0) { True } else { impar(n - 1) }; } proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; } } { par(10); }; } }")))
(display "\n")

; P50 - Probamos un procedimiento recursivo de LOCALS que usa un procedimiento y una
; variable de GLOBALS: 2 elevado a la 10 duplicando.
; Resultado: 1024
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int base = 2; proc doble = lambda (int x) { return (x * base); } } PROGRAM { proc main () { return LOCALS { proc potencia = lambda (int e) { return if (e == 0) { 1 } else { doble(potencia(e - 1)) }; } } { potencia(10); }; } }")))
(display "\n")

; P51 - Probamos una funcion de GLOBALS con LOCALS adentro, cuyo procedimiento local
; llama otra vez a la funcion de GLOBALS: 4 + 3 + 2 + 1 + 0.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumatoria = lambda (int n) { return LOCALS { int previo = 0; proc anterior = lambda (int k) { return sumatoria(k); } } { if (n == 0) { previo } else { n + anterior(sub1(n)) }; }; } } PROGRAM { proc main () { return sumatoria(4); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ASIGNACION
;; ---------------------------------------------------------------------------

; P52 - Asignamos dentro de LOCALS, como el ejemplo triangle del proyecto:
; area empieza en 0 y despues le asignamos (b * h) / 2.
; Resultado: 33.6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float base = 10.5; proc triangulo = lambda (float b, float h) { return LOCALS { float area = 0.0; } { area -> (b * h) / 2; area; }; } } PROGRAM { proc main () { return triangulo(base, 6.4); } }")))
(display "\n")

; P53 - Con un procedimiento cambiamos una variable de GLOBALS: como la asignacion cambia la
; casilla de la referencia, vemos el cambio despues de cada invocacion.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int contador = 0; proc incrementar = lambda () { return contador -> contador + 1; } } PROGRAM { proc main () { return LOCALS { int x = 0; } { incrementar(); incrementar(); incrementar(); contador; }; } }")))
(display "\n")

; P54 - Desde un LOCALS asignamos a una variable de afuera (GLOBALS) y a una local.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return LOCALS { int b = 2; } { a -> a + b; b -> 100; a; }; } }")))
(display "\n")

; P55 - Revisamos que la asignacion solo causa un efecto y devuelve 1, como el set de clase.
; Resultado: 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return a -> 9; } }")))
(display "\n")

; P56 - Cambiamos el tipo de dato de una variable void, como dice el proyecto.
; Resultado: hola
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { void dato = 5; } PROGRAM { proc main () { return LOCALS { int x = 0; } { dato -> \"hola\"; dato; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ASIGNACION: VALIDACION DE TIPOS Y CONSTANTES
;; ---------------------------------------------------------------------------

; P57 - Al modificar validamos con el tipo registrado: un float acepta un
; entero, igual que al declarar (const float valor2 = 20; del proyecto).
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float f = 1.5; } PROGRAM { proc main () { return LOCALS { int x = 0; } { f -> 3; f; }; } }")))
(display "\n")

; P58 - Modificamos una variable de LOCALS con un valor de su mismo tipo.
; Resultado: Hola Ana
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { string saludo = \"Hola\"; } { saludo -> concatenar(saludo, \" Ana\"); saludo; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS: PASO DE PARAMETROS POR VALOR
;; ---------------------------------------------------------------------------

; P59 - Probamos el paso por valor, como el ejemplo de la clase 16: p cambia su parametro
; x a 4, pero eso no cambia la variable a que le pasamos, que sigue en 3.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 3; proc p = lambda (int x) { return x -> 4; } } PROGRAM { proc main () { return LOCALS { int y = 0; } { p(a); a; }; } }")))
(display "\n")

; P60 - Revisamos que dentro del procedimiento el parametro si cambia (es una referencia
; nueva, solo de esa invocacion): p devuelve 4 y a sigue en 3, asi que 4 + 3.
; Resultado: 7
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 3; proc p = lambda (int x) { return LOCALS { int y = 0; } { x -> 4; x; }; } } PROGRAM { proc main () { return (p(a) + a); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  BLOCK
;; ---------------------------------------------------------------------------

; P61 - Probamos el ejemplo BLOCK del proyecto: un BLOCK dentro de square y otro en main.
; Resultado: Bienvenidos a LogicFusion, Funcion square y despues 100
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; proc square = lambda (int x) { return BLOCK { print(\"Funcion square\"); x * x; }; } } PROGRAM { proc main () { return BLOCK { print(\"Bienvenidos a LogicFusion\"); square(a); }; } }")))
(display "\n")

; P62 - Revisamos que BLOCK no crea un ambiente nuevo: sus asignaciones cambian la variable
; de GLOBALS y las ejecutamos en orden: (1 + 1) * 10.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { a -> a + 1; a -> a * 10; a; }; } }")))
(display "\n")

; P63 - Probamos un BLOCK con una sola expresion, el minimo que pide el proyecto.
; Resultado: 5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { 2 + 3; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRINT CON VARIOS ARGUMENTOS
;; ---------------------------------------------------------------------------

; P64 - Usamos print con dos argumentos, como en el ejemplo del while del proyecto:
; los mostramos en la misma linea y devolvemos el ultimo (count).
; Resultado: Cuenta : 1  y despues 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int count = 1; } PROGRAM { proc main () { return print(\"Cuenta : \", count); } }")))
(display "\n")

; P65 - Usamos print con valores de varios tipos: los booleanos salen como True y False.
; Resultado: Activo: True total: 2.5  y despues 2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { bool activo = True; float total = 2.5; } PROGRAM { proc main () { return print(\"Activo: \", activo, \" total: \", total); } }")))
(display "\n")

; P66 - Usamos varios print en un BLOCK con una asignacion en medio, como el ejemplo
; del factorial del proyecto.
; Resultado: El valor es: 1, El valor es: 5 y despues 5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { print(\"El valor es: \", a); a -> 5; print(\"El valor es: \", a); }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS BINARIAS: RELACIONALES CON bool
;; ---------------------------------------------------------------------------

; P67 - Comparamos con > dos booleanos: True cuenta como 1 y False como 0.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { bool activo = True; bool inactivo = False; } PROGRAM { proc main () { return (activo > inactivo); } }")))
(display "\n")

; P68 - Probamos < y <= entre booleanos: False < True y True <= True.
; Resultado: True True  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { print(False < True, \" \", True <= True); True <= True; }; } }")))
(display "\n")

; P69 - Probamos >= entre un booleano y un numero: False (0) no es mayor o igual que 0.5.
; Resultado: False
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (False >= 0.5); } }")))
(display "\n")

; P70 - El resultado de una comparacion es un bool y lo podemos volver a comparar:
; (3 > 2) da True, y True > False.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return ((3 > 2) > False); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  WHILE
;; ---------------------------------------------------------------------------

; P71 - Probamos el ejemplo while del proyecto: contamos de 1 hasta max_num mostrando
; cada valor; al salir, count quedo en 6.
; Resultado: Cuenta : 1 ... Cuenta : 5  y despues 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int max_num = 5; } PROGRAM { proc main () { return LOCALS { int count = 1; } { while (count <= max_num) { print(\"Cuenta : \", count); count -> count + 1; }; count; }; } }")))
(display "\n")

; P72 - Calculamos el factorial con while dentro de un procedimiento, con LOCALS.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc factorial = lambda (int num) { return LOCALS { int result = 1; int i = 1; } { while (i <= num) { result -> result * i; i -> i + 1; }; result; }; } } PROGRAM { proc main () { return factorial(5); } }")))
(display "\n")

; P73 - Si la condicion es falsa desde el principio, no ejecutamos el cuerpo.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = 10; } { while (x < 5) { x -> 0; }; x; }; } }")))
(display "\n")

; P74 - Usamos como condicion una variable bool que el cuerpo cambia.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { bool seguir = True; int vueltas = 0; } { while (seguir) { vueltas -> vueltas + 1; seguir -> vueltas < 3; }; vueltas; }; } }")))
(display "\n")

; P75 - Revisamos que el while, como la asignacion, solo causa efectos y devuelve 1. Si es
; la ultima instruccion del BLOCK, ese 1 es el resultado.
; Resultado: 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { while (False) { 5; } }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  FOR
;; ---------------------------------------------------------------------------

; P76 - Probamos el programa de iteracion completo del proyecto: un while que cuenta
; hasta max_num y un factorial hecho con for.
; Resultado: Cuenta : 1 ... Cuenta : 5, El factorial de 5 es: 120 y despues 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int max_num = 5; proc factorial = lambda (int num) { return LOCALS { int result = 1; int i = 1; } { for (i -> 1; i <= num; i -> i + 1) { result -> result * i; }; result; }; } } PROGRAM { proc main () { return LOCALS { int count = 1; int fact = 0; } { while (count <= max_num) { print(\"Cuenta : \", count); count -> count + 1; }; fact -> factorial(5); print(\"El factorial de 5 es: \", fact); }; } }")))
(display "\n")

; P77 - Probamos el ejemplo for del adendo: resultado = 1 * 2 * 3 * 4 * 5.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int resultado = 1; int i = 1; } { for (i -> 1; i <= 5; i -> i + 1) { resultado -> resultado * i; }; resultado; }; } }")))
(display "\n")

; P78 - Orden del for: ejecutamos el cuerpo antes de la actualizacion, asi
; que mostramos i = 1, 2 y 3, y al salir i quedo en 4.
; Resultado: i = 1, i = 2, i = 3 y despues 4
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int i = 0; } { for (i -> 1; i <= 3; i -> i + 1) { print(\"i = \", i); }; i; }; } }")))
(display "\n")

; P79 - Si la condicion es falsa desde la primera evaluacion, no ejecutamos el
; cuerpo, pero la inicializacion si (una vez): i = 10 y x sigue en 0.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int i = 0; int x = 0; } { for (i -> 10; i < 5; i -> i + 1) { x -> 99; }; i + x; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  SWITCH
;; ---------------------------------------------------------------------------

; P80 - Probamos el ejemplo switch del proyecto con color = "rojo".
; Resultado: Detente
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string color = \"rojo\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { \"Detente\" } case \"amarillo\": { \"Precaucion\" } case \"verde\": { \"Sigue\" } default: { \"Color desconocido\" } }; } }")))
(display "\n")

; P81 - Si ningun case coincide, ejecutamos el default.
; Resultado: Color desconocido
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string color = \"azul\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { \"Detente\" } case \"amarillo\": { \"Precaucion\" } case \"verde\": { \"Sigue\" } default: { \"Color desconocido\" } }; } }")))
(display "\n")

; P82 - Usamos switch con numeros: comparamos igual que ==, asi 2.0 coincide con el case 2.
; Resultado: dos
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float opcion = 2.0; } PROGRAM { proc main () { return switch opcion { case 1: { \"uno\" } case 2: { \"dos\" } default: { \"otro\" } }; } }")))
(display "\n")

; P83 - Solo ejecutamos el bloque de la primera coincidencia: hay dos case 2,
; pero solo sale el print del primero.
; Resultado: primero  y despues primero
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int x = 2; } PROGRAM { proc main () { return switch x { case 1: { print(\"uno\") } case 2: { print(\"primero\") } case 2: { print(\"segundo\") } default: { print(\"otro\") } }; } }")))
(display "\n")

; P84 - Usamos switch dentro de un procedimiento, con un BLOCK en un case para
; ejecutar varias instrucciones.
; Resultado: Avance  y despues 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc semaforo = lambda (string c) { return switch c { case \"verde\": { BLOCK { print(\"Avance\"); 1; } } default: { 0 } }; } } PROGRAM { proc main () { return semaforo(\"verde\"); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  INSTANCIAS SAT: ESTRUCTURA DE DATOS Y TIPO sat
;; ---------------------------------------------------------------------------

; P85 - Guardamos la instancia satisfactible del proyecto en una variable sat:
; al evaluarla queda la estructura instancia-sat, con el numero de variables
; y una lista de literales por clausula.
; Resultado: FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main () { return x; } }")))
(display "\n")

; P86 - Revisamos que es una estructura de datos, no una cadena: instancia-sat? la reconoce.
; Resultado: FNC 2 ((1 or 2) and (-1) and (-2))  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return x; } }")))
(display "\n")
(mostrar-valor (instancia-sat? (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return x; } }"))))
(display "\n")

; P87 - Como valor expresado, usamos una instancia de argumento y de valor de
; retorno de un procedimiento con un parametro sat.
; Resultado: FNC 1 ((1) and (-1))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc identidad = lambda (sat s) { return s; } } PROGRAM { proc main () { return identidad(FNC 1 ((1) and (-1))); } }")))
(display "\n")

; P88 - Modificamos una variable sat con otra instancia SAT.
; Resultado: FNC 3 ((1 or 2 or 3))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 1 ((1)); } PROGRAM { proc main () { return BLOCK { x -> FNC 3 ((1 or 2 or 3)); x; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  INSTANCIAS SAT: VALIDACIONES Y solve
;; ---------------------------------------------------------------------------

; P89 - Probamos el ejemplo 1 del proyecto: instancia satisfactible. Con print
; mostramos el resultado como en el proyecto y despues sale el mismo valor como lista.
; Resultado: (satisfactible (False True True True))  y despues (satisfactible (False True True True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main () { return print(solve(x)); } }")))
(display "\n")

; P90 - Probamos el ejemplo 2 del proyecto: (x or y) and (no x) and (no y) no tiene solucion.
; Resultado: (insatisfactible ())  y despues (insatisfactible ())
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return print(solve(x)); } }")))
(display "\n")

; P91 - Usamos solve con la instancia escrita directamente como argumento.
; Resultado: (satisfactible (False True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return solve(FNC 2 ((1 or 2) and (-1))); } }")))
(display "\n")

; P92 - El resultado de solve es un valor void y lo podemos guardar en una
; variable; solve no modifica la instancia, que sigue igual.
; Resultado: (satisfactible (True))  y despues FNC 1 ((1))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 1 ((1)); void resultado = 0; } PROGRAM { proc main () { return BLOCK { resultado -> solve(x); print(resultado); x; }; } }")))
(display "\n")

; P93 - Probamos validaciones que si pasan: una misma variable aparece varias veces,
; incluso con signos diferentes, y el literal mas alto es n. (1 or -1) siempre
; es verdadera y (3) obliga a que la variable 3 sea True.
; Resultado: (satisfactible (True True True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 3 ((1 or -1) and (3) and (3 or -2)); } PROGRAM { proc main () { return solve(x); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  TIPOS COMPUESTOS
;; ---------------------------------------------------------------------------
;; Como los literales todavia no estan, en P94-P98 llamamos directamente a
;; validar-tipo con valores armados como los vamos a guardar en el interpretador:
;; listas de Racket, crear-vector y crear-diccionario.

; P94 - Revisamos que list<int> acepta una lista de enteros.
; Resultado: (1 2 3)
(mostrar-valor (validar-tipo (tipo-lista (tipo-entero)) (list 1 2 3) 'nums))
(display "\n")

; P95 - Revisamos que vector<float> acepta un vector de numeros, como
; vector<float> nums4 = [1.5, 2.3, 3.8]; del proyecto.
; Al pasar la validacion, guardamos el tipo del vector (float) en la casilla.
; Resultado: [1.5, 2.3, 3.8]
(mostrar-valor (validar-tipo (tipo-vector (tipo-flotante)) (crear-vector (list 1.5 2.3 3.8)) 'nums4))
(display "\n")

; P96 - Probamos dict<string, int> con los pares del proyecto {"Juan": 25, "Ana": 30}.
; Al pasar la validacion, guardamos en el diccionario sus tipos (string e int).
; Resultado: {"Juan": 25, "Ana": 30}
(mostrar-valor (validar-tipo (tipo-diccionario (tipo-cadena) (tipo-entero))
                             (crear-diccionario (list (list "Juan" 25) (list "Ana" 30))) 'edades))
(display "\n")

; P97 - Revisamos que dict<string, void> acepta valores de cualquier tipo, como
; dict<string, void> datos = {"Nombre": "Juan", "Edad": 40, "Casado": True}; del proyecto.
; Resultado: {"Nombre": "Juan", "Edad": 40, "Casado": True}
(mostrar-valor (validar-tipo (tipo-diccionario (tipo-cadena) (tipo-void))
                             (crear-diccionario (list (list "Nombre" "Juan") (list "Edad" 40) (list "Casado" #t))) 'datos))
(display "\n")

; P98 - Probamos tipos compuestos dentro de otros: list<list<int>>.
; Resultado: ((1 2) () (3))
(mostrar-valor (validar-tipo (tipo-lista (tipo-lista (tipo-entero))) (list (list 1 2) (list) (list 3)) 'matriz))
(display "\n")

; P99 - En un programa: el resultado de solve es una lista, asi que lo podemos
; guardar en una variable list<void>.
; Resultado: (satisfactible (True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> r = solve(FNC 1 ((1))); } PROGRAM { proc main () { return r; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  LISTAS (adendo 5 del proyecto)
;; ---------------------------------------------------------------------------

; P100 - Probamos el literal de lista del proyecto: list<int> nums1 = (1, 2, 3);
; Resultado: (1 2 3)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums1 = (1, 2, 3); } PROGRAM { proc main () { return nums1; } }")))
(display "\n")

; P101 - Revisamos que los elementos son expresiones y list<float> acepta decimales, como
; list<float> nums2 = (1.5, 2.3, 3.8); del proyecto.
; Resultado: ((1.5 2.3 3.8) (5 6))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<float> nums2 = (1.5, 2.3, 3.8); int a = 2; } PROGRAM { proc main () { return (nums2, (a + 3, a * 3)); } }")))
(display "\n")

; P102 - Probamos 5.0.1 empty y 5.0.2 empty?: empty?(empty) da True y empty?((1, 2, 3)) da False.
; Resultado: (() True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = empty; } PROGRAM { proc main () { return (nums, empty?(empty), empty?((1, 2, 3))); } }")))
(display "\n")

; P103 - Probamos 5.0.3 make-list: nums = make-list(1, empty); y despues
; nums = make-list(2, nums); da (2 1).
; Resultado: (2 1)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = make-list(1, empty); } PROGRAM { proc main () { return BLOCK { nums -> make-list(2, nums); nums; }; } }")))
(display "\n")

; P104 - Probamos 5.0.4 list?: list?(empty) da True y list?(42) da False; una instancia
; SAT tampoco es una lista.
; Resultado: (True False False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (list?(empty), list?(42), list?(FNC 1 ((1)))); } }")))
(display "\n")

; P105 - Probamos 5.0.5 head y 5.0.6 tail con nums = (10, 20, 30).
; Resultado: (10 (20 30))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return (head(nums), tail(nums)); } }")))
(display "\n")

; P106 - Probamos 5.0.7 append: a = (1, 2) y b = (3, 4) dan (1 2 3 4).
; Resultado: (1 2 3 4)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> a = (1, 2); list<int> b = (3, 4); } PROGRAM { proc main () { return append(a, b); } }")))
(display "\n")

; P107 - Probamos 5.0.8 ref-list y 5.0.9 length con nums = (10, 20, 30).
; Resultado: (20 3)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return (ref-list(nums, 1), length(nums)); } }")))
(display "\n")

; P108 - 5.0.10 Revisamos que las listas son inmutables: make-list, tail y append dan
; listas nuevas y la original no cambia.
; Resultado: (0 1 2), (2), (1 2 1 2)  y despues (1 2)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> a = (1, 2); } PROGRAM { proc main () { return BLOCK { print(make-list(0, a)); print(tail(a)); print(append(a, a)); a; }; } }")))
(display "\n")

; P109 - Probamos listas de un solo elemento (con make-list, porque (5) es el 5
; agrupado), listas de listas y print con booleanos.
; Resultado: ((5) ((1 2) (3)))  y  (True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<list<int>> m = ((1, 2), make-list(3, empty)); } PROGRAM { proc main () { return BLOCK { print((True, False)); (make-list(5, empty), m); }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  VECTORES (adendo 7 del proyecto)
;; ---------------------------------------------------------------------------
;; Con print mostramos los vectores como en el proyecto, entre corchetes y con
;; comas: [10, 20, 30]. Por eso en cada prueba mostramos el vector con print y
;; devolvemos un valor corto.

; P110 - Probamos los literales de vector del proyecto:
; vector<int> nums3 = [1, 2, 3];  y  vector<float> nums4 = [1.5, 2.3, 3.8];
; Resultado: [1, 2, 3] [1.5, 2.3, 3.8]  y despues 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> nums3 = [1, 2, 3]; vector<float> nums4 = [1.5, 2.3, 3.8]; } PROGRAM { proc main () { return BLOCK { print(nums3, \" \", nums4); ref-vector(nums3, 2); }; } }")))
(display "\n")

; P111 - Probamos 7.0.1 vector?: vector?(v) da True y vector?(42) da False; una lista
; no es un vector.
; Resultado: (True False False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return (vector?(v), vector?(42), vector?((1, 2))); } }")))
(display "\n")

; P112 - 7.0.2 make-vector(n): iniciamos las posiciones segun el tipo
; declarado: 0 para int y False para bool.
; Resultado: [0, 0, 0] [False, False]  y despues 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = make-vector(3); vector<bool> b = make-vector(2); } PROGRAM { proc main () { return BLOCK { print(v, \" \", b); length((ref-vector(v, 0), ref-vector(v, 1), ref-vector(v, 2))); }; } }")))
(display "\n")

; P113 - Probamos 7.0.3 ref-vector: v = [10, 20, 30] y ref-vector(v, 1) da 20.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return ref-vector(v, 1); } }")))
(display "\n")

; P114 - Probamos 7.0.4 set-vector: set-vector(v, 1, 50); ref-vector(v, 1) da 50.
; Resultado: [10, 50, 30]  y despues 50
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return BLOCK { set-vector(v, 1, 50); print(v); ref-vector(v, 1); }; } }")))
(display "\n")

; P115 - Probamos 7.0.5 append-vector: append-vector(v, 40) deja [10, 20, 30, 40].
; Resultado: [10, 20, 30, 40]  y despues 40
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return BLOCK { append-vector(v, 40); print(v); ref-vector(v, 3); }; } }")))
(display "\n")

; P116 - Probamos 7.0.6 delete-val-vector: delete-val-vector(v, 1) deja [10, 30, 40].
; Resultado: [10, 30, 40]  y despues 30
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return BLOCK { delete-val-vector(v, 1); print(v); ref-vector(v, 1); }; } }")))
(display "\n")

; P117 - Probamos 7.0.7 insert-val-vector: insert-val-vector(v, 1, -5) deja
; [10, -5, 20, 30, 40]; con la posicion igual al tamano, queda al final.
; Resultado: [10, -5, 20, 30, 40], [10, -5, 20, 30, 40, 50]  y despues -5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return BLOCK { insert-val-vector(v, 1, -5); print(v); insert-val-vector(v, 5, 50); print(v); ref-vector(v, 1); }; } }")))
(display "\n")

; P118 - 7.0.8 Revisamos que los vectores son mutables y las operaciones "modifican
; directamente el vector recibido": un procedimiento que recibe v y le hace
; set-vector cambia el mismo vector.
; Resultado: [99, 20]  y despues 99
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20]; proc poner = lambda (vector<int> w) { return set-vector(w, 0, 99); } } PROGRAM { proc main () { return BLOCK { poner(v); print(v); ref-vector(v, 0); }; } }")))
(display "\n")

; P119 - Revisamos que vector<void> acepta valores de cualquier tipo, como dice el proyecto
; ("excepto cuando se utiliza el tipo de dato void"); un vector puede empezar vacio.
; Resultado: [1, "hola", True]  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<void> v = []; } PROGRAM { proc main () { return BLOCK { append-vector(v, 1); append-vector(v, \"hola\"); append-vector(v, True); print(v); ref-vector(v, 2); }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  DICCIONARIOS (adendo 6 del proyecto)
;; ---------------------------------------------------------------------------
;; Con print mostramos los diccionarios entre llaves, cada par como clave: valor.

; P120 - Probamos el literal del proyecto: dict<string, int> edades = {"Juan": 25, "Ana": 30};
; Resultado: {"Juan": 25, "Ana": 30}  y despues 30
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return BLOCK { print(edades); ref-dict(edades, \"Ana\"); }; } }")))
(display "\n")

; P121 - Revisamos que dict<string, void> acepta valores de cualquier tipo, como
; dict<string, void> datos = {"Nombre": "Juan", "Edad": 40, "Casado": True}; del proyecto.
; Resultado: {"Nombre": "Juan", "Edad": 40, "Casado": True}  y despues 40
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, void> datos = {\"Nombre\": \"Juan\", \"Edad\": 40, \"Casado\": True}; } PROGRAM { proc main () { return BLOCK { print(datos); ref-dict(datos, \"Edad\"); }; } }")))
(display "\n")

; P122 - Probamos 6.0.1 create-dict() y 6.0.2 dict?: dict?(d) da True y dict?(42) da False.
; Resultado: {}  y despues (True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { print(d); (dict?(d), dict?(42)); }; } }")))
(display "\n")

; P123 - Probamos 6.0.3 ref-dict: set-dict(d, "edad", 34); ref-dict(d, "edad") da 34.
; Resultado: 34
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { set-dict(d, \"edad\", 34); ref-dict(d, \"edad\"); }; } }")))
(display "\n")

; P124 - Probamos 6.0.4 set-dict: con 34 y despues 35, la clave queda con 35.
; Resultado: {"edad": 35}  y despues 35
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { set-dict(d, \"edad\", 34); set-dict(d, \"edad\", 35); print(d); ref-dict(d, \"edad\"); }; } }")))
(display "\n")

; P125 - Probamos 6.0.5 keys y 6.0.6 values: las claves y los valores, en el orden
; correspondiente; keys-dict y values-dict hacen lo mismo.
; Resultado: (("Juan" "Ana") (25 30) ("Juan" "Ana") (25 30))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return (keys(d), values(d), keys-dict(d), values-dict(d)); } }")))
(display "\n")

; P126 - Con append-dict agregamos un par nuevo al final.
; Resultado: {"Juan": 25, "Ana": 30, "Luis": 18}  y despues 18
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return BLOCK { append-dict(d, \"Luis\", 18); print(d); ref-dict(d, \"Luis\"); }; } }")))
(display "\n")

; P127 - Con make-dict creamos un diccionario "con claves y valores especificos".
; Resultado: {"Juan": 25, "Ana": 30}  y despues 25
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = make-dict((\"Juan\", \"Ana\"), (25, 30)); } PROGRAM { proc main () { return BLOCK { print(d); ref-dict(d, \"Juan\"); }; } }")))
(display "\n")

; P128 - Revisamos que los valores son mutables a traves de las claves: un procedimiento que
; recibe el diccionario y le hace set-dict cambia el mismo diccionario.
; Resultado: {"Juan": 26}  y despues 26
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25}; proc cumplir = lambda (dict<string, int> e) { return set-dict(e, \"Juan\", ref-dict(e, \"Juan\") + 1); } } PROGRAM { proc main () { return BLOCK { cumplir(d); print(d); ref-dict(d, \"Juan\"); }; } }")))
(display "\n")

; P129 - Probamos claves de tipo int, un diccionario adentro de un if y un diccionario
; vacio con {}: la "{" no choca con las llaves de los bloques.
; Resultado: ("dos" 0)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<int, string> numeros = {1: \"uno\", 2: \"dos\"}; } PROGRAM { proc main () { return (ref-dict(numeros, 2), length(keys(if (False) { {1: 1} } else { {} }))); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  TIPOS DE LOS ARGUMENTOS AL INVOCAR UN PROCEDIMIENTO
;; ---------------------------------------------------------------------------
;; Cada parametro es una variable nueva cuyo valor inicial es el argumento,
;; asi que en validar-argumentos lo revisamos con validar-tipo, como una declaracion.

; P130 - Revisamos que un parametro float recibe enteros, igual que  const float valor2 = 20;
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc area = lambda (float b, float h) { return ((b * h) / 2); } } PROGRAM { proc main () { return area(3, 4); } }")))
(display "\n")

; P131 - Un parametro void no lo validamos: recibe un numero y despues una cadena.
; Resultado: (5 "hola")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc mismo = lambda (void x) { return x; } } PROGRAM { proc main () { return (mismo(5), mismo(\"hola\")); } }")))
(display "\n")

; P132 - Pasamos una lista de enteros a un parametro list<int>, en cada llamada
; recursiva.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumar = lambda (list<int> l) { return if (empty?(l)) { 0 } else { head(l) + sumar(tail(l)) }; } } PROGRAM { proc main () { return sumar((1, 2, 3)); } }")))
(display "\n")

; P133 - Pasamos una instancia SAT a un parametro sat.
; Resultado: (satisfactible (True False))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc resolver = lambda (sat s) { return solve(s); } } PROGRAM { proc main () { return resolver(FNC 2 ((1) and (-2))); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  OPERACIONES Y PRECEDENCIA
;; ---------------------------------------------------------------------------
;; Escribimos las operaciones como en el proyecto: con el guion para la
;; resta y sin parentesis obligatorios. El * y el / los hacemos antes que el +
;; y el -, y estos antes que los relacionales.

; P134 - Precedencia: en 2 + 3 * 4 hacemos primero la multiplicacion; con
; parentesis, (2 + 3) * 4, primero la suma.
; Resultado: 14  y despues 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { print(2 + 3 * 4); (2 + 3) * 4; }; } }")))
(display "\n")

; P135 - Dentro de un mismo nivel operamos de izquierda a derecha:
; 10 - 4 - 3 es (10 - 4) - 3 y 100 / 10 / 4 es (100 / 10) / 4.
; Resultado: 3  y despues 2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { print(10 - 4 - 3); 100 / 10 / 4; }; } }")))
(display "\n")

; P136 - Calculamos el area del ejemplo de LOCALS del proyecto: area -> base * height / 2.
; Resultado: 25
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int base = 10; int height = 5; proc triangle = lambda (int base, int height) { return LOCALS { int area = 0; } { area -> base * height / 2; area; }; } } PROGRAM { proc main () { return triangle(base, height); } }")))
(display "\n")

; P137 - Probamos el menos unario: -5 + 3, la resta 4-5 escrita sin espacios,
; 4 - -5 y -x con un flotante.
; Resultado: -2 -1 9  y despues -2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float x = 2.5; } PROGRAM { proc main () { return BLOCK { print(-5 + 3, \" \", 4-5, \" \", 4 - -5); -x; }; } }")))
(display "\n")

; P138 - Relacionales con operaciones a cada lado: primero hacemos las
; operaciones y despues comparamos, como en if (edad >= 18) del proyecto.
; Resultado: True True  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 17; int n = 6; } PROGRAM { proc main () { return BLOCK { print(edad + 1 >= 18, \" \", n * 2 == n + n); n - 1 < n; }; } }")))
(display "\n")

; P139 - Escribimos la asignacion como en el proyecto, con y sin espacios:
; a ->9; b->True.
; Resultado: 9 True  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 5; bool b = False; } PROGRAM { proc main () { return BLOCK { a ->9; b->True; print(a, \" \", b); }; } }")))
(display "\n")

; P140 - Usamos juntas las dos primitivas de cadenas del proyecto: longitud de lo
; que da concatenar.
; Resultado: Hola Robinson  y despues 13
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { proc main () { return LOCALS { string saludo = concatenar(\"Hola \", nombre); } { print(saludo); longitud(saludo); }; } }")))
(display "\n")

; P141 - Copiamos tal cual el programa de iteracion del proyecto: despues de
; la } del while y del for no hay ";".                             [WHILE] [FOR]
; Resultado: Cuenta : 1 ... Cuenta : 5, El factorial de 5 es: 120  y despues 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int max_num = 5; proc factorial = lambda (int num) { return LOCALS { int result = 1; int i = 1; } { for (i -> 1; i <= num; i -> i + 1) { result -> result * i; } result; }; } } PROGRAM { proc main () { return LOCALS { int count = 1; int fact = 0; } { while (count <= max_num) { print(\"Cuenta : \", count); count -> count + 1; } fact -> factorial(5); print(\"El factorial de 5 es: \", fact); }; } }")))
(display "\n")

; P142 - Copiamos tal cual el for del adendo, sin ";" despues de la }.   [FOR]
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int resultado = 1; int i = 1; } { for (i -> 1; i <= 5; i -> i + 1) { resultado -> resultado * i; } resultado; }; } }")))
(display "\n")

; P143 - Copiamos tal cual el while del adendo, y un while dentro de otro:
; el de adentro tampoco lleva ";".                                 [WHILE]
; Resultado: Iteracion: 0 ... Iteracion: 4  y despues 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int contador = 0; } PROGRAM { proc main () { return LOCALS { int total = 0; int j = 0; } { while (contador < 5) { print(\"Iteracion: \", contador); contador -> contador + 1; } contador -> 0; while (contador < 3) { j -> 0; while (j < 2) { total -> total + 1; j -> j + 1; } contador -> contador + 1; } total; }; } }")))
(display "\n")

; P144 - Usamos make-list con un elemento del mismo tipo que los de la lista, en
; cadenas y en booleanos.                                           [LISTAS]
; Resultado: ("z" "a" "b")  y despues (False True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<string> s = (\"a\", \"b\"); list<bool> b = (True, False); } PROGRAM { proc main () { return BLOCK { print(make-list(\"z\", s)); make-list(False, b); }; } }")))
(display "\n")

; P145 - Revisamos que un float acepta enteros, como en las declaraciones: un entero
; entra en una lista de float y unimos una lista de int con una de float.   [LISTAS]
; Resultado: (1 1.5 2.5)  y despues (1 2 1.5 2.5)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<float> f = (1.5, 2.5); } PROGRAM { proc main () { return BLOCK { print(make-list(1, f)); append((1, 2), f); }; } }")))
(display "\n")

; P146 - Juntamos una lista vacia con cualquier tipo: es el caso base de las
; funciones recursivas que arman listas.                           [LISTAS] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: (4 3 2 1)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc rango = lambda (int n) { return if (n == 0) { empty } else { make-list(n, rango(n - 1)) }; } } PROGRAM { proc main () { return append(empty, rango(4)); } }")))
(display "\n")

; P147 - Una lista void puede mezclar tipos, asi que en make-list y append no la
; revisamos.                                                        [LISTAS] [TIPOS COMPUESTOS]
; Resultado: (True 1 "dos" False False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> l = (1, \"dos\"); } PROGRAM { proc main () { return append(make-list(True, l), (False, False)); } }")))
(display "\n")

; P148 - Una list<void> no la revisamos aunque todos sus elementos sean del
; mismo tipo: miramos el tipo con que se declaro la variable, no lo que
; tiene adentro. "a la variables de tipo void no se les debe hacer
; validacion de tipo alguna".                                      [LISTAS] [TIPOS COMPUESTOS]
; Resultado: ("a" 1 2)  y despues (1 2 "x" "y")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> l = (1, 2); } PROGRAM { proc main () { return BLOCK { print(make-list(\"a\", l)); append(l, (\"x\", \"y\")); }; } }")))
(display "\n")

; P149 - Revisamos que una list<float> que solo tiene enteros sigue siendo de float, asi
; que acepta un decimal.                                           [LISTAS] [TIPOS COMPUESTOS]
; Resultado: (1.5 1 2)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<float> f = (1, 2); } PROGRAM { proc main () { return make-list(1.5, f); } }")))
(display "\n")

; P150 - Tambien lo probamos con el tipo de un parametro y con una variable de
; LOCALS que vamos cambiando con ->.                               [LISTAS] [PROCEDIMIENTOS] [LOCALS]
; Resultado: ("x" 1 2)  y despues ("a" 1 2 True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc agregar = lambda (list<void> l) { return make-list(\"x\", l); } } PROGRAM { proc main () { return LOCALS { list<void> l = (1, 2); } { print(agregar((1, 2))); l -> make-list(\"a\", l); l -> append(l, (True, False)); l; }; } }")))
(display "\n")

; P151 - Revisamos que un make-list o un append dentro de otro conserva el tipo de la
; list<void>, y una variable void que tiene una lista tampoco la revisamos. [LISTAS] [TIPOS COMPUESTOS]
; Resultado: ("a" 1 1 2)  y despues ("z" True 3)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> l = (1, 2); void x = (True, 3); } PROGRAM { proc main () { return BLOCK { print(make-list(\"a\", make-list(1, append(l, empty)))); make-list(\"z\", x); }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  RETURN SIN PUNTO Y COMA
;; ---------------------------------------------------------------------------
;; Copiamos tal cual los ejemplos de las paginas 3 y 4 del proyecto, con sus
;; saltos de linea y sus comentarios con %. El return termina en la } del
;; BLOCK o del LOCALS, sin ";".

; P152 - Probamos el ejemplo de BLOCK del proyecto (pag. 3), tal cual. [RETURN] [BLOCK]
; Resultado: escribe Bienvenidos a LogicFusion y Funcion square, y da 100
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n int a = 10;\n proc square = lambda (int x) {\n return BLOCK {\n print(\"Funcion square\");\n x * x;\n }\n }\n } % End of Globals\nPROGRAM{\n proc main() {\n return BLOCK {\n print(\"Bienvenidos a LogicFusion\");\n square(a);\n }\n }\n}")))
(display "\n")

; P153 - Probamos el ejemplo de LOCALS del proyecto (pag. 4), tal cual. [RETURN] [LOCALS]
; Resultado: escribe las dos instrucciones del cuerpo y da 33.6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n float base = 10.5;\n proc triangle = lambda (float base, float height) {\n return LOCALS {\n float area = 0;\n float b = base;\n float h = height;\n } {\n print(\"Esta es la primera instruccion del cuerpo\");\n print(\"Esta es la segunda instruccion y la siguiente es la tercera\");\n area -> base * height / 2;\n area;\n } % end of locals returns the area\n } % end of triangle\n} % End of Globals\nPROGRAM{\n proc main() {\n return triangle(base, 6.4);\n }\n}")))
(display "\n")

; P154 - Probamos el ejemplo de iteracion del proyecto (pag. 4), tal cual. [RETURN] [WHILE] [FOR]
; Resultado: escribe Cuenta: 1 hasta Cuenta: 5 y El factorial de 5 es: 120, y da 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n int max_num = 5;\n proc factorial = lambda (int num) {\n return LOCALS {\n int result = 1;\n int i = 1;\n } {\n for (i ->1; i <= num; i -> i+1) {\n result -> result * i;\n }\n result; % Retorna el factorial\n } % End of locals\n } % End factorial\n} % End globals\n\nPROGRAM {\n proc main() {\n return LOCALS {\n int count = 1;\n int fact = 0;\n } {\n while (count <= max_num) {\n print(\"Cuenta: \", count);\n count -> count + 1;\n }\n\n fact -> factorial(5);\n print(\"El factorial de 5 es: \", fact);\n } % End of locals\n } % end of main\n} % end of Program")))
(display "\n")

; P155 - Usamos la forma general  { return <cuerpo> }  sin ";", en un proc, en un
; lambda que devolvemos,  en un proc de LOCALS y en main.            [RETURN] [PROCEDIMIENTOS] [LOCALS]
; Resultado: 9  y despues 15  y despues 24
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc cuadrado = lambda (int x) { return x * x } proc sumador = lambda (int n) { return lambda (int m) { return n + m } } } PROGRAM { proc main () { return LOCALS { proc triple = lambda (int x) { return x * 3 } } { print(cuadrado(3)); print(sumador(10)(5)); triple(8); } } }")))
(display "\n")

; P156 - Mezclamos con ";" y sin ";" en el mismo programa, y la
; recursion funciona igual.                                          [RETURN] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc uno = lambda () { return 1; } proc fact = lambda (int n) { return if (n == 0) { uno() } else { n * fact(n - 1) } } } PROGRAM { proc main () { return fact(5); } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  RETURN DENTRO DE LAS RAMAS DEL IF
;; ---------------------------------------------------------------------------
;; El cuerpo de un proc puede ser un if con un return en cada rama, como el
;; factorial recursivo del adendo (pag. 11).

; P157 - Copiamos tal cual el factorial recursivo del adendo (pag. 11), con sus saltos de
; linea. Guardamos el resultado en una variable de LOCALS.          [RETURN] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n proc factorial = lambda (int n) {\n if (n <= 1) {\n return 1;\n } else {\n return (n * factorial(n - 1));\n }\n }\n} PROGRAM { proc main () { return LOCALS { int resultado = factorial(5); } { resultado; }; } }")))
(display "\n")

; P158 - Ponemos un if dentro de la rama del else: cada rama tiene su return. Los
; return tambien pueden ir sin ";".                                  [RETURN] [CONDICIONALES]
; Resultado: escribe positivo y cero, y da negativo
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc signo = lambda (int n) { if (n > 0) { return \"positivo\" } else { if (n == 0) { return \"cero\" } else { return \"negativo\" } } } } PROGRAM { proc main () { return BLOCK { print(signo(3)); print(signo(0)); signo(-2); }; } }")))
(display "\n")

; P159 - Probamos que main tambien puede tener un if con un return en cada rama, como el
; ejemplo de la edad del adendo.                                     [RETURN] [CONDICIONALES]
; Resultado: Mayor de edad
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { if (edad >= 18) { return \"Mayor de edad\"; } else { return \"Menor de edad\"; } } }")))
(display "\n")

; P160 - Probamos recursion mutua con if y return en las ramas, en procs de LOCALS, y
; un lambda guardado en una variable con el mismo cuerpo.            [RETURN] [LOCALS] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: True  y despues 7
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { void abs = lambda (int x) { if (x < 0) { return -x; } else { return x; } }; proc par = lambda (int n) { if (n == 0) { return True; } else { return impar(n - 1); } } proc impar = lambda (int n) { if (n == 0) { return False; } else { return par(n - 1); } } } { print(par(4)); abs(-7); }; } }")))
(display "\n")

; P161 - Probamos que la rama puede devolver un BLOCK, y la recursion llega a 1000 niveles
; igual que con  return if (...) { ... } else { ... }.               [RETURN] [BLOCK] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: escribe rama si, da 20  y despues 1000
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { if (n > 0) { return BLOCK { print(\"rama si\"); n * 10; } } else { return 0; } } proc cuenta = lambda (int n) { if (n == 0) { return 0; } else { return 1 + cuenta(n - 1); } } } PROGRAM { proc main () { return BLOCK { print(f(2)); cuenta(1000); }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  DECLARACIONES EN CUALQUIER ORDEN
;; ---------------------------------------------------------------------------
;; En GLOBALS y en LOCALS escribimos las variables, constantes y proc en
;; cualquier orden, y una variable puede llamar un proc del mismo bloque.

; P162 - Copiamos tal cual los dos ejemplos del adendo (pag. 11), con sus saltos de
; linea: int resultado va despues del proc y lo llama.               [PROCEDIMIENTOS] [VARIABLES]
; Resultado: 16  y despues 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n proc cuadrado = lambda (int x) {\n return x * x;\n }\n int resultado = cuadrado(4);\n} PROGRAM { proc main () { return resultado; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n proc factorial = lambda (int n) {\n if (n <= 1) {\n return 1;\n } else {\n return (n * factorial(n - 1));\n }\n }\n int resultado = factorial(5);\n} PROGRAM { proc main () { return resultado; } }")))
(display "\n")

; P163 - En LOCALS llamamos desde una variable un proc del mismo LOCALS, escrito
; antes o despues de ella: "variables locales (tambien funciones)". [LOCALS] [PROCEDIMIENTOS]
; Resultado: 8  y despues 8
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc doble = lambda (int x) { return x * 2; } int r = doble(4); int s = triple(0) + 8; proc triple = lambda (int x) { return x * 3; } } { print(r); s; }; } }")))
(display "\n")

; P164 - Probamos un proc que usa una variable escrita despues de el, y dos proc con
; recursion mutua tienen una variable en medio.                      [PROCEDIMIENTOS RECURSIVOS] [VARIABLES]
; Resultado: escribe 42 y False, y da 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda () { return base * 2; } int base = 21; proc par = lambda (int n) { if (n == 0) { return True; } else { return impar(n - 1); } } int k = 7; proc impar = lambda (int n) { if (n == 0) { return False; } else { return par(n - 1); } } } PROGRAM { proc main () { return BLOCK { print(f()); print(par(k)); 1; }; } }")))
(display "\n")

; P165 - Revisamos que las variables siguen en orden: cada una ve las anteriores, una
; variable de LOCALS puede usar la de afuera con el mismo nombre, y un proc
; que cambia una variable lo podemos llamar al declarar otra.        [VARIABLES] [LOCALS] [ASIGNACION]
; Resultado: 11  y despues 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; int c = 0; proc inc = lambda () { return c -> c + 1; } int x = inc(); int y = inc(); } PROGRAM { proc main () { return BLOCK { print(LOCALS { int a = a + 10; } { a; }); c; }; } }")))
(display "\n")

; P166 - Probamos una const escrita despues del proc que la usa, y un vector que un
; proc llena al declarar otra variable.                              [CONSTANTES] [VECTORES]
; Resultado: [9, 0]  y despues 101
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumar = lambda (int x) { return x + MAX; } const int MAX = 100; proc llenar = lambda (vector<int> v) { return set-vector(v, 0, 9); } vector<int> w = make-vector(2); int z = BLOCK { llenar(w); sumar(1); }; } PROGRAM { proc main () { return BLOCK { print(w); z; }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  RAMAS DEL IF Y DEL SWITCH CON VARIAS EXPRESIONES
;; ---------------------------------------------------------------------------
;; El adendo 8 dice que "Cada rama contiene un bloque de expresiones" y que
;; el if "retorna el resultado del bloque correspondiente". Cada rama del if
;; y cada case o default del switch puede tener varias expresiones separadas
;; por ";", y devolvemos el valor de la ultima.

; P167 - Copiamos tal cual los tres ejemplos del adendo (pag. 10), con sus saltos
; de linea: el if, el if anidado y el switch.                        [CONDICIONALES] [SWITCH]
; Resultado: Mayor de edad,  Adolescente  y despues Detente
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nint edad = 20;\n} PROGRAM { proc main () {\nreturn if (edad >= 18) {\n    \"Mayor de edad\"\n} else {\n    \"Menor de edad\"\n}\n} }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nint edad = 15;\n} PROGRAM { proc main () {\nreturn if (edad < 13) {\n    \"Nino\"\n} else {\n    if (edad < 18) {\n        \"Adolescente\"\n    } else {\n        \"Adulto\"\n    }\n}\n} }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nstring color = \"rojo\";\n} PROGRAM { proc main () {\nreturn switch color {\n    case \"rojo\": {\n        \"Detente\"\n    }\n    case \"amarillo\": {\n        \"Precaucion\"\n    }\n    case \"verde\": {\n        \"Sigue\"\n    }\n    default: {\n        \"Color desconocido\"\n    }\n}\n} }")))
(display "\n")

; P168 - En una rama con varias expresiones devolvemos el valor de la ultima, con o
; sin ";" al final, y solo ejecutamos la rama elegida.               [CONDICIONALES]
; Resultado: escribe rama si, da Mayor de edad,  escribe si  y da 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { return if (edad >= 18) { print(\"rama si\"); \"Mayor de edad\" } else { \"Menor de edad\" }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (False) { print(\"no\"); 1; } else { print(\"si\"); 2; }; } }")))
(display "\n")

; P169 - En una rama asignamos y despues usamos el nuevo valor, y la
; rama puede terminar en otro if.                                    [CONDICIONALES] [ASIGNACION]
; Resultado: 22  y despues escribe mayor a 5 y da mayor a 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return if (a > 5) { 100 } else { a -> a + 10; a * 2 }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int x = 7; } PROGRAM { proc main () { return if (x > 5) { print(\"mayor a 5\"); if (x > 6) { \"mayor a 6\" } else { \"6\" } } else { \"chico\" }; } }")))
(display "\n")

; P170 - En el switch ponemos varias expresiones en cada case y en el default, y
; solo ejecutamos las del case que coincide.                         [SWITCH]
; Resultado: escribe caso rojo, da Detente,  escribe dos, da 20  y escribe
; sin caso, da Color desconocido
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string color = \"rojo\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { print(\"caso rojo\"); \"Detente\" } case \"verde\": { print(\"caso verde\"); \"Sigue\" } default: { print(\"sin caso\"); \"Color desconocido\" } }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int n = 2; } PROGRAM { proc main () { return switch n { case 1: { \"uno\"; } case 2: { print(\"dos\"); n * 10; } default: { 0 } }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string c = \"azul\"; } PROGRAM { proc main () { return switch c { case \"rojo\": { \"Detente\" } default: { print(\"sin caso\"); \"Color desconocido\" } }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  CONDICIONES NUMERICAS
;; ---------------------------------------------------------------------------
;; El adendo 8 dice que "La expresion condicional debe tener un resultado
;; numerico": 0 es falso y cualquier otro numero es verdadero. True y False
;; (lo que dan las comparaciones) tambien sirven. Con otro valor damos error (X84-X87).

; P171 - Probamos condiciones con numeros y booleanos: 0 y 0.0 son falsos, un
; negativo es verdadero, una resta que da 0 es falsa, y un while cuya
; condicion es un numero termina cuando llega a 0.                   [CONDICIONALES] [WHILE]
; Resultado: 2,  2,  1,  2,  1  y despues 0
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (0) { 1 } else { 2 }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (0.0) { 1 } else { 2 }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (-3) { 1 } else { 2 }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (4 - 4) { 1 } else { 2 }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (\"a\" == \"a\") { 1 } else { 2 }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int c = 3; } PROGRAM { proc main () { return BLOCK { while (c) { c -> c - 1; } c; }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  proc COMO TIPO DE DATO
;; ---------------------------------------------------------------------------
;; El proyecto (pag. 2 y 3) sugiere usar las funciones "como un tipo de dato
;; mas" y dice que "pueden ser definidas como valores de tipo proc". proc es
;; un tipo: lo usamos para declarar, para los parametros de un lambda y adentro
;; de un tipo compuesto, y con validar-tipo revisamos que el valor sea un
;; procedimiento.

; P172 - Probamos un proc que vale otro proc, escrito antes o despues de el, con y
; sin ";", y un proc que vale lo que devuelve otro proc.             [PROCEDIMIENTOS] [TIPOS]
; Resultado: 2,  6  y despues 15
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc g = f; proc f = lambda (int x) { return x + 1; } } PROGRAM { proc main () { return g(1); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x * 2; } proc g = f int a = 3 } PROGRAM { proc main () { return g(a); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumador = lambda (int a) { return lambda (int b) { return a + b; }; } proc sumar10 = sumador(10); } PROGRAM { proc main () { return sumar10(5); } }")))
(display "\n")

; P173 - Probamos parametros de tipo proc: uno, dos, y un lambda escrito en la
; llamada.                                                          [PROCEDIMIENTOS] [TIPOS DE LOS ARGUMENTOS]
; Resultado: 5,  11  y despues 36
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x + 1; } proc aplicar = lambda (proc h, int y) { return h(y); } } PROGRAM { proc main () { return aplicar(f, 4); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc componer = lambda (proc f, proc g, int x) { return f(g(x)); } proc inc = lambda (int x) { return x + 1; } proc doble = lambda (int x) { return x * 2; } } PROGRAM { proc main () { return componer(inc, doble, 5); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc aplicar = lambda (proc h, int y) { return h(y); } } PROGRAM { proc main () { return aplicar(lambda (int z) { return z * z; }, 6); } }")))
(display "\n")

; P174 - Un proc lo podemos cambiar por otro con ->, guardar en una
; list<proc>, declarar en LOCALS a partir de otro y ser const.       [PROCEDIMIENTOS] [ASIGNACION] [LISTAS] [LOCALS] [CONSTANTES]
; Resultado: 200,  12,  9  y despues 9
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x; } proc g = lambda (int x) { return x * 100; } } PROGRAM { proc main () { return BLOCK { f -> g; f(2); }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x + 1; } proc g = lambda (int x) { return x * 3; } list<proc> l = (f, g); proc h = head(tail(l)); } PROGRAM { proc main () { return h(4); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc f = lambda (int x) { return x - 1; } proc g = f; } { g(10); }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { const proc c = lambda (int x) { return x; } } PROGRAM { proc main () { return c(9); } }")))
(display "\n")

; P175 - Copiamos tal cual el ejemplo de GLOBALS del proyecto (pag. 2), con sus
; saltos de linea.                                                  [PROGRAMA] [PROCEDIMIENTOS]
; Resultado: 100
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n   int a = 10;\n   float pi = 3.1415;\n   string nombre = \"Robinson\";\n   bool docente? = True;\n   void sinTipo = 5;\n   list<int> nums1 = (1, 2, 3);\n   list<float> nums2 = (1.5, 2.3, 3.8);\n   vector<int> nums3 = [1, 2, 3];\n   vector<float> nums4 = [1.5, 2.3, 3.8];\n   const int valor = 10;\n   const float valor2 = 20;\n   dict<string, int> edades = {\"Juan\": 25,\n       \"Ana\": 30};\n   dict<string, void> datos = {\"Nombre\": \"\n       Juan\", \"Edad\": 40, \"Casado\": True};\n\n   proc square = lambda (int x) {\n      return x * x;\n   }\n\n} PROGRAM{\n\n   proc main() {\n      return square(a);\n   }\n}")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  values Y keys COMO NOMBRES
;; ---------------------------------------------------------------------------
;; El proyecto usa values como nombre de una variable
;; (vector<float> values = [1.0, 2.5, 3.8]; en la pag. 2) y tambien keys(dic)
;; y values(dic) como operaciones de los diccionarios (adendo 6). keys y
;; values son procedimientos del ambiente-inicial, asi que una declaracion
;; con ese nombre los tapa, como cualquier variable de afuera.

; P176 - Probamos el ejemplo de la pag. 2 con values como nombre de un vector, y una
; list, un int de LOCALS y un parametro que se llaman keys o values. [DICCIONARIOS] [VECTORES] [VARIABLES]
; Resultado: escribe [1.0, 2.5, 3.8] y da 2.5,  a,  escribe (1) y da 8,
; 42  y despues 5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<float> values = [1.0, 2.5, 3.8]; } PROGRAM { proc main () { return BLOCK { print(values); ref-vector(values, 1); }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<string> keys = (\"a\", \"b\"); } PROGRAM { proc main () { return head(keys); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"x\": 1}; } PROGRAM { proc main () { return BLOCK { print(values(d)); LOCALS { int values = 7; } { values + 1; }; }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int values) { return values * 2; } } PROGRAM { proc main () { return f(21); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int values = 1; } PROGRAM { proc main () { return BLOCK { values -> values + 4; values; }; } }")))
(display "\n")

; P177 - Revisamos que keys(d) y values(d) del adendo 6 siguen funcionando: con set-dict,
; dentro de un proc, y con values-dict cuando values es un vector.   [DICCIONARIOS]
; Resultado: escribe ("edad" "peso") y da (34 70),  ("a" "b")  y despues (5)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { set-dict(d, \"edad\", 34); set-dict(d, \"peso\", 70); print(keys(d)); values(d); }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc claves = lambda (dict<string, int> d) { return keys(d); } } PROGRAM { proc main () { return claves({\"a\": 1, \"b\": 2}); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<float> values = [1.0]; dict<string, int> d = {\"x\": 5}; } PROGRAM { proc main () { return values-dict(d); } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  ASIGNACION CON =
;; ---------------------------------------------------------------------------
;; En la seccion de operaciones la asignacion va con -> y en el
;; adendo 5 (pag. 7) con = (nums = make-list(2, nums);). Con las dos formas
;; cambiamos el valor de la variable y la expresion da 1. El == sigue
;; siendo la comparacion.

; P178 - Copiamos tal cual el ejemplo del adendo 5 (pag. 7), con nums en LOCALS y
; con nums en GLOBALS.                                              [ASIGNACION] [LISTAS]
; Resultado: (2 1)  y despues (2 1)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS {\nlist<int> nums = make-list(1, empty);\n} {\nnums = make-list(2, nums);\nnums;\n}; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nlist<int> nums = make-list(1, empty);\n} PROGRAM { proc main () { return BLOCK {\nnums = make-list(2, nums);\nnums;\n}; } }")))
(display "\n")

; P179 - Usamos = en un BLOCK junto con ->, en el for y el while, en una rama del
; if, entre procs, un float que recibe un int y a = b = 3.           [ASIGNACION] [CICLOS] [PROCEDIMIENTOS]
; Resultado: 20,  True,  10,  3,  14,  30,  2,  escribe 3 y da 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; int b = 2; } PROGRAM { proc main () { return BLOCK { a = 10; b -> a * 2; b; }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 9; } PROGRAM { proc main () { return a == 9; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int i = 0; int s = 0; } PROGRAM { proc main () { return BLOCK { for (i = 1; i <= 4; i = i + 1) { s = s + i; } s; }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int c = 0; } PROGRAM { proc main () { return BLOCK { while (c < 3) { c = c + 1; } c; }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 0; } PROGRAM { proc main () { return BLOCK { if (True) { a = 7; a * 2 } else { 0 }; }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x + 1; } proc g = lambda (int x) { return x * 10; } } PROGRAM { proc main () { return BLOCK { f = g; f(3); }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float x = 1.5; } PROGRAM { proc main () { return BLOCK { x = 2; x; }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 0; int b = 0; } PROGRAM { proc main () { return BLOCK { a = b = 3; print(b); a; }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  RESULTADO DE main COMO EN EL PROYECTO
;; ---------------------------------------------------------------------------
;; En los adendos el resultado aparece como # True, # False, [10, 30, 40] y
;; (2 1). Lo que devuelve main lo mostramos con mostrar-valor, como print, y no
;; como lo guarda Racket (#t, #f o la estructura del vector).

; P180 - Copiamos tal cual los ejemplos de los adendos que dan un booleano: empty?,
; list?, dict? y vector? (pags. 7, 8 y 9), y un booleano dentro de una lista. [VALORES] [LISTAS] [DICCIONARIOS] [VECTORES]
; Resultado: True,  False,  True,  False,  True,  False,  True,  False
;            y despues (True False 3)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return empty?(empty); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return empty?([1, 2, 3]); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return list?(empty); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return list?(42); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return dict?(d); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return dict?(42); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return vector?(v); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return vector?(42); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> l = (True, False, 3); } PROGRAM { proc main () { return l; } }")))
(display "\n")

; P181 - Probamos main devolviendo un vector o un diccionario: los ejemplos del adendo 7
; (pag. 9) tal cual, un vector vacio y el diccionario edades de la pag. 2. [VECTORES] [DICCIONARIOS]
; Resultado: [10, 30, 40],  [10, -5, 20, 30, 40],  [10, 20, 30, 40],  [0, 0, 0],
;            [],  {"Juan": 25, "Ana": 30}  y despues {}
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return delete-val-vector(v, 1); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return insert-val-vector(v, 1, -5); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return append-vector(v, 40); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = make-vector(3); } PROGRAM { proc main () { return v; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = make-vector(0); } PROGRAM { proc main () { return v; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return edades; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return d; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  CASOS DE ERROR
;; ---------------------------------------------------------------------------
;; Un error detiene el archivo, por eso dejamos estas pruebas dentro de #| |#.
;; Para verlas, copiamos cada una a la ventana de abajo despues de presionar Run.

#|

; X01 - Probamos un tipo que no coincide con el declarado.         [TIPOS]
; Resultado: validar-tipo: La variable a es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { int a = \"hola\"; } PROGRAM { proc main () { return a; } }"))

; X02 - Probamos un decimal, que no cabe en un int.                [TIPOS]
; Resultado: validar-tipo: La variable a es int y no puede guardar 3.5
(evaluar-programa (scan&parse "GLOBALS { int a = 3.5; } PROGRAM { proc main () { return a; } }"))

; X03 - Probamos un numero, que no cabe en un bool.                [TIPOS]
; Resultado: validar-tipo: La variable activo es bool y no puede guardar 1
(evaluar-programa (scan&parse "GLOBALS { bool activo = 1; } PROGRAM { proc main () { return activo; } }"))

; X04 - Usamos una variable que no existe.                         [VARIABLES]
; Resultado: apply-env: Error, la variable no existe: w
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return w; } }"))

; X05 - Revisamos que una declaracion no vea las que vienen despues.  [VARIABLES]
; Resultado: apply-env: Error, la variable no existe: a
(evaluar-programa (scan&parse "GLOBALS { int b = a; int a = 1; } PROGRAM { proc main () { return b; } }"))

; X06 - Pasamos mas argumentos de los que espera el procedimiento.  [INVOCACION DE PROCEDIMIENTOS]
; Resultado: aplicar-procedimiento: El procedimiento espera 1 argumentos y recibio 2
(evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(1, 2); } }"))

; X07 - Invocamos algo que no es un procedimiento.                 [INVOCACION DE PROCEDIMIENTOS]
; La variable a vale 5, asi que no podemos hacer a(2).
; Resultado: evaluar-invocaciones: No se puede invocar porque no es un procedimiento: 5
(evaluar-programa (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return a(2); } }"))

; X08 - Revisamos que una variable de tipo proc guarde un procedimiento: un
; lambda, otro proc o algo que devuelva un proc.                     [PROCEDIMIENTOS] [TIPOS]
; Resultado: validar-tipo: La variable p es proc y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc p = 5 } PROGRAM { proc main () { return p; } }"))

; X09 - Probamos la division entre cero.                           [PRIMITIVAS BINARIAS]
; Resultado: division: No se puede dividir entre cero: 5 / 0
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (5 / 0); } }"))

; X10 - Una variable existe desde que evaluamos su declaracion: no la podemos
; usar en una declaracion anterior. Los proc si los podemos usar antes o
; despues, porque todos existen desde el comienzo del bloque.        [VARIABLES] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: apply-env: Error, la variable no existe: b
(evaluar-programa (scan&parse "GLOBALS { int a = b + 1; int b = 2; } PROGRAM { proc main () { return a; } }"))

; X11 - Probamos PROGRAM sin la funcion principal main.            [PROGRAMA]
; Esperamos un error porque falta la palabra proc despues de PROGRAM {.
; Resultado: parsing: at line 1: looking for "proc", found ... "(" in production ...
(evaluar-programa (scan&parse "GLOBALS { int a = 2; } PROGRAM { (a + 3) }"))

; X12 - Probamos LOCALS sin ninguna declaracion local.             [LOCALS]
; El proyecto dice que LOCALS "debe contener por lo menos una declaracion local".
; Resultado: evaluar-expresion: LOCALS debe tener por lo menos una declaracion local
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { } { 5; }; } }"))

; X13 - Revisamos que una variable de LOCALS no exista afuera de su LOCALS.  [LOCALS]
; Resultado: apply-env: Error, la variable no existe: x
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (LOCALS { int x = 1; } { x; } + x); } }"))

; X14 - Revisamos que las variables de LOCALS tambien validen su tipo.  [LOCALS] [TIPOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = \"hola\"; } { x; }; } }"))

; X15 - Asignamos a una variable que no existe.                    [ASIGNACION]
; Resultado: apply-env: Error, la variable no existe: w
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return w -> 3; } }"))

; X16 - Asignamos un valor de otro tipo, el ejemplo del proyecto: a -> True.   [ASIGNACION] [TIPOS]
; Resultado: validar-tipo: La variable a es int y no puede guardar True
(evaluar-programa (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return a -> True; } }"))

; X17 - Intentamos modificar una constante.                         [ASIGNACION] [CONSTANTES]
; Resultado: evaluar-expresion: La variable pi es const y no se puede modificar
(evaluar-programa (scan&parse "GLOBALS { const float pi = 3.1415; } PROGRAM { proc main () { return pi -> 3; } }"))

; X18 - Una constante de LOCALS tampoco la podemos modificar.  [ASIGNACION] [CONSTANTES] [LOCALS]
; Resultado: evaluar-expresion: La variable limite es const y no se puede modificar
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { const int limite = 10; } { limite -> 20; limite; }; } }"))

; X19 - Al modificar un parametro tambien validamos su tipo.  [ASIGNACION] [TIPOS] [PROCEDIMIENTOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { proc p = lambda (int x) { return x -> \"hola\"; } } PROGRAM { proc main () { return p(1); } }"))

; X20 - Probamos BLOCK sin ninguna expresion: el proyecto pide minimo una.  [BLOCK]
; En la gramatica exigimos una instruccion (una expresion con ";", un while o un
; for) despues de BLOCK {, asi que lo revisamos en el parser.
; Resultado: parsing: at line 1: nonterminal <instruccion> can't begin with ... "}"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { }; } }"))

; X21 - Probamos print sin ningun argumento.                       [PRINT]
; En la gramatica exigimos por lo menos un argumento, asi que lo revisamos en el parser.
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with ... ")"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return print(); } }"))

; X22 - Probamos que los relacionales de orden solo acepten int, bool y float,
; como dice el proyecto: no podemos comparar una cadena con >.   [PRIMITIVAS BINARIAS]
; Resultado: mayor: Solo compara int, float y bool y recibio una cadena: "hola"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (\"hola\" > 1); } }"))

; X23 - Probamos while con el cuerpo vacio: debe tener por lo menos una instruccion.   [WHILE]
; Resultado: parsing: at line 1: nonterminal <instruccion> can't begin with ... "}"
(evaluar-programa (scan&parse "GLOBALS { int x = 1; } PROGRAM { proc main () { return BLOCK { while (x < 3) { } x; }; } }"))

; X24 - Probamos for sin uno de sus tres componentes: los tres son obligatorios.   [FOR]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with ... ";"
(evaluar-programa (scan&parse "GLOBALS { int i = 0; } PROGRAM { proc main () { return BLOCK { for (i -> 1; ; i -> i + 1) { i; } i; }; } }"))

; X25 - Probamos switch sin default: el proyecto dice "Debe incluir una clausula default".  [SWITCH]
; Esperamos un error porque falta otro case o la palabra default antes de la "}".
; Resultado: parsing: at line 1: nonterminal <arbno...> can't begin with ... "}"
(evaluar-programa (scan&parse "GLOBALS { int x = 1; } PROGRAM { proc main () { return switch x { case 1: { \"uno\" } }; } }"))

; X26 - Probamos una instancia SAT sin clausulas: debe tener por lo menos una.   [INSTANCIAS SAT]
; Resultado: parsing: at line 1: nonterminal <clausula> can't begin with ... ")"
(scan&parse "GLOBALS { void x = FNC 2 (); } PROGRAM { proc main () { return 0; } }")

; X27 - Probamos una clausula vacia: "Una clausula contiene uno o mas literales".  [INSTANCIAS SAT]
; Resultado: parsing: at line 1: nonterminal <literal> can't begin with ... ")"
(scan&parse "GLOBALS { void x = FNC 2 ((1 or 2) and ()); } PROGRAM { proc main () { return 0; } }")

; X28 - Revisamos que una variable sat solo acepte instancias SAT.  [TIPOS] [INSTANCIAS SAT]
; Resultado: validar-tipo: La variable x es sat y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { sat x = 5; } PROGRAM { proc main () { return x; } }"))

; X29 - Al modificar una variable sat tambien validamos el tipo.  [TIPOS] [INSTANCIAS SAT] [ASIGNACION]
; Resultado: validar-tipo: La variable x es sat y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { sat x = FNC 1 ((1)); } PROGRAM { proc main () { return x -> \"hola\"; } }"))

; X30 - "El numero de variables de la instancia debe ser un entero positivo".   [INSTANCIAS SAT]
; Resultado: evaluar-expresion: El numero de variables de la instancia SAT debe ser un entero positivo: 0
(evaluar-programa (scan&parse "GLOBALS { sat x = FNC 0 ((1)); } PROGRAM { proc main () { return 0; } }"))

; X31 - "Los indices de las variables deben estar entre 1 y n": 3 con n = 2.   [INSTANCIAS SAT]
; Resultado: evaluar-expresion: El literal 3 esta fuera de rango: los indices de las variables deben estar entre 1 y 2
(evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 3)); } PROGRAM { proc main () { return 0; } }"))

; X32 - El literal 0 no es ninguna variable (los indices empiezan en 1).   [INSTANCIAS SAT]
; Resultado: evaluar-expresion: El literal 0 esta fuera de rango: los indices de las variables deben estar entre 1 y 2
(evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1) and (0)); } PROGRAM { proc main () { return 0; } }"))

; X33 - Llamamos solve con un valor que no es una instancia SAT.   [INSTANCIAS SAT]
; Resultado: solve: solve debe recibir una instancia SAT y recibio 5
(evaluar-programa (scan&parse "GLOBALS { int x = 5; } PROGRAM { proc main () { return solve(x); } }"))

; X34 - Probamos list<int> con un elemento que no es int: el resultado de solve
; tiene la palabra satisfactible y una lista.                    [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable r es list<int> y no puede guardar (satisfactible (True))
(evaluar-programa (scan&parse "GLOBALS { list<int> r = solve(FNC 1 ((1))); } PROGRAM { proc main () { return r; } }"))

; X35 - Revisamos que un numero no sea una lista.                  [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable nums es list<int> y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = 5; } PROGRAM { proc main () { return nums; } }"))

; X36 - Probamos una lista donde vector<int> exige un vector.     [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable v es vector<int> y no puede guardar (1 2)
(validar-tipo (tipo-vector (tipo-entero)) (list 1 2) 'v)

; X37 - Probamos dict<string,int> con un valor que no es int.      [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable edades es dict<string,int> y no puede guardar ...
(validar-tipo (tipo-diccionario (tipo-cadena) (tipo-entero)) (crear-diccionario (list (list "Juan" "veinte"))) 'edades)

; X38 - Probamos head de la lista vacia: "Genera un error si la lista esta vacia".   [LISTAS]
; Resultado: head: La lista esta vacia
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return head(empty); } }"))

; X39 - Probamos tail de la lista vacia.                              [LISTAS]
; Resultado: tail: La lista esta vacia
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return tail(empty); } }"))

; X40 - Probamos ref-list con una posicion fuera de rango (las posiciones van de 0 a 2).  [LISTAS]
; Resultado: ref-list: La posicion 3 esta fuera de rango: la lista tiene 3 elementos
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return ref-list(nums, 3); } }"))

; X41 - Revisamos que las primitivas de listas solo reciban listas.  [LISTAS]
; Resultado: length: Debe recibir una lista y recibio 5
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return length(5); } }"))

; X42 - Ponemos un elemento de otro tipo en un list<int>.          [LISTAS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable nums es list<int> y no puede guardar (1 "dos")
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (1, \"dos\"); } PROGRAM { proc main () { return nums; } }"))

; X43 - Probamos ref-vector con una posicion fuera de rango.       [VECTORES]
; Resultado: ref-vector: La posicion 3 esta fuera de rango: debe estar entre 0 y 2
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return ref-vector(v, 3); } }"))

; X44 - Probamos set-vector con un valor de otro tipo: "El valor asignado debe
; coincidir con el tipo de dato del vector".                        [VECTORES]
; Resultado: set-vector: El vector es vector<int> y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return set-vector(v, 0, \"hola\"); } }"))

; X45 - Probamos append-vector con un valor de otro tipo: "El nuevo valor debe
; coincidir con el tipo de dato declarado".                         [VECTORES]
; Resultado: append-vector: El vector es vector<int> y no puede guardar 2.5
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return append-vector(v, 2.5); } }"))

; X46 - Probamos delete-val-vector con una posicion fuera de rango.  [VECTORES]
; Resultado: delete-val-vector: La posicion 4 esta fuera de rango: debe estar entre 0 y 3
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return delete-val-vector(v, 4); } }"))

; X47 - Probamos insert-val-vector con una posicion mas alla del final.  [VECTORES]
; Resultado: insert-val-vector: La posicion 5 esta fuera de rango: debe estar entre 0 y 4
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return insert-val-vector(v, 5, 1); } }"))

; X48 - Probamos make-vector con un tamano negativo.                [VECTORES]
; Resultado: make-vector: El tamano debe ser un entero mayor o igual que 0 y recibio -1
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = make-vector(-1); } PROGRAM { proc main () { return v; } }"))

; X49 - Ponemos un elemento de otro tipo en un vector<int>.        [VECTORES] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable v es vector<int> y no puede guardar ...
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [1, \"dos\"]; } PROGRAM { proc main () { return v; } }"))

; X50 - Pasamos una lista a una primitiva de vectores: solo reciben vectores.   [VECTORES]
; Resultado: ref-vector: Debe recibir un vector y recibio (1 2)
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return ref-vector((1, 2), 0); } }"))

; X51 - ref-dict con una clave que no existe: "Si la clave no existe, genera un error".   [DICCIONARIOS]
; Resultado: ref-dict: La clave "Luis" no existe en el diccionario
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25}; } PROGRAM { proc main () { return ref-dict(d, \"Luis\"); } }"))

; X52 - Probamos set-dict con un valor que no respeta dict<T,U>.    [DICCIONARIOS]
; Resultado: set-dict: El diccionario es dict<string,int> y el valor "dos" no es de tipo int
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return set-dict(d, \"b\", \"dos\"); } }"))

; X53 - Probamos append-dict con una clave que no respeta dict<T,U>.  [DICCIONARIOS]
; Resultado: append-dict: El diccionario es dict<string,int> y la clave 5 no es de tipo string
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return append-dict(d, 5, 2); } }"))

; X54 - Probamos append-dict con una clave que ya existe: las claves son unicas.  [DICCIONARIOS]
; Resultado: append-dict: La clave "a" ya existe; para cambiar su valor se usa set-dict
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return append-dict(d, \"a\", 2); } }"))

; X55 - Probamos un literal con una clave repetida: "las claves son unicas". [DICCIONARIOS]
; Resultado: diccionario: Las claves deben ser unicas y "Juan" esta repetida
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25, \"Juan\": 30}; } PROGRAM { proc main () { return d; } }"))

; X56 - Ponemos un valor de otro tipo en un dict<string, int>.   [DICCIONARIOS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable edades es dict<string,int> y no puede guardar ...
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": \"veinte\"}; } PROGRAM { proc main () { return edades; } }"))

; X57 - Probamos make-dict con listas de distinto tamano.           [DICCIONARIOS]
; Resultado: make-dict: Las claves y los valores deben ser del mismo tamano: 2 claves y 1 valores
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = make-dict((\"a\", \"b\"), make-list(1, empty)); } PROGRAM { proc main () { return d; } }"))

; X58 - Revisamos que las primitivas de diccionarios solo reciban diccionarios.  [DICCIONARIOS]
; Con keys llamamos a keys-dict, asi que el error sale con ese nombre.
; Resultado: keys-dict: Debe recibir un diccionario y recibio (1 2)
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return keys((1, 2)); } }"))

; X59 - Pasamos una cadena a un parametro int.  [INVOCACION DE PROCEDIMIENTOS] [TIPOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(\"hola\"); } }"))

; X60 - Pasamos un flotante a un parametro int.  [INVOCACION DE PROCEDIMIENTOS] [TIPOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar 2.5
(evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(2.5); } }"))

; X61 - Pasamos una lista de cadenas a un parametro list<int>.  [INVOCACION DE PROCEDIMIENTOS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable l es list<int> y no puede guardar ("a" "b")
(evaluar-programa (scan&parse "GLOBALS { proc sumar = lambda (list<int> l) { return if (empty?(l)) { 0 } else { head(l) + sumar(tail(l)) }; } } PROGRAM { proc main () { return sumar((\"a\", \"b\")); } }"))

; X62 - Pasamos un numero a un parametro sat.  [INVOCACION DE PROCEDIMIENTOS] [INSTANCIAS SAT]
; Resultado: validar-tipo: La variable s es sat y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc resolver = lambda (sat s) { return solve(s); } } PROGRAM { proc main () { return resolver(5); } }"))

; X63 - Tambien lo revisamos en una llamada recursiva: f(1) pasa, pero adentro
; f(True) le manda un booleano al parametro int.                    [PROCEDIMIENTOS RECURSIVOS] [TIPOS]
; Resultado: validar-tipo: La variable n es int y no puede guardar True
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { return if (n == 0) { 0 } else { f(True) }; } } PROGRAM { proc main () { return f(1); } }"))

; X64 - Tambien lo revisamos en un procedimiento de LOCALS.       [LOCALS] [TIPOS]
; Resultado: validar-tipo: La variable c es string y no puede guardar 7
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc saludar = lambda (string c) { return concatenar(\"Hola \", c); } } { saludar(7); }; } }"))

; X65 - Ponemos una operacion a la izquierda del ->: solo puede ir una variable.   [ASIGNACION]
; Resultado: evaluar-asignacion: A la izquierda de -> o de = solo puede ir el nombre de una variable
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return a + 1 -> 5; } }"))

; X66 - Probamos tambien con una invocacion.  [ASIGNACION] [INVOCACION DE PROCEDIMIENTOS]
; Resultado: evaluar-asignacion: A la izquierda de -> o de = solo puede ir el nombre de una variable
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x; } } PROGRAM { proc main () { return f(2) -> 5; } }"))

; X67 - Aplicamos el menos unario a algo que no es numero.         [VALORES]
; Resultado: evaluar-expresion: El menos unario solo se aplica a numeros y recibio True
(evaluar-programa (scan&parse "GLOBALS { bool activo = True; } PROGRAM { proc main () { return -activo; } }"))

; X68 - Pasamos un numero a concatenar, que solo recibe cadenas.   [PRIMITIVAS DE CADENAS]
; Resultado: concatenar: Solo recibe cadenas y recibio un numero: 20
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return concatenar(\"Edad: \", 20); } }"))

; X69 - Revisamos que (5) no sea una lista: los parentesis solo agrupan, asi que
; es el numero 5 y no cabe en un list<int>.                        [LISTAS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable l es list<int> y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { list<int> l = (5); } PROGRAM { proc main () { return l; } }"))

; X70 - Ponemos un while solo despues de return: es una instruccion, no una
; expresion. Lo escribimos dentro de un BLOCK o de un LOCALS.     [WHILE]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with ... "while"
(evaluar-programa (scan&parse "GLOBALS { int x = 1; } PROGRAM { proc main () { return while (x < 3) { x -> x + 1; }; } }"))

; X71 - Probamos make-list con un elemento de otro tipo: "Ambos deben tener elementos
; del mismo tipo".                                                  [LISTAS]
; Resultado: make-list: El elemento "a" no es de tipo int como los elementos de (1 2)
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (1, 2); } PROGRAM { proc main () { return make-list(\"a\", nums); } }"))

; X72 - Probamos tambien un decimal en una lista de int.          [LISTAS]
; Resultado: make-list: El elemento 1.5 no es de tipo int como los elementos de (1 2)
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (1, 2); } PROGRAM { proc main () { return make-list(1.5, nums); } }"))

; X73 - Probamos append con listas de tipos distintos: "Las listas deben tener el
; mismo tipo de elementos".                                         [LISTAS]
; Resultado: append: Las listas (1 2) y ("x" "y") no tienen el mismo tipo de elementos: int y string
(evaluar-programa (scan&parse "GLOBALS { list<int> a = (1, 2); list<string> b = (\"x\", \"y\"); } PROGRAM { proc main () { return append(a, b); } }"))

; X74 - Revisamos que una list<int> vacia siga siendo de int: no recibe una
; cadena, aunque no tenga elementos con que comparar.              [LISTAS] [TIPOS COMPUESTOS]
; Resultado: make-list: El elemento "a" no es de tipo int como los elementos de ()
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = empty; } PROGRAM { proc main () { return make-list(\"a\", nums); } }"))

; X75 - Probamos lo mismo con un parametro list<int>.               [LISTAS] [PROCEDIMIENTOS]
; Resultado: append: Las listas (1 2) y (True True) no tienen el mismo tipo de elementos: int y bool
(evaluar-programa (scan&parse "GLOBALS { proc unir = lambda (list<int> l) { return append(l, (True, True)); } } PROGRAM { proc main () { return unir((1, 2)); } }"))

; X76 - Ponemos dos ";" despues del return: es opcional, pero solo puede ir uno.   [RETURN]
; Resultado: parsing: at line 1: looking for "}", found literal-string... ";"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 5;; } }"))

; X77 - Probamos { return } sin expresion: el return necesita una.   [RETURN]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with literal-string... "}"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return } }"))

; X78 - Probamos el if del cuerpo de un proc sin else: lo necesita, como el if de
; LogicFusion: si no, el proc no tendria que devolver en esa rama.    [RETURN] [CONDICIONALES]
; Resultado: parsing: at line 1: looking for "else", found literal-string... "}"
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { if (n > 0) { return 1; } } } PROGRAM { proc main () { return f(1); } }"))

; X79 - Probamos una rama sin return: necesita su return (o otro if). [RETURN] [CONDICIONALES]
; Resultado: parsing: at line 1: nonterminal <cuerpo-proc> can't begin with numero 1
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { if (n > 0) { 1 } else { return 0; } } } PROGRAM { proc main () { return f(1); } }"))

; X80 - En un mismo bloque no podemos declarar dos veces el mismo nombre,
; porque todas las declaraciones quedan en el mismo ambiente.        [VARIABLES] [PROCEDIMIENTOS]
; Resultado: ambiente-de-declaraciones: f se declara dos veces en el mismo bloque
(evaluar-programa (scan&parse "GLOBALS { int f = 1; proc f = lambda () { return 2; } } PROGRAM { proc main () { return f(); } }"))

; X81 - Un proc puede usar una variable escrita despues de el, pero si lo
; llamamos antes de que esa variable tenga su valor, la variable todavia no
; existe.                                                            [VARIABLES] [PROCEDIMIENTOS]
; Resultado: apply-env: Error, la variable no existe: base
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda () { return base; } int r = f(); int base = 21; } PROGRAM { proc main () { return r; } }"))

; X82 - Dejamos vacia una rama del if: el bloque tiene por lo menos
; una expresion.                                                     [CONDICIONALES]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with literal-string... "}"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (True) { } else { 1 }; } }"))

; X83 - Usamos ";;" en una rama: separamos las expresiones con un solo ";". [CONDICIONALES] [SWITCH]
; Resultado: parsing: at line 1: nonterminal <despues-de-punto-y-coma> can't begin with literal-string... ";"
(evaluar-programa (scan&parse "GLOBALS { int n = 1; } PROGRAM { proc main () { return switch n { case 1: { 1;; } default: { 0 } }; } }"))

; X84 - Probamos una cadena como condicion del if: debe ser numerica.  [CONDICIONALES]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una cadena: "hola"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (\"hola\") { 1 } else { 2 }; } }"))

; X85 - Probamos lo mismo en el while: antes while ("a") se quedaba en un ciclo
; infinito, ahora damos error en la primera vuelta.                [WHILE]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una cadena: "a"
(evaluar-programa (scan&parse "GLOBALS { int c = 0; } PROGRAM { proc main () { return BLOCK { while (\"a\") { c -> c + 1; } c; }; } }"))

; X86 - Revisamos que una lista tampoco sirva como condicion.     [CONDICIONALES] [LISTAS]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una lista
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if ((1, 2)) { 1 } else { 2 }; } }"))

; X87 - Probamos lo mismo en el for y en el if del cuerpo de un proc.  [FOR] [RETURN]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio un vector
(evaluar-programa (scan&parse "GLOBALS { int i = 0; vector<int> v = [1, 2]; } PROGRAM { proc main () { return BLOCK { for (i -> 1; v; i -> i + 1) { print(i); } i; }; } }"))
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una cadena: "a"
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (string s) { if (s) { return 1; } else { return 0; } } } PROGRAM { proc main () { return f(\"a\"); } }"))

; X88 - Pasamos un numero a un parametro de tipo proc. [PROCEDIMIENTOS] [TIPOS DE LOS ARGUMENTOS]
; Resultado: validar-tipo: La variable h es proc y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc aplicar = lambda (proc h, int y) { return h(y); } } PROGRAM { proc main () { return aplicar(5, 4); } }"))

; X89 - Asignamos un numero a una variable de tipo proc.         [PROCEDIMIENTOS] [ASIGNACION]
; Resultado: validar-tipo: La variable f es proc y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x; } } PROGRAM { proc main () { return BLOCK { f -> 5; f(1); }; } }"))

; X90 - Un proc que vale otro proc (sin lambda) lo llenamos en orden, como
; una variable: no lo podemos usar antes de su declaracion.         [PROCEDIMIENTOS] [VARIABLES]
; Resultado: apply-env: Error, la variable no existe: g
(evaluar-programa (scan&parse "GLOBALS { int r = g(1); proc g = f; proc f = lambda (int x) { return x; } } PROGRAM { proc main () { return r; } }"))

; X91 - Si llamamos values a una variable, en ese bloque values ya no es la
; operacion del diccionario: usamos values-dict.                  [DICCIONARIOS]
; Resultado: evaluar-invocaciones: No se puede invocar porque no es un procedimiento: ...
(evaluar-programa (scan&parse "GLOBALS { vector<float> values = [1.0]; dict<string, int> d = {\"x\": 5}; } PROGRAM { proc main () { return values(d); } }"))

; X92 - En la asignacion con = revisamos lo mismo que en la de ->: el tipo y que
; no sea una constante.                                             [ASIGNACION] [TIPOS] [CONSTANTES]
; Resultado: validar-tipo: La variable a es int y no puede guardar "hola"
;            y la segunda: evaluar-expresion: La variable MAX es const y no se puede modificar
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { a = \"hola\"; a; }; } }"))
(evaluar-programa (scan&parse "GLOBALS { const int MAX = 10; } PROGRAM { proc main () { return BLOCK { MAX = 20; MAX; }; } }"))

; X93 - Las operaciones aritmeticas son "Soportadas para int y float": con
; otro valor damos un error propio (revisar-numero), no el de Racket.  [PRIMITIVAS BINARIAS]
; Resultado: suma: Solo se aplica a numeros (int o float) y recibio una cadena: "a"
;            y la segunda: resta: Solo se aplica a numeros (int o float) y recibio un booleano: True
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return \"a\" + 1; } }"))
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return True - 1; } }"))

; X94 - Pasamos un numero a longitud y una cadena a add1. [PRIMITIVAS DE CADENAS] [PRIMITIVAS UNARIAS]
; Resultado: longitud: Solo recibe cadenas y recibio un numero: 5
;            y la segunda: add1: Solo se aplica a numeros (int o float) y recibio una cadena: "a"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return longitud(5); } }"))
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return add1(\"a\"); } }"))

; X95 - Tampoco dividimos entre 0.0 ni entre una operacion que da cero.  [PRIMITIVAS BINARIAS]
; Resultado: division: No se puede dividir entre cero: 7 / 0.0
;            y la segunda: division: No se puede dividir entre cero: 10 / 0
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 / 0.0; } }"))
(evaluar-programa (scan&parse "GLOBALS { int b = 0; } PROGRAM { proc main () { return 10 / (b * 3); } }"))

|#
