#lang eopl


;; Sergio Andre Sánchez Ortiz - 2178692-3743
;; Wilson Camilo Garces Zuñiga - 2310105-3743
;; Nicolas Felipe Mosorongo Duarte - 2610121-3743 
;; Igino Valencia Mateus - 2110308-3743


; Tareas desempeñadas de cada integrante del grupo

#|

Igino Valencia Mateus

Especificacion gramatical y lexica de las siguientes caracteristicas del lenguaje

  * declaracion de variables, constantes, y procedimientos
  * tipos de datos int, float, string, bool, void
  * definicion de expresiones como numeros, cadenas, booleanos, variables,
    primitivas binarias, primitivas unarias, condicionales, procedimientos
    e invocacion de procedimientos
  * primitivas binarias aritmeticas (+ - * /) y relacionales
    (== != > < >= <=), sin parentesis obligatorios y con precedencia
  * primitivas de cadenas longitud y concatenar
  * primitivas unarias add1, sub1, longitud, neg y print


|#



;; ============================================================================
;; LOGICFUSION - INTERPRETADOR
;; ============================================================================
;;
;; ----------------------------------------------------------------------------
;; INDICE: DONDE ESTA CADA PARTE DEL LENGUAJE
;; ----------------------------------------------------------------------------
;;
;; Cada bloque del archivo lleva una etiqueta con la caracteristica del
;; lenguaje que programa. Para encontrarla, buscar la etiqueta con Ctrl+F.
;;
;;   ESPACIOS Y COMENTARIOS ....... lexica
;;   IDENTIFICADORES .............. lexica
;;   VALORES ...................... lexica, gramatica, evaluar-factor (el
;;                                  menos unario es exp-negativo)
;;   PROGRAMA ..................... gramatica, evaluar-declaraciones,
;;                                  evaluar-declaracion, casilla-del-bloque,
;;                                  evaluar-programa
;;   VALORES DENOTADOS ............ referencia, deref, setref!, apply-env-ref,
;;                                  apply-env
;;   VARIABLES .................... gramatica, ambiente, extender-ambiente,
;;                                  buscar-posicion, posicion-en-nivel,
;;                                  apply-env-ref, apply-env,
;;                                  evaluar-factor, evaluar-declaracion
;;   ASIGNACION ................... gramatica (resto-asignacion y
;;                                  operador-asignacion: -> o =),
;;                                  evaluar-expresion, factor-solo,
;;                                  variable-sola, variable-de-asignacion,
;;                                  evaluar-asignacion (con
;;                                  apply-env-constante?, apply-env-tipo,
;;                                  validar-tipo, apply-env-ref y setref!)
;;   CONSTANTES ................... gramatica, ambiente, apply-env-constante?,
;;                                  evaluar-declaracion
;;   TIPOS ........................ gramatica (tambien tipo-proc), ambiente,
;;                                  apply-env-tipo, validar-tipo, procval (tipos de parametros),
;;                                  validar-argumentos (tipos de los argumentos)
;;   TIPOS COMPUESTOS ............. gramatica (list, vector, dict), vector-lf,
;;                                  diccionario, crear-vector, crear-diccionario,
;;                                  validar-tipo-compuesto, tipo-coincide?,
;;                                  nombre-tipo
;;   OPERACIONES Y PRECEDENCIA .... gramatica (exp-operacion, una-suma,
;;                                  un-producto), evaluar-expresion,
;;                                  evaluar-suma, evaluar-producto,
;;                                  evaluar-operaciones
;;   PRIMITIVAS BINARIAS .......... gramatica (primitiva-aditiva,
;;                                  primitiva-multiplicativa,
;;                                  primitiva-relacional),
;;                                  aplicar-primitiva-aditiva,
;;                                  aplicar-primitiva-multiplicativa,
;;                                  aplicar-primitiva-relacional, bool-a-numero,
;;                                  revisar-numero (errores propios y division
;;                                  entre cero)
;;   PARENTESIS Y LISTAS .......... gramatica (exp-parentesis,
;;                                  resto-agrupacion, resto-lista),
;;                                  evaluar-factor
;;   PRIMITIVAS DE CADENAS ........ gramatica (longitud y concatenar),
;;                                  aplicar-primitiva-unaria, revisar-cadena,
;;                                  aplicar-primitiva-dos-argumentos
;;   LISTAS ....................... gramatica (resto-lista, exp-vacia, primitivas
;;                                  unarias y de dos argumentos), evaluar-factor,
;;                                  aplicar-primitiva-unaria, revisar-lista,
;;                                  tipo-de-elementos, tipo-para-revisar,
;;                                  revisar-make-list, revisar-append,
;;                                  factor-de-expresion, tipo-declarado-lista,
;;                                  aplicar-primitiva-dos-argumentos
;;   VECTORES ..................... gramatica (exp-vector, primitivas de uno,
;;                                  dos y tres argumentos), vector-lf,
;;                                  crear-vector-de-racket, elementos-vector,
;;                                  tamano-vector, elemento-vector,
;;                                  cambiar-elemento-vector!,
;;                                  cambiar-elementos-vector!, lista-de-vector,
;;                                  copiar-posiciones!, vector-con-final,
;;                                  vector-con-insertado, vector-sin-posicion,
;;                                  llenar-sin-inicializar!, tipo-de-vector,
;;                                  preparar-vector, valor-inicial,
;;                                  aplicar-primitiva-tres-argumentos,
;;                                  revisar-vector, revisar-valor-vector,
;;                                  mostrar-valor (escribe [10, 20, 30])
;;   DICCIONARIOS ................. gramatica (exp-diccionario, exp-create-dict,
;;                                  primitivas de uno, dos y tres argumentos),
;;                                  diccionario, cambiar-pares-diccionario!,
;;                                  revisar-diccionario, buscar-par, poner-par,
;;                                  armar-pares, revisar-par-diccionario,
;;                                  mostrar-pares (escribe {Juan: 25, Ana: 30}),
;;                                  ambiente-inicial (keys y values)
;;   PRIMITIVAS UNARIAS ........... gramatica, aplicar-primitiva-unaria,
;;                                  evaluar-factor
;;   PRINT ........................ gramatica, mostrar-valor, imprimir-valores,
;;                                  evaluar-factor
;;   CONDICIONALES ................ gramatica (rama: bloque de expresiones),
;;                                  valor-verdadero? (error si la condicion no
;;                                  es numerica), describir-valor, evaluar-rama,
;;                                  evaluar-factor
;;   PROCEDIMIENTOS ............... gramatica, procval, evaluar-factor,
;;                                  evaluar-programa
;;   RETURN ....................... gramatica (cuerpo-proc: return o if con un
;;                                  return en cada rama; fin-return: el ";"
;;                                  opcional despues del return), evaluar-cuerpo
;;   INVOCACION DE PROCEDIMIENTOS . gramatica (exp-variable), evaluar-factor,
;;                                  evaluar-invocaciones, aplicar-procedimiento,
;;                                  validar-argumentos
;;   PROCEDIMIENTOS RECURSIVOS .... gramatica (dec-variable con tipo-proc,
;;                                  fin-declaracion), extender-ambiente-recursivo,
;;                                  iota, nombre-declaracion, tipo-declaracion,
;;                                  expresion-declaracion, proc-con-lambda?,
;;                                  tipo-proc?, lambda-sola?, con-asignacion?,
;;                                  constante-declaracion?,
;;                                  revisar-nombres-repetidos,
;;                                  ambiente-de-declaraciones, evaluar-factor
;;                                  (LOCALS) (recursion mutua incluida)
;;   LOCALS ....................... gramatica, evaluar-factor,
;;                                  ambiente-de-declaraciones, evaluar-secuencia
;;   BLOCK ........................ gramatica, evaluar-factor, evaluar-secuencia
;;   WHILE ........................ gramatica, evaluar-instruccion, evaluar-while
;;   FOR .......................... gramatica, evaluar-instruccion, evaluar-for
;;   SWITCH ....................... gramatica, evaluar-factor, evaluar-switch,
;;                                  evaluar-rama
;;   INSTANCIAS SAT ............... gramatica (exp-fnc, clausula, literal y
;;                                  tipo sat), instancia-sat,
;;                                  clausula->literales, literal->numero,
;;                                  evaluar-factor, validar-tipo,
;;                                  validar-instancia-sat (validaciones),
;;                                  resolver-sat y buscar-asignacion (solve),
;;                                  aplicar-primitiva-unaria (primitiva-solve)
;;   INTERPRETADOR ................ interpretador
;;
;; ----------------------------------------------------------------------------
;; LO QUE FALTA EN LA ESPECIFICACION LEXICA
;; ----------------------------------------------------------------------------
;;
;; Nada. Las palabras reservadas que vienen despues (sat, FNC, and, or,
;; solve, while, for, switch, BLOCK, list, vector, dict) y los simbolos
;; - y -> NO se escriben aqui: sllgen las vuelve tokens solo con verlas entre
;; comillas dentro de la gramatica.
;;
;;   * El guion. YA DECIDIDO: la resta se escribe con "-", como en el
;;     enunciado (n - 1). Para eso se borraron las dos reglas de numero
;;     negativo: si el guion fuera parte del numero, n -1 se leeria como dos
;;     valores seguidos. Los negativos salen del menos unario (exp-negativo)
;;     y los literales negativos del SAT, como (1 or -2 or 3), se arman en la
;;     gramatica con <literal>.
;;
;; ----------------------------------------------------------------------------
;; LO QUE FALTA EN LA ESPECIFICACION GRAMATICAL
;; ----------------------------------------------------------------------------
;;
;; Tipos
;;   * sat   YA HECHO (tipo-sat)
;;   * list<T>, vector<T>, dict<T,U>   YA HECHOS (tipo-lista, tipo-vector,
;;     tipo-diccionario y su validacion en validar-tipo)
;;
;; Literales de datos compuestos (los valores ya tienen su forma: listas de
;; Racket, vector-lf y diccionario)
;;   * lista        (1, 2, 3)   YA HECHO (exp-parentesis con resto-lista)
;;   * vector       [1, 2, 3]   YA HECHO (exp-vector)
;;   * diccionario  {"Juan": 25, "Ana": 30}   YA HECHO (exp-diccionario)
;;
;; Asignacion: YA HECHA como en el enunciado,  a -> 9  (resto-asignacion),
;;   con validacion del tipo del valor nuevo y error al modificar una const.
;;
;; Operaciones: YA HECHAS como en el enunciado, con el operador en la mitad,
;;   el guion para la resta y sin parentesis obligatorios (count + 1,
;;   base * height / 2). La precedencia queda en la gramatica (exp-operacion,
;;   una-suma y un-producto).
;;
;; Return: YA HECHO como en el enunciado. El ";" despues de la expresion del
;;   return es opcional (fin-return), porque la forma general es
;;   { return <cuerpo> } y los ejemplos de BLOCK, LOCALS e iteracion
;;   (pags. 3 y 4) terminan el return en la } sin ";". El cuerpo de un proc
;;   tambien puede ser un if con un return en cada rama (cuerpo-if), como el
;;   factorial recursivo del adendo (pag. 11).
;;
;; Secuenciacion: YA HECHA. LOCALS y BLOCK { <exp>; <exp>; } (exp-block),
;;   los dos con la misma evaluar-secuencia. El cuerpo es una lista de
;;   <instruccion>: una expresion terminada en ";", un while o un for.
;;
;; Iteracion y control
;;   * while (<exp>) { <exps> }   YA HECHO (instruccion-while, evaluar-while)
;;   * for (i -> 1; i <= num; i -> i + 1) { <exps> }   YA HECHO
;;     (instruccion-for, evaluar-for)
;;   * despues de la } de un while o un for el ";" es opcional, como en los
;;     ejemplos del enunciado   YA HECHO (fin-ciclo)
;;   * switch con case y default, con la sintaxis del adendo 8.0.2   YA HECHO
;;     (exp-switch, evaluar-switch)
;;
;; Instancias SAT
;;   * FNC <entero> ( <clausula> (and <clausula>)* )   YA EN LA GRAMATICA (exp-fnc)
;;   * <clausula> ::= ( <literal> (or <literal>)* )   YA EN LA GRAMATICA (una-clausula,
;;     literal-positivo y literal-negativo)
;;   * estructura propia (instancia-sat) y tipo sat   YA HECHOS
;;   * validaciones (n positivo, literales entre 1 y n)   YA HECHAS
;;   * solve(<exp>) y su error con valores que no son SAT   YA HECHOS
;;     (primitiva-solve)
;;
;; Primitivas nuevas
;;   * de listas: empty?, empty, make-list, list?, head, tail, append,
;;     ref-list y length   YA HECHAS
;;   * de vectores: vector?, make-vector, ref-vector, set-vector,
;;     append-vector, delete-val-vector e insert-val-vector   YA HECHAS
;;   * de diccionarios: dict?, create-dict, make-dict, ref-dict, set-dict,
;;     append-dict, keys, values, keys-dict y values-dict   YA HECHAS
;;   * de cadenas: longitud y concatenar   YA HECHAS
;;   (print con varios argumentos YA ESTA HECHO: print("Cuenta : ", count))
;;
;; ----------------------------------------------------------------------------
;;  PROCEDIMIENTOS RECURSIVOS: YA IMPLEMENTADOS
;; ----------------------------------------------------------------------------
;;
;; Se hicieron igual que el letrec de clase:
;;
;;   letrec {<identificador> ({<identificador>}*(,)) = <expresion>}* in <expresion>
;;
;; El programador escribe los procedimientos como pide el enunciado:
;;
;;   GLOBALS {
;;     int limite = 5;
;;     proc fact = lambda (int n) {
;;       return if (n == 0) { 1 } else { n * fact(n - 1) };
;;     }
;;   }
;;
;; y un proc es una declaracion mas (dec-variable con el tipo proc, porque el
;; enunciado pide usar las funciones "como un tipo de dato mas"), asi que se
;; puede mezclar con las variables en cualquier orden, como en el adendo
;; (pag. 11):
;;
;;   GLOBALS {
;;     proc cuadrado = lambda (int x) { return x * x; }
;;     int resultado = cuadrado(4);
;;   }
;;
;; En la semantica, el bloque GLOBALS se arma como un letrec: un solo
;; extender-ambiente-recursivo (el extend-env-recursively de la clase 16)
;; crea un ambiente con una casilla por declaracion y pone en las casillas de
;; los proc sus closures, y cada closure guarda ese mismo ambiente, asi que
;; cada procedimiento se ve a si mismo, a todos los demas y a todas las
;; variables del bloque. Despues ambiente-de-declaraciones evalua las
;; variables en orden y guarda cada valor en su casilla: como los proc ya
;; estan, una variable puede llamar un proc del bloque.
;; La recursion mutua no hubo que programarla aparte: sale sola del letrec.
;;
;;   proc par   = lambda (int n) { return if (n == 0) { True }  else { impar(n - 1) }; }
;;   proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; }
;;
;; Las variables siguen funcionando en orden: cada una existe desde que se
;; evalua su declaracion (posicion-en-nivel salta las casillas que todavia no
;; tienen valor), asi que  int a = b + 1; int b = 2;  da error con b.
;;
;; LOCALS funciona igual, sobre el ambiente donde se escribe. Por eso los
;; proc de LOCALS tambien son recursivos por defecto y una variable local
;; puede llamar un proc local, como pide el enunciado ("cualquier cantidad de
;; variables locales (tambien funciones)").
;; GLOBALS y LOCALS usan la misma funcion: ambiente-de-declaraciones.
;;
;; Reglas:
;;   * En un mismo bloque no se puede declarar dos veces el mismo nombre,
;;     porque todas las declaraciones quedan en el mismo ambiente.
;;   * Despues de proc siempre va un lambda, como dice el enunciado:
;;     proc <nombre> = lambda(<tipos> <parametros>) { return <cuerpo> }.
;; Para encontrar las partes, buscar "PROCEDIMIENTOS RECURSIVOS".
;;
;; ----------------------------------------------------------------------------
;; CHOQUES DE LL(1) QUE VAN A APARECER
;; ----------------------------------------------------------------------------
;;
;;   * La lista (1, 2, 3) arranca con el mismo token que una agrupacion
;;     (a + b). RESUELTO sin cambiar la sintaxis del enunciado: las dos
;;     comparten el comienzo "(" <expresion> (exp-parentesis) y lo que sigue
;;     (resto-parentesis) decide: si sigue ")" es una agrupacion y si sigue
;;     una coma es una lista.
;;   * La asignacion a -> 9 arranca con un identificador, igual que la
;;     variable a y la invocacion f(2). RESUELTO sin cambiar la sintaxis del
;;     enunciado: primero se lee la operacion y despues resto-asignacion
;;     decide; si sigue "->" es una asignacion. Al evaluar se revisa que a la
;;     izquierda del -> haya solo una variable (variable-de-asignacion).
;;     Asi el for del enunciado, for (i -> 1; i <= num; i -> i + 1), se
;;     escribe tal cual.
;;   * Las operaciones sin parentesis obligatorios: con la gramatica partida
;;     en niveles (exp-operacion, una-suma, un-producto) NO HAY CHOQUE,
;;     porque en ninguna regla viene un operador despues de una expresion.
;;   * El guion es la resta (n - 1), el menos unario (-5) y el literal
;;     negativo del SAT (-2). NO HAY CHOQUE: la resta solo aparece despues de
;;     un operando, el menos unario al comienzo de un factor y el literal
;;     negativo adentro de una clausula. El escaner separa "->" de "-"
;;     porque toma el token mas largo.
;;   * El diccionario {"Juan": 25} usa "{", igual que los bloques. NO HUBO
;;     CHOQUE: en los bloques la "{" va despues de una palabra reservada, y
;;     ninguna otra expresion empieza con "{".
;;   * La invocacion cuadrado(4) arranca con un identificador, igual que la
;;     variable a. RESUELTO sin cambiar la sintaxis del enunciado, igual que la
;;     lista: las dos quedan en exp-variable, que lleva el identificador y
;;     despues cero o mas listas de argumentos entre parentesis. Con cero es
;;     una variable y con una o mas es una invocacion.
;;
;; ============================================================================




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
;; ============================================================================





;; ============================================================================
;;  ESPECIFICACION LEXICA
;; ============================================================================
;; El escaner parte el texto en piezas llamadas tokens. Todavia no entiende
;; que significan: solo dice "esto es un numero", "esto es un identificador".
;; Ejemplo: el texto  int a = 10;  se parte en  int  a  =  10  ;

; Guardamos en esta variable la lista de reglas del escaner.
(define lexica

  ; La comilla simple indica que lo de adentro son datos para sllgen, no codigo.
  '(

    ;; ------------------------ ESPACIOS Y COMENTARIOS ------------------------

    ; Los espacios, tabulaciones y saltos de linea no significan nada;
    ; "whitespace" es el patron que sllgen ya trae y "skip" los descarta.
    (espacio-blanco (whitespace) skip)

    ; Un comentario empieza con porcentaje y llega hasta el fin de la linea.
    ; Ejemplo:  } %End of Globals
    (comentario ("%" (arbno (not #\newline))) skip)

    ;; ---------------------------- IDENTIFICADORES ----------------------------

    ; Un identificador empieza con letra y sigue con letras, digitos,
    ; guion bajo o signo de pregunta; "symbol" lo vuelve un simbolo de Racket.
    ; Validos:  a   pi   max_num   edad2   mayor?      Invalido:  2x
    (identificador (letter (arbno (or letter digit "_" "?"))) symbol)

    ;; ---------------------------- VALORES: NUMEROS ---------------------------

    ; Un entero: un digito seguido de cero o mas digitos.
    ; "number" convierte el texto en un numero de verdad. Ejemplos: 7  2024
    (numero (digit (arbno digit)) number)

    ; Un flotante lleva punto en la mitad y digitos a los dos lados.
    ; Ejemplos:  3.1415   10.5   0.0
    (numero (digit (arbno digit) "." digit (arbno digit)) number)

    ; Los numeros negativos NO tienen regla aqui. Si el guion fuera parte del
    ; numero, el escaner leeria  n -1  como  n  y  -1  (dos valores seguidos)
    ; y la resta del enunciado,  n - 1, no se podria escribir con el guion.
    ; Por eso el guion es siempre un simbolo aparte: entre dos valores es la
    ; resta y adelante de un valor es el menos unario (exp-negativo, en la
    ; gramatica). Asi  -5  da el numero -5 al evaluarlo.
    ; Ejemplos:  4-5  se lee  4  -  5      -2.5  se lee  -  2.5

    ;; ---------------------------- VALORES: CADENAS ---------------------------

    ; Una cadena es todo lo que haya entre comillas dobles, comillas incluidas.
    ; "(not #\")" es "cualquier caracter que no sea comilla", asi que adentro
    ; caben espacios y signos. Ejemplo:  "Bienvenidos a LogicFusion"
    (texto ("\"" (arbno (not #\")) "\"") string)

    )
  )


;; ============================================================================
;;  ESPECIFICACION GRAMATICAL
;; ============================================================================
;; Aqui decimos como se combinan los tokens. Cada regla termina con el nombre
;; del constructor del arbol de sintaxis abstracta que sllgen va a fabricar.
;; RECORDATORIO: sllgen es LL(1), asi que con el PRIMER token debe saber en
;; cual regla esta parado; por eso casi toda regla arranca con palabra reservada.

; Guardamos en esta variable la lista de producciones de la gramatica.
(define gramatica

  '(

    ;; ------------------------------- PROGRAMA --------------------------------

    ; Todo programa tiene dos bloques: GLOBALS y PROGRAM. El "(arbno declaracion)"
    ; junta en una lista las declaraciones globales (pueden ser cero):
    ; variables, constantes y procedimientos, en cualquier orden, como en el
    ; adendo (pag. 11), donde  int resultado = factorial(5);  va despues del
    ; proc factorial.
    ; PROGRAM contiene la funcion principal main, como pide el enunciado: no
    ; recibe parametros y su return dice que valor da el programa. Lo que va
    ; entre sus llaves es un cuerpo-proc, igual que en un proc.
    ; Las palabras fijas (proc, main, return...) no se guardan en el arbol.
    ; Ejemplo:  GLOBALS { int a = 10; } PROGRAM { proc main () { return a; } }
    (programa ("GLOBALS" "{" (arbno declaracion) "}"
               "PROGRAM" "{" "proc" "main" "(" ")" "{" cuerpo-proc "}" "}")
              un-programa)

    ;; ------------------------------- VARIABLES -------------------------------

    ; Declarar una variable mutable: tipo, nombre, igual, valor y punto y coma.
    ; Ejemplos:  int a = 10;      string nombre = "Robinson";
    ; Un procedimiento tambien se declara asi, porque el enunciado pide usar
    ; las funciones "como un tipo de dato mas" y dice que "pueden ser
    ; definidas como valores de tipo proc": proc es un tipo (ver TIPOS) y el
    ; valor es un lambda, otro proc o algo que devuelva un proc.
    ; Ejemplos:  proc doble = lambda (int x) { return (x * 2); }
    ;            proc g = doble;
    ; El ";" del final es opcional (ver FIN DE UNA DECLARACION), porque en el
    ; enunciado el proc con lambda no lo lleva despues de la "}".
    ; Todas las declaraciones de un bloque quedan en el mismo ambiente, como
    ; en el letrec de clase (ver extender-ambiente-recursivo): cada
    ; procedimiento ve a todos los demas y a todas las variables del bloque,
    ; asi que la recursion y la recursion mutua salen solas.
    (declaracion (tipo identificador "=" expresion fin-declaracion)
                 dec-variable)

    ;; ------------------------------- CONSTANTES ------------------------------

    ; Declarar una constante: lo mismo pero con const adelante.
    ; Ejemplo:  const float pi = 3.1415;
    (declaracion ("const" tipo identificador "=" expresion fin-declaracion)
                 dec-constante)

    ;; ------------------------- FIN DE UNA DECLARACION ------------------------

    ; Despues de una declaracion el ";" es opcional, como el del return (ver
    ; FIN DE UN RETURN). No hay choque de LL(1): despues de una declaracion
    ; viene otra (que empieza con un tipo o con const) o la "}" del bloque,
    ; nunca un ";".
    ; Ejemplos:  int a = 10;   y   proc f = lambda (int x) { return x; }
    (fin-declaracion (";")
                     declaracion-con-punto-y-coma)

    (fin-declaracion ()
                     declaracion-sin-punto-y-coma)

    ;; --------------------------------- TIPOS ---------------------------------

    ; La palabra int marca una variable de numeros enteros. Ejemplo: int a = 10;
    (tipo ("int") tipo-entero)

    ; La palabra float marca numeros decimales. Ejemplo: float pi = 3.1415;
    (tipo ("float") tipo-flotante)

    ; La palabra string marca texto. Ejemplo: string nombre = "Robinson";
    (tipo ("string") tipo-cadena)

    ; La palabra bool marca valores True o False. Ejemplo: bool docente = True;
    (tipo ("bool") tipo-booleano)

    ; La palabra void marca una variable sin tipo fijo: no se le valida nada
    ; y puede guardar cualquier cosa. Ejemplo: void sinTipo = 5;
    (tipo ("void") tipo-void)

    ; La palabra sat marca una instancia del problema SAT, como pide el
    ; enunciado. Ejemplo: sat problema = FNC 3 ((1 or -2) and (2));
    (tipo ("sat") tipo-sat)

    ; La palabra proc marca un procedimiento. El enunciado sugiere usar las
    ; funciones "como un tipo de dato mas", asi que proc sirve en cualquier
    ; lugar donde va un tipo: al declarar, en los parametros de un lambda o
    ; adentro de un tipo compuesto.
    ; Ejemplos:  proc g = f;   lambda (proc h, int y) { return h(y); }
    (tipo ("proc") tipo-proc)

    ;; --------------------------- TIPOS COMPUESTOS ----------------------------

    ; Los tres tipos compuestos del enunciado. Adentro de los < > va otro tipo,
    ; asi que la regla se llama a si misma: list<int>, vector<float> o
    ; incluso list<list<int>>. Las palabras list, vector y dict y los simbolos
    ; < > no se escriben en la lexica: sllgen los vuelve tokens al verlos aqui.

    ; list<T>: lista inmutable cuyos elementos son de tipo T.
    ; Ejemplo:  list<int> nums = ...;
    (tipo ("list" "<" tipo ">") tipo-lista)

    ; vector<T>: vector mutable cuyos elementos son de tipo T.
    ; Ejemplo:  vector<float> values = ...;
    (tipo ("vector" "<" tipo ">") tipo-vector)

    ; dict<T,U>: diccionario con claves de tipo T y valores de tipo U.
    ; Ejemplo:  dict<string, int> edades = ...;
    (tipo ("dict" "<" tipo "," tipo ">") tipo-diccionario)

    ;; ----------------------- OPERACIONES Y PRECEDENCIA -----------------------

    ; Las operaciones se escriben como en los ejemplos del enunciado: el
    ; operador en la mitad y sin parentesis obligatorios.
    ;   count + 1      n - 1      base * height / 2      count <= max_num
    ; Para que  2 + 3 * 4  de 14 y no 20, la gramatica se parte en niveles,
    ; uno por cada grupo de operadores, desde el que se hace de ultimo hasta
    ; el que se hace primero:
    ;   <expresion> ::= <suma> {<primitiva-relacional> <suma>}*           == != > < >= <=
    ;   <suma>      ::= <producto> {<primitiva-aditiva> <producto>}*       + -
    ;   <producto>  ::= <factor> {<primitiva-multiplicativa> <factor>}*    * /
    ;   <factor>    ::= numero, cadena, variable, invocacion, ( ... ), if, lambda, ...
    ; Cada nivel solo junta operandos del nivel de abajo, asi que el * se queda
    ; con sus operandos antes que el + y el + antes que el <=. Dentro de un
    ; mismo nivel se opera de izquierda a derecha:  10 - 4 - 3  es  (10 - 4) - 3.
    ; Cada "(arbno <primitiva> <operando>)" arma dos listas paralelas, una con
    ; los operadores y otra con el operando que va despues de cada uno; sin
    ; operadores las dos quedan vacias y queda el primer operando solo.
    ; No hay choque de LL(1): despues de una expresion ninguna regla pone un
    ; operador, asi que si despues de un operando sigue un operador, la
    ; operacion continua, y con cualquier otro token se acabo.

    ; La asignacion del enunciado,  a -> 9, tambien va en este nivel. El lado
    ; izquierdo empieza con un identificador, igual que una variable o una
    ; invocacion, y sllgen (LL(1)) no puede saber con el primer token si viene
    ; una asignacion. Se resolvio como la lista y la invocacion: se factoriza
    ; el comienzo comun. Primero se lee la operacion y despues
    ; resto-asignacion decide: si sigue "->" es una asignacion y si no, es la
    ; operacion sola. Al evaluar se revisa que a la izquierda del -> haya solo
    ; el nombre de una variable.
    ; Ejemplos:  count <= max_num      a -> 9      count -> count + 1
    (expresion (suma (arbno primitiva-relacional suma) resto-asignacion)
               exp-operacion)

    ; Sin "->": la expresion es solo la operacion. Ejemplo:  count + 1
    (resto-asignacion ()
                      sin-asignacion)

    ; Con "->" o "=": lo que se le asigna a la variable, que puede ser
    ; cualquier expresion. Ejemplo:  en  a -> 9  es  -> 9
    (resto-asignacion (operador-asignacion expresion)
                      con-asignacion)

    ; La asignacion se escribe con "->", como en la seccion de operaciones
    ; del enunciado (area -> base * height / 2), o con "=", como en el
    ; adendo 5 (nums = make-list(2, nums);). Las dos hacen lo mismo.
    ; No hay choque de LL(1): ninguna regla pone un "=" despues de una
    ; expresion (en una declaracion el "=" va despues del nombre), y el
    ; scanner lee "==" como un solo token, asi que a == 9 sigue siendo una
    ; comparacion.
    ; Ejemplos:  a -> 9      nums = make-list(2, nums)
    (operador-asignacion ("->")
                         asignacion-flecha)

    (operador-asignacion ("=")
                         asignacion-igual)

    ; Nivel de la suma y la resta. Ejemplo:  n - 1 + 2  ->  una-suma con el
    ; producto n, los operadores (- +) y los productos (1 2)
    (suma (producto (arbno primitiva-aditiva producto))
          una-suma)

    ; Nivel de la multiplicacion y la division. Ejemplo:  base * height / 2  ->
    ; un-producto con el factor base, los operadores (* /) y los factores (height 2)
    (producto (factor (arbno primitiva-multiplicativa factor))
              un-producto)

    ;; -------------------------------- VALORES --------------------------------

    ; Desde aqui van los factores: lo que puede ir como operando. Los arboles
    ; de los ejemplos son solo el del factor; en un programa cada expresion
    ; queda envuelta en exp-operacion, una-suma y un-producto.

    ; Un numero suelto, entero o flotante.
    ; Ejemplo:  10  ->  #(struct:exp-numero 10)
    (factor (numero) exp-numero)

    ; El menos unario: un guion adelante de un factor le cambia el signo. Asi
    ; se escriben los numeros negativos, porque el guion no es parte del numero
    ; en la lexica.
    ; Ejemplos:  -5  ->  #(struct:exp-negativo #(struct:exp-numero 5))      -x      -(a + b)
    (factor ("-" factor) exp-negativo)

    ; Una expresion puede ser una cadena entre comillas.
    ; Ejemplo:  "Robinson"  ->  #(struct:exp-cadena "\"Robinson\"")
    (factor (texto) exp-cadena)

    ; La palabra True es el booleano verdadero. Ejemplo: bool activo = True;
    (factor ("True") exp-verdadero)

    ; La palabra False es el booleano falso. Ejemplo: bool activo = False;
    (factor ("False") exp-falso)

    ;; ------------------------------- VARIABLES -------------------------------
    ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

    ; Una expresion que empieza con un identificador: el nombre de una variable
    ; ya declarada, o la invocacion de un procedimiento escrita como en el
    ; enunciado: "Una llamada a un procedimiento se realiza utilizando su
    ; identificador y suministrando los argumentos correspondientes":
    ;   int resultado = cuadrado(4);
    ; Las dos empiezan con un identificador, y sllgen (LL(1)) tiene que decidir
    ; con el primer token cual regla usar. Por eso quedan en una sola regla, igual
    ; que la agrupacion y la lista comparten exp-parentesis: se factoriza
    ; el comienzo comun (el identificador) y lo que viene despues decide.
    ; El "(arbno "(" ... ")")" junta cero o mas listas de argumentos:
    ;   * Con cero es una variable sola.                  Ejemplo:  a
    ;   * Con una es una invocacion.                      Ejemplo:  cuadrado(4)
    ;   * Con dos o mas, cada lista invoca lo que devolvio la anterior.
    ;     Ejemplo:  sumador(10)(5), donde sumador(10) devuelve un procedimiento.
    ; Es la invocacion de clase  (<expresion> {<expresion>}*)  pero con el
    ; operador antes del parentesis. Como adentro del arbno hay un
    ; separated-list, sllgen arma una lista de listas, igual que los parametros
    ; del letrec de clase (idss).
    ; No queda choque de LL(1): en ninguna regla de la gramatica viene un "("
    ; despues de una expresion, asi que si despues del identificador sigue un
    ; "(" es una lista de argumentos, y con cualquier otro token se acabo.
    ; Ejemplos:  a  ->  #(struct:exp-variable a ())
    ;            cuadrado(4)  ->  #(struct:exp-variable cuadrado ((<el 4>)))
    (factor (identificador (arbno "(" (separated-list expresion ",") ")"))
            exp-variable)

    ;; ------------------------------- ASIGNACION ------------------------------

    ; La asignacion  a -> 9  no tiene regla propia: esta arriba, en
    ; OPERACIONES Y PRECEDENCIA (resto-asignacion), porque empieza con un
    ; identificador, igual que las variables.

    ;; ------------------------ PARENTESIS Y LISTAS ----------------------------

    ; Todo lo que empieza con "(": una agrupacion como (a + b) * c, para
    ; cambiar el orden de las operaciones, o una lista como (1, 2, 3), que es
    ; como el enunciado escribe las listas.
    ; Las dos empiezan con "(" y una expresion, y sllgen (LL(1)) tiene que
    ; decidir con el primer token cual regla usar; por eso las dos comparten
    ; el comienzo "(" <expresion> y lo que viene despues (resto-parentesis)
    ; decide: si sigue el ")" es una agrupacion y si sigue una coma es una
    ; lista. Asi se factoriza el prefijo comun para que la gramatica siga
    ; siendo LL(1).
    ; Ejemplos:  (n * factorial(n - 1))    (2 + 3) * 4    (1, 2, 3)
    (factor ("(" expresion resto-parentesis)
            exp-parentesis)

    ; Lo que sigue despues de "(" <expresion> en una agrupacion: solo el ")".
    ; Ejemplo:  en (2 + 3) es  )
    (resto-parentesis (")")
                      resto-agrupacion)

    ; Lo que sigue despues de "(" <expresion> en una lista: una coma con la
    ; segunda expresion, cero o mas ", <expresion>" y el ")". Una lista
    ; escrita asi tiene por lo menos dos elementos, porque (5) es el 5
    ; agrupado; una lista de un elemento se arma con make-list(5, empty).
    ; Ejemplo:  en (1, 2, 3) es  , 2 , 3 )
    (resto-parentesis ("," expresion (arbno "," expresion) ")")
                      resto-lista)

    ;; -------------------------------- LISTAS ---------------------------------

    ; empty: la lista vacia, como en el adendo de listas del enunciado.
    ; Ejemplo:  list<int> nums = empty;
    (factor ("empty") exp-vacia)

    ; Primitivas de dos argumentos, en notacion prefija: nombre y entre
    ; parentesis los dos argumentos separados por coma, como en el adendo.
    ; Ejemplos:  make-list(1, empty)    append(a, b)    ref-list(nums, 1)
    (factor (primitiva-dos-argumentos "(" expresion "," expresion ")")
            exp-primitiva-dos-argumentos)

    ;; ------------------------------- VECTORES --------------------------------

    ; El literal de vector del enunciado: elementos separados por comas entre
    ; corchetes. Puede estar vacio: [].
    ; Ejemplo:  vector<int> nums3 = [1, 2, 3];
    (factor ("[" (separated-list expresion ",") "]")
            exp-vector)

    ; Primitivas de tres argumentos, en notacion prefija, como en el adendo de
    ; vectores: set-vector(vec, pos, valor) e insert-val-vector(vec, pos, val).
    ; Ejemplo:  set-vector(v, 1, 50)
    (factor (primitiva-tres-argumentos "(" expresion "," expresion "," expresion ")")
            exp-primitiva-tres-argumentos)

    ;; ----------------------------- DICCIONARIOS ------------------------------

    ; El literal de diccionario del enunciado: pares clave : valor separados por
    ; comas entre llaves. Puede estar vacio: {}.
    ; "(separated-list expresion ":" expresion ",")" arma DOS listas paralelas:
    ; una con las claves y otra con los valores.
    ; Aunque los bloques (if, while, LOCALS...) tambien usan "{", no hay choque
    ; de LL(1): en los bloques la "{" va despues de una palabra reservada y ya
    ; se sabe que viene, y ninguna otra expresion empieza con "{"; asi que si
    ; una expresion empieza con "{", es un diccionario.
    ; Ejemplo:  dict<string, int> edades = {"Juan": 25, "Ana": 30};
    (factor ("{" (separated-list expresion ":" expresion ",") "}")
            exp-diccionario)

    ; create-dict(): "Crea un nuevo diccionario vacio", como en el adendo.
    ; Ejemplo:  dict<string, int> d = create-dict();
    (factor ("create-dict" "(" ")")
            exp-create-dict)

    ;; --------------------------- PRIMITIVAS UNARIAS --------------------------

    ; Operacion de un operando, en notacion prefija: nombre y luego parentesis.
    ; Ejemplos:  add1(x)    longitud(nombre)    neg(activo)
    (factor (primitiva-unaria "(" expresion ")")
            exp-primitiva-unaria)

    ;; --------------------------------- PRINT ---------------------------------

    ; print con uno o varios argumentos separados por comas, como en los
    ; ejemplos del enunciado: print("Cuenta : ", count). Antes print era una
    ; primitiva unaria (un solo argumento); ahora tiene su propia produccion.
    ; El primer argumento es obligatorio y el "(arbno "," expresion)" junta los
    ; demas, igual que el begin de clase junta sus expresiones despues de la
    ; primera.
    ; Ejemplos:  print("Hola")    print("Cuenta : ", count)
    (factor ("print" "(" expresion (arbno "," expresion) ")")
            exp-print)

    ;; ----------------------------- CONDICIONALES -----------------------------

    ; El condicional: condicion entre parentesis y cada rama entre llaves.
    ; Las dos ramas son obligatorias, como en los ejemplos del enunciado.
    ; Cada rama es una <rama> (ver RAMAS DEL IF Y DEL SWITCH): una o varias
    ; expresiones, porque el adendo dice que "Cada rama contiene un bloque de
    ; expresiones".
    ; Ejemplo:  if (edad >= 18) { "Mayor" } else { "Menor" }
    (factor ("if" "(" expresion ")" rama "else" rama)
            exp-condicional)

    ;; ----------------------- RAMAS DEL IF Y DEL SWITCH -----------------------

    ; Una rama del if, un case o el default del switch: un bloque de
    ; expresiones entre llaves, como pide el adendo ("Cada rama contiene un
    ; bloque de expresiones"). Las expresiones se separan con ";" y el valor de
    ; la rama es el de la ultima, como en BLOCK. En los ejemplos del enunciado
    ; la rama tiene una sola expresion sin ";":  { "Mayor de edad" }, asi que
    ; el ";" despues de la ultima es opcional.
    ; No se usa (arbno ";" expresion) porque con el ";" final opcional sllgen
    ; no sabria, al ver un ";", si sigue otra expresion o si se acaba la rama.
    ; Por eso se parte en dos reglas, como resto-asignacion: resto-rama mira
    ; si viene ";" y despues-de-punto-y-coma mira si viene otra expresion o la }.
    ; No hay choque de LL(1): ninguna expresion empieza con ";" ni con "}".
    ; Ejemplo:  { print("rama si"); "Mayor de edad" }
    (rama ("{" expresion resto-rama "}")
          una-rama)

    ; Despues de una expresion de la rama viene un ";" o la } que la cierra.
    ; Ejemplo:  ; "Mayor de edad"   despues de  print("rama si")
    (resto-rama (";" despues-de-punto-y-coma)
                rama-con-punto-y-coma)
    ; Ejemplo:  la } despues de  "Mayor de edad"
    (resto-rama ()
                rama-terminada)

    ; Despues de un ";" viene otra expresion (con su resto) o la } que cierra.
    ; Ejemplo:  "Mayor de edad"   en  { print("rama si"); "Mayor de edad" }
    (despues-de-punto-y-coma (expresion resto-rama)
                             rama-otra-expresion)
    ; Ejemplo:  la } en  { "Mayor de edad"; }
    (despues-de-punto-y-coma ()
                             rama-sin-mas)

    ;; ----------------------------- PROCEDIMIENTOS ----------------------------

    ; Un procedimiento se crea con lambda: parametros con su tipo entre
    ; parentesis y el cuerpo entre llaves: un cuerpo-proc, es decir un return
    ; o un if con un return en cada rama (ver CUERPO DE UN PROCEDIMIENTO).
    ; "(separated-list tipo identificador ",")" arma DOS listas paralelas:
    ; una con los tipos y otra con los nombres.
    ; Ejemplo:  lambda (int x) { return (x * x); }
    (factor ("lambda" "(" (separated-list tipo identificador ",") ")"
             "{" cuerpo-proc "}")
            exp-procedimiento)

    ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

    ; La invocacion  cuadrado(4)  no tiene regla propia: esta en la regla de
    ; las variables (exp-variable), arriba en VARIABLES, porque las dos empiezan
    ; con un identificador.

    ;; -------------------------------- LOCALS ---------------------------------

    ; Ambiente local, como pide el enunciado: "Contiene un espacio para creacion
    ; de cualquier cantidad de variables locales (tambien funciones) y un cuerpo
    ; donde se pueden acceder las variables y escribir cualquier cantidad de
    ; instrucciones, al final se retorna la ejecucion de la ultima instruccion".
    ; Las declaraciones se escriben igual que en GLOBALS: variables, constantes
    ; y proc en cualquier orden, y una variable puede usar un proc del mismo
    ; LOCALS, como dice el enunciado ("variables locales (tambien funciones)").
    ; El cuerpo es una o mas instrucciones (ver INSTRUCCIONES abajo): cada
    ; expresion termina en ";" y los while y for pueden ir sin ";" despues de
    ; su llave.
    ; Como es una expresion, sirve dentro de funciones y dentro de main.
    ; Ejemplo:  LOCALS { int x = 2; int y = 3; } { print(x); (x * y); }
    (factor ("LOCALS" "{" (arbno declaracion) "}"
             "{" instruccion (arbno instruccion) "}")
            exp-locals)

    ;; -------------------------------- BLOCK ----------------------------------

    ; Secuencia BLOCK, como pide el enunciado: "Permite ejecutar una secuencia
    ; de expresiones en orden y retornar el resultado de la ultima (debe tener
    ; minimo una expresion)". Es el begin de la clase 16
    ; (begin <expresion> {; <expresion>}* end): la primera instruccion es
    ; obligatoria y el "(arbno instruccion)" junta las demas. A diferencia de
    ; LOCALS, no tiene declaraciones: usa el mismo ambiente donde se escribe.
    ; Como es una expresion, sirve dentro de funciones y dentro de main.
    ; Ejemplo:  BLOCK { print("Funcion square"); (x * x); }
    (factor ("BLOCK" "{" instruccion (arbno instruccion) "}")
            exp-block)

    ;; ----------------------------- INSTRUCCIONES -----------------------------

    ; Lo que va en el cuerpo de BLOCK, de LOCALS, de while y de for. En los
    ; ejemplos del enunciado cada expresion termina en ";", pero despues de la
    ; } de un while o de un for no hay ";":
    ;   while (count <= max_num) { ... count -> count + 1; }
    ;   fact -> factorial(5);
    ; Si el ";" fuera opcional despues de cualquier expresion la gramatica deja
    ; de ser LL(1): en  a - b  sllgen no sabria si el "-" es la resta o el
    ; menos unario de una instruccion nueva. Por eso el while y el for son
    ; instrucciones (no expresiones) y solo despues de ellos el ";" es
    ; opcional. Como sllgen mira un solo token, se distinguen por la primera
    ; palabra: "while", "for" o el comienzo de una expresion.

    ;; -------------------------------- WHILE ----------------------------------

    ; Ciclo while, como pide el enunciado: "Ejecuta repetidamente un bloque de
    ; expresiones mientras la condicion especificada sea verdadera. La
    ; condicion se escribe entre parentesis y el cuerpo del ciclo se delimita
    ; mediante llaves". El cuerpo se escribe como el de BLOCK: una o mas
    ; instrucciones. Al final va fin-ciclo: el ";" despues de la } es opcional.
    ; La condicion va entre parentesis, como en el if, y como las operaciones
    ; no llevan parentesis propios queda igual que en el enunciado.
    ; Ejemplo:  while (count <= max_num) { print("Cuenta: ", count); count -> count + 1; }
    (instruccion ("while" "(" expresion ")" "{" instruccion (arbno instruccion) "}" fin-ciclo)
                 instruccion-while)

    ;; --------------------------------- FOR -----------------------------------

    ; Ciclo for, como pide el enunciado: "Los tres componentes se escriben
    ; entre parentesis y se separan mediante punto y coma. Las asignaciones
    ; utilizan el operador -> de LogicFusion". Los tres componentes son
    ; expresiones: la inicializacion, la condicion y la actualizacion. El
    ; cuerpo se escribe como el de BLOCK y el de while, y el ";" despues de la
    ; } tambien es opcional.
    ; La inicializacion y la actualizacion son asignaciones con ->, y la
    ; condicion es una operacion relacional, asi que el for se escribe igual
    ; que en el enunciado.
    ; Ejemplo:  for (i -> 1; i <= num; i -> i + 1) { result -> result * i; }
    (instruccion ("for" "(" expresion ";" expresion ";" expresion ")"
                  "{" instruccion (arbno instruccion) "}" fin-ciclo)
                 instruccion-for)

    ;; ------------------------- EXPRESION CON PUNTO Y COMA --------------------

    ; Cualquier otra instruccion es una expresion terminada en ";", como antes.
    ; Ejemplo:  count -> count + 1;
    (instruccion (expresion ";")
                 instruccion-expresion)

    ;; ---------------------------- FIN DE UN CICLO ----------------------------

    ; El ";" despues de la } de un while o de un for. Si esta, se lo lleva
    ; con-punto-y-coma; si no, sin-punto-y-coma no lee nada, como la regla
    ; vacia de resto-asignacion. No hay choque de LL(1): lo que puede venir
    ; despues de un ciclo es otra instruccion o la } que cierra el cuerpo, y
    ; ninguna empieza con ";".
    ; Ejemplo:  while (x < 3) { x -> x + 1; }   y   while (x < 3) { x -> x + 1; };
    (fin-ciclo (";")
               con-punto-y-coma)
    (fin-ciclo ()
               sin-punto-y-coma)

    ;; ------------------------- CUERPO DE UN PROCEDIMIENTO --------------------

    ; Lo que va entre las llaves de un proc, de un lambda y de main. Puede ser
    ; un return, como en todos los ejemplos del enunciado:
    ;   proc cuadrado = lambda (int x) { return x * x; }
    ; o un if con un cuerpo en cada rama, como el factorial recursivo del
    ; adendo (pag. 11), donde cada rama tiene su propio return:
    ;   proc factorial = lambda (int n) {
    ;     if (n <= 1) { return 1; } else { return (n * factorial(n - 1)); }
    ;   }
    ; Cada rama es otra vez un cuerpo-proc, asi que puede tener un return o
    ; otro if: es una regla recursiva, como <expresion> en exp-condicional.
    ; No hay choque de LL(1): sllgen mira la primera palabra, "return" o "if".
    ; Este if es distinto de exp-condicional: alla las ramas son bloques de
    ; expresiones (<rama>) y el if devuelve un valor
    ; (return if (...) { 1 } else { 2 }); aca las ramas son cuerpos y cada
    ; una dice con su return que devuelve el proc.
    ; Ejemplo:  { return x * x; }
    (cuerpo-proc ("return" expresion fin-return)
                 cuerpo-return)

    ; Ejemplo:  { if (n <= 1) { return 1; } else { return n * factorial(n - 1); } }
    (cuerpo-proc ("if" "(" expresion ")" "{" cuerpo-proc "}"
                  "else" "{" cuerpo-proc "}")
                 cuerpo-if)

    ;; ---------------------------- FIN DE UN RETURN ---------------------------

    ; El ";" despues de la expresion del return. El enunciado escribe la forma
    ; general sin ";":  proc <nombre> = lambda(...) { return <cuerpo> }  y en
    ; los ejemplos de BLOCK, LOCALS e iteracion (pags. 3 y 4) el return termina
    ; en la } del BLOCK o del LOCALS, sin ";". En otros ejemplos si lleva ";"
    ; (return x * x;). Por eso es opcional, igual que fin-ciclo: si esta, se lo
    ; lleva return-con-punto-y-coma; si no, return-sin-punto-y-coma no lee nada.
    ; No hay choque de LL(1): despues del return solo puede venir la } que
    ; cierra el cuerpo, y no empieza con ";".
    ; Ejemplo:  { return x * x; }   y   { return BLOCK { print("x"); x * x; } }
    (fin-return (";")
                return-con-punto-y-coma)
    (fin-return ()
                return-sin-punto-y-coma)

    ;; -------------------------------- SWITCH ---------------------------------

    ; Estructura de control switch, con la sintaxis del adendo del enunciado:
    ; "Permite seleccionar una alternativa entre varias opciones, comparando el
    ; resultado de una expresion con los valores especificados en las
    ; clausulas case. Debe incluir una clausula default".
    ; El "(arbno "case" ...)" junta todos los case en dos listas paralelas: la
    ; de los valores y la de los cuerpos. Cada cuerpo es una <rama>, igual que
    ; las del if: un bloque de una o varias expresiones entre llaves. El
    ; default es obligatorio y va al final.
    ; Ejemplo:  switch color { case "rojo": { "Detente" } case "verde": { "Sigue" } default: { "Color desconocido" } }
    (factor ("switch" expresion "{"
             (arbno "case" expresion ":" rama)
             "default" ":" rama
             "}")
            exp-switch)

    ;; ---------------------------- INSTANCIAS SAT -----------------------------

    ; Una instancia SAT en forma normal conjuntiva (FNC), con la gramatica que
    ; propone el enunciado:
    ;   <instancia-sat> ::= FNC <entero> ( <clausula-sat> (and <clausula-sat>)* )
    ; Despues de FNC va el numero de variables y, entre parentesis, las
    ; clausulas unidas con and. El "(arbno "and" clausula)" junta en una lista
    ; las clausulas que vienen despues de la primera, que es obligatoria.
    ; Como es una expresion, se puede usar donde vaya cualquier expresion: como
    ; valor inicial de una variable, argumento o valor de retorno, como pide el
    ; enunciado.
    ; Ejemplo:  FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2))
    (factor ("FNC" numero "(" clausula (arbno "and" clausula) ")")
            exp-fnc)

    ; Una clausula: entre parentesis, uno o mas literales unidos con or, como
    ;   <clausula-sat> ::= ( <literal-sat> (or <literal-sat>)* )
    ; Ejemplo:  (1 or -2 or 3)      (2)
    (clausula ("(" literal (arbno "or" literal) ")")
              una-clausula)

    ; Cada literal es un numero: positivo para la variable y negativo para su
    ; negacion. Como la lexica ya no tiene numeros negativos (el guion es
    ; tambien la resta), el literal negativo se arma aqui con el guion y el
    ; numero. No hay choque de LL(1): uno empieza con numero y el otro con "-".
    ; Ejemplos:  3  ->  #(struct:literal-positivo 3)      -2  ->  #(struct:literal-negativo 2)
    (literal (numero) literal-positivo)
    (literal ("-" numero) literal-negativo)

    ;; -------------------------- PRIMITIVAS BINARIAS --------------------------
    ; Los operadores de las operaciones, partidos en los tres niveles de
    ; OPERACIONES Y PRECEDENCIA.

    ;; ---------------------- PRIMITIVAS BINARIAS: ADITIVAS --------------------

    ; El simbolo + suma dos numeros. Ejemplo:  count + 1
    (primitiva-aditiva ("+") primitiva-suma)

    ; El guion resta, como en el enunciado. Ejemplo:  n - 1
    (primitiva-aditiva ("-") primitiva-resta)

    ;; ------------------ PRIMITIVAS BINARIAS: MULTIPLICATIVAS -----------------

    ; El asterisco multiplica. Ejemplo:  x * x
    (primitiva-multiplicativa ("*") primitiva-multiplicacion)

    ; La barra divide el primero entre el segundo. Ejemplo:  area / 2
    (primitiva-multiplicativa ("/") primitiva-division)

    ;; -------------------- PRIMITIVAS BINARIAS: RELACIONALES ------------------

    ; El doble igual pregunta si los dos valores son iguales. Ejemplo: edad == 18
    (primitiva-relacional ("==") primitiva-igual)

    ; El != pregunta si son distintos. Ejemplo:  color != "rojo"
    (primitiva-relacional ("!=") primitiva-diferente)

    ; El > pregunta si el primero es mayor. Ejemplo:  count > 0
    (primitiva-relacional (">") primitiva-mayor)

    ; El < pregunta si el primero es menor. Ejemplo:  edad < 13
    (primitiva-relacional ("<") primitiva-menor)

    ; El >= pregunta si es mayor o igual. Ejemplo:  edad >= 18
    (primitiva-relacional (">=") primitiva-mayor-igual)

    ; El <= pregunta si es menor o igual. Ejemplo:  count <= max_num
    (primitiva-relacional ("<=") primitiva-menor-igual)

    ;; --------------------------- PRIMITIVAS UNARIAS --------------------------

    ; add1 le suma uno al numero. Ejemplo:  add1(count)
    (primitiva-unaria ("add1") primitiva-add1)

    ; sub1 le resta uno al numero. Ejemplo:  sub1(count)
    (primitiva-unaria ("sub1") primitiva-sub1)

    ; longitud cuenta los caracteres de una cadena. Ejemplo: longitud(nombre)
    (primitiva-unaria ("longitud") primitiva-longitud)

    ; neg invierte un booleano: True pasa a False y al reves. Ejemplo: neg(activo)
    (primitiva-unaria ("neg") primitiva-negacion)

    ; solve resuelve una instancia SAT. El enunciado la llama "una operacion
    ; primitiva denominada solve" con la forma solve(<instancia-sat>), asi que
    ; es una primitiva unaria mas. Ejemplo:  solve(x)
    (primitiva-unaria ("solve") primitiva-solve)

    ;; --------------------- PRIMITIVAS UNARIAS DE LISTAS ----------------------
    ; Las primitivas de listas del adendo que reciben un solo argumento.
    ; sllgen reconoce empty? y list? como palabras reservadas aunque tengan "?",
    ; igual que el zero? de los interpretadores de clase.

    ; empty?(lst): True si la lista esta vacia. Ejemplo:  empty?(nums)
    (primitiva-unaria ("empty?") primitiva-vacia?)

    ; list?(x): True si el valor es una lista. Ejemplo:  list?(nums)
    (primitiva-unaria ("list?") primitiva-lista?)

    ; head(lst): el primer elemento. Ejemplo:  head(nums)
    (primitiva-unaria ("head") primitiva-head)

    ; tail(lst): la lista sin el primer elemento. Ejemplo:  tail(nums)
    (primitiva-unaria ("tail") primitiva-tail)

    ; length(lst): cuantos elementos tiene. Ejemplo:  length(nums)
    (primitiva-unaria ("length") primitiva-length)

    ;; ----------------- PRIMITIVAS DE DOS ARGUMENTOS (LISTAS) -----------------

    ; make-list(elem, lst): una lista nueva con elem al inicio de lst.
    ; Ejemplo:  make-list(1, empty)
    (primitiva-dos-argumentos ("make-list") primitiva-make-list)

    ; append(lst1, lst2): una lista nueva con los elementos de las dos.
    ; Ejemplo:  append(a, b)
    (primitiva-dos-argumentos ("append") primitiva-append)

    ; ref-list(lst, pos): el elemento de la posicion pos, contando desde 0.
    ; Ejemplo:  ref-list(nums, 1)
    (primitiva-dos-argumentos ("ref-list") primitiva-ref-list)

    ;; ---------------- PRIMITIVAS DE DOS ARGUMENTOS (CADENAS) -----------------

    ; concatenar(c1, c2): una cadena nueva con c2 pegada al final de c1. El
    ; enunciado pide que las cadenas soporten "las primitivas longitud y
    ; concatenar"; se escribe en notacion prefija como longitud(c), solo que
    ; con dos argumentos.
    ; Ejemplo:  concatenar("Hola ", nombre)
    (primitiva-dos-argumentos ("concatenar") primitiva-concatenar)

    ;; -------------------- PRIMITIVAS DE VECTORES (adendo 7) ------------------

    ; vector?(x): True si el valor es un vector. Ejemplo:  vector?(v)
    (primitiva-unaria ("vector?") primitiva-vector?)

    ; make-vector(n): un vector de tamano n. Ejemplo:  make-vector(3)
    (primitiva-unaria ("make-vector") primitiva-make-vector)

    ; ref-vector(vec, pos): el elemento de la posicion pos. Ejemplo:  ref-vector(v, 1)
    (primitiva-dos-argumentos ("ref-vector") primitiva-ref-vector)

    ; append-vector(vec, valor): agrega valor al final. Ejemplo:  append-vector(v, 40)
    (primitiva-dos-argumentos ("append-vector") primitiva-append-vector)

    ; delete-val-vector(vec, pos): elimina el de la posicion pos.
    ; Ejemplo:  delete-val-vector(v, 1)
    (primitiva-dos-argumentos ("delete-val-vector") primitiva-delete-val-vector)

    ; set-vector(vec, pos, valor): cambia el de la posicion pos.
    ; Ejemplo:  set-vector(v, 1, 50)
    (primitiva-tres-argumentos ("set-vector") primitiva-set-vector)

    ; insert-val-vector(vec, pos, val): inserta val en la posicion pos.
    ; Ejemplo:  insert-val-vector(v, 1, -5)
    (primitiva-tres-argumentos ("insert-val-vector") primitiva-insert-val-vector)

    ;; ------------------ PRIMITIVAS DE DICCIONARIOS (adendo 6) ----------------

    ; dict?(x): True si el valor es un diccionario. Ejemplo:  dict?(d)
    (primitiva-unaria ("dict?") primitiva-diccionario?)

    ; keys-dict(dic) y values-dict(dic): la lista de las claves y la de los
    ; valores, con los nombres de la seccion 2.2.1 del enunciado.
    ; keys(dic) y values(dic) del adendo 6 no son palabras de la gramatica,
    ; porque el enunciado tambien usa values como nombre de una variable
    ; (vector<float> values = [1.0, 2.5, 3.8]; en la pag. 2) y sllgen no deja
    ; que una palabra sea a la vez reservada e identificador. Son dos
    ; procedimientos que ya estan en el ambiente-inicial y llaman a keys-dict y
    ; values-dict (ver AMBIENTE INICIAL).
    ; Ejemplo:  keys-dict(d)    values-dict(d)    keys(d)    values(d)
    (primitiva-unaria ("keys-dict") primitiva-keys-dict)
    (primitiva-unaria ("values-dict") primitiva-values-dict)

    ; ref-dict(dic, clave): el valor asociado a la clave. Ejemplo:  ref-dict(d, "edad")
    (primitiva-dos-argumentos ("ref-dict") primitiva-ref-dict)

    ; make-dict(claves, valores): un diccionario "con claves y valores
    ; especificos", a partir de una lista de claves y una de valores.
    ; Ejemplo:  make-dict(("Juan", "Ana"), (25, 30))
    (primitiva-dos-argumentos ("make-dict") primitiva-make-dict)

    ; set-dict(dic, clave, valor): inserta o cambia el valor de la clave.
    ; Ejemplo:  set-dict(d, "edad", 34)
    (primitiva-tres-argumentos ("set-dict") primitiva-set-dict)

    ; append-dict(dic, clave, valor): agrega un par nuevo.
    ; Ejemplo:  append-dict(d, "Luis", 18)
    (primitiva-tres-argumentos ("append-dict") primitiva-append-dict)

    )
  )


;; ============================================================================
;; TIPOS DE DATO DE LA SINTAXIS ABSTRACTA
;; ============================================================================

; Esta sola instruccion le pide a sllgen que construya todos los datatypes
; del lenguaje: programa, declaracion, tipo, expresion y las dos primitivas.
(sllgen:make-define-datatypes lexica gramatica)

; Ayuda para ver en pantalla los datatypes que sllgen acaba de construir;
; sirve para revisar en que orden le quedaron los campos a cada constructor.
(define mostrar-los-tipos
  (lambda () (sllgen:list-define-datatypes lexica gramatica)))



;; ============================================================================
;;  SCANNER Y PARSER
;; ============================================================================
;; Aqui se conecta la lexica con la gramatica. Sin esto la gramatica queda
;; escrita pero nunca se usa, y un error de sllgen pasaria desapercibido.

; scan&parse recibe el programa como una cadena de texto y devuelve el arbol
; de sintaxis abstracta armado con los constructores de sllgen.
; Ejemplo:  (scan&parse "GLOBALS { } PROGRAM { proc main () { return 10; } }")
;           -> #(struct:un-programa () #(struct:exp-numero 10))
(define scan&parse
  (sllgen:make-string-parser lexica gramatica))

; just-scan hace solo la primera mitad: parte el texto en tokens y NO revisa
; la gramatica. Sirve para ver que esta leyendo el escaner.
; Ejemplo:  (just-scan "int a = 10;")
;           -> ((int "int") (identificador a) (= "=") (numero 10) (; ";"))
(define just-scan
  (sllgen:make-string-scanner lexica gramatica))




;; ============================================================================
;;  VALORES DENOTADOS: REFERENCIAS
;; ============================================================================
;; El enunciado pide  Valores denotados = Ref(valores expresados).
;; Una referencia dice DONDE esta guardado el valor de una variable:
;; en que posicion de que vector. Es el tipo reference de la clase 16.

; Tipo de dato referencia: una caja con una posicion y un vector.
; Ejemplo: (a-ref 1 (vector 10 4)) apunta a la casilla 1, donde esta el 4.
(define-datatype referencia referencia?

  ; Unica variante: la posicion y el vector donde esta el valor.
  ; Ejemplo: (a-ref 0 (vector 10 4)) apunta al 10.
  (a-ref

   ; La posicion de la casilla, contando desde 0.
   ; Ejemplo: 1
   (posicion integer?)

   ; El vector donde esta guardado el valor.
   ; Ejemplo: (vector 10 4)
   (vec vector?))

  )


; Devuelve el valor que esta guardado donde apunta la referencia.
; Ejemplo: (deref (a-ref 1 (vector 10 4))) da 4.
(define deref

  ; Recibe la referencia.
  ; Ejemplo: ref = (a-ref 1 (vector 10 4)).
  (lambda (ref)

    ; cases abre la referencia para sacar la posicion y el vector.
    (cases referencia ref

      ; vector-ref saca lo que hay en esa posicion del vector.
      ; Ejemplo: en (vector 10 4) la posicion 1 es 4.
      (a-ref (posicion vec)
             (vector-ref vec posicion))

      )

    )

  )


; Cambia el valor que esta guardado donde apunta la referencia.
; Lo va a usar la asignacion -> (item 2).
; Ejemplo: (setref! (a-ref 1 v) 99) deja v = (vector 10 99).
(define setref!

  ; Recibe la referencia y el valor nuevo.
  ; Ejemplo: ref = (a-ref 1 v), valor = 99.
  (lambda (ref valor)

    ; cases abre la referencia para sacar la posicion y el vector.
    (cases referencia ref

      ; vector-set! cambia lo que hay en esa posicion del vector.
      ; Ejemplo: la posicion 1 de (vector 10 4) pasa de 4 a 99.
      (a-ref (posicion vec)
             (vector-set! vec posicion valor))

      )

    )

  )




;; ============================================================================
;;  AMBIENTES
;; ============================================================================
;; Aqui viven las VARIABLES (variantes vacio y extendido) y los
;; PROCEDIMIENTOS RECURSIVOS (extender-ambiente-recursivo). Cada nivel guarda
;; sus valores en un vector, y buscar una variable da su referencia
;; (apply-env-ref): el ambiente liga cada nombre a una Ref(valor expresado).

; Tipo de dato ambiente: es la memoria donde viven las variables del programa.
; Ejemplo: int a = 10;  queda guardado en un ambiente como  a -> 10.
(define-datatype ambiente ambiente?

  ;; ------------------------------- VARIABLES -------------------------------

  ; Variante 1: el ambiente vacio, una memoria sin ninguna variable.
  ; Ejemplo: (vacio) es la memoria de un programa con GLOBALS { }.
  (vacio)

  ; Variante 2: el ambiente extendido, pone variables encima de otro ambiente.
  ; Ademas del valor, guarda el tipo declarado de cada variable y si es const,
  ; porque el enunciado pide validar con "el tipo de la variable registrada en
  ; los ambientes" y que modificar una const de error.
  ; Ejemplo: int a = 10;  const int b = 4;  queda como
  ;   (extendido '(a b) (list (tipo-entero) (tipo-entero)) '(#f #t) (vector 10 4) (vacio)).
  ; Para crearlo se usa extender-ambiente, que recibe los valores en una lista.
  (extendido

   ; Los nombres de las variables de este nivel, en una lista de simbolos.
   ; Ejemplo: '(a b)
   (variables (list-of symbol?))

   ; El tipo declarado de cada variable, en el mismo orden que los nombres.
   ; Ejemplo: (list (tipo-entero) (tipo-entero)) porque a y b son int.
   (tipos (list-of tipo?))

   ; Si cada variable es const (#t) o se puede modificar (#f), en el mismo orden.
   ; Ejemplo: '(#f #t) porque a es variable y b es const.
   (constantes (list-of boolean?))

   ; Los valores de esas variables, en un VECTOR y en el mismo orden que los nombres.
   ; Va en un vector para que cada casilla se pueda cambiar con setref!.
   ; Ejemplo: (vector 10 4), o sea que a vale 10 y b vale 4.
   (valores vector?)

   ; El ambiente de abajo, donde se sigue buscando si la variable no esta aqui.
   ; Ejemplo: (vacio) cuando este es el primer nivel de variables.
   (ambiente-anterior ambiente?))

  )


;; ------------------------------- VARIABLES -------------------------------

; Crea un ambiente extendido: recibe los valores en una lista y los guarda en
; un vector, como el extend-env de la clase 16. Tambien guarda el tipo
; declarado y si es const cada variable.
; Ejemplo: (extender-ambiente '(a b) (list (tipo-entero) (tipo-entero)) '(#f #t) '(10 4) (vacio))
;   guarda a = 10 (int, variable) y b = 4 (int, const).
(define extender-ambiente

  ; Recibe los nombres, sus tipos, si son const, sus valores en una lista y el
  ; ambiente de abajo.
  ; Ejemplo: variables = (a b), tipos = ((tipo-entero) (tipo-entero)),
  ;   constantes = (#f #t), valores = (10 4), amb = (vacio).
  (lambda (variables tipos constantes valores amb)

    ; list->vector pasa la lista de valores a un vector; los tipos y las
    ; marcas de const se guardan tal cual, porque no se modifican.
    ; Ejemplo: (list->vector '(10 4)) da (vector 10 4).
    (extendido variables tipos constantes (list->vector valores) amb)

    )

  )


;; >>>>>>>>>>>>>>>> INICIO: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<

; Crea el ambiente de un bloque de declaraciones (GLOBALS o LOCALS), como el
; extend-env-recursively de la clase 16: un extendido cuyo vector guarda las
; closures, y cada closure guarda ESE MISMO ambiente, asi que cada
; procedimiento se ve a si mismo y a los demas (recursion y recursion mutua).
; A diferencia del de clase, el vector tambien tiene una casilla por cada
; variable y constante del bloque, porque el enunciado deja escribirlas en
; cualquier orden: asi cada procedimiento ve todas las variables del bloque y
; una variable puede llamar un procedimiento del bloque. Las casillas de las
; variables quedan con 'sin-valor; las llena despues ambiente-de-declaraciones,
; en orden, con su valor ya evaluado.
; Un procedimiento es una declaracion de tipo proc cuyo valor es un lambda
; (ver lambda-sola): esas casillas se llenan aqui con su closure. Un proc
; cuyo valor es otra cosa, como  proc g = f;, se llena despues en orden, como
; una variable.
; Ejemplo: con  proc cuadrado = lambda (int x) {...}  int r = cuadrado(4);  da
;   (extendido '(cuadrado r) (list (tipo-proc) (tipo-entero)) '(#f #f)
;              (vector (closure (list (tipo-entero)) '(x) cuerpo <este mismo ambiente>) 'sin-valor)
;              amb-anterior).
(define extender-ambiente-recursivo

  ; Recibe la lista de declaraciones del bloque y el ambiente de abajo.
  ; Ejemplo: declaraciones = (proc cuadrado = ...  int r = cuadrado(4);).
  (lambda (declaraciones amb-anterior)

    ; Un vector con una casilla por declaracion, todas con 'sin-valor.
    ; make-vector recibe el tamano y con que llenar cada casilla.
    ; Ejemplo: para (cuadrado r) da (vector 'sin-valor 'sin-valor).
    (let ((vec (make-vector (tamano-lista declaraciones) 'sin-valor)))

      ; El ambiente nuevo: los nombres, los tipos y las marcas de const de
      ; todas las declaraciones, en el mismo orden, y ese vector.
      ; map arma una lista del mismo tamano que declaraciones.
      ; Ejemplo: (extendido '(cuadrado r) (list (tipo-proc) (tipo-entero)) '(#f #f) vec amb-anterior).
      (let ((amb (extendido (map nombre-declaracion declaraciones)
                            (map tipo-declaracion declaraciones)
                            (map constante-declaracion? declaraciones)
                            vec
                            amb-anterior)))

        ; Llenamos la casilla de cada procedimiento con su closure, que guarda
        ; el ambiente amb. Las casillas de las variables no se tocan aqui.
        ; Ejemplo: la casilla 0 recibe (closure (list (tipo-entero)) '(x) cuerpo amb).
        (for-each

         (lambda (posicion dec)

           ; proc-con-lambda? mira si la declaracion es un procedimiento.
           (if (proc-con-lambda? dec)

               ; Un proc con lambda: su casilla recibe la closure. Evaluar el
               ; lambda en amb da la closure que guarda amb.
               ; Ejemplo: proc cuadrado = lambda (int x) {...}  pone la closure en su casilla.
               (vector-set! vec posicion (evaluar-expresion (expresion-declaracion dec) amb))

               ; Una variable, una constante o un proc sin lambda se llena
               ; despues, en ambiente-de-declaraciones.
               ; Ejemplo: int r = cuadrado(4);  deja su casilla con 'sin-valor por ahora.
               #t

               ))

         ; Las posiciones 0, 1, 2, ... y la lista de declaraciones.
         ; Ejemplo: (iota 2) da (0 1).
         (iota (tamano-lista declaraciones)) declaraciones)

        ; Devolvemos el ambiente, ya con las closures adentro.
        amb

        )

      )

    )

  )


; Devuelve el nombre que declara una declaracion, sea variable, constante o proc.
; Ejemplo: int a = 10;  da a  y  proc doble = lambda (int x) {...}  da doble.
(define nombre-declaracion

  ; Recibe la declaracion.
  ; Ejemplo: dec = const float pi = 3.14;
  (lambda (dec)

    ; cases saca el nombre de cada variante.
    (cases declaracion dec
      (dec-variable (tipo-declarado nombre exp fin) nombre)
      (dec-constante (tipo-declarado nombre exp fin) nombre)
      )

    )

  )


; Devuelve el tipo con que queda una declaracion en el ambiente: el tipo
; declarado, tambien proc para un procedimiento.
; Ejemplo: int a = 10;  da (tipo-entero)  y  proc doble = ...  da (tipo-proc).
(define tipo-declaracion

  ; Recibe la declaracion.
  ; Ejemplo: dec = int a = 10;
  (lambda (dec)

    ; cases saca el tipo de cada variante.
    (cases declaracion dec
      (dec-variable (tipo-declarado nombre exp fin) tipo-declarado)
      (dec-constante (tipo-declarado nombre exp fin) tipo-declarado)
      )

    )

  )


; Devuelve la expresion que da el valor de una declaracion.
; Ejemplo: int a = 10;  da 10  y  proc g = f;  da f.
(define expresion-declaracion

  ; Recibe la declaracion.
  ; Ejemplo: dec = proc g = f;
  (lambda (dec)

    ; cases saca la expresion de cada variante.
    (cases declaracion dec
      (dec-variable (tipo-declarado nombre exp fin) exp)
      (dec-constante (tipo-declarado nombre exp fin) exp)
      )

    )

  )


; Dice si una declaracion es un procedimiento escrito con lambda: de tipo
; proc y con un lambda solo como valor. Esos son los que
; extender-ambiente-recursivo pone en el ambiente desde el comienzo, como el
; letrec de clase, para que se puedan llamar antes de su declaracion y entre
; ellos.
; Ejemplo: proc f = lambda (int x) {...}  da #t;  proc g = f;  da #f
;   e  int a = 10;  da #f.
(define proc-con-lambda?

  ; Recibe la declaracion.
  ; Ejemplo: dec = proc f = lambda (int x) { return x; }
  (lambda (dec)

    ; and: tiene que ser de tipo proc y su valor tiene que ser un lambda.
    (and (tipo-proc? (tipo-declaracion dec))
         (lambda-sola? (expresion-declaracion dec)))

    )

  )


; Dice si un tipo es proc.
; Ejemplo: (tipo-proc? (tipo-proc)) da #t y (tipo-proc? (tipo-entero)) da #f.
(define tipo-proc?

  ; Recibe el tipo.
  ; Ejemplo: t = (tipo-proc).
  (lambda (t)

    ; cases: solo tipo-proc da #t.
    (cases tipo t
      (tipo-proc () #t)
      (else #f)
      )

    )

  )


; Dice si una expresion es solo un lambda, sin operadores ni asignacion.
; Usa factor-solo, que da el factor cuando la expresion no tiene operadores.
; Ejemplo: lambda (int x) { return x; }  da #t;  f  da #f  y  sumador(10)
;   da #f.
(define lambda-sola?

  ; Recibe la expresion.
  ; Ejemplo: exp = lambda (int x) { return x; }
  (lambda (exp)

    ; cases abre la expresion para mirar su primera suma.
    (cases expresion exp

      (exp-operacion (primera-suma prims sumas resto)

                     ; let guarda el factor, o #f si hay operadores.
                     ; Ejemplo: en lambda (int x) {...} da ese factor.
                     (let ((un-factor (factor-solo primera-suma prims)))

                       ; Si hay operadores o una asignacion, no es un lambda solo.
                       ; Ejemplo: f(1) + 2.
                       (if (or (eqv? un-factor #f) (con-asignacion? resto))

                           #f

                           ; cases: solo exp-procedimiento es un lambda.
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


; Dice si despues de la operacion viene una asignacion (-> o =).
; Ejemplo: en a -> 9 da #t y en a da #f.
(define con-asignacion?

  ; Recibe el resto de la expresion.
  ; Ejemplo: resto = (con-asignacion (asignacion-flecha) 9).
  (lambda (resto)

    ; cases mira cual de las dos variantes es.
    (cases resto-asignacion resto
      (con-asignacion (operador valor) #t)
      (sin-asignacion () #f)
      )

    )

  )


; Dice si una declaracion es const (#t) o se puede modificar (#f).
; Ejemplo: const int MAX = 100;  da #t  e  int a = 10;  da #f.
(define constante-declaracion?

  ; Recibe la declaracion.
  ; Ejemplo: dec = const int MAX = 100;
  (lambda (dec)

    ; cases: solo dec-constante es const.
    (cases declaracion dec
      (dec-constante (tipo-declarado nombre exp fin) #t)
      (else #f)
      )

    )

  )


; Devuelve la lista de numeros desde 0 hasta fin - 1, como el iota de la clase 16.
; Ejemplo: (iota 3) da (0 1 2) y (iota 0) da ().
(define iota

  ; Recibe hasta donde contar.
  ; Ejemplo: fin = 3.
  (lambda (fin)

    ; loop arranca en 0 y va sumando 1 hasta llegar a fin.
    ; Ejemplo: 0, 1, 2 y al llegar a 3 termina con ().
    (let loop ((siguiente 0))

      (if (>= siguiente fin)
          '()
          (cons siguiente (loop (+ 1 siguiente))))

      )

    )

  )

;; >>>>>>>>>>>>>>>> FIN: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<<<<


; Predicado que dice si algo se puede guardar en un ambiente: siempre dice que si.
; Ejemplo: (valor? 5) da #t, (valor? "hola") da #t y (valor? #f) da #t.
(define valor?
  ; Recibe cualquier cosa, porque una variable puede guardar lo que sea.
  ; Ejemplo: un numero, una cadena, un booleano o un procedimiento.
  (lambda (x)
    ; Siempre responde verdadero.
    ; Ejemplo: (valor? 3.14) da #t.
    #t))


;; ------------------ VARIABLES Y PROCEDIMIENTOS RECURSIVOS ------------------

; Funcion auxiliar: dice en que posicion esta el simbolo en la lista.
; La usan apply-env-ref, apply-env-tipo y apply-env-constante?, por eso
; esta afuera de ellas y no dentro de un letrec.
; Ejemplo: (buscar-posicion 'c '(a b c d e) 0) da 2, se cuenta desde 0.
(define buscar-posicion

  ; Recibe el simbolo, la lista y la posicion por la que va contando.
  ; Ejemplo: simbolo = c, lst_simbolos = (a b c d e), posicion = 0.
  (lambda (simbolo lst_simbolos posicion)

    ; Revisamos los casos uno por uno.
    (cond

      ; Si la lista se acabo, el simbolo no esta y se devuelve #f.
      ; Ejemplo: (buscar-posicion 'w '(a b c d e) 0) da #f.
      [(null? lst_simbolos) #f]

      ; Si la lista todavia tiene elementos, revisamos el primero.
      ; Ejemplo: en (a b c d e) el primero es a.
      [else

       ; Preguntamos si el primero de la lista es el simbolo buscado.
       ; Ejemplo: buscando a en (a b c d e), el primero es a: si es.
       (if (eqv? (car lst_simbolos) simbolo)

           ; Si lo es, devolvemos la posicion que llevamos contada.
           ; Ejemplo: buscando a con posicion 0, da 0.
           posicion

           ; Si no, seguimos en el resto de la lista y sumamos 1.
           ; Ejemplo: buscando c en (a b c d e) pasa a (b c d e) con posicion 1.
           (buscar-posicion simbolo (cdr lst_simbolos) (+ posicion 1))

           )

       ]

      )

    )

  )


; Dice en que posicion de un nivel del ambiente esta una variable que YA TIENE
; su valor. Si la variable esta en el nivel pero su casilla sigue con
; 'sin-valor (su declaracion todavia no se ha evaluado, ver
; extender-ambiente-recursivo), da #f, como si no estuviera: la variable
; existe desde que se evalua su declaracion, igual que antes de juntar
; variables y proc en un solo ambiente. Asi  LOCALS { int a = a + 10; } { a; }
; usa la a de afuera para calcular la a de adentro.
; La usan apply-env-ref, apply-env-tipo y apply-env-constante?.
; Ejemplo: con variables = (f r) y valores = (vector <closure> 'sin-valor),
;   (posicion-en-nivel 'f variables valores) da 0 y (posicion-en-nivel 'r variables valores) da #f.
(define posicion-en-nivel

  ; Recibe el nombre buscado y los nombres y valores de ese nivel.
  ; Ejemplo: simbolo = r, variables = (f r), valores = (vector <closure> 'sin-valor).
  (lambda (simbolo variables valores)

    ; let guarda la posicion que da buscar-posicion (un numero o #f).
    ; Ejemplo: r en (f r) esta en la posicion 1.
    (let ((posicion (buscar-posicion simbolo variables 0)))

      ; Si esta en el nivel y su casilla ya tiene valor, se devuelve la posicion.
      ; vector-ref lee la casilla de esa posicion.
      ; Ejemplo: f esta en la posicion 0 y su casilla tiene la closure: da 0.
      (if (and (number? posicion)
               (not (eqv? (vector-ref valores posicion) 'sin-valor)))

          posicion

          ; Si no esta, o todavia no tiene valor, da #f.
          ; Ejemplo: r todavia tiene 'sin-valor: da #f.
          #f

          )

      )

    )

  )


; Busca una variable recorriendo el ambiente de arriba hacia abajo y devuelve
; su REFERENCIA, es decir, donde esta guardado su valor (apply-env-ref de la clase 16).
; Ejemplo: con amb = (extender-ambiente '(a b) (list (tipo-entero) (tipo-entero)) '(#f #f) '(10 4) (vacio)),
;   (apply-env-ref amb 'b) da (a-ref 1 (vector 10 4)).
(define apply-env-ref

  ; Recibe el ambiente donde buscar y el nombre de la variable.
  ; Ejemplo: amb = el ambiente con a = 10 y b = 4, simbolo = b.
  (lambda (amb simbolo)

    ; cases mira si el ambiente es vacio o extendido.
    ; Ejemplo: (vacio) entra al primer caso y (extendido ...) al segundo.
    (cases ambiente amb

      ; Si llegamos al vacio, la variable no existe en ninguna parte: error.
      ; Ejemplo: buscar w cuando solo existen a y b da el error.
      (vacio ()
             (eopl:error 'apply-env "Error, la variable no existe: ~s" simbolo))

      ; Si es extendido, sacamos sus cinco campos para revisarlos.
      ; Ejemplo: variables = (a b), valores = (vector 10 4), ambiente-anterior = (vacio).
      (extendido (variables tipos constantes valores ambiente-anterior)

                 ; Si posicion-en-nivel da un numero, la variable esta en este nivel.
                 ; Ejemplo: b en (a b) da 1, que es un numero; w da #f, que no lo es.
                 (if (number? (posicion-en-nivel simbolo variables valores))

                     ; Devolvemos la referencia: esa posicion de este vector.
                     ; Ejemplo: b esta en la posicion 1, asi que da (a-ref 1 (vector 10 4)).
                     (a-ref (posicion-en-nivel simbolo variables valores) valores)

                     ; Si no esta aqui, seguimos buscando en el ambiente de abajo.
                     ; Ejemplo: buscar x en (a b) pasa a buscar en ambiente-anterior.
                     (apply-env-ref ambiente-anterior simbolo)

                     )

                 )

      )

    )

  )


; Busca el VALOR de una variable: primero saca su referencia con apply-env-ref
; y despues lee lo que hay guardado ahi con deref (apply-env de la clase 16).
; Ejemplo: con el ambiente de a = 10 y b = 4, (apply-env amb 'b) da 4.
(define apply-env

  ; Recibe el ambiente donde buscar y el nombre de la variable.
  ; Ejemplo: amb = el ambiente con a = 10 y b = 4, simbolo = b.
  (lambda (amb simbolo)

    ; deref lee el valor que esta donde apunta la referencia.
    ; Ejemplo: (deref (a-ref 1 (vector 10 4))) da 4.
    (deref (apply-env-ref amb simbolo))

    )

  )


; Busca el TIPO DECLARADO de una variable, recorriendo el ambiente igual que
; apply-env-ref. Lo va a usar la asignacion -> para validar el tipo del valor
; nuevo con "el tipo de la variable registrada en los ambientes".
; Ejemplo: con int a = 10;  (apply-env-tipo amb 'a) da (tipo-entero).
(define apply-env-tipo

  ; Recibe el ambiente donde buscar y el nombre de la variable.
  ; Ejemplo: amb = el ambiente con a = 10, simbolo = a.
  (lambda (amb simbolo)

    ; cases mira si el ambiente es vacio o extendido.
    (cases ambiente amb

      ; Si llegamos al vacio, la variable no existe en ninguna parte: error.
      ; Ejemplo: buscar el tipo de w cuando solo existe a da el error.
      (vacio ()
             (eopl:error 'apply-env "Error, la variable no existe: ~s" simbolo))

      ; Si es extendido, sacamos sus cinco campos para revisarlos.
      ; Ejemplo: variables = (a), tipos = ((tipo-entero)).
      (extendido (variables tipos constantes valores ambiente-anterior)

                 ; Si la variable esta en este nivel, su tipo esta en la misma posicion.
                 ; Ejemplo: a esta en la posicion 0 de (a).
                 (if (number? (posicion-en-nivel simbolo variables valores))

                     ; list-ref saca el elemento de esa posicion, como en el
                     ; apply-env del interpretador de chequeo de tipos de clase.
                     ; Ejemplo: (list-ref (list (tipo-entero)) 0) da (tipo-entero).
                     (list-ref tipos (posicion-en-nivel simbolo variables valores))

                     ; Si no esta aqui, seguimos buscando en el ambiente de abajo.
                     ; Ejemplo: buscar a en un LOCALS pasa a buscarla en GLOBALS.
                     (apply-env-tipo ambiente-anterior simbolo)

                     )

                 )

      )

    )

  )


; Dice si una variable es const (#t) o se puede modificar (#f), recorriendo el
; ambiente igual que apply-env-ref. Lo va a usar la asignacion -> para dar
; error al modificar una const.
; Ejemplo: con const float pi = 3.1415;  (apply-env-constante? amb 'pi) da #t.
(define apply-env-constante?

  ; Recibe el ambiente donde buscar y el nombre de la variable.
  ; Ejemplo: amb = el ambiente con pi = 3.1415, simbolo = pi.
  (lambda (amb simbolo)

    ; cases mira si el ambiente es vacio o extendido.
    (cases ambiente amb

      ; Si llegamos al vacio, la variable no existe en ninguna parte: error.
      ; Ejemplo: preguntar por w cuando solo existe pi da el error.
      (vacio ()
             (eopl:error 'apply-env "Error, la variable no existe: ~s" simbolo))

      ; Si es extendido, sacamos sus cinco campos para revisarlos.
      ; Ejemplo: variables = (pi), constantes = (#t).
      (extendido (variables tipos constantes valores ambiente-anterior)

                 ; Si la variable esta en este nivel, su marca esta en la misma posicion.
                 ; Ejemplo: pi esta en la posicion 0 de (pi).
                 (if (number? (posicion-en-nivel simbolo variables valores))

                     ; list-ref saca la marca de esa posicion.
                     ; Ejemplo: (list-ref '(#t) 0) da #t.
                     (list-ref constantes (posicion-en-nivel simbolo variables valores))

                     ; Si no esta aqui, seguimos buscando en el ambiente de abajo.
                     ; Ejemplo: preguntar por pi en un LOCALS pasa a GLOBALS.
                     (apply-env-constante? ambiente-anterior simbolo)

                     )

                 )

      )

    )

  )




;; ============================================================================
;;  CONDICIONALES: VALOR DE VERDAD
;; ============================================================================

; Dice si un valor cuenta como verdadero o como falso en una condicion del if,
; del while y del for. El adendo 8 dice que "las condiciones utilizan
; representacion numerica: el valor 0 se interpreta como falso y cualquier
; otro valor como verdadero. La expresion condicional debe tener un resultado
; numerico". True y False son el resultado de las comparaciones y valen como
; numeros (False es el 0), asi que tambien sirven. Una cadena, una lista, un
; vector o cualquier otro valor da error.
; Ejemplo: en if (4 - 4) { 1 } else { 2 } la resta da 0, que es falso, y en
;   if ("hola") { 1 } else { 2 } da error.
(define valor-verdadero?

  ; Recibe el valor que ya devolvio la condicion.
  ; Ejemplo: en if (True) {...} recibe #t, que es como Racket guarda True.
  (lambda (x)

    ; Revisamos que clase de valor es.
    (cond

      ; Si ya es un booleano, se usa tal cual: True es verdadero y False es falso.
      ; Ejemplo: (valor-verdadero? #t) da #t y (valor-verdadero? #f) da #f.
      [(boolean? x) x]

      ; Si es un numero, es la regla del profe: verdadero si NO es cero.
      ; Ejemplo: (valor-verdadero? 0) da #f y (valor-verdadero? 7) da #t.
      [(number? x) (not (zero? x))]

      ; Cualquier otra cosa, como una cadena o una lista, no es un resultado
      ; numerico: se da error, como pide el enunciado.
      ; Ejemplo: (valor-verdadero? "FLP") da error y (valor-verdadero? '(1 2))
      ;   tambien.
      [else (eopl:error 'valor-verdadero?
                        "La condicion debe dar un numero o un booleano, pero dio ~a"
                        (describir-valor x))]

      )

    )

  )


; Dice con palabras que clase de valor es, para los mensajes de error. Un
; vector, un diccionario o un procedimiento se guardan como estructuras
; grandes, asi que de esos solo se dice la clase. string-append es la funcion
; de Racket que pega varias cadenas en una sola. La usan las condiciones y
; los errores de las operaciones (revisar-numero, revisar-cadena y
; bool-a-numero).
; Ejemplo: (describir-valor "hola") da "una cadena: \"hola\"",
;   (describir-valor 20) da "un numero: 20" y
;   (describir-valor (crear-vector '(1 2))) da "un vector".
(define describir-valor

  ; Recibe el valor que no sirvio.
  ; Ejemplo: valor = "hola".
  (lambda (valor)

    ; Revisamos que clase de valor es.
    (cond

      ; Una cadena se muestra con sus comillas.
      ; Ejemplo: "a" da una cadena: "a".
      [(string? valor) (string-append "una cadena: \"" valor "\"")]

      ; Un numero se muestra con number->string, que lo vuelve cadena.
      ; Ejemplo: 20 da un numero: 20.
      [(number? valor) (string-append "un numero: " (number->string valor))]

      ; Un booleano se muestra como en LogicFusion.
      ; Ejemplo: #t da un booleano: True.
      [(boolean? valor) (if valor "un booleano: True" "un booleano: False")]

      ; Ejemplo: empty da una lista vacia.
      [(null? valor) "una lista vacia"]

      ; Ejemplo: (1, 2) da una lista.
      [(list? valor) "una lista"]

      ; Ejemplo: [1, 2] da un vector.
      [(vector-lf? valor) "un vector"]

      ; Ejemplo: {"a": 1} da un diccionario.
      [(diccionario? valor) "un diccionario"]

      ; Ejemplo: un proc o un lambda da un procedimiento.
      [(procval? valor) "un procedimiento"]

      ; Ejemplo: FNC 1 ((1)) da una instancia SAT.
      [(instancia-sat? valor) "una instancia SAT"]

      ; Cualquier otro valor.
      [else "un valor que no es numero"]

      )

    )

  )


; Revisa que el valor de una operacion aritmetica sea un numero; si lo es lo
; devuelve y si no lanza un error propio, con el nombre de la operacion, en
; vez del error de Racket. El enunciado dice que las operaciones aritmeticas
; son "Soportadas para int y float". Es como revisar-lista (LISTAS).
; Ejemplo: (revisar-numero 'suma 4) da 4 y (revisar-numero 'suma "a") da
;   el error  suma: Solo se aplica a numeros (int o float) y recibio una cadena: "a"
(define revisar-numero

  ; Recibe el nombre de la operacion (para el mensaje) y el valor.
  ; Ejemplo: primitiva = suma y valor = "a".
  (lambda (primitiva valor)

    (if (number? valor)
        valor
        (eopl:error primitiva
                    "Solo se aplica a numeros (int o float) y recibio ~a"
                    (describir-valor valor)))

    )

  )


; Revisa que el valor sea una cadena, para longitud y concatenar; si lo es lo
; devuelve y si no lanza un error propio. El enunciado dice: "Cadenas: deben
; soportar las primitivas longitud y concatenar".
; Ejemplo: (revisar-cadena 'concatenar "x") da "x" y
;   (revisar-cadena 'concatenar 20) da el error
;   concatenar: Solo recibe cadenas y recibio un numero: 20
(define revisar-cadena

  ; Recibe el nombre de la primitiva (para el mensaje) y el valor.
  ; Ejemplo: primitiva = concatenar y valor = 20.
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

; Las primitivas binarias quedaron en tres grupos, uno por cada nivel de la
; gramatica (OPERACIONES Y PRECEDENCIA), y cada grupo tiene su funcion que
; hace la operacion con el valor de la izquierda y el de la derecha, que ya
; vienen evaluados.

;; ---------------------- PRIMITIVAS BINARIAS: ADITIVAS --------------------

; Hace la suma o la resta.
; Ejemplo: (aplicar-primitiva-aditiva (primitiva-suma) 4 5) da 9.
(define aplicar-primitiva-aditiva

  ; Recibe la primitiva, el valor de la izquierda y el valor de la derecha.
  ; Ejemplo: en 7 - 2 prim = (primitiva-resta), valor1 = 7 y valor2 = 2.
  (lambda (prim valor1 valor2)

    ; cases mira cual de las dos primitivas aditivas llego.
    ; Ejemplo: en 7 + 2 llega (primitiva-suma).
    (cases primitiva-aditiva prim

      ; Suma: el valor de la izquierda mas el de la derecha. revisar-numero
      ; revisa primero el de la izquierda y despues el de la derecha.
      ; Ejemplo: 4 + 5 da 9, 2.5 + 1 da 3.5 y "a" + 1 da el error
      ;   suma: Solo se aplica a numeros (int o float) y recibio una cadena: "a"
      (primitiva-suma () (+ (revisar-numero 'suma valor1)
                            (revisar-numero 'suma valor2)))

      ; Resta: el de la izquierda menos el de la derecha.
      ; Ejemplo: 4 - -5 da 9 y True - 1 da error.
      (primitiva-resta () (- (revisar-numero 'resta valor1)
                             (revisar-numero 'resta valor2)))

      )

    )

  )


;; ------------------ PRIMITIVAS BINARIAS: MULTIPLICATIVAS -----------------

; Hace la multiplicacion o la division.
; Ejemplo: (aplicar-primitiva-multiplicativa (primitiva-multiplicacion) 3 7) da 21.
(define aplicar-primitiva-multiplicativa

  ; Recibe la primitiva, el valor de la izquierda y el valor de la derecha.
  ; Ejemplo: en 10 / 4 prim = (primitiva-division), valor1 = 10 y valor2 = 4.
  (lambda (prim valor1 valor2)

    ; cases mira cual de las dos primitivas multiplicativas llego.
    ; Ejemplo: en 7 * 2 llega (primitiva-multiplicacion).
    (cases primitiva-multiplicativa prim

      ; Multiplicacion: el de la izquierda por el de la derecha.
      ; Ejemplo: 3 * 7 da 21 y (1, 2) * 2 da error.
      (primitiva-multiplicacion () (* (revisar-numero 'multiplicacion valor1)
                                      (revisar-numero 'multiplicacion valor2)))

      ; Division: el de la izquierda entre el de la derecha.
      ; Ejemplo: 10 / 2 da 5, 10 / 4 da 2.5 y 7 / 0 da error.
      (primitiva-division ()

                          ; Primero se revisa que los dos sean numeros.
                          ; Ejemplo: en 10 / 4 dividendo = 10 y divisor = 4.
                          (let ((dividendo (revisar-numero 'division valor1))
                                (divisor (revisar-numero 'division valor2)))

                            ; Si el divisor es cero (0 o 0.0) se da un error
                            ; propio; zero? es la funcion de Racket que dice si
                            ; un numero es cero.
                            ; Ejemplo: 7 / 0 da  division: No se puede dividir entre cero: 7 / 0
                            (if (zero? divisor)

                                (eopl:error 'division
                                            "No se puede dividir entre cero: ~s / ~s"
                                            dividendo divisor)

                                ; Si la division da exacta, devolvemos el resultado tal cual.
                                ; Ejemplo: (/ 10 2) da 5, que es entero.
                                (if (integer? (/ dividendo divisor))

                                    ; Se devuelve el entero.
                                    ; Ejemplo: 5.
                                    (/ dividendo divisor)

                                    ; Si no, Racket daria una fraccion; exact->inexact la vuelve decimal.
                                    ; Ejemplo: (/ 10 4) daria 5/2 y queda 2.5.
                                    (exact->inexact (/ dividendo divisor))

                                    )

                                )

                            )

                          )

      )

    )

  )


;; -------------------- PRIMITIVAS BINARIAS: RELACIONALES ------------------

; Hace una comparacion y devuelve True o False. La usan tambien los
; diccionarios (para buscar una clave) y el switch (para escoger el case),
; con primitiva-igual.
; Ejemplo: (aplicar-primitiva-relacional (primitiva-menor) 5 9) da #t.
(define aplicar-primitiva-relacional

  ; Recibe la primitiva, el valor de la izquierda y el valor de la derecha.
  ; Ejemplo: en count <= 5 prim = (primitiva-menor-igual), valor1 = count y valor2 = 5.
  (lambda (prim valor1 valor2)

    ; cases mira cual de las seis primitivas relacionales llego.
    ; Ejemplo: en edad >= 18 llega (primitiva-mayor-igual).
    (cases primitiva-relacional prim

      ; Igual: True si los dos valores son iguales.
      ; Ejemplo: 2 == 2.0 da #t y "Ana" == "Luis" da #f.
      (primitiva-igual ()

                       ; Si los dos son numeros, los comparamos como numeros.
                       ; Ejemplo: 2 y 2.0 son numeros.
                       (if (and (number? valor1) (number? valor2))

                           ; = dice que 2 y 2.0 son iguales aunque uno sea entero y otro flotante.
                           ; Ejemplo: (= 2 2.0) da #t.
                           (= valor1 valor2)

                           ; Si no son numeros (cadenas o booleanos), usamos equal?.
                           ; Ejemplo: (equal? "Ana" "Ana") da #t.
                           (equal? valor1 valor2)

                           )

                       )

      ; Diferente: True si los dos valores NO son iguales.
      ; Ejemplo: "rojo" != "verde" da #t y 3 != 3.0 da #f.
      (primitiva-diferente ()

                           ; Si los dos son numeros, los comparamos como numeros.
                           ; Ejemplo: 3 y 3.0 son numeros.
                           (if (and (number? valor1) (number? valor2))

                               ; not invierte el resultado de =.
                               ; Ejemplo: (not (= 3 3.0)) da #f.
                               (not (= valor1 valor2))

                               ; Si no son numeros, invertimos el resultado de equal?.
                               ; Ejemplo: (not (equal? "rojo" "verde")) da #t.
                               (not (equal? valor1 valor2))

                               )

                           )

      ; Los cuatro relacionales de orden (> < >= <=) funcionan con int, float y
      ; bool, como pide el enunciado: "Las comparaciones funcionan con int,
      ; bool y float". Antes de comparar, bool-a-numero vuelve los booleanos
      ; numeros (False = 0 y True = 1), la misma regla del enunciado para las
      ; condiciones ("el valor 0 se interpreta como falso").

      ; Mayor: True si el de la izquierda es mas grande.
      ; Ejemplo: 5 > 9 da #f y True > False da #t.
      (primitiva-mayor () (> (bool-a-numero 'mayor valor1) (bool-a-numero 'mayor valor2)))

      ; Menor: True si el de la izquierda es mas pequeno.
      ; Ejemplo: 5 < 9 da #t y False < True da #t.
      (primitiva-menor () (< (bool-a-numero 'menor valor1) (bool-a-numero 'menor valor2)))

      ; Mayor o igual: True si el de la izquierda es mas grande o igual.
      ; Ejemplo: 18 >= 18 da #t y True >= True da #t.
      (primitiva-mayor-igual () (>= (bool-a-numero 'mayor-igual valor1) (bool-a-numero 'mayor-igual valor2)))

      ; Menor o igual: True si el de la izquierda es mas pequeno o igual.
      ; Ejemplo: 7 <= 2 da #f y False <= 0.5 da #t.
      (primitiva-menor-igual () (<= (bool-a-numero 'menor-igual valor1) (bool-a-numero 'menor-igual valor2)))

      )

    )

  )


; Funcion auxiliar de los relacionales: vuelve un booleano numero, con la
; regla del enunciado (0 es falso): False da 0 y True da 1. Los numeros se
; devuelven tal cual, asi que int y float siguen comparandose igual que antes.
; Cualquier otro valor (una cadena, una lista...) da un error propio, porque
; "Las comparaciones funcionan con int, bool y float".
; Ejemplo: (bool-a-numero 'mayor #t) da 1, (bool-a-numero 'mayor 2.5) da 2.5
;   y (bool-a-numero 'menor "a") da el error
;   menor: Solo compara int, float y bool y recibio una cadena: "a"
(define bool-a-numero

  ; Recibe el nombre de la comparacion (para el mensaje) y el valor.
  ; Ejemplo: primitiva = mayor y valor = #t.
  (lambda (primitiva valor)

    ; Revisamos que clase de valor es.
    (cond

      ; Un booleano: True da 1 y False da 0.
      ; Ejemplo: #t da 1.
      [(boolean? valor) (if valor 1 0)]

      ; Un numero se deja igual.
      ; Ejemplo: 7 da 7.
      [(number? valor) valor]

      ; Cualquier otro valor no se puede comparar.
      ; Ejemplo: "a" da error.
      [else (eopl:error primitiva
                        "Solo compara int, float y bool y recibio ~a"
                        (describir-valor valor))]

      )

    )

  )


;; ============================================================================
;;  PRIMITIVAS UNARIAS
;; ============================================================================

; Hace la operacion de una primitiva unaria con un solo valor ya evaluado.
; Ejemplo: (aplicar-primitiva-unaria (primitiva-add1) 4) da 5.
(define aplicar-primitiva-unaria

  ; Recibe la primitiva y el valor sobre el que se aplica.
  ; Ejemplo: en longitud("hola") prim = (primitiva-longitud) y valor = "hola".
  (lambda (prim valor)

    ; cases mira cual de las cinco primitivas unarias llego (print es una
    ; expresion aparte, exp-print, porque recibe varios argumentos).
    ; Ejemplo: en add1(x) llega (primitiva-add1).
    (cases primitiva-unaria prim

      ; add1: le suma 1 al numero.
      ; Ejemplo: add1(4) da 5, add1(2.5) da 3.5 y add1("a") da error.
      (primitiva-add1 () (+ (revisar-numero 'add1 valor) 1))

      ; sub1: le resta 1 al numero.
      ; Ejemplo: sub1(4) da 3 y sub1(True) da error.
      (primitiva-sub1 () (- (revisar-numero 'sub1 valor) 1))

      ; longitud: cuenta los caracteres de la cadena.
      ; Ejemplo: longitud("hola") da 4, longitud("") da 0 y longitud(5) da
      ;   el error  longitud: Solo recibe cadenas y recibio un numero: 5
      (primitiva-longitud () (string-length (revisar-cadena 'longitud valor)))

      ; neg: invierte el valor de verdad, usando la regla de valor-verdadero?,
      ; asi que tambien necesita un numero o un booleano.
      ; Ejemplo: neg(True) da #f, neg(False) da #t, neg(0) da #t y neg("a")
      ;   da error.
      (primitiva-negacion () (not (valor-verdadero? valor)))

      ; solve: resuelve la instancia SAT con resolver-sat. Como pide el
      ; enunciado, "La operacion solve debera recibir un valor de tipo
      ; instancia SAT. Si recibe un valor de otro tipo, debera generar un error".
      ; Ejemplo: solve(FNC 1 ((1))) da (satisfactible (#t)) y solve(5) da error.
      (primitiva-solve ()

                       ; instancia-sat? dice si el valor es una instancia SAT.
                       (if (instancia-sat? valor)

                           (resolver-sat valor)

                           (eopl:error 'solve
                                       "solve debe recibir una instancia SAT y recibio ~s" valor)

                           )

                       )

      ;; --------------------------------- LISTAS --------------------------------

      ; empty?(lst): True si es la lista vacia. null? (de clase) dice si una
      ; lista esta vacia; list? es la funcion de Racket que dice si algo es una
      ; lista. Si el valor no es una lista, no esta vacia: da False.
      ; Ejemplo: empty?(empty) da #t y empty?((1, 2)) da #f.
      (primitiva-vacia? () (and (list? valor) (null? valor)))

      ; list?(x): True si el valor es una lista. Los vectores, los diccionarios
      ; y las instancias SAT son otras estructuras, asi que dan False.
      ; Ejemplo: list?(empty) da #t y list?(42) da #f.
      (primitiva-lista? () (list? valor))

      ; head(lst): el primer elemento, con car. "Genera un error si la lista
      ; esta vacia".
      ; Ejemplo: head((10, 20, 30)) da 10.
      (primitiva-head ()
                      (if (null? (revisar-lista 'head valor))
                          (eopl:error 'head "La lista esta vacia")
                          (car valor)))

      ; tail(lst): una lista nueva con todos menos el primero, con cdr.
      ; "Genera un error si la lista esta vacia".
      ; Ejemplo: tail((10, 20, 30)) da (20 30).
      (primitiva-tail ()
                      (if (null? (revisar-lista 'tail valor))
                          (eopl:error 'tail "La lista esta vacia")
                          (cdr valor)))

      ; length(lst): cuantos elementos tiene, con tamano-lista (la del Taller III).
      ; Ejemplo: length((10, 20, 30)) da 3.
      (primitiva-length () (tamano-lista (revisar-lista 'length valor)))

      ;; -------------------------------- VECTORES -------------------------------

      ; vector?(x): True si el valor es un vector de LogicFusion. Una lista no
      ; es un vector.
      ; Ejemplo: vector?([10, 20]) da #t y vector?(42) da #f.
      (primitiva-vector? () (vector-lf? valor))

      ; make-vector(n): "Crea un vector de tamano n". Cada posicion queda sin
      ; valor ('sin-inicializar) y se llena con el valor inicial del tipo T
      ; cuando el vector se guarda en una variable vector<T> (preparar-vector),
      ; porque "La inicializacion de sus posiciones debe respetar el tipo de
      ; dato declarado".
      ; Ejemplo: vector<int> v = make-vector(3);  deja v = [0, 0, 0].
      ; make-vector de Racket crea el vector de Racket del tamano pedido con
      ; todas las posiciones en 'sin-inicializar.
      (primitiva-make-vector ()
                             (if (and (integer? valor) (exact? valor) (>= valor 0))
                                 (crear-vector-de-racket (make-vector valor 'sin-inicializar))
                                 (eopl:error 'make-vector
                                             "El tamano debe ser un entero mayor o igual que 0 y recibio ~s"
                                             valor)))

      ;; ------------------------------ DICCIONARIOS -----------------------------

      ; dict?(x): "Retorna True si el valor x es un diccionario y False en caso
      ; contrario".
      ; Ejemplo: dict?(create-dict()) da #t y dict?(42) da #f.
      (primitiva-diccionario? () (diccionario? valor))

      ; keys-dict(dic): "Retorna una lista de todas las claves en el
      ; diccionario". map con car saca la clave de cada par, en el orden en que
      ; se agregaron. keys(dic) del adendo 6 llama a esta primitiva (ver
      ; AMBIENTE INICIAL).
      ; Ejemplo: keys-dict({"Juan": 25, "Ana": 30}) da ("Juan" "Ana").
      (primitiva-keys-dict () (map car (pares-diccionario (revisar-diccionario 'keys-dict valor))))

      ; values-dict(dic): "Retorna una lista de todos los valores en el
      ; diccionario", en el orden de las claves. cadr es la funcion de Racket
      ; que saca el segundo elemento de una lista: aqui el valor de cada par.
      ; values(dic) del adendo 6 llama a esta primitiva (ver AMBIENTE INICIAL).
      ; Ejemplo: values-dict({"Juan": 25, "Ana": 30}) da (25 30).
      (primitiva-values-dict () (map cadr (pares-diccionario (revisar-diccionario 'values-dict valor))))

      )

    )

  )


;; ============================================================================
;;  DICCIONARIOS
;; ============================================================================
;; Un diccionario de LogicFusion guarda una lista de pares (clave valor) en una
;; casilla que se puede cambiar, asi que set-dict y append-dict lo modifican
;; directamente. Las claves son unicas y se comparan con la misma regla de ==
;; (2 y 2.0 son la misma clave). Todo se hace con funciones recursivas sobre
;; listas (null?, car, cdr), como en clase.

; Revisa que un valor sea un diccionario; si lo es lo devuelve y si no lanza un
; error con el nombre de la primitiva.
; Ejemplo: (revisar-diccionario 'keys-dict 5) da error.
(define revisar-diccionario

  (lambda (primitiva valor)

    (if (diccionario? valor)
        valor
        (eopl:error primitiva "Debe recibir un diccionario y recibio ~s" valor))

    )

  )


; Dice si dos claves son iguales, con la misma regla de la primitiva ==.
; Ejemplo: (misma-clave? "Juan" "Juan") da #t y (misma-clave? 2 2.0) da #t.
(define misma-clave?

  (lambda (clave1 clave2)

    (aplicar-primitiva-relacional (primitiva-igual) clave1 clave2)

    )

  )


; Busca el par de una clave en la lista de pares; devuelve el par o #f si la
; clave no esta.
; Ejemplo: (buscar-par "Ana" '(("Juan" 25) ("Ana" 30))) da ("Ana" 30).
(define buscar-par

  (lambda (clave pares)

    (cond

      ; Si ya no quedan pares, la clave no esta.
      [(null? pares) #f]

      ; Si la clave del primer par es la buscada, ese es el par.
      [(misma-clave? (car (car pares)) clave) (car pares)]

      ; Si no, se sigue buscando en los demas.
      [else (buscar-par clave (cdr pares))]

      )

    )

  )


; Una lista de pares nueva donde la clave queda con el valor nuevo: si la
; clave ya estaba se reemplaza su valor (en el mismo lugar) y si no estaba se
; agrega el par al final.
; Ejemplo: (poner-par "Ana" 31 '(("Juan" 25) ("Ana" 30))) da (("Juan" 25) ("Ana" 31)).
(define poner-par

  (lambda (clave valor pares)

    (cond

      ; Si ya no quedan pares, la clave no estaba: se agrega al final.
      [(null? pares) (list (list clave valor))]

      ; Si la clave del primer par es la buscada, se cambia su valor.
      [(misma-clave? (car (car pares)) clave) (cons (list clave valor) (cdr pares))]

      ; Si no, se deja el primer par y se sigue con los demas.
      [else (cons (car pares) (poner-par clave valor (cdr pares)))]

      )

    )

  )


; Arma la lista de pares a partir de una lista de claves y una de valores (las
; dos del mismo tamano), revisando que las claves sean unicas, como pide el
; enunciado ("las claves son unicas").
; Ejemplo: (armar-pares '("Juan" "Ana") '(25 30) '()) da (("Juan" 25) ("Ana" 30)).
(define armar-pares

  ; Recibe las claves, los valores y los pares que ya se armaron.
  (lambda (claves valores pares)

    (cond

      ; Si ya no quedan claves, los pares estan listos.
      [(null? claves) pares]

      ; Si la clave ya estaba en los pares armados, esta repetida: error.
      [(not (eqv? (buscar-par (car claves) pares) #f))
       (eopl:error 'diccionario "Las claves deben ser unicas y ~s esta repetida" (car claves))]

      ; Si no, se agrega el par al final y se sigue.
      [else (armar-pares (cdr claves) (cdr valores)
                         (append pares (list (list (car claves) (car valores)))))]

      )

    )

  )


; Revisa que una clave y un valor nuevos respeten los tipos T y U guardados en
; el diccionario: "Cualquier adicion o modificacion al diccionario debe
; coincidir con la definicion inicial de su tipo de datos". Si el diccionario
; todavia no tiene tipos, no se revisa.
; Ejemplo: con dict<string, int> d, (revisar-par-diccionario 'set-dict d "edad" "x") da error.
(define revisar-par-diccionario

  (lambda (primitiva d clave valor)

    (cond

      ; Sin tipos guardados: se acepta.
      [(eqv? (tipo-de-diccionario d 1) #f) #t]

      ; La clave no es del tipo T: error.
      [(not (tipo-coincide? (tipo-de-diccionario d 1) clave))
       (eopl:error primitiva "El diccionario es dict<~a,~a> y la clave ~s no es de tipo ~a"
                   (nombre-tipo (tipo-de-diccionario d 1)) (nombre-tipo (tipo-de-diccionario d 2))
                   clave (nombre-tipo (tipo-de-diccionario d 1)))]

      ; El valor no es del tipo U: error.
      [(not (tipo-coincide? (tipo-de-diccionario d 2) valor))
       (eopl:error primitiva "El diccionario es dict<~a,~a> y el valor ~s no es de tipo ~a"
                   (nombre-tipo (tipo-de-diccionario d 1)) (nombre-tipo (tipo-de-diccionario d 2))
                   valor (nombre-tipo (tipo-de-diccionario d 2)))]

      ; Los dos coinciden.
      [else #t]

      )

    )

  )


;; ============================================================================
;;  VECTORES
;; ============================================================================
;; Un vector de LogicFusion (vector-lf) guarda la lista de sus elementos en una
;; casilla que se puede cambiar, asi que set-vector, append-vector,
;; insert-val-vector y delete-val-vector "modifican directamente el vector
;; recibido": arman la lista nueva con funciones recursivas sobre listas y la
;; ponen en la casilla con cambiar-elementos-vector!. Las posiciones empiezan
;; en cero, como dice el enunciado.

; Revisa que un valor sea un vector de LogicFusion; si lo es lo devuelve y si
; no lanza un error con el nombre de la primitiva.
; Ejemplo: (revisar-vector 'ref-vector 5) da error.
(define revisar-vector

  (lambda (primitiva valor)

    (if (vector-lf? valor)
        valor
        (eopl:error primitiva "Debe recibir un vector y recibio ~s" valor))

    )

  )


; Revisa que una posicion sea un entero entre 0 y maximo (incluido); si lo es
; la devuelve y si no lanza el error "fuera de rango".
; Ejemplo: (revisar-posicion 'ref-vector 1 2) da 1 y (revisar-posicion 'ref-vector 3 2) da error.
(define revisar-posicion

  (lambda (primitiva pos maximo)

    (if (and (integer? pos) (exact? pos) (>= pos 0) (<= pos maximo))
        pos
        (eopl:error primitiva "La posicion ~s esta fuera de rango: debe estar entre 0 y ~s"
                    pos maximo))

    )

  )


; Revisa que un valor nuevo respete el tipo T guardado en el vector, como pide
; el enunciado: "Todas las operaciones deben garantizar que los elementos
; almacenados respeten el tipo declarado en vector<T>, excepto cuando se
; utiliza el tipo de dato void". Si el vector todavia no tiene tipo, no se
; revisa. Si coincide devuelve el valor.
; Ejemplo: con vector<int> v, (revisar-valor-vector 'set-vector v "hola") da error.
(define revisar-valor-vector

  (lambda (primitiva v valor)

    (cond

      ; Sin tipo guardado: se acepta.
      [(eqv? (tipo-de-vector v) #f) valor]

      ; El valor es del tipo T (void acepta todo): se acepta.
      [(tipo-coincide? (tipo-de-vector v) valor) valor]

      ; Si no, error con el tipo del vector.
      [else (eopl:error primitiva "El vector es vector<~a> y no puede guardar ~s"
                        (nombre-tipo (tipo-de-vector v)) valor)]

      )

    )

  )


; Una lista con n veces el mismo valor. Recursion con n.
; Ejemplo: (lista-repetida 0 3) da (0 0 0).
(define lista-repetida

  (lambda (valor n)

    (if (= n 0)
        '()
        (cons valor (lista-repetida valor (- n 1))))

    )

  )


; Una lista nueva igual a la original pero con valor en la posicion pos.
; Ejemplo: (reemplazar-posicion '(10 20 30) 1 50) da (10 50 30).
(define reemplazar-posicion

  (lambda (lista pos valor)

    (if (= pos 0)
        (cons valor (cdr lista))
        (cons (car lista) (reemplazar-posicion (cdr lista) (- pos 1) valor)))

    )

  )


; Una lista nueva sin el elemento de la posicion pos: los de la derecha
; quedan una posicion a la izquierda.
; Ejemplo: (quitar-posicion '(10 20 30 40) 1) da (10 30 40).
(define quitar-posicion

  (lambda (lista pos)

    (if (= pos 0)
        (cdr lista)
        (cons (car lista) (quitar-posicion (cdr lista) (- pos 1))))

    )

  )


; Una lista nueva con valor en la posicion pos: los que estaban desde pos
; quedan una posicion a la derecha.
; Ejemplo: (insertar-posicion '(10 20 30 40) 1 -5) da (10 -5 20 30 40).
(define insertar-posicion

  (lambda (lista pos valor)

    (if (= pos 0)
        (cons valor lista)
        (cons (car lista) (insertar-posicion (cdr lista) (- pos 1) valor)))

    )

  )


; Hace la operacion de una primitiva de tres argumentos ya evaluados. Las dos
; cambian el vector y lo devuelven, para poder verlo o seguir usandolo.
; Ejemplo: (aplicar-primitiva-tres-argumentos (primitiva-set-vector) v 1 50)
;   con v = [10, 20, 30] deja v = [10, 50, 30].
(define aplicar-primitiva-tres-argumentos

  ; Recibe la primitiva y los tres valores.
  (lambda (prim valor1 valor2 valor3)

    (cases primitiva-tres-argumentos prim

      ; set-vector(vec, pos, valor): "Modifica el elemento ubicado en la
      ; posicion pos por el nuevo valor. El valor asignado debe coincidir con
      ; el tipo de dato del vector". La posicion va de 0 a tamano - 1.
      ; Con el vector de Racket esto es una sola escritura en la posicion:
      ; no hay que volver a armar nada y el tamano no cambia.
      ; Ejemplo: set-vector([10, 20, 30], 1, 50) deja [10, 50, 30].
      (primitiva-set-vector ()
                            (let ((v (revisar-vector 'set-vector valor1)))
                              (let ((pos (revisar-posicion 'set-vector valor2
                                                           (- (tamano-vector v) 1)))
                                    (nuevo (revisar-valor-vector 'set-vector v valor3)))
                                (let ((cambio (cambiar-elemento-vector! v pos nuevo)))
                                  v))))

      ; insert-val-vector(vec, pos, val): "Inserta el valor val en la posicion
      ; pos y desplaza una posicion a la derecha todos los elementos a la
      ; derecha de la posicion pos". La posicion va de 0 a tamano (en tamano
      ; queda al final).
      ; Aqui el tamano crece, asi que toca armar un vector de Racket nuevo y
      ; dejarlo en la casilla: un vector de Racket no se puede agrandar.
      ; Ejemplo: insert-val-vector([10, 20, 30, 40], 1, -5) deja [10, -5, 20, 30, 40].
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

      ; set-dict(dic, clave, valor): "Inserta un nuevo par clave-valor o
      ; actualiza el valor asociado a una clave existente. Esta operacion
      ; modifica el diccionario". Revisa los tipos T y U y devuelve el mismo
      ; diccionario, ya cambiado.
      ; Ejemplo: set-dict(d, "edad", 34) y despues set-dict(d, "edad", 35) dejan {"edad": 35}.
      (primitiva-set-dict ()
                          (let ((revisado (revisar-par-diccionario 'set-dict
                                                                   (revisar-diccionario 'set-dict valor1)
                                                                   valor2 valor3)))
                            (let ((cambio (cambiar-pares-diccionario!
                                           valor1
                                           (poner-par valor2 valor3 (pares-diccionario valor1)))))
                              valor1)))

      ; append-dict(dic, clave, valor): "agregar nuevos elementos clave y valor
      ; al diccionario". Como las claves son unicas, si la clave ya existe da
      ; error (para cambiar su valor esta set-dict). Revisa los tipos y
      ; devuelve el mismo diccionario, ya cambiado.
      ; Ejemplo: append-dict({"Juan": 25}, "Ana", 30) deja {"Juan": 25, "Ana": 30}.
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
                                               "La clave ~s ya existe; para cambiar su valor se usa set-dict"
                                               valor2))))

      )

    )

  )


;; ============================================================================
;;  LISTAS
;; ============================================================================
;; Las listas de LogicFusion son listas de Racket, que tambien son inmutables:
;; make-list, tail y append "generan nuevas listas sin modificar las
;; originales", como pide el enunciado.

; Revisa que un valor sea una lista; si lo es lo devuelve y si no lanza un
; error con el nombre de la primitiva. list? es la funcion de Racket que dice
; si algo es una lista.
; Ejemplo: (revisar-lista 'head '(1 2)) da (1 2) y (revisar-lista 'head 5) da error.
(define revisar-lista

  ; Recibe el nombre de la primitiva (para el mensaje) y el valor.
  (lambda (primitiva valor)

    (if (list? valor)
        valor
        (eopl:error primitiva "Debe recibir una lista y recibio ~s" valor))

    )

  )


; Averigua de que tipo son los elementos de una lista. Una lista de Racket no
; guarda el tipo con el que se declaro, asi que se mira su contenido: el
; enunciado dice que en list<T> "T representa el tipo de dato de sus
; elementos (int, float, string, bool)", y se prueba con todos-coinciden? en
; ese orden. Primero int y despues float, porque un float acepta enteros
; (como en validar-tipo): (1, 2.5) es una lista de float. Si la lista esta
; vacia o sus elementos son de varios tipos (una lista void, que el enunciado
; deja mezclar), da void, que acepta todo.
; Ejemplo: (tipo-de-elementos '(1 2)) da (tipo-entero),
;   (tipo-de-elementos '(1 2.5)) da (tipo-flotante) y
;   (tipo-de-elementos '(1 "dos")) da (tipo-void).
(define tipo-de-elementos

  ; Recibe la lista ya revisada con revisar-lista.
  ; Ejemplo: lst = (1 2).
  (lambda (lst)

    ; Revisamos los tipos uno por uno, como los case de un switch.
    (cond

      ; La lista vacia no tiene elementos con que comparar.
      ; Ejemplo: empty da void.
      [(null? lst) (tipo-void)]

      ; Todos enteros.
      ; Ejemplo: (1 2) da int.
      [(todos-coinciden? (tipo-entero) lst) (tipo-entero)]

      ; Todos numeros, con algun decimal.
      ; Ejemplo: (1.5 2) da float.
      [(todos-coinciden? (tipo-flotante) lst) (tipo-flotante)]

      ; Todas cadenas.
      ; Ejemplo: ("x" "y") da string.
      [(todos-coinciden? (tipo-cadena) lst) (tipo-cadena)]

      ; Todos booleanos.
      ; Ejemplo: (#t #f) da bool.
      [(todos-coinciden? (tipo-booleano) lst) (tipo-booleano)]

      ; Elementos de varios tipos (o de otro tipo, como listas de listas):
      ; void, que no revisa nada.
      ; Ejemplo: (1 "dos" #t) da void.
      [else (tipo-void)]

      )

    )

  )


; Escoge el tipo con que se revisa una lista en make-list y append. Si la
; lista viene de una variable declarada list<T>, se usa T, que es lo que
; declaro el programador (tipo-declarado-lista). Si no, se averigua mirando
; sus elementos con tipo-de-elementos.
; Ejemplo: (tipo-para-revisar '(1 2) (tipo-void)) da (tipo-void) y
;   (tipo-para-revisar '(1 2) #f) da (tipo-entero).
(define tipo-para-revisar

  ; Recibe la lista ya revisada con revisar-lista y el tipo declarado o #f.
  ; Ejemplo: lst = (1 2), tipo-declarado = (tipo-void).
  (lambda (lst tipo-declarado)

    (if (eqv? tipo-declarado #f)

        (tipo-de-elementos lst)

        tipo-declarado

        )

    )

  )


; Revisa lo que pide el enunciado para make-list: "Ambos deben tener elementos
; del mismo tipo". El elemento nuevo tiene que coincidir con el tipo de los
; elementos de la lista, con tipo-coincide?, la misma funcion que revisa las
; declaraciones. Si todo esta bien devuelve la lista y si no lanza un error,
; como check-equal-type! del interpretador de chequeo de tipos de clase.
; Si la lista se declaro list<void> no se revisa nada, porque void acepta todo.
; Ejemplo: (revisar-make-list 3 '(1 2) #f) da (1 2),
;   (revisar-make-list "a" '(1 2) #f) da error y
;   (revisar-make-list "a" '(1 2) (tipo-void)) da (1 2).
(define revisar-make-list

  ; Recibe el elemento nuevo, la lista y el tipo con que se declaro la lista
  ; (o #f si no es una variable).
  ; Ejemplo: elem = "a", lst = (1 2), tipo-declarado = #f.
  (lambda (elem lst tipo-declarado)

    ; let guarda el tipo de los elementos de la lista para usarlo dos veces.
    ; Ejemplo: (1 2) da int.
    (let ((tipo-lista (tipo-para-revisar (revisar-lista 'make-list lst) tipo-declarado)))

      (if (tipo-coincide? tipo-lista elem)

          lst

          ; nombre-tipo escribe el tipo como en el lenguaje.
          ; Ejemplo: make-list: El elemento "a" no es de tipo int como los elementos de (1 2)
          (eopl:error 'make-list
                      "El elemento ~s no es de tipo ~a como los elementos de ~s"
                      elem (nombre-tipo tipo-lista) lst)

          )

      )

    )

  )


; Revisa lo que pide el enunciado para append: "Las listas deben tener el
; mismo tipo de elementos". Sirve si los elementos de la segunda lista son
; del tipo de los de la primera, o al reves: asi (1, 2) y (1.5, 2.5) se
; pueden unir, porque un float acepta enteros. Una lista vacia, mezclada o
; declarada list<void> se une con cualquiera. Si todo esta bien devuelve la
; primera lista y si no lanza un error.
; Ejemplo: (revisar-append '(1 2) '(3 4) #f #f) da (1 2),
;   (revisar-append '(1 2) '("x") #f #f) da error y
;   (revisar-append '(1 2) '("x") (tipo-void) #f) da (1 2).
(define revisar-append

  ; Recibe las dos listas y el tipo con que se declaro cada una (o #f).
  ; Ejemplo: lst1 = (1 2), lst2 = ("x"), tipo-declarado1 = #f, tipo-declarado2 = #f.
  (lambda (lst1 lst2 tipo-declarado1 tipo-declarado2)

    ; let guarda el tipo de los elementos de cada lista.
    ; Ejemplo: (1 2) da int y ("x") da string.
    (let ((tipo1 (tipo-para-revisar (revisar-lista 'append lst1) tipo-declarado1))
          (tipo2 (tipo-para-revisar (revisar-lista 'append lst2) tipo-declarado2)))

      ; todos-coinciden? revisa cada elemento de una lista contra el tipo de
      ; la otra. Con void (lista vacia o mezclada) siempre da #t.
      ; Ejemplo: ("x") contra int da #f y (1 2) contra string tambien.
      (if (or (todos-coinciden? tipo1 lst2)
              (todos-coinciden? tipo2 lst1))

          lst1

          ; Ejemplo: append: Las listas (1 2) y ("x") no tienen el mismo tipo de elementos: int y string
          (eopl:error 'append
                      "Las listas ~s y ~s no tienen el mismo tipo de elementos: ~a y ~a"
                      lst1 lst2 (nombre-tipo tipo1) (nombre-tipo tipo2))

          )

      )

    )

  )


; Hace la operacion de una primitiva de dos argumentos ya evaluados.
; Ejemplo: (aplicar-primitiva-dos-argumentos (primitiva-ref-list) '(10 20 30) 1 #f #f) da 20.
(define aplicar-primitiva-dos-argumentos

  ; Recibe la primitiva, los dos valores y el tipo de elementos con que se
  ; declaro cada argumento si es una variable de tipo lista (o #f). Esos dos
  ; tipos solo los usan make-list y append.
  ; Ejemplo: en append(a, b) prim = (primitiva-append), valor1 = a, valor2 = b
  ;   y con list<int> a, b: tipo1 = (tipo-entero), tipo2 = (tipo-entero).
  (lambda (prim valor1 valor2 tipo1 tipo2)

    ; cases mira cual de las primitivas de dos argumentos llego.
    (cases primitiva-dos-argumentos prim

      ; make-list(elem, lst): "Construye una nueva lista agregando el elemento
      ; elem al inicio de la lista lst", con cons. Antes revisar-make-list
      ; revisa que "Ambos deben tener elementos del mismo tipo".
      ; Ejemplo: make-list(2, (1, 3)) da (2 1 3) y make-list("a", (1, 3)) da error.
      (primitiva-make-list () (cons valor1 (revisar-make-list valor1 valor2 tipo2)))

      ; append(lst1, lst2): "Concatena dos listas y retorna una nueva lista con
      ; los elementos de ambas". append es la funcion de Racket que une dos
      ; listas (la usa tambien el interpretador de chequeo de tipos de clase).
      ; Antes revisar-append revisa que "Las listas deben tener el mismo tipo
      ; de elementos".
      ; Ejemplo: append((1, 2), (3, 4)) da (1 2 3 4) y append((1, 2), ("x", "y")) da error.
      (primitiva-append () (append (revisar-append valor1 valor2 tipo1 tipo2)
                                   valor2))

      ; concatenar(c1, c2): pega las dos cadenas en una sola, con
      ; string-append, la funcion de Racket que une cadenas (asi como
      ; longitud usa string-length).
      ; Ejemplo: concatenar("hola ", "mundo") da "hola mundo" y
      ;   concatenar("x", 20) da el error
      ;   concatenar: Solo recibe cadenas y recibio un numero: 20
      (primitiva-concatenar () (string-append (revisar-cadena 'concatenar valor1)
                                              (revisar-cadena 'concatenar valor2)))

      ; ref-list(lst, pos): "Retorna el elemento almacenado en la posicion pos
      ; de la lista. Los indices comienzan en cero. Genera un error si la
      ; posicion esta fuera de rango". list-ref saca el elemento de una
      ; posicion, como en el apply-env del interpretador de chequeo de clase.
      ; Ejemplo: ref-list((10, 20, 30), 1) da 20 y ref-list((10, 20, 30), 3) da error.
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

      ; ref-vector(vec, pos): "Retorna el elemento almacenado en la posicion pos
      ; del vector. Genera un error si la posicion esta fuera de rango". La
      ; posicion va de 0 a tamano - 1. Con el vector de Racket el elemento se
      ; saca de una con vector-ref, sin recorrer nada.
      ; Ejemplo: ref-vector([10, 20, 30], 1) da 20.
      (primitiva-ref-vector ()
                            (let ((v (revisar-vector 'ref-vector valor1)))
                              (elemento-vector v
                                               (revisar-posicion 'ref-vector valor2
                                                                 (- (tamano-vector v) 1)))))

      ; append-vector(vec, valor): "Agrega un nuevo elemento al final del
      ; vector. El nuevo valor debe coincidir con el tipo de dato declarado".
      ; El tamano crece, asi que se arma un vector de Racket nuevo con una
      ; posicion mas y se deja en la casilla. Devuelve el mismo vector de
      ; LogicFusion, ya cambiado.
      ; Ejemplo: append-vector([10, 20, 30], 40) deja [10, 20, 30, 40].
      (primitiva-append-vector ()
                               (let ((v (revisar-vector 'append-vector valor1)))
                                 (let ((nuevo (revisar-valor-vector 'append-vector v valor2)))
                                   (let ((cambio (cambiar-elementos-vector!
                                                  v
                                                  (vector-con-final (elementos-vector v) nuevo))))
                                     v))))

      ; delete-val-vector(vec, pos): "Elimina el elemento ubicado en la posicion
      ; pos. Los elementos que se encuentran a su derecha se desplazan una
      ; posicion hacia la izquierda". El tamano baja, asi que tambien va un
      ; vector de Racket nuevo. Devuelve el mismo vector, ya cambiado.
      ; Ejemplo: delete-val-vector([10, 20, 30, 40], 1) deja [10, 30, 40].
      (primitiva-delete-val-vector ()
                                   (let ((v (revisar-vector 'delete-val-vector valor1)))
                                     (let ((pos (revisar-posicion 'delete-val-vector valor2
                                                                  (- (tamano-vector v) 1))))
                                       (let ((cambio (cambiar-elementos-vector!
                                                      v
                                                      (vector-sin-posicion (elementos-vector v) pos))))
                                         v))))

      ;; ------------------------------ DICCIONARIOS -----------------------------

      ; ref-dict(dic, clave): "Retorna el valor asociado a la clave dentro del
      ; diccionario dic. Si la clave no existe, genera un error".
      ; Ejemplo: ref-dict({"edad": 34}, "edad") da 34.
      (primitiva-ref-dict ()
                          (let ((par (buscar-par valor2 (pares-diccionario (revisar-diccionario 'ref-dict valor1)))))
                            (if (eqv? par #f)
                                (eopl:error 'ref-dict "La clave ~s no existe en el diccionario" valor2)
                                (cadr par))))

      ; make-dict(claves, valores): un diccionario "con claves y valores
      ; especificos": la primera lista trae las claves y la segunda los valores,
      ; en el mismo orden.
      ; Ejemplo: make-dict(("Juan", "Ana"), (25, 30)) da {"Juan": 25, "Ana": 30}.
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
;; print muestra en una misma linea uno o varios valores, uno detras del otro,
;; salta de linea y devuelve el ultimo valor, para poder usar print dentro de
;; otra expresion. Con un solo argumento hace lo mismo que antes.
;; Ejemplo: print("Cuenta : ", 3) escribe  Cuenta : 3  y devuelve 3.

; Muestra UN valor en pantalla, sin saltar de linea. Los booleanos se muestran
; como en LogicFusion y no como en Racket, tambien dentro de una lista, para
; que el resultado de solve salga como en el enunciado:
; (satisfactible (False True True True)).
; Ejemplo: (mostrar-valor #t) escribe True y (mostrar-valor 42) escribe 42.
(define mostrar-valor

  ; Recibe el valor ya evaluado.
  ; Ejemplo: valor = "Cuenta : ".
  (lambda (valor)

    ; Revisamos los casos uno por uno.
    (cond

      ; Un booleano se escribe True o False.
      ; Ejemplo: #f se escribe False.
      [(boolean? valor) (if valor (display "True") (display "False"))]

      ; Una lista vacia se escribe ().
      ; Ejemplo: la asignacion de (insatisfactible ()).
      [(null? valor) (display "()")]

      ; Una lista se escribe entre parentesis, con sus elementos separados
      ; por espacios; let hace las cosas en orden.
      ; Ejemplo: (list 'satisfactible (list #f #t)) se escribe (satisfactible (False True)).
      [(pair? valor)
       (let ((abre (display "(")))
         (let ((elementos (mostrar-elementos valor " ")))
           (display ")")))]

      ; Un vector se escribe entre corchetes y con comas, como en el enunciado.
      ; Ejemplo: el vector de (10 30 40) se escribe [10, 30, 40].
      [(vector-lf? valor)
       (let ((abre (display "[")))
         (let ((elementos (if (= (tamano-vector valor) 0)
                              #t
                              (mostrar-elementos (lista-de-vector valor) ", "))))
           (display "]")))]

      ; Un diccionario se escribe entre llaves, cada par como clave: valor y
      ; separados por comas, como en el enunciado.
      ; Ejemplo: el diccionario de (("Juan" 25) ("Ana" 30)) se escribe {Juan: 25, Ana: 30}.
      [(diccionario? valor)
       (let ((abre (display "{")))
         (let ((pares (if (null? (pares-diccionario valor))
                          #t
                          (mostrar-pares (pares-diccionario valor)))))
           (display "}")))]

      ; Cualquier otro valor se escribe tal cual.
      ; Ejemplo: "hola" se escribe hola.
      [else (display valor)]

      )

    )

  )


; Escribe los pares (clave valor) de un diccionario como clave: valor,
; separados por ", ". Recorre la lista con null?, car y cdr; cadr es la
; funcion de Racket que saca el segundo elemento de una lista (el valor).
; Ejemplo: (mostrar-pares '(("Juan" 25) ("Ana" 30))) escribe  Juan: 25, Ana: 30
(define mostrar-pares

  ; Recibe la lista de pares (con por lo menos uno).
  (lambda (pares)

    (let ((clave (mostrar-valor (car (car pares)))))
      (let ((dos-puntos (display ": ")))
        (let ((valor (mostrar-valor (cadr (car pares)))))

          (if (null? (cdr pares))

              ; Si era el ultimo par, no se escribe nada mas.
              #t

              ; Si quedan mas, se escribe la coma y se siguen escribiendo.
              (let ((coma (display ", ")))
                (mostrar-pares (cdr pares)))

              )

          )

        )

      )

    )

  )


; Escribe los elementos de una lista separados por el separador (un espacio
; para las listas y ", " para los vectores), con mostrar-valor. Recorre la
; lista con null?, car y cdr.
; Ejemplo: (mostrar-elementos (list #f #t) " ") escribe  False True
(define mostrar-elementos

  ; Recibe la lista (con por lo menos un elemento) y el separador.
  (lambda (lista separador)

    (let ((primero (mostrar-valor (car lista))))

      (if (null? (cdr lista))

          ; Si era el ultimo, no se escribe nada mas.
          #t

          ; Si quedan mas, se escribe el separador y se siguen escribiendo.
          (let ((espacio (display separador)))
            (mostrar-elementos (cdr lista) separador))

          )

      )

    )

  )


; Muestra todos los valores de la lista en la misma linea, en orden, salta de
; linea al final y devuelve el ultimo. Recorre la lista con null?, car y cdr,
; como las funciones recursivas sobre listas vistas en clase.
; Ejemplo: (imprimir-valores (list "Cuenta : " 3)) escribe  Cuenta : 3  y da 3.
(define imprimir-valores

  ; Recibe la lista de valores ya evaluados (por lo menos uno).
  ; Ejemplo: valores = ("Cuenta : " 3).
  (lambda (valores)

    ; let evalua primero lo que va entre sus parentesis y despues su cuerpo,
    ; asi que sirve para hacer las cosas en orden: primero se muestra el
    ; primer valor y despues se sigue.
    ; Ejemplo: con ("Cuenta : " 3) primero escribe Cuenta :
    (let ((mostrado (mostrar-valor (car valores))))

      ; Si era el ultimo valor, se salta de linea y se devuelve ese valor.
      ; Ejemplo: con (3) se escribe el salto y se devuelve 3.
      (if (null? (cdr valores))

          ; (display "\n") salta de linea, como en los ejemplos de clase.
          ; Ejemplo: dos print seguidos salen en dos lineas distintas.
          (let ((salto (display "\n")))

            (car valores)

            )

          ; Si quedan mas, se siguen mostrando en la misma linea.
          ; Ejemplo: despues de "Cuenta : " sigue con (3).
          (imprimir-valores (cdr valores))

          )

      )

    )

  )



;; ============================================================================
;;  PROCEDIMIENTOS: CLOSURES
;; ============================================================================

; Tipo de dato procval: es el valor que queda guardado cuando se crea un lambda.
; Ejemplo: proc doble = lambda (int x) { return (x * 2); }  guarda una closure en doble.
(define-datatype procval procval?

  ; Unica variante: la closure, una caja con cuatro casillas.
  ; Ejemplo: (closure (list (tipo-entero)) '(x) <cuerpo> amb) es el procedimiento doble ya creado.
  (closure

   ; Casilla 1: los tipos declarados de los parametros, en el mismo orden.
   ; Se guardan para que, al invocar, cada parametro quede en el ambiente con su tipo.
   ; Ejemplo: en lambda (int x, float y) {...} los tipos son (list (tipo-entero) (tipo-flotante)).
   (tipos (list-of tipo?))

   ; Casilla 2: los nombres de los parametros, en una lista de simbolos.
   ; Ejemplo: en lambda (int x, int y) {...} los parametros son '(x y).
   (parametros (list-of symbol?))

   ; Casilla 3: el cuerpo del lambda, guardado como arbol y SIN evaluar todavia.
   ; Es un cuerpo-proc: un return o un if con un return en cada rama.
   ; Ejemplo: en { return x + y; } el cuerpo es (cuerpo-return <x + y> ...).
   (cuerpo cuerpo-proc?)

   ; Casilla 4: el ambiente que existia cuando se creo el lambda.
   ; Ejemplo: si el lambda se crea en GLOBALS, aqui queda guardada la memoria de GLOBALS.
   (amb ambiente?)))




;; ============================================================================
;;  TIPOS COMPUESTOS: COMO SE GUARDAN LAS LISTAS, VECTORES Y DICCIONARIOS
;; ============================================================================
;; Cada tipo compuesto se guarda con la estructura de Racket que mejor le
;; queda:
;;   * list<T>: la lista misma de Racket, porque las listas del enunciado son
;;     inmutables y las de Racket tambien.
;;     Ejemplo: (1, 2, 3) se guarda como la lista (1 2 3).
;;   * vector<T>: un VECTOR DE RACKET con los elementos, guardado a su vez en
;;     una casilla. El vector de Racket es la estructura que corresponde,
;;     porque el enunciado pide que los vectores sean mutables y que las
;;     posiciones se puedan leer y cambiar por su indice: con vector-ref y
;;     vector-set! eso es una sola operacion sobre la posicion, sin recorrer
;;     ni volver a armar nada, y el cambio lo ven todas las variables que
;;     esten apuntando a ese mismo vector.
;;     La casilla sigue haciendo falta porque un vector de Racket tiene tamano
;;     fijo: append-vector, insert-val-vector y delete-val-vector cambian el
;;     tamano, asi que arman un vector nuevo y lo dejan en la casilla. La
;;     casilla es un vector de Racket de dos posiciones, como las referencias
;;     de la clase 16: en la 0 va el vector de los elementos y en la 1 el tipo T.
;;     Ejemplo: [10, 20, 30] se guarda como (un-vector #(#(10 20 30) #f)).
;;   * dict<T,U>: una lista de pares (clave valor), cada par como una lista de
;;     dos elementos, tambien en una casilla que se puede cambiar, porque los
;;     valores del diccionario son mutables.
;;     Ejemplo: {"Juan": 25, "Ana": 30} se guarda como
;;     (un-diccionario #((("Juan" 25) ("Ana" 30)))).
;; Los vectores y los diccionarios tienen su propio define-datatype para que se
;; puedan distinguir de las listas: (vector? x), (dict? x) y (list? x) deben
;; responder distinto.

; Tipo de dato vector-lf: un vector de LogicFusion (se llama vector-lf para no
; confundirlo con los vectores de Racket, que son los que guardan por dentro
; los elementos y la casilla).
; Ejemplo: (un-vector (vector (vector 10 20 30) #f)).
(define-datatype vector-lf vector-lf?

  ; Unica variante: una casilla con los elementos y el tipo T.
  (un-vector

   ; La casilla: un vector de Racket de dos posiciones. En la posicion 0 esta
   ; el VECTOR DE RACKET con los elementos y en la posicion 1 el tipo T de
   ; esos elementos (el de la declaracion vector<T>), o #f si todavia no se
   ; sabe. El tipo se guarda porque el enunciado pide que "Todas las
   ; operaciones deben garantizar que los elementos almacenados respeten el
   ; tipo declarado en vector<T>". vector? es la funcion de Racket que dice si
   ; algo es un vector de Racket.
   ; Ejemplo: #(#(10 20 30) #(struct:tipo-entero)).
   (casilla vector?)))


; Tipo de dato diccionario: un diccionario de LogicFusion.
; Ejemplo: (un-diccionario (list->vector (list '(("Juan" 25) ("Ana" 30))))).
(define-datatype diccionario diccionario?

  ; Unica variante: una casilla con la lista de pares (clave valor).
  (un-diccionario

   ; La casilla: un vector de Racket de tres posiciones. En la posicion 0 esta
   ; la lista de pares (clave valor), en la 1 el tipo T de las claves y en la
   ; 2 el tipo U de los valores (los de la declaracion dict<T,U>), o #f si
   ; todavia no se saben. Los tipos se guardan porque "Cualquier adicion o
   ; modificacion al diccionario debe coincidir con la definicion inicial de
   ; su tipo de datos".
   ; Ejemplo: #((("Juan" 25) ("Ana" 30)) #(struct:tipo-cadena) #(struct:tipo-entero)).
   (casilla vector?)))


; Crea un vector de LogicFusion a partir de un vector de Racket ya armado,
; todavia sin tipo (#f): el tipo se guarda cuando el vector se guarda en una
; variable vector<T>.
; vector es la funcion de Racket que arma un vector con los valores dados:
; (vector 'a 'b) da #(a b). Aqui arma la casilla de dos posiciones.
; Ejemplo: (crear-vector-de-racket #(10 20 30)) da (un-vector #(#(10 20 30) #f)).
(define crear-vector-de-racket

  ; Recibe el vector de Racket con los elementos.
  (lambda (elementos)

    (un-vector (vector elementos #f))

    )

  )


; Crea un vector de LogicFusion a partir de la LISTA de sus elementos. Es la
; puerta de entrada que usan el literal [1, 2, 3] y valor-inicial, que traen
; los elementos en una lista.
; list->vector es la funcion de Racket que pasa una lista a un vector de
; Racket (la misma de extender-ambiente).
; Ejemplo: (crear-vector '(10 20 30)) da (un-vector #(#(10 20 30) #f)).
(define crear-vector

  ; Recibe la lista de elementos.
  (lambda (elementos)

    (crear-vector-de-racket (list->vector elementos))

    )

  )


; Cambia el vector de Racket que guarda los elementos. Solo hace falta para
; las operaciones que cambian el TAMANO (append, insert y delete), porque un
; vector de Racket tiene tamano fijo y toca poner uno nuevo en la casilla.
; Para cambiar un elemento sin cambiar el tamano NO se usa esta funcion, sino
; cambiar-elemento-vector!, que escribe directamente en la posicion.
; vector-set! es la funcion de Racket que cambia lo que hay en una posicion de
; un vector de Racket (la misma de setref!).
; Ejemplo: con v = [10, 20], (cambiar-elementos-vector! v #(10 20 30)) deja v = [10, 20, 30].
(define cambiar-elementos-vector!

  ; Recibe el vector de LogicFusion y el vector de Racket nuevo.
  (lambda (v elementos)

    (cases vector-lf v

      (un-vector (casilla) (vector-set! casilla 0 elementos))

      )

    )

  )


; Devuelve el tipo T guardado en un vector, o #f si todavia no tiene.
; Ejemplo: con vector<int> v = [1, 2];  da (tipo-entero).
(define tipo-de-vector

  (lambda (v)

    (cases vector-lf v

      (un-vector (casilla) (vector-ref casilla 1))

      )

    )

  )


; Guarda el tipo T en un vector que todavia no tiene tipo; si ya tiene, lo deja
; como estaba (el vector se declaro primero con ese tipo).
; Ejemplo: en vector<int> v = [1, 2];  queda guardado (tipo-entero).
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


; Devuelve el VECTOR DE RACKET con los elementos de un vector de LogicFusion.
; vector-ref es la funcion de Racket que saca lo que hay en una posicion de un
; vector de Racket (la misma de deref): aqui saca el vector de la posicion 0.
; Ejemplo: (elementos-vector (crear-vector '(10 20 30))) da #(10 20 30).
(define elementos-vector

  ; Recibe el vector de LogicFusion.
  (lambda (v)

    (cases vector-lf v

      (un-vector (casilla) (vector-ref casilla 0))

      )

    )

  )


; Cuantos elementos tiene un vector de LogicFusion.
; vector-length es la funcion de Racket que dice el tamano de un vector de
; Racket. Antes habia que recorrer toda la lista para contarlos; ahora el
; tamano se sabe de una.
; Ejemplo: (tamano-vector (crear-vector '(10 20 30))) da 3.
(define tamano-vector

  ; Recibe el vector de LogicFusion.
  (lambda (v)

    (vector-length (elementos-vector v))

    )

  )


; Saca el elemento que esta en la posicion pos de un vector de LogicFusion.
; Las posiciones empiezan en cero.
; Ejemplo: (elemento-vector v 1) con v = [10, 20, 30] da 20.
(define elemento-vector

  ; Recibe el vector de LogicFusion y la posicion.
  (lambda (v pos)

    (vector-ref (elementos-vector v) pos)

    )

  )


; Cambia el elemento que esta en la posicion pos de un vector de LogicFusion.
; Esta es la ganancia de usar el vector de Racket: escribe directamente en la
; casilla, sin volver a armar nada. Como escribe sobre el mismo vector, el
; cambio lo ven todas las variables que esten apuntando a el.
; Ejemplo: con v = [10, 20, 30], (cambiar-elemento-vector! v 1 50) deja v = [10, 50, 30].
(define cambiar-elemento-vector!

  ; Recibe el vector de LogicFusion, la posicion y el valor nuevo.
  (lambda (v pos valor)

    (vector-set! (elementos-vector v) pos valor)

    )

  )


; Pasa los elementos de un vector de LogicFusion a una lista de Racket, para
; las partes que trabajan con listas: mostrarlo en pantalla y revisar que
; todos los elementos sean del tipo T.
; vector->list es la funcion de Racket que pasa un vector a una lista.
; Ejemplo: (lista-de-vector (crear-vector '(10 20))) da (10 20).
(define lista-de-vector

  ; Recibe el vector de LogicFusion.
  (lambda (v)

    (vector->list (elementos-vector v))

    )

  )


; Copia "cuantos" elementos de un vector de Racket a otro: empieza a leer en
; la posicion "desde" del origen y a escribir en la posicion "hasta" del
; destino. Recursion con cuantos, igual que las funciones sobre listas.
; Sirve para las tres operaciones que cambian el tamano del vector.
; Ejemplo: copiar 2 elementos de #(10 20 30) desde 1 a un destino en 0
;   deja el destino con 20 y 30 en sus dos primeras posiciones.
(define copiar-posiciones!

  ; Recibe el vector origen, por donde empieza a leer, el destino, por donde
  ; empieza a escribir, y cuantos elementos copiar.
  (lambda (origen desde destino hasta cuantos)

    (if (= cuantos 0)

        ; Si ya no quedan elementos por copiar, termina.
        #t

        ; Copia uno y sigue con el siguiente de cada lado.
        (let ((copia (vector-set! destino hasta (vector-ref origen desde))))
          (copiar-posiciones! origen (+ desde 1) destino (+ hasta 1) (- cuantos 1))))

    )

  )


; Un vector de Racket NUEVO, con un elemento mas al final. Hay que crear uno
; nuevo porque los vectores de Racket tienen tamano fijo.
; make-vector crea el vector nuevo ya lleno con el valor, asi que la ultima
; posicion queda lista y solo hay que copiar encima las anteriores.
; Ejemplo: (vector-con-final #(10 20) 30) da #(10 20 30).
(define vector-con-final

  ; Recibe el vector de Racket y el valor que va al final.
  (lambda (vec valor)

    (let ((n (vector-length vec)))

      (let ((nuevo (make-vector (+ n 1) valor)))

        (let ((copia (copiar-posiciones! vec 0 nuevo 0 n)))

          nuevo)))

    )

  )


; Un vector de Racket NUEVO con valor en la posicion pos: los que estaban
; desde pos quedan una posicion a la derecha.
; La posicion pos ya queda con el valor porque make-vector llena todo con el,
; asi que solo se copian los de la izquierda y los de la derecha.
; Ejemplo: (vector-con-insertado #(10 20 30) 1 -5) da #(10 -5 20 30).
(define vector-con-insertado

  ; Recibe el vector de Racket, la posicion y el valor.
  (lambda (vec pos valor)

    (let ((n (vector-length vec)))

      (let ((nuevo (make-vector (+ n 1) valor)))

        ; Los de la izquierda de pos quedan donde estaban.
        (let ((izquierda (copiar-posiciones! vec 0 nuevo 0 pos)))

          ; Los de pos en adelante se corren una posicion a la derecha.
          (let ((derecha (copiar-posiciones! vec pos nuevo (+ pos 1) (- n pos))))

            nuevo))))

    )

  )


; Un vector de Racket NUEVO sin el elemento de la posicion pos: los de la
; derecha quedan una posicion a la izquierda.
; Ejemplo: (vector-sin-posicion #(10 20 30 40) 1) da #(10 30 40).
(define vector-sin-posicion

  ; Recibe el vector de Racket y la posicion que se quita.
  (lambda (vec pos)

    (let ((n (vector-length vec)))

      ; El vector nuevo tiene un elemento menos; se llena con 0 y enseguida se
      ; copia todo encima.
      (let ((nuevo (make-vector (- n 1) 0)))

        ; Los de la izquierda de pos quedan donde estaban.
        (let ((izquierda (copiar-posiciones! vec 0 nuevo 0 pos)))

          ; Los de la derecha de pos se corren una posicion a la izquierda.
          (let ((derecha (copiar-posiciones! vec (+ pos 1) nuevo pos (- n pos 1))))

            nuevo))))

    )

  )


; Cambia por el valor inicial de T cada posicion que make-vector dejo sin
; valor. Escribe directamente sobre el vector, sin armar uno nuevo. Recursion
; con la posicion.
; Ejemplo: en vector<int> v = make-vector(3);  deja #(0 0 0).
(define llenar-sin-inicializar!

  ; Recibe el vector de Racket, la posicion por la que va y el valor inicial.
  (lambda (vec pos valor)

    (if (= pos (vector-length vec))

        ; Si ya recorrio todas las posiciones, termina.
        #t

        ; Si esta posicion quedo sin valor, le pone el valor inicial; si ya
        ; tenia valor, la deja como estaba. Luego sigue con la siguiente.
        (let ((cambio (if (eqv? (vector-ref vec pos) 'sin-inicializar)
                          (vector-set! vec pos valor)
                          #t)))
          (llenar-sin-inicializar! vec (+ pos 1) valor)))

    )

  )


; Crea un diccionario de LogicFusion a partir de la lista de sus pares,
; todavia sin tipos (#f): se guardan cuando el diccionario se guarda en una
; variable dict<T,U>.
; Ejemplo: (crear-diccionario '(("Juan" 25))) da (un-diccionario #((("Juan" 25)) #f #f)).
(define crear-diccionario

  ; Recibe la lista de pares (clave valor).
  (lambda (pares)

    (un-diccionario (list->vector (list pares #f #f)))

    )

  )


; Cambia la lista de pares de un diccionario: asi se hace que sea mutable.
; vector-set! es la funcion de Racket que cambia lo que hay en una posicion de
; un vector de Racket (la misma de setref!).
; Ejemplo: (cambiar-pares-diccionario! d '(("Juan" 26))) deja d = {"Juan": 26}.
(define cambiar-pares-diccionario!

  (lambda (d pares)

    (cases diccionario d

      (un-diccionario (casilla) (vector-set! casilla 0 pares))

      )

    )

  )


; Devuelve el tipo de las claves (posicion 1) o de los valores (posicion 2)
; guardado en un diccionario, o #f si todavia no tiene.
; Ejemplo: con dict<string, int> d,  (tipo-de-diccionario d 2) da (tipo-entero).
(define tipo-de-diccionario

  (lambda (d posicion)

    (cases diccionario d

      (un-diccionario (casilla) (vector-ref casilla posicion))

      )

    )

  )


; Guarda los tipos T y U en un diccionario que todavia no tiene tipos; si ya
; tiene, lo deja como estaba (se declaro primero con esos tipos).
; Ejemplo: en dict<string, int> d = {"Juan": 25};  quedan string e int.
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


; Devuelve la lista de pares (clave valor) de un diccionario de LogicFusion.
; Ejemplo: (pares-diccionario (crear-diccionario '(("Juan" 25)))) da (("Juan" 25)).
(define pares-diccionario

  ; Recibe el diccionario.
  (lambda (d)

    (cases diccionario d

      (un-diccionario (casilla) (vector-ref casilla 0))

      )

    )

  )




;; ============================================================================
;;  INSTANCIAS SAT: ESTRUCTURA DE DATOS
;; ============================================================================
;; El enunciado pide que "Las instancias SAT deberan representarse mediante
;; una estructura de datos propia dentro del interpretador. No deberan
;; tratarse simplemente como cadenas de caracteres". Por eso, igual que
;; procval para los procedimientos, las instancias SAT tienen su propio
;; define-datatype: es el valor expresado que queda cuando se evalua un FNC.

; Tipo de dato instancia-sat: el numero de variables y las clausulas, cada
; clausula como una lista de literales (enteros: positivo es la variable y
; negativo su negacion).
; Ejemplo: FNC 2 ((1 or 2) and (-1) and (-2))  queda como
;   (una-instancia-sat 2 '((1 2) (-1) (-2))).
(define-datatype instancia-sat instancia-sat?

  ; Unica variante: una caja con dos casillas.
  ; Ejemplo: (una-instancia-sat 2 '((1 2) (-1) (-2))).
  (una-instancia-sat

   ; Casilla 1: cuantas variables booleanas tiene la instancia.
   ; Ejemplo: 2, que son x = 1 y y = 2.
   (num-variables number?)

   ; Casilla 2: las clausulas, una lista por clausula con sus literales.
   ; Ejemplo: '((1 2) (-1) (-2)) es (x or y) and (no x) and (no y).
   (clausulas (list-of (list-of number?)))))


; Convierte una clausula del arbol de sintaxis abstracta (lo que arma
; scan&parse) en la lista de sus literales, como numeros.
; Ejemplo: (clausula->literales (una-clausula (literal-positivo 1)
;            (list (literal-negativo 2) (literal-positivo 3)))) da (1 -2 3).
(define clausula->literales

  ; Recibe la clausula del arbol.
  ; Ejemplo: c = la clausula que viene de (1 or -2 or 3).
  (lambda (c)

    ; cases abre la clausula para sacar su primer literal y los demas.
    (cases clausula c

      ; cons pone el primer literal adelante de los demas y map vuelve cada
      ; uno un numero con literal->numero.
      ; Ejemplo: 1 y (-2 3) dan (1 -2 3).
      (una-clausula (primer-literal resto-literales)
                    (map literal->numero (cons primer-literal resto-literales)))

      )

    )

  )


; Convierte un literal del arbol en el numero que lo representa: positivo
; para la variable y negativo para su negacion, que es como los guarda la
; instancia SAT.
; Ejemplo: (literal->numero (literal-positivo 3)) da 3 y
;          (literal->numero (literal-negativo 2)) da -2.
(define literal->numero

  ; Recibe el literal del arbol.
  ; Ejemplo: l = (literal-negativo 2), que viene de -2.
  (lambda (l)

    ; cases mira cual de los dos literales llego.
    (cases literal l

      ; Un literal positivo es el mismo numero.
      ; Ejemplo: 3 da 3.
      (literal-positivo (numero) numero)

      ; Un literal negativo se guarda con el signo cambiado.
      ; Ejemplo: -2 llega como (literal-negativo 2) y da -2.
      (literal-negativo (numero) (- numero))

      )

    )

  )


;; ---------------------- INSTANCIAS SAT: VALIDACIONES ---------------------

; Revisa las condiciones que pide el enunciado y, si todo esta bien, devuelve
; la misma instancia:
;   * "El numero de variables de la instancia debe ser un entero positivo."
;   * "Los indices de las variables deben estar entre 1 y n, donde n es el
;     numero de variables declarado en la instancia."
; Las otras condiciones (cada clausula tiene uno o mas literales, and entre
; clausulas y or entre literales) ya las revisa la gramatica.
; Ejemplo: FNC 2 ((1 or -2)) pasa; FNC 0 ((1)) y FNC 2 ((1 or 3)) dan error.
(define validar-instancia-sat

  ; Recibe la instancia ya armada.
  ; Ejemplo: (una-instancia-sat 2 '((1 -2))).
  (lambda (instancia)

    ; cases abre la instancia para sacar sus dos casillas.
    (cases instancia-sat instancia

      (una-instancia-sat (num-variables clausulas)

                         ; El numero de variables debe ser un entero exacto mayor que 0.
                         ; Ejemplo: 4 pasa; 0, -1 y 2.5 no pasan.
                         (if (and (integer? num-variables) (exact? num-variables) (> num-variables 0))

                             ; Si esta bien, se revisan los literales de todas las clausulas.
                             ; Ejemplo: con n = 2, los literales deben ser 1, 2, -1 o -2.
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


; Revisa que todos los literales de todas las clausulas esten en el rango.
; Recorre la lista de clausulas con null?, car y cdr.
; Ejemplo: (validar-clausulas-sat '((1 -2) (2)) 2) da #t.
(define validar-clausulas-sat

  ; Recibe la lista de clausulas y el numero de variables n.
  ; Ejemplo: clausulas = ((1 -2) (2)), n = 2.
  (lambda (clausulas n)

    (if (null? clausulas)

        ; Si ya no quedan clausulas, todas estaban bien.
        #t

        ; Si no, se revisa la primera y despues las demas.
        ; Ejemplo: primero (1 -2) y despues ((2)).
        (let ((primera (validar-literales-sat (car clausulas) n)))

          (validar-clausulas-sat (cdr clausulas) n)

          )

        )

    )

  )


; Revisa que cada literal de una clausula sea un entero con indice entre 1 y n
; (sin el signo, porque el signo solo dice si es la variable o su negacion).
; Ejemplo: con n = 2, (1 -2) pasa y (1 3) da error porque 3 es mayor que 2.
(define validar-literales-sat

  ; Recibe la lista de literales de una clausula y el numero de variables n.
  ; Ejemplo: literales = (1 -2), n = 2.
  (lambda (literales n)

    (cond

      ; Si ya no quedan literales, todos estaban bien.
      [(null? literales) #t]

      ; Si el primero es un entero y su indice esta entre 1 y n, seguimos.
      ; Ejemplo: -2 tiene indice 2, que esta entre 1 y 2.
      [(and (integer? (car literales))
            (exact? (car literales))
            (>= (valor-absoluto (car literales)) 1)
            (<= (valor-absoluto (car literales)) n))
       (validar-literales-sat (cdr literales) n)]

      ; Si no, el literal esta fuera de rango: error.
      ; Ejemplo: 3 con n = 2, o 0, que no es ninguna variable.
      [else (eopl:error 'evaluar-expresion
                        "El literal ~s esta fuera de rango: los indices de las variables deben estar entre 1 y ~s"
                        (car literales) n)]

      )

    )

  )


; El valor absoluto de un numero: el indice de la variable de un literal.
; Ejemplo: (valor-absoluto -2) da 2 y (valor-absoluto 3) da 3.
(define valor-absoluto

  (lambda (x)

    ; Si es negativo se le cambia el signo restandolo de 0.
    (if (< x 0) (- 0 x) x)

    )

  )


;; ----------------------- INSTANCIAS SAT: solve -----------------------------

; Resuelve una instancia SAT por busqueda exhaustiva, como pide el enunciado:
; "un mecanismo de busqueda exhaustiva que explore las posibles asignaciones
; de valores booleanos ... podra detener la busqueda tan pronto encuentre una
; asignacion satisfactoria". Devuelve una lista:
;   (satisfactible (<valor de x1> <valor de x2> ...))  si encuentra asignacion
;   (insatisfactible ())                               si ninguna sirve
; No usa asignaciones ni setref!, asi que "no debera modificar las variables, listas,
; vectores o diccionarios definidos en el programa".
; Ejemplo: FNC 2 ((1 or 2) and (-1)) da (satisfactible (#f #t)).
(define resolver-sat

  ; Recibe la instancia ya validada.
  ; Ejemplo: (una-instancia-sat 2 '((1 2) (-1))).
  (lambda (instancia)

    (cases instancia-sat instancia

      (una-instancia-sat (num-variables clausulas)

                         ; buscar-asignacion prueba las asignaciones; da la primera
                         ; que satisface todas las clausulas o #f si ninguna sirve.
                         (let ((asignacion (buscar-asignacion clausulas '() num-variables)))

                           (if (eqv? asignacion #f)

                               ; Ninguna asignacion sirvio.
                               ; Ejemplo: FNC 2 ((1 or 2) and (-1) and (-2)).
                               (list 'insatisfactible '())

                               ; Se encontro una: va con la palabra satisfactible.
                               ; Ejemplo: (satisfactible (#f #t #t #t)).
                               (list 'satisfactible asignacion)

                               )

                           )

                         )

      )

    )

  )


; Prueba las 2^n asignaciones con recursion: le va dando valor a las
; variables 1, 2, ..., n en orden, primero True y despues False. Cuando ya
; tiene el valor de las n variables, revisa si la formula se cumple. Si se
; cumple devuelve esa asignacion y la busqueda se detiene; si no, devuelve #f
; y se prueba la siguiente.
; Ejemplo: con n = 1 prueba (#t) y despues (#f).
(define buscar-asignacion

  ; Recibe las clausulas, la asignacion que va armando (los valores de las
  ; primeras variables) y cuantas variables le faltan por asignar.
  ; Ejemplo: clausulas = ((1 2) (-1)), asignacion = (), faltan = 2.
  (lambda (clausulas asignacion faltan)

    (if (= faltan 0)

        ; Ya estan todas las variables: se revisa si la formula es verdadera.
        ; Ejemplo: con (#f #t), (1 or 2) y (-1) son verdaderas: sirve.
        (if (formula-verdadera? clausulas asignacion)
            asignacion
            #f)

        ; Si faltan variables, se prueba la siguiente con True; append la pone
        ; al final de la asignacion, en la posicion de su variable.
        ; Ejemplo: de (#f) se prueba (#f #t).
        (let ((con-verdadero (buscar-asignacion clausulas
                                                (append asignacion (list #t))
                                                (- faltan 1))))

          ; Si con True se encontro una asignacion, esa es la respuesta;
          ; si no, se prueba la misma variable con False.
          ; Ejemplo: si (#f #t ...) no sirve se prueba (#f #f ...).
          (if (eqv? con-verdadero #f)
              (buscar-asignacion clausulas (append asignacion (list #f)) (- faltan 1))
              con-verdadero)

          )

        )

    )

  )


; La instancia es verdadera si TODAS sus clausulas son verdaderas.
; Ejemplo: con (#f #t), ((1 2) (-1)) es verdadera.
(define formula-verdadera?

  ; Recibe las clausulas y la asignacion completa.
  (lambda (clausulas asignacion)

    (cond

      ; Si ya no quedan clausulas, todas fueron verdaderas.
      [(null? clausulas) #t]

      ; Si la primera es verdadera, se revisan las demas.
      [(clausula-verdadera? (car clausulas) asignacion)
       (formula-verdadera? (cdr clausulas) asignacion)]

      ; Si una clausula es falsa, la formula es falsa.
      [else #f]

      )

    )

  )


; Una clausula es verdadera si AL MENOS UNO de sus literales es verdadero.
; Ejemplo: con (#f #t), (1 2) es verdadera porque la variable 2 es True.
(define clausula-verdadera?

  ; Recibe la lista de literales y la asignacion completa.
  (lambda (literales asignacion)

    (cond

      ; Si ya no quedan literales, ninguno fue verdadero.
      [(null? literales) #f]

      ; Si el primero es verdadero, la clausula es verdadera.
      [(literal-verdadero? (car literales) asignacion) #t]

      ; Si no, se revisan los demas.
      [else (clausula-verdadera? (cdr literales) asignacion)]

      )

    )

  )


; Valor de un literal con una asignacion: un literal positivo vale lo mismo
; que su variable y uno negativo vale lo contrario. La variable k esta en la
; posicion k - 1 de la asignacion, y list-ref la saca.
; Ejemplo: con (#f #t), el literal 2 da #t y el literal -1 da #t.
(define literal-verdadero?

  ; Recibe el literal y la asignacion completa.
  (lambda (literal asignacion)

    ; El valor de la variable del literal.
    ; Ejemplo: el literal -1 es la variable 1, que esta en la posicion 0.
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

; Convierte una expresion (un nodo del arbol) en un valor, buscando las
; variables en el ambiente. Es el corazon del interpretador.
; Una expresion llega con los tres niveles de la gramatica (OPERACIONES Y
; PRECEDENCIA): relacionales, sumas y productos. evaluar-expresion,
; evaluar-suma y evaluar-producto se encargan cada una de su nivel, y los
; operandos de abajo del todo (numeros, variables, if, LOCALS...) los evalua
; evaluar-factor.
; Ejemplo: (evaluar-expresion <el arbol de 2 + 3 * 4> (vacio)) da 14.
(define evaluar-expresion

  ; Recibe la expresion a evaluar y el ambiente donde buscar las variables.
  ; Ejemplo: exp = a + b y amb = el ambiente con a = 10 y b = 4.
  (lambda (exp amb)

    ; La unica variante de expresion es exp-operacion.
    (cases expresion exp

      ; Llegan la primera suma, la lista de los operadores relacionales, la
      ; lista de las sumas que van despues de cada uno y el resto, que dice
      ; si hay una asignacion.
      ; Ejemplo: count <= max_num llega con primera-suma = count,
      ;   prims = (<=), sumas = (max_num) y resto = (sin-asignacion).
      (exp-operacion (primera-suma prims sumas resto)

                     ; cases mira si despues venia un "->".
                     (cases resto-asignacion resto

                       ; Sin asignacion: se evalua la primera suma y se
                       ; hacen las comparaciones de izquierda a derecha.
                       ; Ejemplo: count <= max_num con count = 1 y max_num = 5 da #t.
                       (sin-asignacion ()

                                       (evaluar-operaciones (evaluar-suma primera-suma amb)
                                                            prims
                                                            sumas
                                                            evaluar-suma
                                                            aplicar-primitiva-relacional
                                                            amb)

                                       )

                       ; Con asignacion: lo de la izquierda del -> (o del =)
                       ; debe ser el nombre de una variable;
                       ; variable-de-asignacion lo saca (o da error) y
                       ; evaluar-asignacion hace el cambio. Las dos formas
                       ; hacen lo mismo, asi que el operador no se mira.
                       ; Ejemplo: a -> 9  y  a = 9  cambian a por 9 y dan 1.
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


; Evalua el nivel de las sumas y restas.
; Ejemplo: (evaluar-suma <el arbol de 10 - 4 - 3> (vacio)) da 3.
(define evaluar-suma

  ; Recibe la suma del arbol y el ambiente.
  ; Ejemplo: s = n - 1 con n = 5 en amb.
  (lambda (s amb)

    ; La unica variante de suma es una-suma.
    (cases suma s

      ; Llegan el primer producto, los operadores (+ o -) y los productos que
      ; van despues de cada uno.
      ; Ejemplo: n - 1 llega con primer-producto = n, prims = (-) y productos = (1).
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


; Evalua el nivel de las multiplicaciones y divisiones.
; Ejemplo: (evaluar-producto <el arbol de 10 * 3 / 2> (vacio)) da 15.
(define evaluar-producto

  ; Recibe el producto del arbol y el ambiente.
  ; Ejemplo: p = base * height / 2 con base = 10 y height = 3 en amb.
  (lambda (p amb)

    ; La unica variante de producto es un-producto.
    (cases producto p

      ; Llegan el primer factor, los operadores (* o /) y los factores que van
      ; despues de cada uno.
      ; Ejemplo: base * height / 2 llega con primer-factor = base,
      ;   prims = (* /) y factores = (height 2).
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


; Hace las operaciones de un mismo nivel de izquierda a derecha. Lleva en
; acumulado lo que va dando la operacion y recorre las dos listas paralelas
; (operadores y operandos) con null?, car y cdr, como las funciones
; recursivas sobre listas de clase. Los tres niveles la usan: cada uno le
; pasa la funcion que evalua sus operandos y la que aplica sus operadores,
; porque en Racket los procedimientos son valores y se pueden pasar como
; argumento, igual que las closures del lenguaje.
; Ejemplo: 10 - 4 - 3 empieza con acumulado = 10, prims = (- -) y
;   operandos = (4 3): primero 10 - 4 da 6 y despues 6 - 3 da 3.
(define evaluar-operaciones

  ; Recibe el valor acumulado, los operadores, los operandos sin evaluar, la
  ; funcion que evalua un operando, la que aplica un operador y el ambiente.
  ; Ejemplo: acumulado = 10, prims = (- -), operandos = (4 3),
  ;   evaluar-operando = evaluar-producto y aplicar = aplicar-primitiva-aditiva.
  (lambda (acumulado prims operandos evaluar-operando aplicar amb)

    ; Si ya no quedan operadores, el acumulado es el resultado.
    ; Ejemplo: count sin operadores da el valor de count.
    (if (null? prims)

        acumulado

        ; Si no, se aplica el primer operador al acumulado y al primer
        ; operando, y se sigue con los demas; cdr quita los que ya se usaron.
        ; Ejemplo: con acumulado = 10, (- -) y (4 3) se sigue con 6, (-) y (3).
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

; Dice si una operacion es un solo factor: sin operadores relacionales, ni
; + o -, ni * o /. Si lo es devuelve ese factor y si no devuelve #f. Con el
; factor, variable-sola mira si es el nombre de una variable (para la
; asignacion) y tipo-declarado-lista mira si es una variable o un make-list
; o un append (para saber con que tipo se declaro una lista).
; Ejemplo: en a da el factor a; en make-list(1, l) da ese factor;
;   en a + 1 da #f.
(define factor-solo

  ; Recibe la primera suma y los operadores relacionales de la expresion.
  ; Ejemplo: en a -> 9, primera-suma = a y prims = ().
  (lambda (primera-suma prims)

    ; Si hay un operador relacional, no es un solo factor: #f.
    ; Ejemplo: a < b.
    (if (null? prims)

        ; cases abre la suma para mirar sus operadores.
        (cases suma primera-suma

          (una-suma (primer-producto prims-aditivas productos)

                    ; Si hay un + o un -, tampoco es un solo factor.
                    ; Ejemplo: a + 1.
                    (if (null? prims-aditivas)

                        ; cases abre el producto para mirar sus operadores.
                        (cases producto primer-producto

                          (un-producto (primer-factor prims-multiplicativas factores)

                                       ; Si hay un * o un /, tampoco.
                                       ; Ejemplo: a * 2.
                                       (if (null? prims-multiplicativas)

                                           ; Lo que queda es el factor.
                                           ; Ejemplo: a.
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


; Dice si una operacion es solo el nombre de una variable: un solo factor
; (factor-solo) que sea un identificador sin listas de argumentos. Si lo es
; devuelve el nombre y si no devuelve #f.
; Ejemplo: en a da a; en a + 1, en f(2) y en 5 da #f.
(define variable-sola

  ; Recibe la primera suma y los operadores relacionales de la expresion.
  ; Ejemplo: en a -> 9, primera-suma = a y prims = ().
  (lambda (primera-suma prims)

    ; let guarda el factor, o #f si hay operadores.
    ; Ejemplo: a da el factor a.
    (let ((un-factor (factor-solo primera-suma prims)))

      (if (eqv? un-factor #f)

          #f

          ; cases mira que clase de factor es.
          (cases factor un-factor

            ; Ejemplo: a da a; f(2) da #f.
            (exp-variable (identificador lista-argumentos)

                          (if (null? lista-argumentos)
                              identificador
                              #f)

                          )

            ; Cualquier otro factor no es una variable.
            ; Ejemplo: 5 da #f.
            (else #f)

            )

          )

      )

    )

  )


; Saca el nombre de la variable que esta a la izquierda del ->. Como la
; asignacion se lee despues de una operacion completa (para que la gramatica
; siga siendo LL(1)), aqui se revisa con variable-sola que esa operacion sea
; solo un identificador. Si no lo es, da error.
; Ejemplo: en a -> 9 da a; en a + 1 -> 9 y en f(2) -> 9 da el error.
(define variable-de-asignacion

  ; Recibe la primera suma y los operadores relacionales de la expresion.
  ; Ejemplo: en a -> 9, primera-suma = a y prims = ().
  (lambda (primera-suma prims)

    ; let guarda lo que da variable-sola para no buscarlo dos veces.
    ; Ejemplo: en a -> 9 da a.
    (let ((nombre (variable-sola primera-suma prims)))

      (if (eqv? nombre #f)

          (eopl:error 'evaluar-asignacion
                      "A la izquierda de -> o de = solo puede ir el nombre de una variable")

          nombre

          )

      )

    )

  )


; Dice si una expresion completa es un solo factor, sin asignacion. Si lo es
; devuelve el factor y si no devuelve #f. Abre la expresion con cases y le
; pasa la primera suma a factor-solo.
; Ejemplo: en l da el factor l; en make-list(1, l) da ese factor;
;   en l -> (1, 2) y en l + 1 da #f.
(define factor-de-expresion

  ; Recibe la expresion sin evaluar.
  ; Ejemplo: exp = el arbol de l.
  (lambda (exp)

    (cases expresion exp

      (exp-operacion (primera-suma prims sumas resto)

                     ; Si tiene -> (o =) es una asignacion y no un solo factor.
                     ; Ejemplo: l -> (1, 2) da #f.
                     (cases resto-asignacion resto

                       (sin-asignacion () (factor-solo primera-suma prims))

                       (con-asignacion (operador exp-derecha) #f)

                       )

                     )

      )

    )

  )


; Busca el tipo de los elementos con el que se declaro una lista, para
; make-list y append. Una lista de Racket no guarda su tipo, pero la variable
; si lo tiene en el ambiente, con apply-env-tipo (la misma que usa la
; asignacion ->). Se mira que es el argumento:
;   * El nombre de una variable declarada list<T>: da T. Asi una list<void>
;     deja agregar cualquier cosa, como dice el enunciado de void: "no se
;     les debe hacer validacion de tipo alguna".
;   * El nombre de una variable declarada void: da void, por lo mismo.
;   * Un make-list(elem, lst): la lista nueva es del tipo de lst, asi que se
;     busca el tipo de lst. Un append(lst1, lst2): se busca el de lst1 y,
;     si no se sabe, el de lst2. Asi se puede escribir
;     make-list("a", make-list(1, l)) con una list<void> l.
;   * Cualquier otra cosa (una lista escrita (1, 2), el llamado a un
;     procedimiento, ...): da #f, y entonces el tipo se averigua mirando los
;     elementos con tipo-de-elementos.
; Ejemplo: con list<void> l = (1, 2);  (tipo-declarado-lista <l> amb) da (tipo-void),
;   (tipo-declarado-lista <make-list(1, l)> amb) tambien da (tipo-void)
;   y (tipo-declarado-lista <(1, 2)> amb) da #f.
(define tipo-declarado-lista

  ; Recibe la expresion del argumento, sin evaluar, y el ambiente.
  ; Ejemplo: exp = el arbol de l.
  (lambda (exp amb)

    ; let guarda el factor, o #f si la expresion tiene operadores.
    ; Ejemplo: l da el factor l.
    (let ((un-factor (factor-de-expresion exp)))

      (if (eqv? un-factor #f)

          #f

          ; cases mira que clase de factor es.
          (cases factor un-factor

            ; Una variable sin argumentos: se busca su tipo declarado.
            ; Ejemplo: l da list<void> y se devuelve void.
            (exp-variable (identificador lista-argumentos)

                          (if (null? lista-argumentos)

                              ; cases mira con que tipo se declaro la variable.
                              (cases tipo (apply-env-tipo amb identificador)

                                ; Ejemplo: list<void> da (tipo-void).
                                (tipo-lista (tipo-elementos) tipo-elementos)

                                ; Ejemplo: void x = (1, 2);  da (tipo-void).
                                (tipo-void () (tipo-void))

                                ; Otro tipo: no es una lista, se mira el valor.
                                (else #f)

                                )

                              ; Un llamado f(x): se mira el valor que da.
                              #f

                              )

                          )

            ; Un make-list o un append: el tipo sale de sus listas.
            ; Ejemplo: make-list(1, l) da el tipo de l.
            (exp-primitiva-dos-argumentos (prim exp-1 exp-2)

                                          (cases primitiva-dos-argumentos prim

                                            ; Ejemplo: make-list(1, l) da el tipo de l.
                                            (primitiva-make-list () (tipo-declarado-lista exp-2 amb))

                                            ; Ejemplo: append(l, (3, 4)) da el tipo de l.
                                            (primitiva-append ()
                                                              (let ((tipo1 (tipo-declarado-lista exp-1 amb)))
                                                                (if (eqv? tipo1 #f)
                                                                    (tipo-declarado-lista exp-2 amb)
                                                                    tipo1)))

                                            ; Las demas no devuelven una lista con tipo conocido.
                                            (else #f)

                                            )

                                          )

            ; Cualquier otro factor: se mira el valor.
            ; Ejemplo: (1, 2) da #f.
            (else #f)

            )

          )

      )

    )

  )


; Asignacion: <variable> -> <expresion>, como el set-exp de la clase 16.
; Se evalua la expresion de la derecha y con setref! se cambia el valor
; guardado en la referencia de la variable, que da apply-env-ref. Como se
; cambia la casilla y no se crea una variable nueva, el cambio lo ve todo
; el que use esa variable (por ejemplo, un procedimiento que la recuerda).
; La asignacion solo causa un efecto, asi que devuelve 1, como en clase
; ("cualquier valor simbolico").
; Antes de cambiar el valor se hacen las dos revisiones del enunciado:
;   * "El intento de modificar una variable inmutable (const), debera
;     generar un error": se pregunta con apply-env-constante?.
;   * "se debera validar que el tipo de la variable registrada en los
;     ambientes coincida con el tipo del nuevo valor asignado": se busca
;     el tipo con apply-env-tipo y se revisa con validar-tipo, la misma
;     funcion de las declaraciones (void acepta cualquier valor).
; Ejemplo: a -> 9  con int a = 5 deja a = 9 y da 1;
;   a -> True  da error porque a es int;
;   pi -> 3  da error si pi es const.
(define evaluar-asignacion

  ; Recibe el nombre de la variable, la expresion de la derecha (sin
  ; evaluar) y el ambiente.
  ; Ejemplo: identificador = a y exp-derecha = 9.
  (lambda (identificador exp-derecha amb)

    ; Si la variable es const, no se puede modificar: error.
    ; Ejemplo: const float pi = 3.1415;  y  pi -> 3  da el error.
    (if (apply-env-constante? amb identificador)

        (eopl:error 'evaluar-expresion
                    "La variable ~s es const y no se puede modificar" identificador)

        ; Si no es const, let evalua primero lo que va entre sus
        ; parentesis: validar-tipo revisa el valor nuevo contra el
        ; tipo registrado y setref! lo guarda; despues el cuerpo
        ; devuelve 1.
        ; Ejemplo: con int a, el valor 9 pasa y se guarda; True da error.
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

; Evalua un factor: los operandos de abajo del todo, como numeros,
; variables, invocaciones, parentesis, if, lambda, LOCALS o FNC.
; Ejemplo: (evaluar-factor (exp-numero 5) (vacio)) da 5.
(define evaluar-factor

  ; Recibe el factor a evaluar y el ambiente donde buscar las variables.
  ; Ejemplo: exp = doble(21) y amb = el ambiente donde esta doble.
  (lambda (exp amb)

    ; cases mira cual de las variantes de factor llego.
    ; Ejemplo: 42 llega como (exp-numero 42).
    (cases factor exp

      ;; -------------------------------- VALORES --------------------------------

      ; Un numero se evalua a si mismo.
      ; Ejemplo: (exp-numero 42) da 42.
      (exp-numero (numero) numero)

      ; Menos unario: se evalua el factor y se le cambia el signo. Solo se
      ; puede con numeros.
      ; Ejemplo: -5 da -5, -x con x = 2.5 da -2.5 y -True da error.
      (exp-negativo (exp-operando)

                    ; let guarda el valor del factor ya evaluado.
                    (let ((valor (evaluar-factor exp-operando amb)))

                      ; Si es un numero, - de Racket con un solo argumento le
                      ; cambia el signo; si no, error.
                      ; Ejemplo: (- 5) da -5.
                      (if (number? valor)
                          (- valor)
                          (eopl:error 'evaluar-expresion
                                      "El menos unario solo se aplica a numeros y recibio ~s" valor))

                      )

                    )

      ; Una cadena llega con comillas desde el escaner; substring se las quita.
      ; Ejemplo: "\"hola\"" va de la posicion 1 a la 5 y queda "hola".
      (exp-cadena (texto) (substring texto 1 (- (string-length texto) 1)))

      ; La palabra True se guarda como el booleano verdadero de Racket.
      ; Ejemplo: True da #t.
      (exp-verdadero () #t)

      ; La palabra False se guarda como el booleano falso de Racket.
      ; Ejemplo: False da #f.
      (exp-falso () #f)

      ;; ------------------------------- VARIABLES -------------------------------
      ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

      ; Un identificador con sus listas de argumentos (cero o mas).
      ; El identificador se busca en el ambiente con apply-env. Si no trae
      ; argumentos es una variable y ese es su valor; si trae, evaluar-invocaciones
      ; invoca el procedimiento con cada lista de argumentos.
      ; Ejemplo: a con a = 10 llega con lista-argumentos = () y da 10.
      ;          doble(21) llega con lista-argumentos = ((21)) y da 42.
      (exp-variable (identificador lista-argumentos)

                    (evaluar-invocaciones (apply-env amb identificador)
                                          lista-argumentos
                                          amb)

                    )

      ;; ------------------------------- ASIGNACION ------------------------------

      ; La asignacion  a -> 9  llega en exp-operacion (arriba, en
      ; evaluar-expresion) y la hace evaluar-asignacion.

      ;; ------------------------ PARENTESIS Y LISTAS ----------------------------

      ; "(" <expresion> <resto>: llega la primera expresion y el resto, que
      ; dice si es una agrupacion o una lista.
      ; Ejemplo: (a + b) llega como exp-primera = a + b y resto = (resto-agrupacion);
      ;   (1, 2, 3) llega como exp-primera = 1 y resto = (resto-lista 2 (3)).
      (exp-parentesis (exp-primera resto)

                      ; cases mira cual de los dos restos llego.
                      (cases resto-parentesis resto

                        ; Agrupacion: el valor es el de la expresion de adentro.
                        ; Los parentesis solo sirvieron para que el parser la
                        ; leyera completa antes de seguir.
                        ; Ejemplo: (2 + 3) * 4: (2 + 3) da 5 y el producto da 20.
                        (resto-agrupacion ()

                                          (evaluar-expresion exp-primera amb)

                                          )

                        ; Lista: se evalua cada elemento, en orden, y queda una
                        ; lista de Racket, que es como se guardan las listas de
                        ; LogicFusion. cons junta los dos primeros elementos con
                        ; los demas y map evalua cada uno, igual que los
                        ; argumentos de una invocacion.
                        ; Ejemplo: (1, 2 + 3, x) con x = 7 da (1 5 7).
                        (resto-lista (exp-segunda resto-exps)

                                     (map (lambda (elemento) (evaluar-expresion elemento amb))
                                          (cons exp-primera (cons exp-segunda resto-exps)))

                                     )

                        )

                      )


      ;; --------------------------- PRIMITIVAS UNARIAS --------------------------

      ; Primitiva unaria: se evalua el operando y luego se hace la operacion.
      ; Ejemplo: longitud(nombre) con nombre = "Ana" da 3.
      (exp-primitiva-unaria (prim exp-operando)

                            ; Se evalua el operando y se le aplica la primitiva.
                            ; Ejemplo: nombre da "Ana" y longitud de "Ana" da 3.
                            (aplicar-primitiva-unaria prim (evaluar-expresion exp-operando amb))

                            )

      ;; -------------------------------- LISTAS ---------------------------------

      ; empty: la lista vacia de Racket.
      ; Ejemplo: list<int> nums = empty;  deja nums = ().
      (exp-vacia () '())

      ; Primitiva de dos argumentos: se evaluan los dos, en orden, y luego se
      ; hace la operacion. Tambien se busca con tipo-declarado-lista el tipo
      ; con que se declaro cada argumento, si es una variable de tipo lista,
      ; para que make-list y append revisen con ese tipo.
      ; Ejemplo: append(a, b) con a = (1 2) y b = (3) da (1 2 3).
      (exp-primitiva-dos-argumentos (prim exp-1 exp-2)

                                    ; let guarda los dos valores ya evaluados.
                                    (let ((valor1 (evaluar-expresion exp-1 amb))
                                          (valor2 (evaluar-expresion exp-2 amb)))

                                      (aplicar-primitiva-dos-argumentos prim valor1 valor2
                                                                        (tipo-declarado-lista exp-1 amb)
                                                                        (tipo-declarado-lista exp-2 amb))

                                      )

                                    )

      ;; ------------------------------- VECTORES --------------------------------

      ; [<exp>, <exp>, ...]: se evalua cada elemento, en orden, con map, y se
      ; guardan en un vector nuevo (su tipo se guarda al declararlo).
      ; Ejemplo: [10, (10 * 2), 30] da el vector [10, 20, 30].
      (exp-vector (elementos)

                  (crear-vector (map (lambda (elemento) (evaluar-expresion elemento amb))
                                     elementos))

                  )

      ; Primitiva de tres argumentos: se evaluan los tres, en orden, y luego se
      ; hace la operacion.
      ; Ejemplo: set-vector(v, 1, 50).
      (exp-primitiva-tres-argumentos (prim exp-1 exp-2 exp-3)

                                     (let ((valor1 (evaluar-expresion exp-1 amb))
                                           (valor2 (evaluar-expresion exp-2 amb))
                                           (valor3 (evaluar-expresion exp-3 amb)))

                                       (aplicar-primitiva-tres-argumentos prim valor1 valor2 valor3)

                                       )

                                     )

      ;; ----------------------------- DICCIONARIOS ------------------------------

      ; {<clave>: <valor>, ...}: llegan la lista de claves y la de valores; se
      ; evaluan en orden con map y armar-pares junta cada clave con su valor,
      ; revisando que las claves sean unicas.
      ; Ejemplo: {"Juan": 25, "Ana": 30} da el diccionario con (("Juan" 25) ("Ana" 30)).
      (exp-diccionario (claves valores)

                       (crear-diccionario
                        (armar-pares (map (lambda (clave) (evaluar-expresion clave amb)) claves)
                                     (map (lambda (valor) (evaluar-expresion valor amb)) valores)
                                     '()))

                       )

      ; create-dict(): un diccionario vacio.
      ; Ejemplo: dict<string, int> d = create-dict();  deja d = {}.
      (exp-create-dict () (crear-diccionario '()))

      ;; ----------------------------- CONDICIONALES -----------------------------

      ; Condicional: se evalua la condicion y se escoge una sola rama. Cada
      ; rama es un bloque de expresiones y la evalua evaluar-rama.
      ; Ejemplo: if (a > b) { a } else { b } con a = 10 y b = 4 da 10.
      (exp-condicional (condicion rama-verdadera rama-falsa)

                       ; valor-verdadero? decide si la condicion cuenta como verdadera.
                       ; Ejemplo: (10 > 4) da #t, que es verdadero.
                       (if (valor-verdadero? (evaluar-expresion condicion amb))

                           ; Si es verdadera, se evalua solo la rama del if.
                           ; Ejemplo: se evalua a y da 10.
                           (evaluar-rama rama-verdadera amb)

                           ; Si es falsa, se evalua solo la rama del else.
                           ; Ejemplo: en if (False) { 1 } else { 2 } da 2.
                           (evaluar-rama rama-falsa amb)

                           )

                       )

      ;; ----------------------------- PROCEDIMIENTOS ----------------------------

      ; Lambda: no se ejecuta nada, solo se arma la closure con el ambiente actual.
      ; Ejemplo: lambda (int x) { return (x * 2); } da (closure (list (tipo-entero)) '(x) <cuerpo> amb).
      ; El cuerpo es un cuerpo-proc (un return o un if con un return en cada
      ; rama) y se guarda sin evaluar; lo evalua evaluar-cuerpo al invocar.
      (exp-procedimiento (tipos parametros cuerpo)

                         ; La closure lleva los tipos, los parametros, el cuerpo y amb.
                         ; Ejemplo: tipos = ((tipo-entero)), parametros = (x).
                         (closure tipos parametros cuerpo amb)

                         )

      ;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

      ; La invocacion  doble(21)  llega como exp-variable (arriba en VARIABLES)
      ; y la resuelve evaluar-invocaciones.

      ;; -------------------------------- LOCALS ---------------------------------

      ; LOCALS { <declaraciones> } { <exp>; <exp>; ... }
      ; Llegan las declaraciones (variables, constantes y proc en cualquier
      ; orden, como en GLOBALS) y el cuerpo partido en la primera expresion y
      ; las demas.
      ; Ejemplo: LOCALS { int x = 2; } { print(x); x * 3; }  llega con
      ;   declaraciones = (int x = 2;), primera-exp = print(x), resto-exps = (x * 3).
      (exp-locals (declaraciones primera-exp resto-exps)

                  ; El enunciado dice que LOCALS "debe contener por lo menos una
                  ; declaracion local": si no hay variables ni procedimientos, es un error.
                  ; Ejemplo: LOCALS { } { 5; }  da este error.
                  (if (null? declaraciones)

                      (eopl:error 'evaluar-expresion
                                  "LOCALS debe tener por lo menos una declaracion local")

                      ; Se evalua el cuerpo, en orden, en el ambiente local.
                      ; Ejemplo: print(x) y despues (x * 3), que da 6.
                      (evaluar-secuencia

                       ; cons junta la primera expresion con las demas en una sola lista.
                       ; Ejemplo: (print(x) (x * 3)).
                       (cons primera-exp resto-exps)

                       ;; >>>>>>>>>>>>>>>> INICIO: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<

                       ; El ambiente local se arma igual que el de GLOBALS: un solo
                       ; ambiente con todas las declaraciones, como un letrec, sobre el
                       ; ambiente actual. Asi los proc de LOCALS tambien son recursivos
                       ; por defecto, una variable local puede llamar un proc local y
                       ; todos ven las variables de afuera (alcance estatico).
                       ; Ejemplo: LOCALS { proc fact = lambda (int n) {...} int r = fact(5); } { r; }
                       ;   puede llamar a fact dentro de fact, y r queda con 120.
                       (ambiente-de-declaraciones declaraciones amb)

                       ;; >>>>>>>>>>>>>>>> FIN: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<<<<

                       )

                      )

                  )

      ;; -------------------------------- BLOCK ----------------------------------

      ; BLOCK { <exp>; <exp>; ... }, como el begin-exp de la clase 16: se
      ; evaluan las expresiones en orden y se devuelve el valor de la ultima.
      ; Llega la primera expresion y la lista con las demas, igual que en el
      ; cuerpo de LOCALS, asi que se usa la misma evaluar-secuencia. No crea un
      ; ambiente nuevo: todo se evalua en el ambiente donde esta escrito el BLOCK.
      ; Ejemplo: BLOCK { print("Funcion square"); (x * x); }  con x = 10
      ;   escribe Funcion square y da 100.
      (exp-block (primera-exp resto-exps)

                 ; cons junta la primera expresion con las demas en una sola
                 ; lista, y evaluar-secuencia las evalua en orden en el mismo amb.
                 ; Ejemplo: (print("Funcion square") (x * x)).
                 (evaluar-secuencia (cons primera-exp resto-exps) amb)

                 )

      ;; --------------------------------- PRINT ---------------------------------

      ; print(<exp>, <exp>, ...): se evaluan todos los argumentos en orden y
      ; imprimir-valores los muestra en una misma linea y devuelve el ultimo.
      ; Ejemplo: print("Cuenta : ", count)  con count = 3 escribe  Cuenta : 3  y da 3.
      (exp-print (primera-exp resto-exps)

                 ; cons junta el primer argumento con los demas y map evalua cada
                 ; uno, igual que los argumentos de una invocacion.
                 ; Ejemplo: ("Cuenta : " count) da ("Cuenta : " 3).
                 (imprimir-valores
                  (map (lambda (argumento) (evaluar-expresion argumento amb))
                       (cons primera-exp resto-exps)))

                 )

      ; El while y el for ya no estan aqui: son instrucciones y los evalua
      ; evaluar-instruccion (abajo, antes de evaluar-while).

      ;; -------------------------------- SWITCH ---------------------------------

      ; switch <exp> { case <valor>: <rama> ... default: <rama> }:
      ; llegan la expresion a comparar, la lista de valores de los case, la
      ; lista de sus ramas y la rama del default. La expresion se evalua
      ; una sola vez y evaluar-switch busca el primer case que coincida.
      ; Ejemplo: switch color { case "rojo": { "Detente" } default: { "?" } }
      ;   con color = "rojo" da "Detente".
      (exp-switch (exp valores-case cuerpos-case cuerpo-default)

                  ; Se evalua la expresion y se recorren los case con su valor.
                  ; Ejemplo: color da "rojo".
                  (evaluar-switch (evaluar-expresion exp amb)
                                  valores-case cuerpos-case cuerpo-default amb)

                  )

      ;; ---------------------------- INSTANCIAS SAT -----------------------------

      ; FNC <numero> ( <clausula> and ... ): una instancia SAT es un valor
      ; expresado, asi que evaluarla da la estructura de datos propia
      ; instancia-sat, con el numero de variables y la lista de clausulas.
      ; Ejemplo: FNC 2 ((1 or 2) and (-1))  llega como
      ;   num-variables = 2, primera-clausula = la clausula (1 or 2) y
      ;   resto-clausulas = la lista con la clausula (-1)
      ; y da (una-instancia-sat 2 '((1 2) (-1))).
      (exp-fnc (num-variables primera-clausula resto-clausulas)

               ; cons junta la primera clausula con las demas y map convierte
               ; cada una en su lista de literales. validar-instancia-sat revisa
               ; las condiciones del enunciado (n positivo y literales entre 1
               ; y n) y devuelve la misma instancia si todo esta bien.
               ; Ejemplo: las clausulas (1 or 2) y (-1) dan ((1 2) (-1)).
               (validar-instancia-sat
                (una-instancia-sat num-variables
                                   (map clausula->literales
                                        (cons primera-clausula resto-clausulas))))

               )

      )

    )

  )


;; ----------------------------- INSTRUCCIONES -----------------------------

; Evalua una instruccion del cuerpo de BLOCK, LOCALS, while o for. Hay un caso
; por cada variante de <instruccion>, con cases, igual que evaluar-expresion.
; El fin-ciclo (el ";" opcional despues de la }) no cambia nada al evaluar,
; asi que se recibe y no se usa.
; Ejemplo: la instruccion  count -> count + 1;  deja count una unidad mas
;   grande y da 1; la instruccion  while (count <= 3) { count -> count + 1; }
;   hace el ciclo y da 1.
(define evaluar-instruccion

  ; Recibe la instruccion (un arbol de <instruccion>) y el ambiente.
  ; Ejemplo: ins = el arbol de  x * 3;  y amb con x = 2.
  (lambda (ins amb)

    ; cases revisa que variante de instruccion es.
    (cases instruccion ins

      ;; -------------------------------- WHILE ----------------------------------

      ; while (<condicion>) { <ins> <ins> ... }: llega la condicion, la primera
      ; instruccion del cuerpo, la lista con las demas y el fin-ciclo.
      ; evaluar-while hace el ciclo en el mismo ambiente, asi que el cuerpo
      ; puede cambiar con -> las variables de la condicion.
      ; Ejemplo: while (count <= 3) { count -> count + 1; }  con count = 1
      ;   repite el cuerpo 3 veces y deja count = 4.
      (instruccion-while (condicion primera-ins resto-ins fin)

                         ; cons junta el cuerpo en una sola lista, como en BLOCK.
                         ; Ejemplo: (print("Cuenta : ", count); count -> count + 1;).
                         (evaluar-while condicion (cons primera-ins resto-ins) amb)

                         )

      ;; --------------------------------- FOR -----------------------------------

      ; for (<inicializacion>; <condicion>; <actualizacion>) { <ins> ... }:
      ; llegan los tres componentes, la primera instruccion del cuerpo, la
      ; lista con las demas y el fin-ciclo. Todo se evalua en el mismo
      ; ambiente donde esta el for.
      ; Ejemplo: for (i -> 1; i <= 3; i -> i + 1) { print(i); }
      ;   escribe 1, 2 y 3 y deja i = 4.
      (instruccion-for (inicializacion condicion actualizacion primera-ins resto-ins fin)

                       ; Paso 1 del enunciado: "Se ejecuta la inicializacion una sola
                       ; vez, antes de comenzar el ciclo". let la evalua primero y
                       ; despues su cuerpo hace el ciclo con evaluar-for.
                       ; Ejemplo: i -> 1 deja i = 1.
                       (let ((inicio (evaluar-expresion inicializacion amb)))

                         ; cons junta el cuerpo en una sola lista, como en BLOCK y while.
                         ; Ejemplo: (result -> result * i;).
                         (evaluar-for condicion actualizacion (cons primera-ins resto-ins) amb)

                         )

                       )

      ;; ------------------------- EXPRESION CON PUNTO Y COMA --------------------

      ; <expresion> ; : se evalua la expresion, como antes.
      ; Ejemplo: x * 3;  con x = 2 da 6.
      (instruccion-expresion (exp)

                             (evaluar-expresion exp amb)

                             )

      )

    )

  )


;; -------------------------------- WHILE ----------------------------------

; Hace el ciclo while con recursion, en el orden que explica el enunciado:
; "La condicion se evalua antes de cada iteracion. Si el resultado de la
; condicion es diferente de cero (i.e., True), se ejecuta el bloque; si es
; igual a cero (i.e., False), el ciclo termina". Para saber si la condicion es
; verdadera usa valor-verdadero?, la misma regla del if (False y 0 son falsos).
; Despues de cada vuelta se llama a si misma, como el loop del begin-exp y del
; iota de la clase 16. La llamada recursiva es lo ultimo que hace, asi que un
; ciclo largo no llena la memoria.
; El while solo causa efectos (cambia variables, muestra en pantalla), asi que
; al terminar devuelve 1, como la asignacion ("cualquier valor simbolico").
; Ejemplo: con count = 1, (evaluar-while (count <= 3) (count -> count + 1) amb)
;   hace 3 vueltas, deja count = 4 y da 1.
(define evaluar-while

  ; Recibe la condicion (sin evaluar), el cuerpo como lista de instrucciones y
  ; el ambiente.
  ; Ejemplo: condicion = (count <= 3), cuerpo = (count -> count + 1).
  (lambda (condicion cuerpo amb)

    ; Se evalua la condicion antes de cada vuelta.
    ; Ejemplo: con count = 1, (count <= 3) da #t.
    (if (valor-verdadero? (evaluar-expresion condicion amb))

        ; Si es verdadera, let ejecuta primero el cuerpo en orden con
        ; evaluar-secuencia y despues se vuelve a empezar.
        ; Ejemplo: count -> count + 1 deja count = 2 y se vuelve a preguntar.
        (let ((vuelta (evaluar-secuencia cuerpo amb)))

          (evaluar-while condicion cuerpo amb)

          )

        ; Si es falsa, el ciclo termina y devuelve 1. Si es falsa desde el
        ; principio, el cuerpo no se ejecuta ni una vez.
        ; Ejemplo: con count = 4, (count <= 3) da #f y el while da 1.
        1

        )

    )

  )


;; --------------------------------- FOR -----------------------------------

; Hace el ciclo for con recursion, igual que evaluar-while pero con la
; actualizacion despues del cuerpo, en el orden que da el enunciado (la
; inicializacion, el paso 1, ya la hizo instruccion-for):
;   2. Se evalua la condicion. Si es verdadera se ejecuta el cuerpo; si es
;      falsa, el ciclo termina.
;   3. Se ejecuta la actualizacion de la variable de control.
;   4. Se vuelve al paso de evaluacion de la condicion.
; Para la condicion usa valor-verdadero?, la misma regla del if y del while.
; Como el while, solo causa efectos y al terminar devuelve 1.
; Ejemplo: con i = 1, (evaluar-for (i <= 3) (i -> i + 1) cuerpo amb)
;   ejecuta el cuerpo con i = 1, 2 y 3, deja i = 4 y da 1.
(define evaluar-for

  ; Recibe la condicion y la actualizacion (sin evaluar), el cuerpo como
  ; lista de instrucciones y el ambiente.
  ; Ejemplo: condicion = (i <= 3), actualizacion = i -> i + 1.
  (lambda (condicion actualizacion cuerpo amb)

    ; Paso 2: se evalua la condicion antes de cada vuelta.
    ; Ejemplo: con i = 1, (i <= 3) da #t.
    (if (valor-verdadero? (evaluar-expresion condicion amb))

        ; Si es verdadera, let ejecuta primero el cuerpo en orden con
        ; evaluar-secuencia.
        ; Ejemplo: result -> result * i.
        (let ((vuelta (evaluar-secuencia cuerpo amb)))

          ; Paso 3: despues del cuerpo se ejecuta la actualizacion.
          ; Ejemplo: i -> i + 1 deja i = 2.
          (let ((paso (evaluar-expresion actualizacion amb)))

            ; Paso 4: se vuelve a evaluar la condicion.
            ; Ejemplo: se pregunta otra vez (i <= 3) con i = 2.
            (evaluar-for condicion actualizacion cuerpo amb)

            )

          )

        ; Si es falsa, el ciclo termina y devuelve 1. "Si la condicion es
        ; falsa desde la primera evaluacion, el cuerpo del ciclo no se ejecuta".
        ; Ejemplo: con i = 4, (i <= 3) da #f y el for da 1.
        1

        )

    )

  )


;; -------------------------------- SWITCH ---------------------------------

; Evalua una rama del if o del switch. El adendo 8 del enunciado dice que
; "Cada rama contiene un bloque de expresiones": se evaluan en orden y la
; rama devuelve el valor de la ultima, como el begin de clase.
; Ejemplo: { print("rama si"); "Mayor de edad" } escribe "rama si" y da
;   "Mayor de edad".
(define evaluar-rama

  ; Recibe la rama (se llama una-rama-dada para no tapar el nombre del
  ; tipo rama que usa cases) y el ambiente donde se evalua.
  ; Ejemplo: rama = { 1; 2 }.
  (lambda (una-rama-dada amb)

    (cases rama una-rama-dada

      ; Se evalua la primera expresion y con su valor se sigue el resto.
      ; Ejemplo: en { 1; 2 } se evalua 1 y luego se mira "; 2".
      (una-rama (exp resto)
                (evaluar-resto-rama (evaluar-expresion exp amb) resto amb))

      )

    )

  )


; Sigue evaluando lo que queda de una rama. Recibe el valor de la ultima
; expresion evaluada: si ya no hay mas expresiones, ese es el resultado.
; Ejemplo: con valor = 1 y resto = "; 2" evalua 2 y da 2.
(define evaluar-resto-rama

  ; Recibe el valor de la expresion anterior, el resto de la rama y el ambiente.
  ; Ejemplo: valor = 1, resto = "; 2".
  (lambda (valor resto amb)

    (cases resto-rama resto

      ; No hay punto y coma: la rama termino y da el ultimo valor.
      ; Ejemplo: en { 7 } da 7.
      (rama-terminada () valor)

      ; Hay punto y coma: puede venir otra expresion o el cierre de la rama.
      ; Ejemplo: en { 7; } despues del ; viene }.
      (rama-con-punto-y-coma (despues)

                             (cases despues-de-punto-y-coma despues

                               ; El ; era el ultimo: la rama da el ultimo valor.
                               ; Ejemplo: en { 7; } da 7.
                               (rama-sin-mas () valor)

                               ; Viene otra expresion: se evalua y se sigue.
                               ; Ejemplo: en { 1; 2 } se evalua 2 y da 2.
                               (rama-otra-expresion (exp resto2)
                                                    (evaluar-resto-rama (evaluar-expresion exp amb) resto2 amb))

                               )

                             )

      )

    )

  )


; Busca el case que corresponde, como dice el enunciado: "La expresion
; evaluada se compara con los valores de cada clausula case. Se ejecuta
; unicamente el bloque correspondiente a la primera coincidencia; si no existe
; ninguna, se ejecuta el bloque default". Recorre las dos listas paralelas
; (valores y ramas) con null?, car y cdr, como las funciones recursivas
; sobre listas de clase. Para comparar usa la misma primitiva == del lenguaje,
; asi que 2 y 2.0 coinciden y las cadenas se comparan por su contenido.
; Ejemplo: con valor = "verde", valores = ("rojo" "verde") y cuerpos =
;   ("Detente" "Sigue"), el primer case no coincide, el segundo si y da "Sigue".
(define evaluar-switch

  ; Recibe el valor ya evaluado, la lista de valores de los case (sin
  ; evaluar), la lista de sus ramas, la rama del default y el ambiente.
  ; Ejemplo: valor = "verde", valores = ("rojo" "verde").
  (lambda (valor valores cuerpos cuerpo-default amb)

    ; Revisamos los casos uno por uno.
    (cond

      ; Si ya no quedan case, ninguno coincidio: se ejecuta el default.
      ; Ejemplo: con "azul" y ningun case "azul" da "Color desconocido".
      [(null? valores) (evaluar-rama cuerpo-default amb)]

      ; Si el primer case coincide, se ejecuta SOLO su rama.
      ; Ejemplo: "verde" == "verde" da #t y se evalua "Sigue".
      [(aplicar-primitiva-relacional (primitiva-igual) valor (evaluar-expresion (car valores) amb))
       (evaluar-rama (car cuerpos) amb)]

      ; Si no, se sigue buscando en los demas case.
      ; Ejemplo: "verde" con "rojo" no coincide y se pasa a ("verde").
      [else (evaluar-switch valor (cdr valores) (cdr cuerpos) cuerpo-default amb)]

      )

    )

  )


;; ---------------------- INVOCACION DE PROCEDIMIENTOS ---------------------

; Invoca un valor con cada una de las listas de argumentos que vienen despues
; del identificador, de izquierda a derecha. Hace lo mismo que el app-exp de
; clase: evalua los operandos, revisa que el operador sea un procedimiento
; (procval?) y llama a aplicar-procedimiento (el apply-procedure de clase).
; Recorre las listas con null?, car y cdr, como las funciones recursivas sobre
; listas del curso.
; Ejemplo: (evaluar-invocaciones 10 '() amb) da 10, porque a no tiene argumentos.
;          (evaluar-invocaciones <closure de sumador> '((10) (5)) amb) da 15.
(define evaluar-invocaciones

  ; Recibe el valor que se va a invocar, las listas de argumentos que faltan
  ; (todavia sin evaluar) y el ambiente donde se evaluan los argumentos.
  ; Ejemplo: valor = la closure de doble, lista-argumentos = ((21)).
  (lambda (valor lista-argumentos amb)

    ; Si ya no quedan listas de argumentos, el valor es el resultado.
    ; Ejemplo: a sin argumentos da el valor de a; doble(21) ya invocado da 42.
    (if (null? lista-argumentos)

        valor

        ; let guarda los argumentos de la primera lista ya evaluados.
        ; car saca la primera lista de argumentos.
        ; Ejemplo: en ((21)) car da (21).
        (let

            (

             ; map evalua cada argumento y devuelve la lista de valores, como el
             ; eval-rands de clase.
             ; Ejemplo: los operandos (a, b) con a = 10 y b = 4 dan (10 4).
             (args (map (lambda (operando) (evaluar-expresion operando amb))
                        (car lista-argumentos)))

             )

          ; Revisamos que de verdad sea un procedimiento.
          ; Ejemplo: una closure si lo es; el numero 5 no.
          (if (procval? valor)

              ; Si lo es, se aplica a los argumentos y lo que devuelve se invoca
              ; con las listas que quedan; cdr quita la lista que ya se uso.
              ; Ejemplo: sumador(10)(5): sumador con (10) da un procedimiento,
              ;   y ese procedimiento se invoca con la lista que queda, (5).
              (evaluar-invocaciones (aplicar-procedimiento valor args)
                                    (cdr lista-argumentos)
                                    amb)

              ; Si no lo es, lanzamos un error.
              ; Ejemplo: a(2) con a = 5 da este error.
              (eopl:error 'evaluar-invocaciones
                          "No se puede invocar porque no es un procedimiento: ~s" valor)

              )

          )

        )

    )

  )


; Revisa que cada argumento coincida con el tipo de su parametro, antes de
; ejecutar el cuerpo del procedimiento. Al invocar, cada parametro es una
; variable nueva cuyo valor inicial es el argumento, y el enunciado pide que
; "al momento de la creacion de variables se debera verificar que el tipo de
; dato indicado para una variable ... coincida con su valor inicial asignado.
; En caso que no exista coincidencia, se debera lanzar algun mensaje de error".
; Es la misma revision del interpretador de chequeo de tipos de clase
; (Clase19): en type-of-application, si el operador tiene tipo
; (t1 t2 ... tn -> t), "el tipo del i-esimo operando debe ser ti", y eso se
; hace con  (for-each check-equal-type! rand-types arg-types rands).
; Aqui los argumentos ya son valores, asi que en lugar de check-equal-type!
; se usa validar-tipo, la misma que revisa las declaraciones; por eso un
; parametro void acepta cualquier argumento y uno float acepta un entero.
; Devuelve la lista de argumentos ya revisados.
; Ejemplo: (validar-argumentos (list (tipo-entero)) '(21) '(x)) da (21).
;          (validar-argumentos (list (tipo-entero)) '("hola") '(x)) da el error
;          "La variable x es int y no puede guardar "hola"".
(define validar-argumentos

  ; Recibe las tres listas paralelas: los tipos de los parametros, los
  ; argumentos ya evaluados y los nombres de los parametros.
  ; Ejemplo: tipos = ((tipo-entero) (tipo-entero)), args = (3 4), parametros = (x y).
  (lambda (tipos args parametros)

    ; map con tres listas recorre las tres a la vez, como el for-each de
    ; clase con rand-types, arg-types y rands: a validar-tipo le llega el
    ; primer tipo con el primer argumento y el primer parametro, luego los
    ; segundos, y asi. validar-tipo devuelve el mismo valor si el tipo
    ; coincide, asi que map arma la lista de los argumentos revisados.
    ; Ejemplo: tipos = ((tipo-entero) (tipo-cadena)), args = (3 "a") y
    ;   parametros = (x s) dan (3 "a").
    (map validar-tipo tipos args parametros)

    )

  )


; Evalua el cuerpo de un proc, de un lambda o de main. Hay un caso por cada
; variante de cuerpo-proc, con cases, igual que evaluar-instruccion.
; Ejemplo: el cuerpo de factorial  { if (n <= 1) { return 1; } else
;   { return (n * factorial(n - 1)); } }  con n = 3 da 6.
(define evaluar-cuerpo

  ; Recibe el cuerpo (un arbol de cuerpo-proc) y el ambiente donde se evalua.
  ; Ejemplo: cuerpo = el arbol de  return x * x;  y amb con x = 4.
  (lambda (cuerpo amb)

    ; cases revisa que variante de cuerpo-proc es.
    (cases cuerpo-proc cuerpo

      ; return <exp>: el valor del proc es el de la expresion. fin es el ";"
      ; opcional despues del return: no cambia nada al evaluar, asi que no se usa.
      ; Ejemplo: return x * x;  con x = 4 da 16.
      (cuerpo-return (exp fin)

                     (evaluar-expresion exp amb)

                     )

      ; if (<condicion>) { <cuerpo> } else { <cuerpo> }: se evalua la condicion
      ; y se evalua solo el cuerpo de la rama escogida, que dice con su propio
      ; return que devuelve el proc. Se hace igual que exp-condicional, pero las
      ; ramas se evaluan con evaluar-cuerpo porque son cuerpos y no expresiones.
      ; Ejemplo: if (n <= 1) { return 1; } else { return (n * factorial(n - 1)); }
      ;   con n = 1 da 1, y con n = 3 da 3 * factorial(2).
      (cuerpo-if (condicion cuerpo-verdadero cuerpo-falso)

                 ; valor-verdadero? decide si la condicion cuenta como verdadera,
                 ; igual que en exp-condicional.
                 ; Ejemplo: (1 <= 1) da #t, que es verdadero.
                 (if (valor-verdadero? (evaluar-expresion condicion amb))

                     ; Si es verdadera, se evalua solo el cuerpo de la rama del if.
                     ; Ejemplo: return 1; da 1.
                     (evaluar-cuerpo cuerpo-verdadero amb)

                     ; Si es falsa, se evalua solo el cuerpo de la rama del else.
                     ; Ejemplo: return (n * factorial(n - 1)); con n = 3 da 6.
                     (evaluar-cuerpo cuerpo-falso amb)

                     )

                 )

      )

    )

  )


; Ejecuta una closure con los valores de los argumentos.
; Ejemplo: la closure de doble con args = (21) da 42.
(define aplicar-procedimiento

  ; Recibe la closure y la lista de argumentos ya evaluados.
  ; Ejemplo: proc = (closure (list (tipo-entero)) '(x) <cuerpo> amb) y args = (21).
  (lambda (proc args)

    ; cases abre la closure para sacar sus cuatro casillas.
    ; Ejemplo: tipos = ((tipo-entero)), parametros = (x), cuerpo = (x * 2)
    ;   y amb = el ambiente guardado.
    (cases procval proc

      ; La unica variante es la closure.
      ; Ejemplo: (closure (list (tipo-entero)) '(x) <cuerpo> amb).
      (closure (tipos parametros cuerpo amb)

               ; tamano-lista cuenta elementos: debe haber tantos argumentos como parametros.
               ; Ejemplo: (x) tiene 1 parametro y (21) tiene 1 argumento: esta bien.
               (if (= (tamano-lista parametros) (tamano-lista args))

                   ; Se evalua el cuerpo en el ambiente GUARDADO en la closure,
                   ; extendido con cada parametro ligado a su argumento. Cada
                   ; parametro queda con su tipo declarado y no es const (#f),
                   ; asi que se podra modificar dentro del procedimiento.
                   ; Antes de ligarlos, validar-argumentos revisa que cada
                   ; argumento coincida con el tipo de su parametro.
                   ; evaluar-cuerpo resuelve el return o el if del cuerpo.
                   ; Ejemplo: (x * 2) se evalua con x = 21 (int) y da 42;
                   ;   con x = "hola" da error antes de evaluar el cuerpo.
                   (evaluar-cuerpo cuerpo
                                   (extender-ambiente parametros
                                                      tipos
                                                      (map (lambda (parametro) #f) parametros)
                                                      (validar-argumentos tipos args parametros)
                                                      amb))

                   ; Si no coinciden, lanzamos un error, como en el Taller III.
                   ; Ejemplo: doble con (1, 2) da "espera 1 argumentos y recibio 2".
                   (eopl:error 'aplicar-procedimiento
                               "El procedimiento espera ~s argumentos y recibio ~s"
                               (tamano-lista parametros) (tamano-lista args))

                   )

               )

      )

    )

  )


; Cuenta los elementos de una lista recorriendola con null? y cdr, como el
; tamano_lista del Taller III.
; Ejemplo: (tamano-lista '(x y z)) da 3 y (tamano-lista '()) da 0.
(define tamano-lista

  ; Recibe la lista que se quiere contar.
  ; Ejemplo: lst = (x y z).
  (lambda (lst)

    ; Si la lista esta vacia no hay nada que contar.
    ; Ejemplo: '() da 0.
    (if (null? lst)

        0

        ; Si no, contamos el primero y seguimos con el resto.
        ; Ejemplo: (x y z) da 1 + (tamano-lista '(y z)).
        (+ 1 (tamano-lista (cdr lst)))

        )

    )

  )



;; ============================================================================
;;  TIPOS: VALIDACION DE TIPOS
;; ============================================================================

; Revisa que el valor de una variable coincida con el tipo que se declaro.
; Si coincide devuelve el mismo valor; si no, lanza un error.
; Se usa en los dos momentos que pide el enunciado: al declarar la variable
; (evaluar-declaracion) y al modificarla con -> (evaluar-asignacion). Tambien al
; invocar un procedimiento (validar-argumentos), porque cada parametro es una
; variable nueva que se crea con el argumento como valor inicial.
; Ejemplo: int a = 10;  pasa, pero  int a = "hola";  y  a -> True  dan error.
(define validar-tipo

  ; Recibe el tipo declarado, el valor ya evaluado y el nombre de la variable.
  ; Ejemplo: en int a = 10;  tipo-declarado = (tipo-entero), valor = 10, nombre = a.
  (lambda (tipo-declarado valor nombre)

    ; cases mira cual de los nueve tipos se declaro (seis primitivos y tres
    ; compuestos).
    ; Ejemplo: en string nombre = "Ana";  llega (tipo-cadena).
    (cases tipo tipo-declarado

      ;; ---------------------------------- int ---------------------------------

      ; int: el valor debe ser un numero entero exacto, sin parte decimal.
      ; Ejemplo: 10 pasa; 3.5 y "hola" no pasan.
      (tipo-entero ()

                   ; integer? pregunta si es entero y exact? que no sea un decimal como 5.0.
                   ; Ejemplo: (integer? 10) da #t y (exact? 10) da #t.
                   (if (and (integer? valor) (exact? valor))

                       ; Si es entero, devolvemos el valor tal cual.
                       ; Ejemplo: 10.
                       valor

                       ; Si no, lanzamos el error con el nombre de la variable.
                       ; Ejemplo: int a = "hola";  da "La variable a es int y no puede guardar hola".
                       (eopl:error 'validar-tipo "La variable ~s es int y no puede guardar ~s" nombre valor)

                       )

                   )

      ;; --------------------------------- float --------------------------------

      ; float: acepta cualquier numero, con decimales o sin ellos.
      ; Ejemplo: 3.14 pasa y 20 tambien, como en  const float valor2 = 20;  del enunciado.
      (tipo-flotante ()

                     ; number? pregunta si es un numero.
                     ; Ejemplo: (number? 3.14) da #t y (number? #t) da #f.
                     (if (number? valor)

                         ; Si es numero, devolvemos el valor tal cual.
                         ; Ejemplo: 3.14.
                         valor

                         ; Si no, lanzamos el error.
                         ; Ejemplo: float pi = True;  da error.
                         (eopl:error 'validar-tipo "La variable ~s es float y no puede guardar ~s" nombre valor)

                         )

                     )

      ;; -------------------------------- string --------------------------------

      ; string: el valor debe ser una cadena.
      ; Ejemplo: "Robinson" pasa y 10 no.
      (tipo-cadena ()

                   ; string? pregunta si es una cadena.
                   ; Ejemplo: (string? "Robinson") da #t.
                   (if (string? valor)

                       ; Si es cadena, devolvemos el valor tal cual.
                       ; Ejemplo: "Robinson".
                       valor

                       ; Si no, lanzamos el error.
                       ; Ejemplo: string nombre = 10;  da error.
                       (eopl:error 'validar-tipo "La variable ~s es string y no puede guardar ~s" nombre valor)

                       )

                   )

      ;; --------------------------------- bool ---------------------------------

      ; bool: el valor debe ser True o False.
      ; Ejemplo: True pasa; 1 no pasa aunque sirva como verdadero en un if.
      (tipo-booleano ()

                     ; boolean? pregunta si es #t o #f.
                     ; Ejemplo: (boolean? #t) da #t y (boolean? 1) da #f.
                     (if (boolean? valor)

                         ; Si es booleano, devolvemos el valor tal cual.
                         ; Ejemplo: #t.
                         valor

                         ; Si no, lanzamos el error.
                         ; Ejemplo: bool activo = 1;  da error.
                         (eopl:error 'validar-tipo "La variable ~s es bool y no puede guardar ~s" nombre valor)

                         )

                     )

      ;; --------------------------------- void ---------------------------------

      ; void: no se valida nada, acepta cualquier valor, como dice el enunciado.
      ; Ejemplo: void sinTipo = 5;  y  void sinTipo = "hola";  pasan los dos.
      (tipo-void () valor)

      ;; ---------------------------------- sat ---------------------------------

      ; sat: el valor debe ser una instancia SAT, es decir, la estructura que
      ; da un FNC al evaluarse.
      ; Ejemplo: sat x = FNC 2 ((1 or 2));  pasa, pero  sat x = 5;  no pasa.
      (tipo-sat ()

                ; instancia-sat? es el predicado que crea define-datatype.
                ; Ejemplo: (instancia-sat? (una-instancia-sat 2 '((1 2)))) da #t.
                (if (instancia-sat? valor)

                    ; Si es una instancia SAT, devolvemos el valor tal cual.
                    valor

                    ; Si no, lanzamos el error con el nombre de la variable.
                    ; Ejemplo: sat x = 5;  da "La variable x es sat y no puede guardar 5".
                    (eopl:error 'validar-tipo "La variable ~s es sat y no puede guardar ~s" nombre valor)

                    )

                )

      ;; --------------------------------- proc ---------------------------------

      ; proc: el valor debe ser un procedimiento, es decir, la closure que da
      ; un lambda al evaluarse (o que devuelve otro proc).
      ; Ejemplo: proc g = f;  pasa si f es un proc, pero  proc p = 5;  no pasa.
      (tipo-proc ()

                 ; procval? es el predicado que crea define-datatype.
                 ; Ejemplo: (procval? (closure '() '() cuerpo amb)) da #t.
                 (if (procval? valor)

                     ; Si es un procedimiento, devolvemos el valor tal cual.
                     valor

                     ; Si no, lanzamos el error con el nombre de la variable.
                     ; Ejemplo: proc p = 5;  da "La variable p es proc y no puede guardar 5".
                     (eopl:error 'validar-tipo "La variable ~s es proc y no puede guardar ~s" nombre valor)

                     )

                 )

      ;; ---------------------------- tipos compuestos --------------------------

      ; list<T>, vector<T> y dict<T,U>: tipo-coincide? revisa la estructura y
      ; el tipo de cada elemento. Si no coincide, el error dice el tipo completo
      ; con nombre-tipo, por ejemplo list<int>.
      ; Ejemplo: list<int> con (1 2 3) pasa; con (1 "dos") da error.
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

; Valida un valor contra un tipo compuesto: si coincide lo devuelve y si no
; lanza el error con el tipo escrito completo.
; ~a escribe la cadena sin comillas, para que el mensaje diga list<int>.
; En un vector<T>, antes de revisar se llenan las posiciones que dejo
; make-vector sin valor, y despues de revisar se guarda T en el vector, para
; que set-vector, append-vector e insert-val-vector revisen el tipo.
; Ejemplo: (validar-tipo-compuesto (tipo-lista (tipo-entero)) '(1 2) 'nums) da (1 2).
(define validar-tipo-compuesto

  ; Recibe el tipo declarado, el valor y el nombre de la variable.
  (lambda (tipo-declarado valor nombre)

    ; let hace las cosas en orden: primero prepara el vector (si lo es).
    (let ((preparado (preparar-vector tipo-declarado valor)))

      (if (tipo-coincide? tipo-declarado valor)

          ; Si coincide, se guarda el tipo en el vector (si lo es) y se devuelve.
          (let ((guardado (guardar-tipo-si-es-vector tipo-declarado valor)))
            valor)

          (eopl:error 'validar-tipo "La variable ~s es ~a y no puede guardar ~s"
                      nombre (nombre-tipo tipo-declarado) valor)

          )

      )

    )

  )


; Si el tipo es vector<T> y el valor es un vector, cambia cada posicion que
; dejo make-vector sin valor por el valor inicial de T, como pide el enunciado:
; "La inicializacion de sus posiciones debe respetar el tipo de dato declarado".
; Ejemplo: vector<int> v = make-vector(3);  deja v = [0, 0, 0].
(define preparar-vector

  (lambda (t valor)

    (cases tipo t

      (tipo-vector (tipo-elementos)
                   (if (vector-lf? valor)
                       ; Escribe el valor inicial directamente en las
                       ; posiciones que quedaron sin valor, sin armar un
                       ; vector nuevo.
                       (llenar-sin-inicializar! (elementos-vector valor)
                                                0
                                                (valor-inicial tipo-elementos))
                       #t))

      (else #t)

      )

    )

  )


; Si el tipo es vector<T> y el valor es un vector, guarda T en el vector; si
; es dict<T,U> y el valor es un diccionario, guarda T y U en el diccionario.
(define guardar-tipo-si-es-vector

  (lambda (t valor)

    (cases tipo t

      (tipo-vector (tipo-elementos)
                   (if (vector-lf? valor)
                       (guardar-tipo-vector! valor tipo-elementos)
                       #t))

      ; Lo mismo para los diccionarios: dict<T,U> guarda T y U.
      (tipo-diccionario (tipo-claves tipo-valores)
                        (if (diccionario? valor)
                            (guardar-tipos-diccionario! valor tipo-claves tipo-valores)
                            #t))

      (else #t)

      )

    )

  )


; El valor con el que make-vector llena cada posicion, segun el tipo T del
; vector: 0 para int, 0.0 para float, "" para string, False para bool, 0
; para void, y vacios para los tipos compuestos.
; Ejemplo: (valor-inicial (tipo-booleano)) da #f.
(define valor-inicial

  (lambda (t)

    (cases tipo t

      (tipo-entero () 0)

      (tipo-flotante () 0.0)

      (tipo-cadena () "")

      (tipo-booleano () #f)

      (tipo-void () 0)

      ; Una instancia SAT no tiene un valor inicial natural.
      (tipo-sat () (eopl:error 'make-vector "No se puede inicializar un vector<sat> con make-vector"))

      ; Un procedimiento tampoco.
      (tipo-proc () (eopl:error 'make-vector "No se puede inicializar un vector<proc> con make-vector"))

      (tipo-lista (tipo-elementos) '())

      (tipo-vector (tipo-elementos) (crear-vector '()))

      (tipo-diccionario (tipo-claves tipo-valores) (crear-diccionario '()))

      )

    )

  )


; Dice si un valor es del tipo dado (#t o #f), sin lanzar error. Sirve para
; los elementos de las listas, los vectores y los diccionarios, que pueden ser
; de cualquier tipo, incluso otro tipo compuesto.
; Ejemplo: (tipo-coincide? (tipo-entero) 5) da #t y (tipo-coincide? (tipo-entero) 2.5) da #f.
(define tipo-coincide?

  ; Recibe el tipo y el valor.
  (lambda (t valor)

    ; cases mira cual de los nueve tipos es; las reglas son las mismas de
    ; validar-tipo.
    (cases tipo t

      ; int: entero exacto, sin parte decimal.
      (tipo-entero () (and (integer? valor) (exact? valor)))

      ; float: cualquier numero.
      (tipo-flotante () (number? valor))

      ; string: string? es la funcion de Racket que dice si es una cadena.
      (tipo-cadena () (string? valor))

      ; bool: True o False.
      (tipo-booleano () (boolean? valor))

      ; void: acepta cualquier valor.
      (tipo-void () #t)

      ; sat: una instancia SAT.
      (tipo-sat () (instancia-sat? valor))

      ; proc: un procedimiento (una closure).
      (tipo-proc () (procval? valor))

      ; list<T>: list? es la funcion de Racket que dice si algo es una lista
      ; (terminada en vacio); ademas cada elemento debe ser de tipo T.
      ; Ejemplo: (1 2 3) es list<int>.
      (tipo-lista (tipo-elementos)
                  (and (list? valor)
                       (todos-coinciden? tipo-elementos valor)))

      ; vector<T>: debe ser un vector de LogicFusion y cada elemento de tipo T.
      ; Ejemplo: (crear-vector '(1.5 2)) es vector<float>.
      (tipo-vector (tipo-elementos)
                   (and (vector-lf? valor)
                        (todos-coinciden? tipo-elementos (lista-de-vector valor))))

      ; dict<T,U>: debe ser un diccionario de LogicFusion, cada clave de tipo T
      ; y cada valor de tipo U.
      ; Ejemplo: (crear-diccionario '(("Juan" 25))) es dict<string,int>.
      (tipo-diccionario (tipo-claves tipo-valores)
                        (and (diccionario? valor)
                             (pares-coinciden? tipo-claves tipo-valores (pares-diccionario valor))))

      )

    )

  )


; Dice si TODOS los elementos de una lista son del tipo dado.
; Recorre la lista con null?, car y cdr.
; Ejemplo: (todos-coinciden? (tipo-entero) '(1 2 3)) da #t y con '(1 "x") da #f.
(define todos-coinciden?

  (lambda (t elementos)

    (cond

      ; Si ya no quedan elementos, todos coincidieron.
      [(null? elementos) #t]

      ; Si el primero coincide, se revisan los demas.
      [(tipo-coincide? t (car elementos)) (todos-coinciden? t (cdr elementos))]

      ; Si uno no coincide, la respuesta es #f.
      [else #f]

      )

    )

  )


; Dice si TODOS los pares (clave valor) tienen la clave del tipo T y el valor
; del tipo U. cadr es la funcion de Racket que saca el segundo elemento de una
; lista: (cadr '("Juan" 25)) da 25.
; Ejemplo: (pares-coinciden? (tipo-cadena) (tipo-entero) '(("Juan" 25))) da #t.
(define pares-coinciden?

  (lambda (tipo-claves tipo-valores pares)

    (cond

      ; Si ya no quedan pares, todos coincidieron.
      [(null? pares) #t]

      ; El primer par: (car par) es la clave y (cadr par) es el valor.
      [(and (tipo-coincide? tipo-claves (car (car pares)))
            (tipo-coincide? tipo-valores (cadr (car pares))))
       (pares-coinciden? tipo-claves tipo-valores (cdr pares))]

      ; Si un par no coincide, la respuesta es #f.
      [else #f]

      )

    )

  )


; Escribe un tipo como texto, para los mensajes de error.
; string-append es la funcion de Racket que pega varias cadenas en una sola
; (tambien la usa concatenar).
; Ejemplo: (nombre-tipo (tipo-diccionario (tipo-cadena) (tipo-entero))) da "dict<string,int>".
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

; Evalua UNA declaracion de un bloque (GLOBALS o LOCALS) y guarda su valor en
; la casilla que ya le reservo extender-ambiente-recursivo, que esta en la
; posicion de la declaracion dentro del bloque. La casilla se llena con
; setref!, como la asignacion de la clase 16.
; Ejemplo: int a = 10;  deja a = 10 en la casilla de a.
(define evaluar-declaracion

  ; Recibe la declaracion, su posicion en el bloque y el ambiente del bloque,
  ; que ya tiene una casilla para cada declaracion y las closures de todos
  ; los proc.
  ; Ejemplo: dec = int b = (a * 2);, posicion = 1 y amb ya tiene a = 10.
  (lambda (dec posicion amb)

    ; Un procedimiento con lambda no se vuelve a evaluar: extender-ambiente-recursivo
    ; ya puso su closure en la casilla.
    ; Ejemplo: proc doble = lambda (int x) {...}  ya tiene su closure.
    (if (proc-con-lambda? dec)

        #t

    ; cases mira cual de los dos tipos de declaracion llego.
    ; Ejemplo: int a = 10;  llega como (dec-variable ...).
    (cases declaracion dec

      ;; ------------------------------- VARIABLES -------------------------------

      ; Variable: se evalua su valor en el ambiente del bloque, se valida el
      ; tipo y se guarda en su casilla. Como el ambiente ya tiene las closures,
      ; el valor puede llamar un proc del mismo bloque. Un proc sin lambda
      ; tambien llega aqui: validar-tipo revisa que su valor sea un procedimiento.
      ; Ejemplo: int resultado = cuadrado(4);  deja resultado = 16  y
      ;   proc g = cuadrado;  deja en g la closure de cuadrado.
      (dec-variable (tipo-declarado nombre exp fin)

                    ; setref! cambia lo que hay en la casilla de la variable.
                    ; Ejemplo: la casilla de a pasa de 'sin-valor a 10.
                    (setref!

                     ; casilla-del-bloque da la referencia de la casilla de esta
                     ; declaracion. No se usa apply-env-ref porque esa casilla
                     ; todavia no tiene valor y apply-env-ref la saltaria.
                     ; Ejemplo: (a-ref 0 vec).
                     (casilla-del-bloque amb posicion)

                     ; Su valor ya evaluado y revisado por validar-tipo.
                     ; Ejemplo: 10; si fuera int a = "hola"; aqui saldria el error.
                     (validar-tipo tipo-declarado (evaluar-expresion exp amb) nombre))

                    )

      ;; ------------------------------- CONSTANTES ------------------------------

      ; Constante: se guarda igual que una variable, con su tipo validado. La
      ; marca de const ya quedo en el ambiente (constante-declaracion?).
      ; Ejemplo: const float pi = 3.1415;  deja pi = 3.1415 en su casilla.
      (dec-constante (tipo-declarado nombre exp fin)

                     ; Igual que la variable: la casilla y el valor validado.
                     ; Ejemplo: (setref! (a-ref 0 vec) 3.1415).
                     (setref! (casilla-del-bloque amb posicion)
                              (validar-tipo tipo-declarado (evaluar-expresion exp amb) nombre))

                     )

      )

        )

    )

  )


; Da la referencia a la casilla de una posicion del nivel de arriba de un
; ambiente: la casilla que extender-ambiente-recursivo le reservo a una
; declaracion del bloque.
; Ejemplo: con amb = (extendido '(f r) ... (vector <closure> 'sin-valor) ...),
;   (casilla-del-bloque amb 1) da (a-ref 1 (vector <closure> 'sin-valor)).
(define casilla-del-bloque

  ; Recibe el ambiente del bloque y la posicion de la declaracion.
  ; Ejemplo: amb = el ambiente de GLOBALS, posicion = 1.
  (lambda (amb posicion)

    ; cases abre el ambiente para sacar su vector de valores.
    (cases ambiente amb

      ; El ambiente de un bloque nunca es vacio, porque lo armo
      ; extender-ambiente-recursivo; si llegara uno vacio, es un error.
      (vacio ()
             (eopl:error 'casilla-del-bloque "El bloque no tiene declaraciones"))

      ; La referencia a esa posicion del vector, como en apply-env-ref.
      ; Ejemplo: (a-ref 1 valores).
      (extendido (variables tipos constantes valores ambiente-anterior)
                 (a-ref posicion valores))

      )

    )

  )


;; ------------------------------- PROGRAMA --------------------------------

; Evalua todas las declaraciones de un bloque en orden y devuelve el ambiente.
; Cada una puede usar las que ya se evaluaron y todos los proc del bloque.
; Ejemplo: GLOBALS { int a = 10; int b = (a * 2); }  deja a = 10 y b = 20.
(define evaluar-declaraciones

  ; Recibe la lista de declaraciones, la posicion de la primera en el bloque
  ; y el ambiente del bloque.
  ; Ejemplo: declaraciones = (int a = 10; int b = (a * 2);), posicion = 0 y
  ;   amb con sus dos casillas.
  (lambda (declaraciones posicion amb)

    ; Revisamos los casos uno por uno.
    (cond

      ; Si ya no quedan declaraciones, el ambiente esta completo.
      ; Ejemplo: GLOBALS { } devuelve el mismo ambiente.
      [(null? declaraciones) amb]

      ; Si no, evaluamos la primera y seguimos con el resto en el mismo
      ; ambiente, en la posicion siguiente.
      ; begin hace las dos cosas en orden: primero guarda el valor de la
      ; primera y despues sigue con las demas.
      ; Ejemplo: despues de int a = 10;  sigue int b = (a * 2);  que ya puede ver a.
      [else

       (begin
         (evaluar-declaracion (car declaraciones) posicion amb)
         (evaluar-declaraciones (cdr declaraciones) (+ posicion 1) amb))

       ]

      )

    )

  )


; Revisa que en un bloque no se declare dos veces el mismo nombre: todas las
; declaraciones quedan en el mismo ambiente, asi que la segunda no tendria
; casilla propia.
; Ejemplo: (revisar-nombres-repetidos '(a b a)) da error con a.
(define revisar-nombres-repetidos

  ; Recibe la lista de nombres del bloque.
  ; Ejemplo: nombres = (a b a).
  (lambda (nombres)

    ; Revisamos los casos uno por uno.
    (cond

      ; Si la lista se acabo, no hay repetidos.
      ; Ejemplo: (revisar-nombres-repetidos '()) da #t.
      [(null? nombres) #t]

      ; Si el primero aparece otra vez en el resto, esta repetido: error.
      ; buscar-posicion da un numero si lo encuentra.
      ; Ejemplo: a aparece en (b a), asi que da el error.
      [(number? (buscar-posicion (car nombres) (cdr nombres) 0))
       (eopl:error 'ambiente-de-declaraciones
                   "~s se declara dos veces en el mismo bloque" (car nombres))]

      ; Si no, seguimos con el resto.
      ; Ejemplo: en (a b c) se revisa a y despues (b c).
      [else (revisar-nombres-repetidos (cdr nombres))]

      )

    )

  )


;; >>>>>>>>>>>>>>>> INICIO: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<

; Arma el ambiente de un bloque de declaraciones (GLOBALS o LOCALS), como el
; letrec de la clase 16, pero con variables y proc en cualquier orden:
;   1. extender-ambiente-recursivo crea un solo ambiente con una casilla por
;      declaracion y pone las closures de todos los proc, que guardan ese
;      mismo ambiente: recursion y recursion mutua sin programar nada mas.
;   2. evaluar-declaraciones evalua las variables y constantes en orden y
;      guarda cada valor en su casilla. Como los proc ya estan, una variable
;      puede llamar un proc del bloque aunque este escrito antes o despues.
; Asi los proc funcionan como el letrec de clase (existen desde el comienzo
; del bloque) y las variables como antes, en orden: cada una existe desde que
; se evalua su declaracion (ver posicion-en-nivel).
; Ejemplo: con  proc cuadrado = lambda (int x) { return x * x; }  int r = cuadrado(4);
;   da un ambiente con cuadrado = (closure ...) y r = 16.
(define ambiente-de-declaraciones

  ; Recibe la lista de declaraciones del bloque y el ambiente sobre el que
  ; se pone.
  ; Ejemplo: para GLOBALS, amb es el ambiente-inicial; para LOCALS, el ambiente actual.
  (lambda (declaraciones amb)

    ; Primero se revisa que no haya nombres repetidos en el bloque.
    ; Ejemplo: int a = 1; int a = 2;  da error.
    (revisar-nombres-repetidos (map nombre-declaracion declaraciones))

    ; Pasos 1 y 2: el ambiente con las closures y despues las variables en orden.
    ; Ejemplo: int r = cuadrado(4);  queda con 16.
    (evaluar-declaraciones declaraciones 0
                           (extender-ambiente-recursivo declaraciones amb))

    )

  )

;; >>>>>>>>>>>>>>>> FIN: PROCEDIMIENTOS RECURSIVOS <<<<<<<<<<<<<<<<<<<


;; -------------------------------- LOCALS ---------------------------------

; Evalua una lista de instrucciones en orden y devuelve el valor de la ultima,
; como pide el enunciado: "al final se retorna la ejecucion de la ultima
; instruccion". La usan el cuerpo de LOCALS, BLOCK, while y for, como el
; begin-exp de la clase 16. Cada instruccion la evalua evaluar-instruccion.
; Ejemplo: (print("hola"); (2 + 3);) escribe hola y da 5.
(define evaluar-secuencia

  ; Recibe la lista de instrucciones (al menos una) y el ambiente.
  ; Ejemplo: exps = (print("hola"); (2 + 3);).
  (lambda (exps amb)

    ; Si solo queda una instruccion, su valor es el resultado.
    ; Ejemplo: ((2 + 3);) da 5.
    (if (null? (cdr exps))

        (evaluar-instruccion (car exps) amb)

        ; Si quedan mas, se evalua la primera y despues se sigue con las demas.
        ; let evalua primero lo que va entre sus parentesis y despues su cuerpo,
        ; asi la primera instruccion se ejecuta antes que las otras.
        ; Ejemplo: print("hola"); se ejecuta y despues sigue (2 + 3);.
        (let ((primera (evaluar-instruccion (car exps) amb)))

          (evaluar-secuencia (cdr exps) amb)

          )

        )

    )

  )


;; ---------------------------- AMBIENTE INICIAL ---------------------------

; Ambiente con el que arranca todo programa, como el init-env de clase, que
; ya traia unas variables. Aqui trae dos procedimientos, keys y values, que
; son keys(dic) y values(dic) del adendo 6. No son palabras de la gramatica
; porque el enunciado tambien usa values como nombre de variable
; (vector<float> values = [1.0, 2.5, 3.8]; en la pag. 2), asi que se escriben
; en LogicFusion y llaman a las primitivas keys-dict y values-dict.
; Como GLOBALS se pone encima de este ambiente, una variable de GLOBALS o de
; LOCALS que se llame values tapa a este procedimiento, como cualquier
; variable de afuera.
; El parametro es void porque keys-dict y values-dict ya revisan que llegue
; un diccionario (con revisar-diccionario).
; cases saca las declaraciones del programa que arma scan&parse, y
; ambiente-de-declaraciones las pone sobre el ambiente vacio.
; Ejemplo: keys({"Juan": 25}) busca keys aqui y da ("Juan").
(define ambiente-inicial

  (cases programa
    (scan&parse "GLOBALS { proc keys = lambda (void dic) { return keys-dict(dic) } proc values = lambda (void dic) { return values-dict(dic) } } PROGRAM { proc main () { return 0 } }")

    ; Solo se usan las declaraciones; el main no se evalua.
    (un-programa (declaraciones cuerpo)
                 (ambiente-de-declaraciones declaraciones (vacio)))

    )

  )


;; ------------------------------- PROGRAMA --------------------------------

; Punto de entrada: arma el ambiente de GLOBALS y evalua lo que devuelve main.
; Funciona como el letrec de clase: un solo ambiente con todas las
; declaraciones de GLOBALS, que arma ambiente-de-declaraciones.
; Ejemplo: GLOBALS { int a = 2; } PROGRAM { proc main () { return (a + 3); } }  da 5.
(define evaluar-programa

  ; Recibe el arbol completo que armo scan&parse.
  ; Ejemplo: (un-programa declaraciones cuerpo).
  (lambda (pgm)

    ; cases abre el programa; solo existe la variante un-programa.
    (cases programa pgm

      ; Sacamos las declaraciones de GLOBALS (variables, constantes y proc en
      ; el orden en que se escribieron) y el cuerpo de main.
      ; Ejemplo: con  proc cuadrado = ...  int resultado = cuadrado(4);  llegan
      ;   declaraciones = (proc cuadrado = ...  int resultado = cuadrado(4);).
      ; cuerpo es el cuerpo-proc de main: un return o un if con un return en
      ; cada rama, igual que el de cualquier proc.
      (un-programa (declaraciones cuerpo)

                   ; Evaluamos el cuerpo de main en el ambiente final de GLOBALS,
                   ; con evaluar-cuerpo, como el cuerpo de cualquier proc.
                   ; Ejemplo: (a + 3) con a = 2 da 5.
                   (evaluar-cuerpo cuerpo

                                   ; El ambiente de GLOBALS: todas las declaraciones en un
                                   ; solo ambiente, sobre el ambiente vacio.
                                   ; Ejemplo: GLOBALS { int a = 2; }  da un ambiente con a = 2.
                                   (ambiente-de-declaraciones declaraciones ambiente-inicial)

                                   )

                   )

      )

    )

  )


;; ============================================================================
;;  EJEMPLOS DE CADA PRODUCCION USANDO scan&parse
;; ============================================================================
;; Un ejemplo por cada produccion de la gramatica: 1 de <programa>,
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
;; en E103). E101 mezcla un proc y una variable que lo llama y E105 usa proc
;; como tipo de un parametro y de una variable. E91 y E92
;; muestran la precedencia y el menos unario.
;; Al lado de cada ejemplo va la etiqueta de la caracteristica que prueba.


;; ---------------------------------------------------------------------------
;;  PROGRAMA: produccion <programa>
;; ---------------------------------------------------------------------------

; E01 - <programa> -> un-programa                                  [PROGRAMA]
; GLOBALS vacio: el (arbno declaracion) produce la lista '().
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 10; } }"))
(display "\n")

; E02 - <programa> -> un-programa, con varias declaraciones        [PROGRAMA]
; El arbno las acumula en una lista, en el orden en que fueron escritas.
(display (scan&parse "GLOBALS { int a = 1; int b = 2; } PROGRAM { proc main () { return (a + b); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  VARIABLES, CONSTANTES Y PROCEDIMIENTOS: <declaracion> y procs de <programa>
;; ---------------------------------------------------------------------------

; E03 - <declaracion> -> dec-variable                              [VARIABLES]
; Guarda tres cosas en el arbol: el tipo, el nombre y la expresion inicial.
(display (scan&parse "GLOBALS { int edad = 21; } PROGRAM { proc main () { return edad; } }"))
(display "\n")

; E04 - <declaracion> -> dec-constante                             [CONSTANTES]
; Es la palabra "const" la que le dice al parser en cual regla esta.
(display (scan&parse "GLOBALS { const int MAX = 100; } PROGRAM { proc main () { return MAX; } }"))
(display "\n")

; E05 - <declaracion> -> dec-variable con el tipo proc              [PROCEDIMIENTOS]
; Un proc es una declaracion mas de GLOBALS, con el tipo proc y un lambda como
; valor. No termina en ";" porque el cuerpo del lambda ya cierra con "}"
; (declaracion-sin-punto-y-coma). En el arbol sale (dec-variable (tipo-proc)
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
; El guion no es parte del numero: -7 sale como exp-negativo con el 7 adentro.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return -7; } }"))
(display "\n")

; E13 - <factor> -> exp-cadena                                     [VALORES]
; El texto llega al arbol con las comillas incluidas.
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
; Los parentesis que agrupan, como en el return del factorial del enunciado.
; Sale como exp-parentesis con la expresion de adentro y (resto-agrupacion).
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 + 3); } }"))
(display "\n")

; E18 - <factor> -> exp-parentesis con resto-agrupacion, como operando   [PRIMITIVAS BINARIAS]
; (2 + 3) * 4: la agrupacion es el primer factor del producto, asi que la
; suma se hace antes que la multiplicacion.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 + 3) * 4; } }"))
(display "\n")

; E19 - <factor> -> exp-primitiva-unaria                           [PRIMITIVAS UNARIAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return add1(10); } }"))
(display "\n")

; E20 - <factor> -> exp-condicional                                [CONDICIONALES]
; La condicion va entre los parentesis del "if", sin parentesis propios.
(display (scan&parse "GLOBALS { int a = 3; } PROGRAM { proc main () { return if (a > 0) { 1 } else { 0 }; } }"))
(display "\n")

; E21 - <factor> -> exp-procedimiento                              [PROCEDIMIENTOS]
; El separated-list arma dos listas paralelas: una de tipos y otra de nombres.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return lambda (int x, int y) { return (x + y); }; } }"))
(display "\n")

; E22 - <factor> -> exp-procedimiento, sin parametros              [PROCEDIMIENTOS]
; La lista separada por comas tambien puede quedar vacia.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return lambda () { return 7; }; } }"))
(display "\n")

; E23 - <factor> -> exp-variable con una lista de argumentos       [INVOCACION DE PROCEDIMIENTOS]
; Como en el enunciado: el nombre del procedimiento y los argumentos entre
; parentesis. Sale como exp-variable con una lista que tiene los argumentos.
(display (scan&parse "GLOBALS { proc suma = lambda (int x, int y) { return (x + y); } } PROGRAM { proc main () { return suma(3, 4); } }"))
(display "\n")

; E24 - <factor> -> exp-variable con una lista de argumentos vacia      [INVOCACION DE PROCEDIMIENTOS]
(display (scan&parse "GLOBALS { proc siete = lambda () { return 7; } } PROGRAM { proc main () { return siete(); } }"))
(display "\n")

; E25 - <factor> -> exp-variable con dos listas de argumentos      [INVOCACION DE PROCEDIMIENTOS]
; sumador(10) devuelve un procedimiento y el (5) lo invoca. Sale como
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
; concatenar no es un operador: se escribe como longitud, en notacion prefija.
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
; print ya no es una primitiva unaria: en el arbol sale exp-print con el
; primer argumento y la lista con los demas.
(display (scan&parse "GLOBALS { int count = 1; } PROGRAM { proc main () { return print(\"Cuenta : \", count); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ESPACIOS Y COMENTARIOS E IDENTIFICADORES: just-scan, para ver los tokens
;; ---------------------------------------------------------------------------

; E42 - los tokens en que el escaner parte el texto, antes de que la
; gramatica opine nada.                                            [IDENTIFICADORES]
(display (just-scan "GLOBALS { int a = 10; } PROGRAM { proc main () { return a+1; } }"))
(display "\n")

; E43 - los comentarios con "%" los borra el escaner por la regla "skip",
; por eso no aparece ningun token del comentario.                  [ESPACIOS Y COMENTARIOS]
(display (just-scan "% esto es un comentario
GLOBALS { } PROGRAM { proc main () { return 1; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROGRAMA: un programa completo
;; ---------------------------------------------------------------------------

; E44 - variables, constante, procedimiento, condicional e invocacion juntos.   [PROGRAMA]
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
; En el arbol salen la lista de declaraciones,
; la primera expresion del cuerpo y la lista con las demas.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = 2; int y = 3; } { print(x); x * y; }; } }"))
(display "\n")

; E46 - <factor> -> exp-locals, con un procedimiento recursivo      [LOCALS] [PROCEDIMIENTOS RECURSIVOS]
; Los proc de LOCALS salen como dec-variable con tipo-proc en la lista de
; declaraciones, igual que en GLOBALS.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } } { fact(5); }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ASIGNACION: produccion <resto-asignacion> -> con-asignacion
;; ---------------------------------------------------------------------------

; E47 - <resto-asignacion> -> con-asignacion                       [ASIGNACION]
; a -> a + b sale como exp-operacion con la variable a (envuelta en una-suma
; y un-producto) y (con-asignacion (asignacion-flecha) <a + b>).
(display (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return LOCALS { int b = 2; } { a -> a + b; a; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  BLOCK: produccion <factor> -> exp-block
;; ---------------------------------------------------------------------------

; E48 - <factor> -> exp-block                                      [BLOCK]
; En el arbol salen la primera expresion y la lista con las demas; la palabra
; BLOCK, las llaves y los ";" no se guardan.
(display (scan&parse "GLOBALS { int a = 10; } PROGRAM { proc main () { return BLOCK { print(\"Bienvenidos a LogicFusion\"); a * a; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  WHILE: produccion <instruccion> -> instruccion-while
;; ---------------------------------------------------------------------------

; E49 - <instruccion> -> instruccion-while                         [WHILE]
; En el arbol salen la condicion, la primera instruccion del cuerpo, la lista
; con las demas y el fin-ciclo; la palabra while, los parentesis, las llaves
; y los ";" no se guardan. El while va dentro de un BLOCK porque es una
; instruccion.
(display (scan&parse "GLOBALS { int count = 1; } PROGRAM { proc main () { return BLOCK { while (count <= 5) { print(\"Cuenta : \", count); count -> count + 1; } count; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  FOR: produccion <instruccion> -> instruccion-for
;; ---------------------------------------------------------------------------

; E50 - <instruccion> -> instruccion-for                           [FOR]
; En el arbol salen la inicializacion, la condicion, la actualizacion, la
; primera instruccion del cuerpo, la lista con las demas y el fin-ciclo.
(display (scan&parse "GLOBALS { int i = 0; int resultado = 1; } PROGRAM { proc main () { return BLOCK { for (i -> 1; i <= 5; i -> i + 1) { resultado -> resultado * i; } resultado; }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  SWITCH: produccion <factor> -> exp-switch
;; ---------------------------------------------------------------------------

; E51 - <factor> -> exp-switch                                     [SWITCH]
; En el arbol salen la expresion, la lista de valores de los case, la lista
; de sus cuerpos y el cuerpo del default.
(display (scan&parse "GLOBALS { string color = \"rojo\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { \"Detente\" } case \"amarillo\": { \"Precaucion\" } case \"verde\": { \"Sigue\" } default: { \"Color desconocido\" } }; } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  INSTANCIAS SAT: producciones <factor> -> exp-fnc, <clausula> -> una-clausula y <literal>
;; ---------------------------------------------------------------------------

; E52 - <factor> -> exp-fnc, <clausula> -> una-clausula y <literal>   [INSTANCIAS SAT]
; La instancia satisfactible del enunciado, con 4 variables y 5 clausulas.
; En el arbol salen el numero de variables, la primera clausula y la lista
; con las demas; cada clausula sale con su primer literal y la lista de los
; demas, y cada literal como literal-positivo o literal-negativo con su
; numero. Las palabras FNC, and, or, el guion y los parentesis no se guardan.
(display (scan&parse "GLOBALS { void x = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main () { return 0; } }"))
(display "\n")

; E53 - <factor> -> exp-fnc, con clausulas de un solo literal      [INSTANCIAS SAT]
; La instancia insatisfactible del enunciado: (x or y) and (no x) and (no y).
(display (scan&parse "GLOBALS { void x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return 0; } }"))
(display "\n")

; E54 - <tipo> -> tipo-sat                                         [TIPOS] [INSTANCIAS SAT]
; El ejemplo del tipo sat del enunciado: sat problema = FNC 3 ((1 or -2) and (2));
(display (scan&parse "GLOBALS { sat problema = FNC 3 ((1 or -2) and (2)); } PROGRAM { proc main () { return problema; } }"))
(display "\n")

; E55 - <primitiva-unaria> -> primitiva-solve                      [PRIMITIVAS UNARIAS] [INSTANCIAS SAT]
; solve(x) del enunciado: sale como una primitiva unaria aplicada a x.
(display (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return solve(x); } }"))
(display "\n")


;; ---------------------------------------------------------------------------
;;  TIPOS COMPUESTOS: producciones de <tipo> -> tipo-lista, tipo-vector y tipo-diccionario
;; ---------------------------------------------------------------------------
;; Los literales (1, 2, 3), [1, 2, 3] y {"Juan": 25} todavia no estan, asi que
;; los tipos se muestran en los parametros de un lambda.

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
; Sale como exp-parentesis con el primer elemento y (resto-lista <el segundo> (los demas)).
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
; En el arbol salen dos listas paralelas: las claves y los valores.
(display (scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return edades; } }"))
(display "\n")

; E78 - <factor> -> exp-create-dict                                [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return d; } }"))
(display "\n")

; E79 - <primitiva-unaria> -> primitiva-diccionario?               [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return dict?(d); } }"))
(display "\n")

; E80 - keys(d) del adendo 6: ya no es una primitiva de la gramatica
; sino una invocacion (exp-variable) del procedimiento keys que esta en el
; ambiente-inicial.                                                 [DICCIONARIOS]
(display (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return keys(d); } }"))
(display "\n")

; E81 - values(d) del adendo 6: tambien es una invocacion del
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
; Toda expresion sale como exp-operacion. Con un relacional, como la
; condicion del while del enunciado, salen la primera suma, la lista (<=),
; la lista con la otra suma y (sin-asignacion), porque no hay "->".
(display (scan&parse "GLOBALS { int count = 1; int max_num = 5; } PROGRAM { proc main () { return count <= max_num; } }"))
(display "\n")

; E89 - <suma> -> una-suma, con varios operadores                   [PRIMITIVAS BINARIAS]
; n - 1 + 2: una-suma con el producto n, los operadores (- +) y los
; productos (1 2), que se operan de izquierda a derecha.
(display (scan&parse "GLOBALS { int n = 5; } PROGRAM { proc main () { return n - 1 + 2; } }"))
(display "\n")

; E90 - <producto> -> un-producto, el area del enunciado             [PRIMITIVAS BINARIAS]
; base * height / 2: un-producto con el factor base, los operadores (* /) y
; los factores (height 2).
(display (scan&parse "GLOBALS { float base = 10.5; float height = 6.4; } PROGRAM { proc main () { return base * height / 2; } }"))
(display "\n")

; E91 - precedencia: 2 + 3 * 4                                      [PRIMITIVAS BINARIAS]
; El 3 * 4 queda adentro de un un-producto, que es el segundo operando de la
; suma: la multiplicacion se hace primero.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 2 + 3 * 4; } }"))
(display "\n")

; E92 - la resta y el menos unario en la misma expresion           [PRIMITIVAS BINARIAS] [VALORES]
; 4-5 sin espacios sigue siendo una resta, y en 4 - -5 el segundo guion es
; el menos unario (exp-negativo) del factor de la derecha.
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return 4-5 + (4 - -5); } }"))
(display "\n")

; E93 - <resto-asignacion> -> con-asignacion, escrita como en el enunciado:
; a ->9; b->True   El escaner separa "->" del identificador aunque no haya
; espacios.                                                         [ASIGNACION]
(display (scan&parse "GLOBALS { int a = 5; bool b = False; } PROGRAM { proc main () { return BLOCK { a ->9; b->True; }; } }"))
(display "\n")

; E94 - <instruccion> -> instruccion-expresion                    [BLOCK]
; Cada expresion del cuerpo con su ";" queda como instruccion-expresion.
(display (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { a -> 2; a; }; } }"))
(display "\n")

; E95 - <fin-ciclo> -> sin-punto-y-coma, escrito como en el enunciado:
; despues de la } del while no hay ";".                            [WHILE]
(display (scan&parse "GLOBALS { int c = 0; } PROGRAM { proc main () { return BLOCK { while (c < 3) { c -> c + 1; } c; }; } }"))
(display "\n")

; E96 - <fin-ciclo> -> con-punto-y-coma: el ";" despues de la } tambien se
; acepta.                                                           [FOR]
(display (scan&parse "GLOBALS { int i = 0; } PROGRAM { proc main () { return BLOCK { for (i -> 1; i <= 3; i -> i + 1) { print(i); }; i; }; } }"))
(display "\n")

; E97 - <fin-return> -> return-sin-punto-y-coma, escrito como la forma
; general del enunciado:  { return <cuerpo> }  sin ";" antes de la }.  [RETURN]
(display (scan&parse "GLOBALS { proc cuadrado = lambda (int x) { return x * x } } PROGRAM { proc main () { return cuadrado(3) } }"))
(display "\n")

; E98 - <fin-return> -> return-con-punto-y-coma: el ";" despues del return
; tambien se acepta, como en  return x * x;                          [RETURN]
(display (scan&parse "GLOBALS { proc cuadrado = lambda (int x) { return x * x; } } PROGRAM { proc main () { return cuadrado(3); } }"))
(display "\n")

; E99 - <cuerpo-proc> -> cuerpo-if, con el factorial recursivo del adendo
; (pag. 11): el cuerpo es un if y cada rama tiene su propio return.  [RETURN] [CONDICIONALES]
(display (scan&parse "GLOBALS { proc factorial = lambda (int n) { if (n <= 1) { return 1; } else { return (n * factorial(n - 1)); } } } PROGRAM { proc main () { return factorial(5); } }"))
(display "\n")

; E100 - <cuerpo-proc> -> cuerpo-if anidado: la rama del else es otro
; cuerpo-if. Tambien sirve en main.                                 [RETURN] [CONDICIONALES]
(display (scan&parse "GLOBALS { int n = 0; } PROGRAM { proc main () { if (n > 0) { return 1; } else { if (n == 0) { return 0; } else { return -1; } } } }"))
(display "\n")

; E101 - <declaracion> -> un proc y una variable mezclados, como
; en el adendo (pag. 11): la variable va despues del proc y lo llama.  [PROCEDIMIENTOS] [VARIABLES]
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

; E104 - Las ramas del switch son las mismas <rama> del if: un case y el
; default con varias expresiones.                                   [SWITCH]
(display (scan&parse "GLOBALS { string color = \"rojo\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { print(\"caso rojo\"); \"Detente\" } default: { print(\"sin caso\"); \"Color desconocido\"; } }; } }"))
(display "\n")

; E105 - <tipo> -> tipo-proc: un parametro de tipo proc y un proc que vale
; otro proc. El enunciado pide usar las funciones "como un tipo de dato mas".
; proc g = doble; termina en ";" (declaracion-con-punto-y-coma).    [PROCEDIMIENTOS] [TIPOS]
(display (scan&parse "GLOBALS { proc doble = lambda (int x) { return x * 2; } proc aplicar = lambda (proc h, int y) { return h(y); } proc g = doble; } PROGRAM { proc main () { return aplicar(g, 4); } }"))
(display "\n")

; E106 - <operador-asignacion> -> asignacion-igual: la asignacion con "=",
; como en el adendo 5 (pag. 7): nums = make-list(2, nums);           [ASIGNACION] [LISTAS]
(display (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { list<int> nums = make-list(1, empty); } { nums = make-list(2, nums); nums; }; } }"))
(display "\n")





;; ============================================================================
;;  INTERPRETADOR
;; ============================================================================

; El ciclo que lee un programa, lo evalua y muestra el resultado, una y otra vez.
; El resultado de main se muestra con mostrar-valor, igual que print, para que
; salga como en el enunciado: True y False, [10, 20] y {Juan: 25}. El
; sllgen:make-rep-loop de clase escribe el resultado con write, y write
; muestra los booleanos como #t y #f; por eso el ciclo se arma aqui con la
; misma idea: mostrar el prompt, leer, evaluar, mostrar y volver a empezar.
; Ejemplo: se escribe (interpretador) y luego  GLOBALS { int a = 2; } PROGRAM { proc main () { return (a + 3); } }
(define interpretador

  ; No recibe nada; se llama (interpretador), como antes.
  (lambda ()

    ; Primero se muestra el prompt. flush-output hace que salga en pantalla
    ; antes de esperar lo que se escribe.
    ; Ejemplo: LogicFusion --> GLOBALS { } PROGRAM { proc main () { return 42; } }
    (let ((prompt (display "LogicFusion --> ")))
      (let ((salida (flush-output)))

        ; leer-programa trae el texto del programa (puede ocupar varias lineas).
        ; Ejemplo: "GLOBALS { } PROGRAM { proc main () { return True; } }".
        (let ((texto (leer-programa '() 0 0 #f)))

          ; Si ya no hay nada mas que leer, el ciclo termina.
          (if (eof-object? texto)

              #t

              ; Se arma el arbol con scan&parse, se evalua, se muestra el
              ; resultado y se vuelve a empezar.
              ; Ejemplo: return True; muestra True.
              (let ((mostrado (mostrar-valor (evaluar-programa (scan&parse texto)))))
                (let ((salto (display "\n")))
                  (interpretador)))

              )

          )

        )

      )

    )

  )


; Lee un programa desde el teclado, caracter por caracter con read-char, hasta
; que se cierra la llave del PROGRAM: un programa tiene dos bloques entre
; llaves, GLOBALS { ... } y PROGRAM { ... }, asi que termina cuando se cierran
; dos llaves de afuera. Las llaves dentro de una cadena o de un comentario
; (% hasta el final de la linea, como en la lexica) no cuentan.
; Ejemplo: GLOBALS { int a = 2; } PROGRAM { proc main () { return a; } }
;          termina en la ultima }.
(define leer-programa

  ; leidos: los caracteres leidos hasta ahora, del ultimo al primero.
  ; bloques: cuantos bloques de afuera ya se cerraron (0, 1 o 2).
  ; profundidad: cuantas llaves estan abiertas.
  ; modo: #f normal, 'cadena dentro de "..." o 'comentario despues de %.
  ; Ejemplo: despues de  GLOBALS { }  llega bloques = 1 y profundidad = 0.
  (lambda (leidos bloques profundidad modo)

    (let ((c (read-char)))

      (cond

        ; Si se acabo la entrada antes de empezar un programa, se devuelve
        ; el fin de archivo para que el ciclo termine.
        [(eof-object? c) c]

        ; Dentro de una cadena solo importa la comilla que la cierra.
        ; Ejemplo: en "{a}" las llaves no cuentan.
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

        ; Se abre una llave.
        [(char=? c #\{)
         (leer-programa (cons c leidos) bloques (+ profundidad 1) #f)]

        ; Se cierra una llave. Si era de afuera (queda profundidad 0) se
        ; cuenta el bloque; con el segundo el programa ya esta completo y se
        ; devuelve el texto en orden con reverse y list->string.
        ; Ejemplo: la } final de PROGRAM { ... } devuelve todo el programa.
        [(char=? c #\})
         (if (= profundidad 1)
             (if (= bloques 1)
                 (list->string (reverse (cons c leidos)))
                 (leer-programa (cons c leidos) (+ bloques 1) 0 #f))
             (leer-programa (cons c leidos) bloques (- profundidad 1) #f))]

        ; Cualquier otro caracter se guarda y se sigue leyendo.
        [else (leer-programa (cons c leidos) bloques profundidad #f)]

        )

      )

    )

  )



;; ============================================================================
;;  PRUEBAS DE LA SEMANTICA
;; ============================================================================
;; Cada prueba ejecuta un programa completo con evaluar-programa y muestra el
;; resultado con mostrar-valor, la misma funcion de print, para que salga como
;; en el enunciado: True y False, [10, 20] y {Juan: 25}. Encima de cada una
;; esta el resultado que debe salir.


;; ---------------------------------------------------------------------------
;;  VALORES: numeros, cadenas y booleanos
;; ---------------------------------------------------------------------------

; P01 - Un numero se evalua a si mismo.
; Resultado: 42
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 42; } }")))
(display "\n")

; P02 - Una cadena pierde las comillas que deja el escaner.
; Resultado: hola mundo
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return \"hola mundo\"; } }")))
(display "\n")

; P03 - True se guarda como el booleano verdadero de Racket (#t) y se
; muestra True, como en el enunciado.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return True; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  VARIABLES, CONSTANTES Y TIPOS
;; ---------------------------------------------------------------------------

; P04 - Variable int declarada en GLOBALS y usada en PROGRAM.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; } PROGRAM { proc main () { return a; } }")))
(display "\n")

; P05 - Una variable float puede guardar un entero.
; Resultado: 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float r = 2; } PROGRAM { proc main () { return r; } }")))
(display "\n")

; P06 - Una constante se declara y se usa igual que una variable.
; Resultado: 3.1415
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { const float pi = 3.1415; } PROGRAM { proc main () { return pi; } }")))
(display "\n")

; P07 - Variable string usada con concatenar, una de las primitivas de cadenas del enunciado.
; Resultado: Hola Robinson
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { proc main () { return concatenar(\"Hola \", nombre); } }")))
(display "\n")

; P08 - Variable bool usada como condicion del if.
; Resultado: si
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { bool docente = True; } PROGRAM { proc main () { return if (docente) { \"si\" } else { \"no\" }; } }")))
(display "\n")

; P09 - Una variable void acepta cualquier valor, aqui una cadena.
; Resultado: cualquier cosa
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { void x = \"cualquier cosa\"; } PROGRAM { proc main () { return x; } }")))
(display "\n")

; P10 - Cada declaracion ve las anteriores: b usa el valor de a.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; int b = (a * 2); } PROGRAM { proc main () { return b; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS BINARIAS
;; ---------------------------------------------------------------------------

; P11 - Los parentesis agrupan la suma para que se haga antes: (2 + 3) * 4.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 + 3) * 4; } }")))
(display "\n")

; P12 - Resta con el guion, como en el enunciado: 10 - 4.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 10 - 4; } }")))
(display "\n")

; P13 - Division que no da exacta: queda en decimal.
; Resultado: 2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (10 / 4); } }")))
(display "\n")

; P14 - == compara un entero y un flotante del mismo valor.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (2 == 2.0); } }")))
(display "\n")

; P15 - != entre dos cadenas distintas.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (\"rojo\" != \"verde\"); } }")))
(display "\n")

; P16 - Relacional con variables: 18 >= 18.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 18; } PROGRAM { proc main () { return (edad >= 18); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS UNARIAS
;; ---------------------------------------------------------------------------

; P17 - add1 y sub1 anidados: sub1(5) da 4 y add1(4) da 5.
; Resultado: 5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return add1(sub1(5)); } }")))
(display "\n")

; P18 - longitud de una variable string.
; Resultado: 8
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { proc main () { return longitud(nombre); } }")))
(display "\n")

; P19 - neg invierte False.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return neg(False); } }")))
(display "\n")

; P20 - print muestra el valor y ademas lo devuelve, por eso sale dos veces.
; Resultado: Bienvenidos a LogicFusion  (dos veces)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return print(\"Bienvenidos a LogicFusion\"); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  CONDICIONALES
;; ---------------------------------------------------------------------------

; P21 - Condicion verdadera: toma la rama del if.
; Resultado: Mayor
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { return if (edad >= 18) { \"Mayor\" } else { \"Menor\" }; } }")))
(display "\n")

; P22 - Condicion numerica en 0: es falsa y toma el else.
; Resultado: 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (4 - 4) { 1 } else { 2 }; } }")))
(display "\n")

; P23 - if anidado dentro de otro if.
; Resultado: Adolescente
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 15; } PROGRAM { proc main () { return if (edad < 13) { \"Nino\" } else { if (edad < 18) { \"Adolescente\" } else { \"Adulto\" } }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS E INVOCACION DE PROCEDIMIENTOS
;; ---------------------------------------------------------------------------

; P24 - Procedimiento de un parametro declarado con proc.
; Resultado: 42
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(21); } }")))
(display "\n")

; P25 - Procedimiento de dos parametros con variables como argumentos.
; Resultado: 14
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; int b = 4; proc suma = lambda (int x, int y) { return (x + y); } } PROGRAM { proc main () { return suma(a, b); } }")))
(display "\n")

; P26 - Procedimiento sin parametros.
; Resultado: 7
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc siete = lambda () { return 7; } } PROGRAM { proc main () { return siete(); } }")))
(display "\n")

; P27 - Un lambda guardado en una variable void y luego invocado por su nombre.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { void f = lambda (int x) { return add1(x); }; } { f(9); }; } }")))
(display "\n")

; P28 - El if dentro de un procedimiento: el mayor de dos numeros.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc mayor = lambda (int x, int y) { return if (x > y) { x } else { y }; } } PROGRAM { proc main () { return mayor(10, 4); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS: CLOSURES Y ALCANCE ESTATICO
;; ---------------------------------------------------------------------------

; P29 - La closure recuerda la variable n de GLOBALS.
; Resultado: 15
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int n = 10; proc sumarN = lambda (int x) { return (x + n); } } PROGRAM { proc main () { return sumarN(5); } }")))
(display "\n")

; P30 - Un procedimiento que devuelve otro procedimiento: sumador recuerda n = 10.
; sumador(10) da el procedimiento de adentro y el (5) lo invoca.
; Resultado: 15
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumador = lambda (int n) { return lambda (int m) { return (n + m); }; } } PROGRAM { proc main () { return sumador(10)(5); } }")))
(display "\n")

; P31 - Un procedimiento que recibe otro procedimiento como argumento.
; Resultado: 21
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc aplicar = lambda (void f, int x) { return f(x); } proc triple = lambda (int m) { return (m * 3); } } PROGRAM { proc main () { return aplicar(triple, 7); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROGRAMA: un programa completo
;; ---------------------------------------------------------------------------

; P32 - Variables, constante, procedimiento, if e invocacion juntos.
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

; P33 - Factorial recursivo: 5 * 4 * 3 * 2 * 1.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } } PROGRAM { proc main () { return fact(5); } }")))
(display "\n")

; P34 - Fibonacci recursivo: se llama a si mismo dos veces.
; Resultado: 55
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc fib = lambda (int n) { return if (n < 2) { n } else { fib(n - 1) + fib(n - 2) }; } } PROGRAM { proc main () { return fib(10); } }")))
(display "\n")

; P35 - Suma de 1 hasta 100 con recursion.
; Resultado: 5050
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumatoria = lambda (int n) { return if (n == 0) { 0 } else { n + sumatoria(sub1(n)) }; } } PROGRAM { proc main () { return sumatoria(100); } }")))
(display "\n")

; P36 - Recursion con dos parametros: 2 elevado a la 10.
; Resultado: 1024
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc potencia = lambda (int b, int e) { return if (e == 0) { 1 } else { b * potencia(b, e - 1) }; } } PROGRAM { proc main () { return potencia(2, 10); } }")))
(display "\n")

; P37 - Recursion con cadenas que usa una variable de GLOBALS.
; Resultado: *****
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string estrella = \"*\"; proc repetir = lambda (int n) { return if (n == 0) { \"\" } else { concatenar(estrella, repetir(sub1(n))) }; } } PROGRAM { proc main () { return repetir(5); } }")))
(display "\n")

; P38 - Un procedimiento que usa a otro recursivo: combinaciones de 5 en 2.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } proc combinaciones = lambda (int n, int k) { return (fact(n) / (fact(k) * fact(n - k))); } } PROGRAM { proc main () { return combinaciones(5, 2); } }")))
(display "\n")

; P39 - Maximo comun divisor de 48 y 18, restando el menor al mayor.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc mcd = lambda (int a, int b) { return if (a == b) { a } else { if (a > b) { mcd(a - b, b) } else { mcd(a, b - a) } }; } } PROGRAM { proc main () { return mcd(48, 18); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS RECURSIVOS: RECURSION MUTUA
;; ---------------------------------------------------------------------------

; P40 - par llama a impar e impar llama a par: 4 es par.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc par = lambda (int n) { return if (n == 0) { True } else { impar(n - 1) }; } proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; } } PROGRAM { proc main () { return par(4); } }")))
(display "\n")

; P41 - El mismo grupo, preguntando a impar: 7 es impar.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc par = lambda (int n) { return if (n == 0) { True } else { impar(n - 1) }; } proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; } } PROGRAM { proc main () { return impar(7); } }")))
(display "\n")

; P42 - Un procedimiento usa a otro declarado DESPUES de el, en el mismo grupo.
; Resultado: 30
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc triple_doble = lambda (int x) { return doble(x * 3); } proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return triple_doble(5); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROGRAMA: FUNCION PRINCIPAL main
;; ---------------------------------------------------------------------------

; P43 - main escrito en varias lineas, como en el enunciado, con un if en su return.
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

; P44 - LOCALS dentro de main: variables locales y un cuerpo de una expresion.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = 2; int y = 3; } { x * y; }; } }")))
(display "\n")

; P45 - El cuerpo de LOCALS se ejecuta en orden y devuelve la ultima expresion.
; Resultado: primera, segunda y despues hola mundo
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { string s = \"hola\"; } { print(\"primera\"); print(\"segunda\"); concatenar(s, \" mundo\"); }; } }")))
(display "\n")

; P46 - LOCALS dentro de una funcion, como el ejemplo triangle del enunciado.
; Resultado: Calculando el area y despues 33.6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float base = 10.5; proc triangulo = lambda (float b, float h) { return LOCALS { float bb = b; float hh = h; } { print(\"Calculando el area\"); (bb * hh) / 2; }; } } PROGRAM { proc main () { return triangulo(base, 6.4); } }")))
(display "\n")

; P47 - Alcance: primero se busca en el LOCALS de adentro, despues en el de
; afuera y por ultimo en GLOBALS. a = 3 del LOCALS interno y b = 10 del externo.
; Resultado: 13
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return LOCALS { int a = 2; int b = 10; } { LOCALS { int a = 3; } { a + b; }; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS RECURSIVOS DENTRO DE LOCALS
;; ---------------------------------------------------------------------------

; P48 - Un procedimiento recursivo declarado en LOCALS, que usa una variable local.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int n = 5; proc fact = lambda (int k) { return if (k == 0) { 1 } else { k * fact(k - 1) }; } } { fact(n); }; } }")))
(display "\n")

; P49 - Recursion mutua dentro de LOCALS: par e impar en el mismo grupo.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc par = lambda (int n) { return if (n == 0) { True } else { impar(n - 1) }; } proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; } } { par(10); }; } }")))
(display "\n")

; P50 - Un procedimiento recursivo de LOCALS que usa un procedimiento y una
; variable de GLOBALS: 2 elevado a la 10 duplicando.
; Resultado: 1024
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int base = 2; proc doble = lambda (int x) { return (x * base); } } PROGRAM { proc main () { return LOCALS { proc potencia = lambda (int e) { return if (e == 0) { 1 } else { doble(potencia(e - 1)) }; } } { potencia(10); }; } }")))
(display "\n")

; P51 - Una funcion de GLOBALS con LOCALS adentro, cuyo procedimiento local
; llama otra vez a la funcion de GLOBALS: 4 + 3 + 2 + 1 + 0.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumatoria = lambda (int n) { return LOCALS { int previo = 0; proc anterior = lambda (int k) { return sumatoria(k); } } { if (n == 0) { previo } else { n + anterior(sub1(n)) }; }; } } PROGRAM { proc main () { return sumatoria(4); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ASIGNACION
;; ---------------------------------------------------------------------------

; P52 - Asignacion dentro de LOCALS, como el ejemplo triangle del enunciado:
; area empieza en 0 y despues se le asigna (b * h) / 2.
; Resultado: 33.6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float base = 10.5; proc triangulo = lambda (float b, float h) { return LOCALS { float area = 0.0; } { area -> (b * h) / 2; area; }; } } PROGRAM { proc main () { return triangulo(base, 6.4); } }")))
(display "\n")

; P53 - Un procedimiento cambia una variable de GLOBALS: como la asignacion cambia la
; casilla de la referencia, el cambio se ve despues de cada invocacion.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int contador = 0; proc incrementar = lambda () { return contador -> contador + 1; } } PROGRAM { proc main () { return LOCALS { int x = 0; } { incrementar(); incrementar(); incrementar(); contador; }; } }")))
(display "\n")

; P54 - Desde un LOCALS se asigna a una variable de afuera (GLOBALS) y a una local.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return LOCALS { int b = 2; } { a -> a + b; b -> 100; a; }; } }")))
(display "\n")

; P55 - La asignacion solo causa un efecto y devuelve 1, como el set de clase.
; Resultado: 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return a -> 9; } }")))
(display "\n")

; P56 - Una variable void puede cambiar de tipo de dato, como dice el enunciado.
; Resultado: hola
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { void dato = 5; } PROGRAM { proc main () { return LOCALS { int x = 0; } { dato -> \"hola\"; dato; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  ASIGNACION: VALIDACION DE TIPOS Y CONSTANTES
;; ---------------------------------------------------------------------------

; P57 - Al modificar se valida con el tipo registrado: un float acepta un
; entero, igual que al declarar (const float valor2 = 20; del enunciado).
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float f = 1.5; } PROGRAM { proc main () { return LOCALS { int x = 0; } { f -> 3; f; }; } }")))
(display "\n")

; P58 - Una variable de LOCALS se modifica con un valor de su mismo tipo.
; Resultado: Hola Ana
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { string saludo = \"Hola\"; } { saludo -> concatenar(saludo, \" Ana\"); saludo; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PROCEDIMIENTOS: PASO DE PARAMETROS POR VALOR
;; ---------------------------------------------------------------------------

; P59 - Paso por valor, como el ejemplo de la clase 16: p cambia su parametro
; x a 4, pero eso no cambia la variable a que se le paso, que sigue en 3.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 3; proc p = lambda (int x) { return x -> 4; } } PROGRAM { proc main () { return LOCALS { int y = 0; } { p(a); a; }; } }")))
(display "\n")

; P60 - Dentro del procedimiento el parametro si cambia (es una referencia
; nueva, solo de esa invocacion): p devuelve 4 y a sigue en 3, asi que 4 + 3.
; Resultado: 7
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 3; proc p = lambda (int x) { return LOCALS { int y = 0; } { x -> 4; x; }; } } PROGRAM { proc main () { return (p(a) + a); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  BLOCK
;; ---------------------------------------------------------------------------

; P61 - El ejemplo BLOCK del enunciado: un BLOCK dentro de square y otro en main.
; Resultado: Bienvenidos a LogicFusion, Funcion square y despues 100
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 10; proc square = lambda (int x) { return BLOCK { print(\"Funcion square\"); x * x; }; } } PROGRAM { proc main () { return BLOCK { print(\"Bienvenidos a LogicFusion\"); square(a); }; } }")))
(display "\n")

; P62 - BLOCK no crea un ambiente nuevo: sus asignaciones cambian la variable
; de GLOBALS y se ejecutan en orden: (1 + 1) * 10.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { a -> a + 1; a -> a * 10; a; }; } }")))
(display "\n")

; P63 - Un BLOCK con una sola expresion, el minimo que pide el enunciado.
; Resultado: 5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { 2 + 3; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRINT CON VARIOS ARGUMENTOS
;; ---------------------------------------------------------------------------

; P64 - print con dos argumentos, como en el ejemplo del while del enunciado:
; se muestran en la misma linea y devuelve el ultimo (count).
; Resultado: Cuenta : 1  y despues 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int count = 1; } PROGRAM { proc main () { return print(\"Cuenta : \", count); } }")))
(display "\n")

; P65 - print con valores de varios tipos: los booleanos salen como True y False.
; Resultado: Activo: True total: 2.5  y despues 2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { bool activo = True; float total = 2.5; } PROGRAM { proc main () { return print(\"Activo: \", activo, \" total: \", total); } }")))
(display "\n")

; P66 - Varios print en un BLOCK con una asignacion en medio, como el ejemplo
; del factorial del enunciado.
; Resultado: El valor es: 1, El valor es: 5 y despues 5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { print(\"El valor es: \", a); a -> 5; print(\"El valor es: \", a); }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  PRIMITIVAS BINARIAS: RELACIONALES CON bool
;; ---------------------------------------------------------------------------

; P67 - > entre dos booleanos: True cuenta como 1 y False como 0.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { bool activo = True; bool inactivo = False; } PROGRAM { proc main () { return (activo > inactivo); } }")))
(display "\n")

; P68 - < y <= entre booleanos: False < True y True <= True.
; Resultado: True True  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { print(False < True, \" \", True <= True); True <= True; }; } }")))
(display "\n")

; P69 - >= entre un booleano y un numero: False (0) no es mayor o igual que 0.5.
; Resultado: False
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (False >= 0.5); } }")))
(display "\n")

; P70 - El resultado de una comparacion es un bool y se puede volver a comparar:
; (3 > 2) da True, y True > False.
; Resultado: True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return ((3 > 2) > False); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  WHILE
;; ---------------------------------------------------------------------------

; P71 - El ejemplo while del enunciado: cuenta de 1 hasta max_num mostrando
; cada valor; al salir, count quedo en 6.
; Resultado: Cuenta : 1 ... Cuenta : 5  y despues 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int max_num = 5; } PROGRAM { proc main () { return LOCALS { int count = 1; } { while (count <= max_num) { print(\"Cuenta : \", count); count -> count + 1; }; count; }; } }")))
(display "\n")

; P72 - Factorial con while dentro de un procedimiento, con LOCALS.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc factorial = lambda (int num) { return LOCALS { int result = 1; int i = 1; } { while (i <= num) { result -> result * i; i -> i + 1; }; result; }; } } PROGRAM { proc main () { return factorial(5); } }")))
(display "\n")

; P73 - Si la condicion es falsa desde el principio, el cuerpo no se ejecuta.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = 10; } { while (x < 5) { x -> 0; }; x; }; } }")))
(display "\n")

; P74 - La condicion puede ser una variable bool que el cuerpo cambia.
; Resultado: 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { bool seguir = True; int vueltas = 0; } { while (seguir) { vueltas -> vueltas + 1; seguir -> vueltas < 3; }; vueltas; }; } }")))
(display "\n")

; P75 - Como la asignacion, el while solo causa efectos y devuelve 1. Si es
; la ultima instruccion del BLOCK, ese 1 es el resultado.
; Resultado: 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { while (False) { 5; } }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  FOR
;; ---------------------------------------------------------------------------

; P76 - El programa de iteracion completo del enunciado: un while que cuenta
; hasta max_num y un factorial hecho con for.
; Resultado: Cuenta : 1 ... Cuenta : 5, El factorial de 5 es: 120 y despues 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int max_num = 5; proc factorial = lambda (int num) { return LOCALS { int result = 1; int i = 1; } { for (i -> 1; i <= num; i -> i + 1) { result -> result * i; }; result; }; } } PROGRAM { proc main () { return LOCALS { int count = 1; int fact = 0; } { while (count <= max_num) { print(\"Cuenta : \", count); count -> count + 1; }; fact -> factorial(5); print(\"El factorial de 5 es: \", fact); }; } }")))
(display "\n")

; P77 - El ejemplo for del adendo: resultado = 1 * 2 * 3 * 4 * 5.
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int resultado = 1; int i = 1; } { for (i -> 1; i <= 5; i -> i + 1) { resultado -> resultado * i; }; resultado; }; } }")))
(display "\n")

; P78 - Orden del for: el cuerpo se ejecuta antes de la actualizacion, asi
; que muestra i = 1, 2 y 3, y al salir i quedo en 4.
; Resultado: i = 1, i = 2, i = 3 y despues 4
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int i = 0; } { for (i -> 1; i <= 3; i -> i + 1) { print(\"i = \", i); }; i; }; } }")))
(display "\n")

; P79 - Si la condicion es falsa desde la primera evaluacion, el cuerpo no se
; ejecuta, pero la inicializacion si (una vez): i = 10 y x sigue en 0.
; Resultado: 10
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int i = 0; int x = 0; } { for (i -> 10; i < 5; i -> i + 1) { x -> 99; }; i + x; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  SWITCH
;; ---------------------------------------------------------------------------

; P80 - El ejemplo switch del enunciado con color = "rojo".
; Resultado: Detente
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string color = \"rojo\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { \"Detente\" } case \"amarillo\": { \"Precaucion\" } case \"verde\": { \"Sigue\" } default: { \"Color desconocido\" } }; } }")))
(display "\n")

; P81 - Si ningun case coincide, se ejecuta el default.
; Resultado: Color desconocido
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string color = \"azul\"; } PROGRAM { proc main () { return switch color { case \"rojo\": { \"Detente\" } case \"amarillo\": { \"Precaucion\" } case \"verde\": { \"Sigue\" } default: { \"Color desconocido\" } }; } }")))
(display "\n")

; P82 - switch con numeros: compara igual que ==, asi que 2.0 coincide con el case 2.
; Resultado: dos
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float opcion = 2.0; } PROGRAM { proc main () { return switch opcion { case 1: { \"uno\" } case 2: { \"dos\" } default: { \"otro\" } }; } }")))
(display "\n")

; P83 - Solo se ejecuta el bloque de la primera coincidencia: hay dos case 2,
; pero solo sale el print del primero.
; Resultado: primero  y despues primero
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int x = 2; } PROGRAM { proc main () { return switch x { case 1: { print(\"uno\") } case 2: { print(\"primero\") } case 2: { print(\"segundo\") } default: { print(\"otro\") } }; } }")))
(display "\n")

; P84 - switch dentro de un procedimiento, con un BLOCK en un case para
; ejecutar varias instrucciones.
; Resultado: Avance  y despues 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc semaforo = lambda (string c) { return switch c { case \"verde\": { BLOCK { print(\"Avance\"); 1; } } default: { 0 } }; } } PROGRAM { proc main () { return semaforo(\"verde\"); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  INSTANCIAS SAT: ESTRUCTURA DE DATOS Y TIPO sat
;; ---------------------------------------------------------------------------

; P85 - La instancia satisfactible del enunciado, guardada en una variable sat:
; al evaluarla queda la estructura instancia-sat, con el numero de variables
; y una lista de literales por clausula.
; Resultado: #(struct:una-instancia-sat 4 ((1 -2 3 4) (-2 3) (-1 -2 -3) (3 4) (2)))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main () { return x; } }")))
(display "\n")

; P86 - Es una estructura de datos, no una cadena: instancia-sat? la reconoce.
; Resultado: #(struct:una-instancia-sat 2 ((1 2) (-1) (-2)))  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return x; } }")))
(display "\n")
(mostrar-valor (instancia-sat? (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return x; } }"))))
(display "\n")

; P87 - Como valor expresado, una instancia sirve de argumento y de valor de
; retorno de un procedimiento con un parametro sat.
; Resultado: #(struct:una-instancia-sat 1 ((1) (-1)))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc identidad = lambda (sat s) { return s; } } PROGRAM { proc main () { return identidad(FNC 1 ((1) and (-1))); } }")))
(display "\n")

; P88 - Una variable sat se puede modificar con otra instancia SAT.
; Resultado: #(struct:una-instancia-sat 3 ((1 2 3)))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 1 ((1)); } PROGRAM { proc main () { return BLOCK { x -> FNC 3 ((1 or 2 or 3)); x; }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  INSTANCIAS SAT: VALIDACIONES Y solve
;; ---------------------------------------------------------------------------

; P89 - Ejemplo 1 del enunciado: instancia satisfactible. print muestra el
; resultado como en el enunciado y despues sale el mismo valor como lista.
; Resultado: (satisfactible (False True True True))  y despues (satisfactible (False True True True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main () { return print(solve(x)); } }")))
(display "\n")

; P90 - Ejemplo 2 del enunciado: (x or y) and (no x) and (no y) no tiene solucion.
; Resultado: (insatisfactible ())  y despues (insatisfactible ())
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main () { return print(solve(x)); } }")))
(display "\n")

; P91 - solve con la instancia escrita directamente como argumento.
; Resultado: (satisfactible (False True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return solve(FNC 2 ((1 or 2) and (-1))); } }")))
(display "\n")

; P92 - El resultado de solve es un valor void y se puede guardar en una
; variable; solve no modifica la instancia, que sigue igual.
; Resultado: (satisfactible (True))  y despues #(struct:una-instancia-sat 1 ((1)))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 1 ((1)); void resultado = 0; } PROGRAM { proc main () { return BLOCK { resultado -> solve(x); print(resultado); x; }; } }")))
(display "\n")

; P93 - Validaciones que si pasan: una misma variable aparece varias veces,
; incluso con signos diferentes, y el literal mas alto es n. (1 or -1) siempre
; es verdadera y (3) obliga a que la variable 3 sea True.
; Resultado: (satisfactible (True True True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { sat x = FNC 3 ((1 or -1) and (3) and (3 or -2)); } PROGRAM { proc main () { return solve(x); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  TIPOS COMPUESTOS
;; ---------------------------------------------------------------------------
;; Como los literales todavia no estan, P94-P98 llaman directamente a
;; validar-tipo con valores armados como los va a guardar el interpretador:
;; listas de Racket, crear-vector y crear-diccionario.

; P94 - list<int> acepta una lista de enteros.
; Resultado: (1 2 3)
(mostrar-valor (validar-tipo (tipo-lista (tipo-entero)) (list 1 2 3) 'nums))
(display "\n")

; P95 - vector<float> acepta un vector cuyos elementos son numeros, como
; vector<float> nums4 = [1.5, 2.3, 3.8]; del enunciado.
; Al pasar la validacion, el vector guarda su tipo (float) en la casilla.
; Resultado: [1.5, 2.3, 3.8]
(mostrar-valor (validar-tipo (tipo-vector (tipo-flotante)) (crear-vector (list 1.5 2.3 3.8)) 'nums4))
(display "\n")

; P96 - dict<string, int> acepta los pares del enunciado {"Juan": 25, "Ana": 30}.
; Al pasar la validacion, el diccionario guarda sus tipos (string e int).
; Resultado: {Juan: 25, Ana: 30}
(mostrar-valor (validar-tipo (tipo-diccionario (tipo-cadena) (tipo-entero))
                             (crear-diccionario (list (list "Juan" 25) (list "Ana" 30))) 'edades))
(display "\n")

; P97 - dict<string, void> acepta valores de cualquier tipo, como
; dict<string, void> datos = {"Nombre": "Juan", "Edad": 40, "Casado": True}; del enunciado.
; Resultado: {Nombre: Juan, Edad: 40, Casado: True}
(mostrar-valor (validar-tipo (tipo-diccionario (tipo-cadena) (tipo-void))
                             (crear-diccionario (list (list "Nombre" "Juan") (list "Edad" 40) (list "Casado" #t))) 'datos))
(display "\n")

; P98 - Tipos compuestos dentro de otros: list<list<int>>.
; Resultado: ((1 2) () (3))
(mostrar-valor (validar-tipo (tipo-lista (tipo-lista (tipo-entero))) (list (list 1 2) (list) (list 3)) 'matriz))
(display "\n")

; P99 - En un programa: el resultado de solve es una lista, asi que se puede
; guardar en una variable list<void>.
; Resultado: (satisfactible (True))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> r = solve(FNC 1 ((1))); } PROGRAM { proc main () { return r; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  LISTAS (adendo 5 del enunciado)
;; ---------------------------------------------------------------------------

; P100 - El literal de lista del enunciado: list<int> nums1 = (1, 2, 3);
; Resultado: (1 2 3)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums1 = (1, 2, 3); } PROGRAM { proc main () { return nums1; } }")))
(display "\n")

; P101 - Los elementos son expresiones y list<float> acepta decimales, como
; list<float> nums2 = (1.5, 2.3, 3.8); del enunciado.
; Resultado: ((1.5 2.3 3.8) (5 6))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<float> nums2 = (1.5, 2.3, 3.8); int a = 2; } PROGRAM { proc main () { return (nums2, (a + 3, a * 3)); } }")))
(display "\n")

; P102 - 5.0.1 empty y 5.0.2 empty?: empty?(empty) da True y empty?((1, 2, 3)) da False.
; Resultado: (() True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = empty; } PROGRAM { proc main () { return (nums, empty?(empty), empty?((1, 2, 3))); } }")))
(display "\n")

; P103 - 5.0.3 make-list: nums = make-list(1, empty); y despues
; nums = make-list(2, nums); da (2 1).
; Resultado: (2 1)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = make-list(1, empty); } PROGRAM { proc main () { return BLOCK { nums -> make-list(2, nums); nums; }; } }")))
(display "\n")

; P104 - 5.0.4 list?: list?(empty) da True y list?(42) da False; una instancia
; SAT tampoco es una lista.
; Resultado: (True False False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (list?(empty), list?(42), list?(FNC 1 ((1)))); } }")))
(display "\n")

; P105 - 5.0.5 head y 5.0.6 tail con nums = (10, 20, 30).
; Resultado: (10 (20 30))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return (head(nums), tail(nums)); } }")))
(display "\n")

; P106 - 5.0.7 append: a = (1, 2) y b = (3, 4) dan (1 2 3 4).
; Resultado: (1 2 3 4)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> a = (1, 2); list<int> b = (3, 4); } PROGRAM { proc main () { return append(a, b); } }")))
(display "\n")

; P107 - 5.0.8 ref-list y 5.0.9 length con nums = (10, 20, 30).
; Resultado: (20 3)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return (ref-list(nums, 1), length(nums)); } }")))
(display "\n")

; P108 - 5.0.10 Las listas son inmutables: make-list, tail y append dan
; listas nuevas y la original no cambia.
; Resultado: (0 1 2), (2), (1 2 1 2)  y despues (1 2)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<int> a = (1, 2); } PROGRAM { proc main () { return BLOCK { print(make-list(0, a)); print(tail(a)); print(append(a, a)); a; }; } }")))
(display "\n")

; P109 - Listas de un solo elemento (con make-list, porque (5) es el 5
; agrupado), listas de listas y print con booleanos.
; Resultado: ((5) ((1 2) (3)))  y  (True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<list<int>> m = ((1, 2), make-list(3, empty)); } PROGRAM { proc main () { return BLOCK { print((True, False)); (make-list(5, empty), m); }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  VECTORES (adendo 7 del enunciado)
;; ---------------------------------------------------------------------------
;; print muestra los vectores como en el enunciado, entre corchetes y con
;; comas: [10, 20, 30]. Por eso cada prueba muestra el vector con print y
;; devuelve un valor corto.

; P110 - Los literales de vector del enunciado:
; vector<int> nums3 = [1, 2, 3];  y  vector<float> nums4 = [1.5, 2.3, 3.8];
; Resultado: [1, 2, 3] [1.5, 2.3, 3.8]  y despues 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> nums3 = [1, 2, 3]; vector<float> nums4 = [1.5, 2.3, 3.8]; } PROGRAM { proc main () { return BLOCK { print(nums3, \" \", nums4); ref-vector(nums3, 2); }; } }")))
(display "\n")

; P111 - 7.0.1 vector?: vector?(v) da True y vector?(42) da False; una lista
; no es un vector.
; Resultado: (True False False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return (vector?(v), vector?(42), vector?((1, 2))); } }")))
(display "\n")

; P112 - 7.0.2 make-vector(n): las posiciones se inician segun el tipo
; declarado: 0 para int y False para bool.
; Resultado: [0, 0, 0] [False, False]  y despues 3
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = make-vector(3); vector<bool> b = make-vector(2); } PROGRAM { proc main () { return BLOCK { print(v, \" \", b); length((ref-vector(v, 0), ref-vector(v, 1), ref-vector(v, 2))); }; } }")))
(display "\n")

; P113 - 7.0.3 ref-vector: v = [10, 20, 30] y ref-vector(v, 1) da 20.
; Resultado: 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return ref-vector(v, 1); } }")))
(display "\n")

; P114 - 7.0.4 set-vector: set-vector(v, 1, 50); ref-vector(v, 1) da 50.
; Resultado: [10, 50, 30]  y despues 50
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return BLOCK { set-vector(v, 1, 50); print(v); ref-vector(v, 1); }; } }")))
(display "\n")

; P115 - 7.0.5 append-vector: append-vector(v, 40) deja [10, 20, 30, 40].
; Resultado: [10, 20, 30, 40]  y despues 40
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return BLOCK { append-vector(v, 40); print(v); ref-vector(v, 3); }; } }")))
(display "\n")

; P116 - 7.0.6 delete-val-vector: delete-val-vector(v, 1) deja [10, 30, 40].
; Resultado: [10, 30, 40]  y despues 30
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return BLOCK { delete-val-vector(v, 1); print(v); ref-vector(v, 1); }; } }")))
(display "\n")

; P117 - 7.0.7 insert-val-vector: insert-val-vector(v, 1, -5) deja
; [10, -5, 20, 30, 40]; con la posicion igual al tamano, queda al final.
; Resultado: [10, -5, 20, 30, 40], [10, -5, 20, 30, 40, 50]  y despues -5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return BLOCK { insert-val-vector(v, 1, -5); print(v); insert-val-vector(v, 5, 50); print(v); ref-vector(v, 1); }; } }")))
(display "\n")

; P118 - 7.0.8 Los vectores son mutables y las operaciones "modifican
; directamente el vector recibido": un procedimiento que recibe v y le hace
; set-vector cambia el mismo vector.
; Resultado: [99, 20]  y despues 99
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20]; proc poner = lambda (vector<int> w) { return set-vector(w, 0, 99); } } PROGRAM { proc main () { return BLOCK { poner(v); print(v); ref-vector(v, 0); }; } }")))
(display "\n")

; P119 - vector<void> acepta valores de cualquier tipo, como dice el enunciado
; ("excepto cuando se utiliza el tipo de dato void"); un vector puede empezar vacio.
; Resultado: [1, hola, True]  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<void> v = []; } PROGRAM { proc main () { return BLOCK { append-vector(v, 1); append-vector(v, \"hola\"); append-vector(v, True); print(v); ref-vector(v, 2); }; } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  DICCIONARIOS (adendo 6 del enunciado)
;; ---------------------------------------------------------------------------
;; print muestra los diccionarios entre llaves, con cada par como clave: valor.

; P120 - El literal del enunciado: dict<string, int> edades = {"Juan": 25, "Ana": 30};
; Resultado: {Juan: 25, Ana: 30}  y despues 30
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return BLOCK { print(edades); ref-dict(edades, \"Ana\"); }; } }")))
(display "\n")

; P121 - dict<string, void> acepta valores de cualquier tipo, como
; dict<string, void> datos = {"Nombre": "Juan", "Edad": 40, "Casado": True}; del enunciado.
; Resultado: {Nombre: Juan, Edad: 40, Casado: True}  y despues 40
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, void> datos = {\"Nombre\": \"Juan\", \"Edad\": 40, \"Casado\": True}; } PROGRAM { proc main () { return BLOCK { print(datos); ref-dict(datos, \"Edad\"); }; } }")))
(display "\n")

; P122 - 6.0.1 create-dict() y 6.0.2 dict?: dict?(d) da True y dict?(42) da False.
; Resultado: {}  y despues (True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { print(d); (dict?(d), dict?(42)); }; } }")))
(display "\n")

; P123 - 6.0.3 ref-dict: set-dict(d, "edad", 34); ref-dict(d, "edad") da 34.
; Resultado: 34
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { set-dict(d, \"edad\", 34); ref-dict(d, \"edad\"); }; } }")))
(display "\n")

; P124 - 6.0.4 set-dict: con 34 y despues 35, la clave queda con 35.
; Resultado: {edad: 35}  y despues 35
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { set-dict(d, \"edad\", 34); set-dict(d, \"edad\", 35); print(d); ref-dict(d, \"edad\"); }; } }")))
(display "\n")

; P125 - 6.0.5 keys y 6.0.6 values: las claves y los valores, en el orden
; correspondiente; keys-dict y values-dict hacen lo mismo.
; Resultado: ((Juan Ana) (25 30) (Juan Ana) (25 30))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return (keys(d), values(d), keys-dict(d), values-dict(d)); } }")))
(display "\n")

; P126 - append-dict agrega un par nuevo al final.
; Resultado: {Juan: 25, Ana: 30, Luis: 18}  y despues 18
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main () { return BLOCK { append-dict(d, \"Luis\", 18); print(d); ref-dict(d, \"Luis\"); }; } }")))
(display "\n")

; P127 - make-dict crea un diccionario "con claves y valores especificos".
; Resultado: {Juan: 25, Ana: 30}  y despues 25
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = make-dict((\"Juan\", \"Ana\"), (25, 30)); } PROGRAM { proc main () { return BLOCK { print(d); ref-dict(d, \"Juan\"); }; } }")))
(display "\n")

; P128 - Los valores son mutables a traves de las claves: un procedimiento que
; recibe el diccionario y le hace set-dict cambia el mismo diccionario.
; Resultado: {Juan: 26}  y despues 26
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25}; proc cumplir = lambda (dict<string, int> e) { return set-dict(e, \"Juan\", ref-dict(e, \"Juan\") + 1); } } PROGRAM { proc main () { return BLOCK { cumplir(d); print(d); ref-dict(d, \"Juan\"); }; } }")))
(display "\n")

; P129 - Claves de tipo int, un diccionario adentro de un if y un diccionario
; vacio con {}: la "{" no choca con las llaves de los bloques.
; Resultado: (dos 0)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<int, string> numeros = {1: \"uno\", 2: \"dos\"}; } PROGRAM { proc main () { return (ref-dict(numeros, 2), length(keys(if (False) { {1: 1} } else { {} }))); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  TIPOS DE LOS ARGUMENTOS AL INVOCAR UN PROCEDIMIENTO
;; ---------------------------------------------------------------------------
;; Cada parametro es una variable nueva cuyo valor inicial es el argumento,
;; asi que validar-argumentos lo revisa con validar-tipo, como una declaracion.

; P130 - Un parametro float recibe enteros, igual que  const float valor2 = 20;
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc area = lambda (float b, float h) { return ((b * h) / 2); } } PROGRAM { proc main () { return area(3, 4); } }")))
(display "\n")

; P131 - Un parametro void no se valida: recibe un numero y despues una cadena.
; Resultado: (5 hola)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc mismo = lambda (void x) { return x; } } PROGRAM { proc main () { return (mismo(5), mismo(\"hola\")); } }")))
(display "\n")

; P132 - Un parametro list<int> recibe una lista de enteros, en cada llamada
; recursiva.
; Resultado: 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumar = lambda (list<int> l) { return if (empty?(l)) { 0 } else { head(l) + sumar(tail(l)) }; } } PROGRAM { proc main () { return sumar((1, 2, 3)); } }")))
(display "\n")

; P133 - Un parametro sat recibe una instancia SAT.
; Resultado: (satisfactible (True False))
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc resolver = lambda (sat s) { return solve(s); } } PROGRAM { proc main () { return resolver(FNC 2 ((1) and (-2))); } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;;  OPERACIONES Y PRECEDENCIA
;; ---------------------------------------------------------------------------
;; Las operaciones se escriben como en el enunciado: con el guion para la
;; resta y sin parentesis obligatorios. El * y el / se hacen antes que el +
;; y el -, y estos antes que los relacionales.

; P134 - Precedencia: en 2 + 3 * 4 la multiplicacion se hace primero; con
; parentesis, (2 + 3) * 4, primero la suma.
; Resultado: 14  y despues 20
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { print(2 + 3 * 4); (2 + 3) * 4; }; } }")))
(display "\n")

; P135 - Dentro de un mismo nivel se opera de izquierda a derecha:
; 10 - 4 - 3 es (10 - 4) - 3 y 100 / 10 / 4 es (100 / 10) / 4.
; Resultado: 3  y despues 2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { print(10 - 4 - 3); 100 / 10 / 4; }; } }")))
(display "\n")

; P136 - El area del ejemplo de LOCALS del enunciado: area -> base * height / 2.
; Resultado: 25
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int base = 10; int height = 5; proc triangle = lambda (int base, int height) { return LOCALS { int area = 0; } { area -> base * height / 2; area; }; } } PROGRAM { proc main () { return triangle(base, height); } }")))
(display "\n")

; P137 - El menos unario: -5 + 3, la resta 4-5 escrita sin espacios,
; 4 - -5 y -x con un flotante.
; Resultado: -2 -1 9  y despues -2.5
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { float x = 2.5; } PROGRAM { proc main () { return BLOCK { print(-5 + 3, \" \", 4-5, \" \", 4 - -5); -x; }; } }")))
(display "\n")

; P138 - Relacionales con operaciones a cada lado: primero se hacen las
; operaciones y despues se compara, como en if (edad >= 18) del enunciado.
; Resultado: True True  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 17; int n = 6; } PROGRAM { proc main () { return BLOCK { print(edad + 1 >= 18, \" \", n * 2 == n + n); n - 1 < n; }; } }")))
(display "\n")

; P139 - La asignacion escrita como en el enunciado, con y sin espacios:
; a ->9; b->True.
; Resultado: 9 True  y despues True
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 5; bool b = False; } PROGRAM { proc main () { return BLOCK { a ->9; b->True; print(a, \" \", b); }; } }")))
(display "\n")

; P140 - Las dos primitivas de cadenas del enunciado juntas: longitud de lo
; que da concatenar.
; Resultado: Hola Robinson  y despues 13
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { proc main () { return LOCALS { string saludo = concatenar(\"Hola \", nombre); } { print(saludo); longitud(saludo); }; } }")))
(display "\n")

; P141 - El programa de iteracion del enunciado escrito tal cual: despues de
; la } del while y del for no hay ";".                             [WHILE] [FOR]
; Resultado: Cuenta : 1 ... Cuenta : 5, El factorial de 5 es: 120  y despues 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int max_num = 5; proc factorial = lambda (int num) { return LOCALS { int result = 1; int i = 1; } { for (i -> 1; i <= num; i -> i + 1) { result -> result * i; } result; }; } } PROGRAM { proc main () { return LOCALS { int count = 1; int fact = 0; } { while (count <= max_num) { print(\"Cuenta : \", count); count -> count + 1; } fact -> factorial(5); print(\"El factorial de 5 es: \", fact); }; } }")))
(display "\n")

; P142 - El for del adendo escrito tal cual, sin ";" despues de la }.   [FOR]
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int resultado = 1; int i = 1; } { for (i -> 1; i <= 5; i -> i + 1) { resultado -> resultado * i; } resultado; }; } }")))
(display "\n")

; P143 - El while del adendo escrito tal cual, y un while dentro de otro:
; el de adentro tampoco lleva ";".                                 [WHILE]
; Resultado: Iteracion: 0 ... Iteracion: 4  y despues 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int contador = 0; } PROGRAM { proc main () { return LOCALS { int total = 0; int j = 0; } { while (contador < 5) { print(\"Iteracion: \", contador); contador -> contador + 1; } contador -> 0; while (contador < 3) { j -> 0; while (j < 2) { total -> total + 1; j -> j + 1; } contador -> contador + 1; } total; }; } }")))
(display "\n")

; P144 - make-list con un elemento del mismo tipo que los de la lista, en
; cadenas y en booleanos.                                           [LISTAS]
; Resultado: (z a b)  y despues (False True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<string> s = (\"a\", \"b\"); list<bool> b = (True, False); } PROGRAM { proc main () { return BLOCK { print(make-list(\"z\", s)); make-list(False, b); }; } }")))
(display "\n")

; P145 - Un float acepta enteros, igual que en las declaraciones: un entero
; entra en una lista de float y una lista de int se une con una de float.   [LISTAS]
; Resultado: (1 1.5 2.5)  y despues (1 2 1.5 2.5)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<float> f = (1.5, 2.5); } PROGRAM { proc main () { return BLOCK { print(make-list(1, f)); append((1, 2), f); }; } }")))
(display "\n")

; P146 - Una lista vacia se junta con cualquier tipo: es el caso base de las
; funciones recursivas que arman listas.                           [LISTAS] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: (4 3 2 1)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc rango = lambda (int n) { return if (n == 0) { empty } else { make-list(n, rango(n - 1)) }; } } PROGRAM { proc main () { return append(empty, rango(4)); } }")))
(display "\n")

; P147 - Una lista void puede mezclar tipos, asi que make-list y append no la
; revisan.                                                          [LISTAS] [TIPOS COMPUESTOS]
; Resultado: (True 1 dos False False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> l = (1, \"dos\"); } PROGRAM { proc main () { return append(make-list(True, l), (False, False)); } }")))
(display "\n")

; P148 - Una list<void> no se revisa aunque todos sus elementos sean del
; mismo tipo: se mira el tipo con que se declaro la variable, no lo que
; tiene adentro. "a la variables de tipo void no se les debe hacer
; validacion de tipo alguna".                                      [LISTAS] [TIPOS COMPUESTOS]
; Resultado: (a 1 2)  y despues (1 2 x y)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> l = (1, 2); } PROGRAM { proc main () { return BLOCK { print(make-list(\"a\", l)); append(l, (\"x\", \"y\")); }; } }")))
(display "\n")

; P149 - Una list<float> que solo tiene enteros sigue siendo de float, asi
; que acepta un decimal.                                           [LISTAS] [TIPOS COMPUESTOS]
; Resultado: (1.5 1 2)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<float> f = (1, 2); } PROGRAM { proc main () { return make-list(1.5, f); } }")))
(display "\n")

; P150 - Tambien sirve con el tipo de un parametro y con una variable de
; LOCALS que se va cambiando con ->.                               [LISTAS] [PROCEDIMIENTOS] [LOCALS]
; Resultado: (x 1 2)  y despues (a 1 2 True False)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc agregar = lambda (list<void> l) { return make-list(\"x\", l); } } PROGRAM { proc main () { return LOCALS { list<void> l = (1, 2); } { print(agregar((1, 2))); l -> make-list(\"a\", l); l -> append(l, (True, False)); l; }; } }")))
(display "\n")

; P151 - Un make-list o un append dentro de otro conserva el tipo de la
; list<void>, y una variable void que guarda una lista tampoco se revisa.   [LISTAS] [TIPOS COMPUESTOS]
; Resultado: (a 1 1 2)  y despues (z True 3)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { list<void> l = (1, 2); void x = (True, 3); } PROGRAM { proc main () { return BLOCK { print(make-list(\"a\", make-list(1, append(l, empty)))); make-list(\"z\", x); }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  RETURN SIN PUNTO Y COMA
;; ---------------------------------------------------------------------------
;; Los ejemplos de las paginas 3 y 4 del enunciado copiados tal cual, con sus
;; saltos de linea y sus comentarios con %. El return termina en la } del
;; BLOCK o del LOCALS, sin ";".

; P152 - Ejemplo de BLOCK del enunciado (pag. 3), tal cual.          [RETURN] [BLOCK]
; Resultado: escribe Bienvenidos a LogicFusion y Funcion square, y da 100
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n int a = 10;\n proc square = lambda (int x) {\n return BLOCK {\n print(\"Funcion square\");\n x * x;\n }\n }\n } % End of Globals\nPROGRAM{\n proc main() {\n return BLOCK {\n print(\"Bienvenidos a LogicFusion\");\n square(a);\n }\n }\n}")))
(display "\n")

; P153 - Ejemplo de LOCALS del enunciado (pag. 4), tal cual.          [RETURN] [LOCALS]
; Resultado: escribe las dos instrucciones del cuerpo y da 33.6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n float base = 10.5;\n proc triangle = lambda (float base, float height) {\n return LOCALS {\n float area = 0;\n float b = base;\n float h = height;\n } {\n print(\"Esta es la primera instruccion del cuerpo\");\n print(\"Esta es la segunda instruccion y la siguiente es la tercera\");\n area -> base * height / 2;\n area;\n } % end of locals returns the area\n } % end of triangle\n} % End of Globals\nPROGRAM{\n proc main() {\n return triangle(base, 6.4);\n }\n}")))
(display "\n")

; P154 - Ejemplo de iteracion del enunciado (pag. 4), tal cual.       [RETURN] [WHILE] [FOR]
; Resultado: escribe Cuenta: 1 hasta Cuenta: 5 y El factorial de 5 es: 120, y da 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n int max_num = 5;\n proc factorial = lambda (int num) {\n return LOCALS {\n int result = 1;\n int i = 1;\n } {\n for (i ->1; i <= num; i -> i+1) {\n result -> result * i;\n }\n result; % Retorna el factorial\n } % End of locals\n } % End factorial\n} % End globals\n\nPROGRAM {\n proc main() {\n return LOCALS {\n int count = 1;\n int fact = 0;\n } {\n while (count <= max_num) {\n print(\"Cuenta: \", count);\n count -> count + 1;\n }\n\n fact -> factorial(5);\n print(\"El factorial de 5 es: \", fact);\n } % End of locals\n } % end of main\n} % end of Program")))
(display "\n")

; P155 - La forma general  { return <cuerpo> }  sin ";", en un proc, en un
; lambda que se devuelve, en un proc de LOCALS y en main.            [RETURN] [PROCEDIMIENTOS] [LOCALS]
; Resultado: 9  y despues 15  y despues 24
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc cuadrado = lambda (int x) { return x * x } proc sumador = lambda (int n) { return lambda (int m) { return n + m } } } PROGRAM { proc main () { return LOCALS { proc triple = lambda (int x) { return x * 3 } } { print(cuadrado(3)); print(sumador(10)(5)); triple(8); } } }")))
(display "\n")

; P156 - Con ";" y sin ";" se pueden mezclar en el mismo programa, y la
; recursion funciona igual.                                          [RETURN] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc uno = lambda () { return 1; } proc fact = lambda (int n) { return if (n == 0) { uno() } else { n * fact(n - 1) } } } PROGRAM { proc main () { return fact(5); } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  RETURN DENTRO DE LAS RAMAS DEL IF
;; ---------------------------------------------------------------------------
;; El cuerpo de un proc puede ser un if con un return en cada rama, como el
;; factorial recursivo del adendo (pag. 11).

; P157 - Factorial recursivo del adendo (pag. 11), tal cual, con sus saltos de
; linea. El resultado se guarda en una variable de LOCALS.          [RETURN] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n proc factorial = lambda (int n) {\n if (n <= 1) {\n return 1;\n } else {\n return (n * factorial(n - 1));\n }\n }\n} PROGRAM { proc main () { return LOCALS { int resultado = factorial(5); } { resultado; }; } }")))
(display "\n")

; P158 - Un if dentro de la rama del else: cada rama tiene su return. Los
; return tambien pueden ir sin ";".                                  [RETURN] [CONDICIONALES]
; Resultado: escribe positivo y cero, y da negativo
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc signo = lambda (int n) { if (n > 0) { return \"positivo\" } else { if (n == 0) { return \"cero\" } else { return \"negativo\" } } } } PROGRAM { proc main () { return BLOCK { print(signo(3)); print(signo(0)); signo(-2); }; } }")))
(display "\n")

; P159 - main tambien puede tener un if con un return en cada rama, como el
; ejemplo de la edad del adendo.                                     [RETURN] [CONDICIONALES]
; Resultado: Mayor de edad
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { if (edad >= 18) { return \"Mayor de edad\"; } else { return \"Menor de edad\"; } } }")))
(display "\n")

; P160 - Recursion mutua con if y return en las ramas, en procs de LOCALS, y
; un lambda guardado en una variable con el mismo cuerpo.            [RETURN] [LOCALS] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: True  y despues 7
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { void abs = lambda (int x) { if (x < 0) { return -x; } else { return x; } }; proc par = lambda (int n) { if (n == 0) { return True; } else { return impar(n - 1); } } proc impar = lambda (int n) { if (n == 0) { return False; } else { return par(n - 1); } } } { print(par(4)); abs(-7); }; } }")))
(display "\n")

; P161 - La rama puede devolver un BLOCK, y la recursion llega a 1000 niveles
; igual que con  return if (...) { ... } else { ... }.               [RETURN] [BLOCK] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: escribe rama si, da 20  y despues 1000
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { if (n > 0) { return BLOCK { print(\"rama si\"); n * 10; } } else { return 0; } } proc cuenta = lambda (int n) { if (n == 0) { return 0; } else { return 1 + cuenta(n - 1); } } } PROGRAM { proc main () { return BLOCK { print(f(2)); cuenta(1000); }; } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  DECLARACIONES EN CUALQUIER ORDEN
;; ---------------------------------------------------------------------------
;; En GLOBALS y en LOCALS las variables, constantes y proc se escriben en
;; cualquier orden, y una variable puede llamar un proc del mismo bloque.

; P162 - Los dos ejemplos del adendo (pag. 11), tal cual, con sus saltos de
; linea: int resultado va despues del proc y lo llama.               [PROCEDIMIENTOS] [VARIABLES]
; Resultado: 16  y despues 120
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n proc cuadrado = lambda (int x) {\n return x * x;\n }\n int resultado = cuadrado(4);\n} PROGRAM { proc main () { return resultado; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n proc factorial = lambda (int n) {\n if (n <= 1) {\n return 1;\n } else {\n return (n * factorial(n - 1));\n }\n }\n int resultado = factorial(5);\n} PROGRAM { proc main () { return resultado; } }")))
(display "\n")

; P163 - En LOCALS una variable llama un proc del mismo LOCALS, escrito
; antes o despues de ella: "variables locales (tambien funciones)". [LOCALS] [PROCEDIMIENTOS]
; Resultado: 8  y despues 8
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc doble = lambda (int x) { return x * 2; } int r = doble(4); int s = triple(0) + 8; proc triple = lambda (int x) { return x * 3; } } { print(r); s; }; } }")))
(display "\n")

; P164 - Un proc usa una variable escrita despues de el, y dos proc con
; recursion mutua tienen una variable en medio.                      [PROCEDIMIENTOS RECURSIVOS] [VARIABLES]
; Resultado: escribe 42 y False, y da 1
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda () { return base * 2; } int base = 21; proc par = lambda (int n) { if (n == 0) { return True; } else { return impar(n - 1); } } int k = 7; proc impar = lambda (int n) { if (n == 0) { return False; } else { return par(n - 1); } } } PROGRAM { proc main () { return BLOCK { print(f()); print(par(k)); 1; }; } }")))
(display "\n")

; P165 - Las variables siguen en orden: cada una ve las anteriores, una
; variable de LOCALS puede usar la de afuera con el mismo nombre, y un proc
; que cambia una variable se puede llamar al declarar otra.          [VARIABLES] [LOCALS] [ASIGNACION]
; Resultado: 11  y despues 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; int c = 0; proc inc = lambda () { return c -> c + 1; } int x = inc(); int y = inc(); } PROGRAM { proc main () { return BLOCK { print(LOCALS { int a = a + 10; } { a; }); c; }; } }")))
(display "\n")

; P166 - Una const escrita despues del proc que la usa, y un vector que un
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
;; por ";" y da el valor de la ultima.

; P167 - Los tres ejemplos del adendo (pag. 10), tal cual, con sus saltos
; de linea: el if, el if anidado y el switch.                        [CONDICIONALES] [SWITCH]
; Resultado: Mayor de edad,  Adolescente  y despues Detente
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nint edad = 20;\n} PROGRAM { proc main () {\nreturn if (edad >= 18) {\n    \"Mayor de edad\"\n} else {\n    \"Menor de edad\"\n}\n} }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nint edad = 15;\n} PROGRAM { proc main () {\nreturn if (edad < 13) {\n    \"Nino\"\n} else {\n    if (edad < 18) {\n        \"Adolescente\"\n    } else {\n        \"Adulto\"\n    }\n}\n} }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nstring color = \"rojo\";\n} PROGRAM { proc main () {\nreturn switch color {\n    case \"rojo\": {\n        \"Detente\"\n    }\n    case \"amarillo\": {\n        \"Precaucion\"\n    }\n    case \"verde\": {\n        \"Sigue\"\n    }\n    default: {\n        \"Color desconocido\"\n    }\n}\n} }")))
(display "\n")

; P168 - Una rama con varias expresiones da el valor de la ultima, con o
; sin ";" al final, y solo se ejecuta la rama elegida.               [CONDICIONALES]
; Resultado: escribe rama si, da Mayor de edad,  escribe si  y da 2
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int edad = 20; } PROGRAM { proc main () { return if (edad >= 18) { print(\"rama si\"); \"Mayor de edad\" } else { \"Menor de edad\" }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (False) { print(\"no\"); 1; } else { print(\"si\"); 2; }; } }")))
(display "\n")

; P169 - En una rama se puede asignar y despues usar el nuevo valor, y la
; rama puede terminar en otro if.                                    [CONDICIONALES] [ASIGNACION]
; Resultado: 22  y despues escribe mayor a 5 y da mayor a 6
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return if (a > 5) { 100 } else { a -> a + 10; a * 2 }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { int x = 7; } PROGRAM { proc main () { return if (x > 5) { print(\"mayor a 5\"); if (x > 6) { \"mayor a 6\" } else { \"6\" } } else { \"chico\" }; } }")))
(display "\n")

; P170 - En el switch cada case y el default tienen varias expresiones, y
; solo se ejecutan las del case que coincide.                        [SWITCH]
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
;; (lo que dan las comparaciones) tambien sirven. Otro valor da error (X84-X87).

; P171 - Condiciones con numeros y booleanos: 0 y 0.0 son falsos, un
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
;; El enunciado (pag. 2 y 3) sugiere usar las funciones "como un tipo de dato
;; mas" y dice que "pueden ser definidas como valores de tipo proc". proc es
;; un tipo: sirve para declarar, para los parametros de un lambda y adentro
;; de un tipo compuesto, y validar-tipo revisa que el valor sea un
;; procedimiento.

; P172 - Un proc que vale otro proc, escrito antes o despues de el, con y
; sin ";", y un proc que vale lo que devuelve otro proc.             [PROCEDIMIENTOS] [TIPOS]
; Resultado: 2,  6  y despues 15
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc g = f; proc f = lambda (int x) { return x + 1; } } PROGRAM { proc main () { return g(1); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x * 2; } proc g = f int a = 3 } PROGRAM { proc main () { return g(a); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc sumador = lambda (int a) { return lambda (int b) { return a + b; }; } proc sumar10 = sumador(10); } PROGRAM { proc main () { return sumar10(5); } }")))
(display "\n")

; P173 - Parametros de tipo proc: uno, dos, y un lambda escrito en la
; llamada.                                                          [PROCEDIMIENTOS] [TIPOS DE LOS ARGUMENTOS]
; Resultado: 5,  11  y despues 36
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x + 1; } proc aplicar = lambda (proc h, int y) { return h(y); } } PROGRAM { proc main () { return aplicar(f, 4); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc componer = lambda (proc f, proc g, int x) { return f(g(x)); } proc inc = lambda (int x) { return x + 1; } proc doble = lambda (int x) { return x * 2; } } PROGRAM { proc main () { return componer(inc, doble, 5); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc aplicar = lambda (proc h, int y) { return h(y); } } PROGRAM { proc main () { return aplicar(lambda (int z) { return z * z; }, 6); } }")))
(display "\n")

; P174 - Un proc se puede cambiar por otro con ->, guardar en una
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

; P175 - El ejemplo de GLOBALS del enunciado (pag. 2), tal cual, con sus
; saltos de linea.                                                  [PROGRAMA] [PROCEDIMIENTOS]
; Resultado: 100
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\n   int a = 10;\n   float pi = 3.1415;\n   string nombre = \"Robinson\";\n   bool docente? = True;\n   void sinTipo = 5;\n   list<int> nums1 = (1, 2, 3);\n   list<float> nums2 = (1.5, 2.3, 3.8);\n   vector<int> nums3 = [1, 2, 3];\n   vector<float> nums4 = [1.5, 2.3, 3.8];\n   const int valor = 10;\n   const float valor2 = 20;\n   dict<string, int> edades = {\"Juan\": 25,\n       \"Ana\": 30};\n   dict<string, void> datos = {\"Nombre\": \"\n       Juan\", \"Edad\": 40, \"Casado\": True};\n\n   proc square = lambda (int x) {\n      return x * x;\n   }\n\n} PROGRAM{\n\n   proc main() {\n      return square(a);\n   }\n}")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  values Y keys COMO NOMBRES
;; ---------------------------------------------------------------------------
;; El enunciado usa values como nombre de una variable
;; (vector<float> values = [1.0, 2.5, 3.8]; en la pag. 2) y tambien keys(dic)
;; y values(dic) como operaciones de los diccionarios (adendo 6). keys y
;; values son procedimientos del ambiente-inicial, asi que una declaracion
;; con ese nombre los tapa, como cualquier variable de afuera.

; P176 - El ejemplo de la pag. 2 con values como nombre de un vector, y una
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

; P177 - keys(d) y values(d) del adendo 6 siguen funcionando: con set-dict,
; dentro de un proc, y con values-dict cuando values es un vector.   [DICCIONARIOS]
; Resultado: escribe (edad peso) y da (34 70),  (a b)  y despues (5)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main () { return BLOCK { set-dict(d, \"edad\", 34); set-dict(d, \"peso\", 70); print(keys(d)); values(d); }; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { proc claves = lambda (dict<string, int> d) { return keys(d); } } PROGRAM { proc main () { return claves({\"a\": 1, \"b\": 2}); } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { vector<float> values = [1.0]; dict<string, int> d = {\"x\": 5}; } PROGRAM { proc main () { return values-dict(d); } }")))
(display "\n")

;; ---------------------------------------------------------------------------
;;  ASIGNACION CON =
;; ---------------------------------------------------------------------------
;; En la seccion de operaciones la asignacion se escribe con -> y en el
;; adendo 5 (pag. 7) con = (nums = make-list(2, nums);). Las dos formas hacen
;; lo mismo: cambian el valor de la variable y la expresion da 1. El == sigue
;; siendo la comparacion.

; P178 - El ejemplo del adendo 5 (pag. 7) tal cual, con nums en LOCALS y
; con nums en GLOBALS.                                              [ASIGNACION] [LISTAS]
; Resultado: (2 1)  y despues (2 1)
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS {\nlist<int> nums = make-list(1, empty);\n} {\nnums = make-list(2, nums);\nnums;\n}; } }")))
(display "\n")
(mostrar-valor (evaluar-programa (scan&parse "GLOBALS {\nlist<int> nums = make-list(1, empty);\n} PROGRAM { proc main () { return BLOCK {\nnums = make-list(2, nums);\nnums;\n}; } }")))
(display "\n")

; P179 - = en un BLOCK junto con ->, en el for y el while, en una rama del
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
;;  RESULTADO DE main COMO EN EL ENUNCIADO
;; ---------------------------------------------------------------------------
;; En los adendos el resultado se escribe # True, # False, [10, 30, 40] y
;; (2 1). Lo que devuelve main se muestra con mostrar-valor, como print, y no
;; como lo guarda Racket (#t, #f o la estructura del vector).

; P180 - Los ejemplos de los adendos que dan un booleano, tal cual: empty?,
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

; P181 - main devuelve un vector o un diccionario: los ejemplos del adendo 7
; (pag. 9) tal cual, un vector vacio y el diccionario edades de la pag. 2. [VECTORES] [DICCIONARIOS]
; Resultado: [10, 30, 40],  [10, -5, 20, 30, 40],  [10, 20, 30, 40],  [0, 0, 0],
;            [],  {Juan: 25, Ana: 30}  y despues {}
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
;; Un error detiene el archivo, por eso estas pruebas quedan dentro de #| |#.
;; Para verlas, copiar cada una a la ventana de abajo despues de presionar Run.

#|

; X01 - El tipo no coincide con el declarado.                      [TIPOS]
; Resultado: validar-tipo: La variable a es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { int a = \"hola\"; } PROGRAM { proc main () { return a; } }"))

; X02 - Un decimal no cabe en un int.                              [TIPOS]
; Resultado: validar-tipo: La variable a es int y no puede guardar 3.5
(evaluar-programa (scan&parse "GLOBALS { int a = 3.5; } PROGRAM { proc main () { return a; } }"))

; X03 - Un numero no cabe en un bool.                              [TIPOS]
; Resultado: validar-tipo: La variable activo es bool y no puede guardar 1
(evaluar-programa (scan&parse "GLOBALS { bool activo = 1; } PROGRAM { proc main () { return activo; } }"))

; X04 - Variable que no existe.                                    [VARIABLES]
; Resultado: apply-env: Error, la variable no existe: w
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return w; } }"))

; X05 - Una declaracion no ve las que vienen despues.              [VARIABLES]
; Resultado: apply-env: Error, la variable no existe: a
(evaluar-programa (scan&parse "GLOBALS { int b = a; int a = 1; } PROGRAM { proc main () { return b; } }"))

; X06 - Mas argumentos de los que espera el procedimiento.         [INVOCACION DE PROCEDIMIENTOS]
; Resultado: aplicar-procedimiento: El procedimiento espera 1 argumentos y recibio 2
(evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(1, 2); } }"))

; X07 - Invocar algo que no es un procedimiento.                   [INVOCACION DE PROCEDIMIENTOS]
; La variable a vale 5, asi que a(2) no se puede hacer.
; Resultado: evaluar-invocaciones: No se puede invocar porque no es un procedimiento: 5
(evaluar-programa (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return a(2); } }"))

; X08 - Una variable de tipo proc tiene que guardar un procedimiento: un
; lambda, otro proc o algo que devuelva un proc.                     [PROCEDIMIENTOS] [TIPOS]
; Resultado: validar-tipo: La variable p es proc y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc p = 5 } PROGRAM { proc main () { return p; } }"))

; X09 - Division entre cero.                                       [PRIMITIVAS BINARIAS]
; Resultado: division: No se puede dividir entre cero: 5 / 0
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (5 / 0); } }"))

; X10 - Una variable existe desde que se evalua su declaracion: no se puede
; usar en una declaracion anterior. Los proc si se pueden usar antes o
; despues, porque todos existen desde el comienzo del bloque.        [VARIABLES] [PROCEDIMIENTOS RECURSIVOS]
; Resultado: apply-env: Error, la variable no existe: b
(evaluar-programa (scan&parse "GLOBALS { int a = b + 1; int b = 2; } PROGRAM { proc main () { return a; } }"))

; X11 - PROGRAM sin la funcion principal main.                     [PROGRAMA]
; El parser esperaba la palabra proc despues de PROGRAM {.
; Resultado: parsing: at line 1: looking for "proc", found ... "(" in production ...
(evaluar-programa (scan&parse "GLOBALS { int a = 2; } PROGRAM { (a + 3) }"))

; X12 - LOCALS sin ninguna declaracion local.                      [LOCALS]
; El enunciado dice que LOCALS "debe contener por lo menos una declaracion local".
; Resultado: evaluar-expresion: LOCALS debe tener por lo menos una declaracion local
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { } { 5; }; } }"))

; X13 - Una variable de LOCALS no existe afuera de su LOCALS.       [LOCALS]
; Resultado: apply-env: Error, la variable no existe: x
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (LOCALS { int x = 1; } { x; } + x); } }"))

; X14 - Las variables de LOCALS tambien validan su tipo.            [LOCALS] [TIPOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { int x = \"hola\"; } { x; }; } }"))

; X15 - Asignar a una variable que no existe.                      [ASIGNACION]
; Resultado: apply-env: Error, la variable no existe: w
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return w -> 3; } }"))

; X16 - Asignar un valor de otro tipo, el ejemplo del enunciado: a -> True.   [ASIGNACION] [TIPOS]
; Resultado: validar-tipo: La variable a es int y no puede guardar #t
(evaluar-programa (scan&parse "GLOBALS { int a = 5; } PROGRAM { proc main () { return a -> True; } }"))

; X17 - Modificar una constante.                                    [ASIGNACION] [CONSTANTES]
; Resultado: evaluar-expresion: La variable pi es const y no se puede modificar
(evaluar-programa (scan&parse "GLOBALS { const float pi = 3.1415; } PROGRAM { proc main () { return pi -> 3; } }"))

; X18 - Una constante de LOCALS tampoco se puede modificar.          [ASIGNACION] [CONSTANTES] [LOCALS]
; Resultado: evaluar-expresion: La variable limite es const y no se puede modificar
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { const int limite = 10; } { limite -> 20; limite; }; } }"))

; X19 - Un parametro tambien valida su tipo al modificarlo.          [ASIGNACION] [TIPOS] [PROCEDIMIENTOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { proc p = lambda (int x) { return x -> \"hola\"; } } PROGRAM { proc main () { return p(1); } }"))

; X20 - BLOCK sin ninguna expresion: el enunciado pide minimo una.  [BLOCK]
; La gramatica exige una expresion despues de BLOCK {, asi que lo revisa el parser.
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with ... "}"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return BLOCK { }; } }"))

; X21 - print sin ningun argumento.                                [PRINT]
; La gramatica exige por lo menos un argumento, asi que lo revisa el parser.
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with ... ")"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return print(); } }"))

; X22 - Los relacionales de orden solo funcionan con int, bool y float, como
; dice el enunciado: una cadena no se puede comparar con >.   [PRIMITIVAS BINARIAS]
; Resultado: mayor: Solo compara int, float y bool y recibio una cadena: "hola"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return (\"hola\" > 1); } }"))

; X23 - while con el cuerpo vacio: debe tener por lo menos una instruccion.   [WHILE]
; Resultado: parsing: at line 1: nonterminal <instruccion> can't begin with ... "}"
(evaluar-programa (scan&parse "GLOBALS { int x = 1; } PROGRAM { proc main () { return BLOCK { while (x < 3) { } x; }; } }"))

; X24 - for sin uno de sus tres componentes: los tres son obligatorios.   [FOR]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with ... ";"
(evaluar-programa (scan&parse "GLOBALS { int i = 0; } PROGRAM { proc main () { return BLOCK { for (i -> 1; ; i -> i + 1) { i; } i; }; } }"))

; X25 - switch sin default: el enunciado dice que "Debe incluir una clausula default".   [SWITCH]
; El parser esperaba otro case o la palabra default antes de la "}".
; Resultado: parsing: at line 1: nonterminal <arbno...> can't begin with ... "}"
(evaluar-programa (scan&parse "GLOBALS { int x = 1; } PROGRAM { proc main () { return switch x { case 1: { \"uno\" } }; } }"))

; X26 - Una instancia SAT sin clausulas: debe tener por lo menos una.   [INSTANCIAS SAT]
; Resultado: parsing: at line 1: nonterminal <clausula> can't begin with ... ")"
(scan&parse "GLOBALS { void x = FNC 2 (); } PROGRAM { proc main () { return 0; } }")

; X27 - Una clausula sin literales: "Una clausula contiene uno o mas literales".   [INSTANCIAS SAT]
; Resultado: parsing: at line 1: looking for numero, found ... ")" in production ...
(scan&parse "GLOBALS { void x = FNC 2 ((1 or 2) and ()); } PROGRAM { proc main () { return 0; } }")

; X28 - Una variable sat solo acepta instancias SAT.                [TIPOS] [INSTANCIAS SAT]
; Resultado: validar-tipo: La variable x es sat y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { sat x = 5; } PROGRAM { proc main () { return x; } }"))

; X29 - Al modificar una variable sat tambien se valida el tipo.    [TIPOS] [INSTANCIAS SAT] [ASIGNACION]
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

; X33 - solve con un valor que no es una instancia SAT.             [INSTANCIAS SAT]
; Resultado: solve: solve debe recibir una instancia SAT y recibio 5
(evaluar-programa (scan&parse "GLOBALS { int x = 5; } PROGRAM { proc main () { return solve(x); } }"))

; X34 - list<int> con un elemento que no es int: el resultado de solve tiene
; la palabra satisfactible y una lista.                          [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable r es list<int> y no puede guardar (satisfactible (#t))
(evaluar-programa (scan&parse "GLOBALS { list<int> r = solve(FNC 1 ((1))); } PROGRAM { proc main () { return r; } }"))

; X35 - Un numero no es una lista.                                  [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable nums es list<int> y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = 5; } PROGRAM { proc main () { return nums; } }"))

; X36 - Una lista no es un vector: vector<int> exige un vector.     [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable v es vector<int> y no puede guardar (1 2)
(validar-tipo (tipo-vector (tipo-entero)) (list 1 2) 'v)

; X37 - dict<string,int> con un valor que no es int.               [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable edades es dict<string,int> y no puede guardar ...
(validar-tipo (tipo-diccionario (tipo-cadena) (tipo-entero)) (crear-diccionario (list (list "Juan" "veinte"))) 'edades)

; X38 - head de la lista vacia: "Genera un error si la lista esta vacia".   [LISTAS]
; Resultado: head: La lista esta vacia
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return head(empty); } }"))

; X39 - tail de la lista vacia.                                       [LISTAS]
; Resultado: tail: La lista esta vacia
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return tail(empty); } }"))

; X40 - ref-list con una posicion fuera de rango (las posiciones van de 0 a 2).   [LISTAS]
; Resultado: ref-list: La posicion 3 esta fuera de rango: la lista tiene 3 elementos
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main () { return ref-list(nums, 3); } }"))

; X41 - Las primitivas de listas solo reciben listas.               [LISTAS]
; Resultado: length: Debe recibir una lista y recibio 5
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return length(5); } }"))

; X42 - Una lista con un elemento de otro tipo en un list<int>.     [LISTAS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable nums es list<int> y no puede guardar (1 "dos")
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (1, \"dos\"); } PROGRAM { proc main () { return nums; } }"))

; X43 - ref-vector con una posicion fuera de rango.                [VECTORES]
; Resultado: ref-vector: La posicion 3 esta fuera de rango: debe estar entre 0 y 2
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return ref-vector(v, 3); } }"))

; X44 - set-vector con un valor de otro tipo: "El valor asignado debe
; coincidir con el tipo de dato del vector".                        [VECTORES]
; Resultado: set-vector: El vector es vector<int> y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return set-vector(v, 0, \"hola\"); } }"))

; X45 - append-vector con un valor de otro tipo: "El nuevo valor debe
; coincidir con el tipo de dato declarado".                         [VECTORES]
; Resultado: append-vector: El vector es vector<int> y no puede guardar 2.5
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main () { return append-vector(v, 2.5); } }"))

; X46 - delete-val-vector con una posicion fuera de rango.         [VECTORES]
; Resultado: delete-val-vector: La posicion 4 esta fuera de rango: debe estar entre 0 y 3
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return delete-val-vector(v, 4); } }"))

; X47 - insert-val-vector con una posicion mas alla del final.     [VECTORES]
; Resultado: insert-val-vector: La posicion 5 esta fuera de rango: debe estar entre 0 y 4
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return insert-val-vector(v, 5, 1); } }"))

; X48 - make-vector con un tamano negativo.                         [VECTORES]
; Resultado: make-vector: El tamano debe ser un entero mayor o igual que 0 y recibio -1
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = make-vector(-1); } PROGRAM { proc main () { return v; } }"))

; X49 - Un vector con un elemento de otro tipo en un vector<int>.   [VECTORES] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable v es vector<int> y no puede guardar ...
(evaluar-programa (scan&parse "GLOBALS { vector<int> v = [1, \"dos\"]; } PROGRAM { proc main () { return v; } }"))

; X50 - Las primitivas de vectores solo reciben vectores: una lista no sirve.   [VECTORES]
; Resultado: ref-vector: Debe recibir un vector y recibio (1 2)
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return ref-vector((1, 2), 0); } }"))

; X51 - ref-dict con una clave que no existe: "Si la clave no existe, genera un error".   [DICCIONARIOS]
; Resultado: ref-dict: La clave "Luis" no existe en el diccionario
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25}; } PROGRAM { proc main () { return ref-dict(d, \"Luis\"); } }"))

; X52 - set-dict con un valor que no respeta dict<T,U>.             [DICCIONARIOS]
; Resultado: set-dict: El diccionario es dict<string,int> y el valor "dos" no es de tipo int
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return set-dict(d, \"b\", \"dos\"); } }"))

; X53 - append-dict con una clave que no respeta dict<T,U>.         [DICCIONARIOS]
; Resultado: append-dict: El diccionario es dict<string,int> y la clave 5 no es de tipo string
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return append-dict(d, 5, 2); } }"))

; X54 - append-dict con una clave que ya existe: las claves son unicas.   [DICCIONARIOS]
; Resultado: append-dict: La clave "a" ya existe; para cambiar su valor se usa set-dict
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"a\": 1}; } PROGRAM { proc main () { return append-dict(d, \"a\", 2); } }"))

; X55 - Un literal con una clave repetida: "las claves son unicas". [DICCIONARIOS]
; Resultado: diccionario: Las claves deben ser unicas y "Juan" esta repetida
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = {\"Juan\": 25, \"Juan\": 30}; } PROGRAM { proc main () { return d; } }"))

; X56 - Un diccionario con un valor de otro tipo en un dict<string, int>.   [DICCIONARIOS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable edades es dict<string,int> y no puede guardar ...
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": \"veinte\"}; } PROGRAM { proc main () { return edades; } }"))

; X57 - make-dict con listas de distinto tamano.                    [DICCIONARIOS]
; Resultado: make-dict: Las claves y los valores deben ser del mismo tamano: 2 claves y 1 valores
(evaluar-programa (scan&parse "GLOBALS { dict<string, int> d = make-dict((\"a\", \"b\"), make-list(1, empty)); } PROGRAM { proc main () { return d; } }"))

; X58 - Las primitivas de diccionarios solo reciben diccionarios.   [DICCIONARIOS]
; keys llama a keys-dict, asi que el error sale con ese nombre.
; Resultado: keys-dict: Debe recibir un diccionario y recibio (1 2)
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return keys((1, 2)); } }"))

; X59 - Un argumento cadena para un parametro int.                 [INVOCACION DE PROCEDIMIENTOS] [TIPOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(\"hola\"); } }"))

; X60 - Un argumento flotante para un parametro int.               [INVOCACION DE PROCEDIMIENTOS] [TIPOS]
; Resultado: validar-tipo: La variable x es int y no puede guardar 2.5
(evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { proc main () { return doble(2.5); } }"))

; X61 - Una lista de cadenas para un parametro list<int>.          [INVOCACION DE PROCEDIMIENTOS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable l es list<int> y no puede guardar ("a" "b")
(evaluar-programa (scan&parse "GLOBALS { proc sumar = lambda (list<int> l) { return if (empty?(l)) { 0 } else { head(l) + sumar(tail(l)) }; } } PROGRAM { proc main () { return sumar((\"a\", \"b\")); } }"))

; X62 - Un numero para un parametro sat.                           [INVOCACION DE PROCEDIMIENTOS] [INSTANCIAS SAT]
; Resultado: validar-tipo: La variable s es sat y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc resolver = lambda (sat s) { return solve(s); } } PROGRAM { proc main () { return resolver(5); } }"))

; X63 - Tambien se revisa en una llamada recursiva: f(1) pasa, pero adentro
; f(True) le manda un booleano al parametro int.                    [PROCEDIMIENTOS RECURSIVOS] [TIPOS]
; Resultado: validar-tipo: La variable n es int y no puede guardar #t
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { return if (n == 0) { 0 } else { f(True) }; } } PROGRAM { proc main () { return f(1); } }"))

; X64 - Tambien en un procedimiento de LOCALS.                     [LOCALS] [TIPOS]
; Resultado: validar-tipo: La variable c es string y no puede guardar 7
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return LOCALS { proc saludar = lambda (string c) { return concatenar(\"Hola \", c); } } { saludar(7); }; } }"))

; X65 - A la izquierda del -> solo puede ir una variable, no una operacion.   [ASIGNACION]
; Resultado: evaluar-asignacion: A la izquierda de -> o de = solo puede ir el nombre de una variable
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return a + 1 -> 5; } }"))

; X66 - Tampoco una invocacion.                                      [ASIGNACION] [INVOCACION DE PROCEDIMIENTOS]
; Resultado: evaluar-asignacion: A la izquierda de -> o de = solo puede ir el nombre de una variable
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x; } } PROGRAM { proc main () { return f(2) -> 5; } }"))

; X67 - El menos unario solo se aplica a numeros.                   [VALORES]
; Resultado: evaluar-expresion: El menos unario solo se aplica a numeros y recibio #t
(evaluar-programa (scan&parse "GLOBALS { bool activo = True; } PROGRAM { proc main () { return -activo; } }"))

; X68 - concatenar solo recibe cadenas.                              [PRIMITIVAS DE CADENAS]
; Resultado: concatenar: Solo recibe cadenas y recibio un numero: 20
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return concatenar(\"Edad: \", 20); } }"))

; X69 - (5) ya no es una lista: los parentesis solo agrupan, asi que es el
; numero 5 y no cabe en un list<int>.                               [LISTAS] [TIPOS COMPUESTOS]
; Resultado: validar-tipo: La variable l es list<int> y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { list<int> l = (5); } PROGRAM { proc main () { return l; } }"))

; X70 - El while es una instruccion, no una expresion: no puede ir solo
; despues de return. Se escribe dentro de un BLOCK o de un LOCALS.   [WHILE]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with ... "while"
(evaluar-programa (scan&parse "GLOBALS { int x = 1; } PROGRAM { proc main () { return while (x < 3) { x -> x + 1; }; } }"))

; X71 - make-list con un elemento de otro tipo: "Ambos deben tener elementos
; del mismo tipo".                                                  [LISTAS]
; Resultado: make-list: El elemento "a" no es de tipo int como los elementos de (1 2)
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (1, 2); } PROGRAM { proc main () { return make-list(\"a\", nums); } }"))

; X72 - Tampoco un decimal en una lista de int.                     [LISTAS]
; Resultado: make-list: El elemento 1.5 no es de tipo int como los elementos de (1 2)
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = (1, 2); } PROGRAM { proc main () { return make-list(1.5, nums); } }"))

; X73 - append con listas de tipos distintos: "Las listas deben tener el
; mismo tipo de elementos".                                         [LISTAS]
; Resultado: append: Las listas (1 2) y ("x" "y") no tienen el mismo tipo de elementos: int y string
(evaluar-programa (scan&parse "GLOBALS { list<int> a = (1, 2); list<string> b = (\"x\", \"y\"); } PROGRAM { proc main () { return append(a, b); } }"))

; X74 - Una list<int> vacia sigue siendo de int: no recibe una cadena,
; aunque no tenga elementos con que comparar.                      [LISTAS] [TIPOS COMPUESTOS]
; Resultado: make-list: El elemento "a" no es de tipo int como los elementos de ()
(evaluar-programa (scan&parse "GLOBALS { list<int> nums = empty; } PROGRAM { proc main () { return make-list(\"a\", nums); } }"))

; X75 - Lo mismo con un parametro list<int>.                        [LISTAS] [PROCEDIMIENTOS]
; Resultado: append: Las listas (1 2) y (#t #t) no tienen el mismo tipo de elementos: int y bool
(evaluar-programa (scan&parse "GLOBALS { proc unir = lambda (list<int> l) { return append(l, (True, True)); } } PROGRAM { proc main () { return unir((1, 2)); } }"))

; X76 - El ";" despues del return es opcional, pero solo puede ir uno.   [RETURN]
; Resultado: parsing: at line 1: looking for "}", found literal-string... ";"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 5;; } }"))

; X77 - El return necesita una expresion: { return } no es valido.      [RETURN]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with literal-string... "}"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return } }"))

; X78 - El if del cuerpo de un proc necesita su else, como el if de
; LogicFusion: si no, el proc no tendria que devolver en esa rama.    [RETURN] [CONDICIONALES]
; Resultado: parsing: at line 1: looking for "else", found literal-string... "}"
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { if (n > 0) { return 1; } } } PROGRAM { proc main () { return f(1); } }"))

; X79 - Cada rama de ese if es un cuerpo: necesita su return (o otro if). [RETURN] [CONDICIONALES]
; Resultado: parsing: at line 1: nonterminal <cuerpo-proc> can't begin with numero 1
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int n) { if (n > 0) { 1 } else { return 0; } } } PROGRAM { proc main () { return f(1); } }"))

; X80 - En un mismo bloque no se puede declarar dos veces el mismo nombre,
; porque todas las declaraciones quedan en el mismo ambiente.        [VARIABLES] [PROCEDIMIENTOS]
; Resultado: ambiente-de-declaraciones: f se declara dos veces en el mismo bloque
(evaluar-programa (scan&parse "GLOBALS { int f = 1; proc f = lambda () { return 2; } } PROGRAM { proc main () { return f(); } }"))

; X81 - Un proc puede usar una variable escrita despues de el, pero si se
; llama antes de que esa variable tenga su valor, la variable todavia no
; existe.                                                            [VARIABLES] [PROCEDIMIENTOS]
; Resultado: apply-env: Error, la variable no existe: base
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda () { return base; } int r = f(); int base = 21; } PROGRAM { proc main () { return r; } }"))

; X82 - Una rama del if no puede quedar vacia: el bloque tiene por lo menos
; una expresion.                                                     [CONDICIONALES]
; Resultado: parsing: at line 1: nonterminal <expresion> can't begin with literal-string... "}"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (True) { } else { 1 }; } }"))

; X83 - Las expresiones de una rama se separan con un solo ";".      [CONDICIONALES] [SWITCH]
; Resultado: parsing: at line 1: nonterminal <despues-de-punto-y-coma> can't begin with literal-string... ";"
(evaluar-programa (scan&parse "GLOBALS { int n = 1; } PROGRAM { proc main () { return switch n { case 1: { 1;; } default: { 0 } }; } }"))

; X84 - La condicion del if debe ser numerica: una cadena da error.  [CONDICIONALES]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una cadena: "hola"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if (\"hola\") { 1 } else { 2 }; } }"))

; X85 - Lo mismo en el while: antes while ("a") se quedaba en un ciclo
; infinito, ahora da error en la primera vuelta.                    [WHILE]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una cadena: "a"
(evaluar-programa (scan&parse "GLOBALS { int c = 0; } PROGRAM { proc main () { return BLOCK { while (\"a\") { c -> c + 1; } c; }; } }"))

; X86 - Una lista tampoco es una condicion.                         [CONDICIONALES] [LISTAS]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una lista
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return if ((1, 2)) { 1 } else { 2 }; } }"))

; X87 - Lo mismo en el for y en el if del cuerpo de un proc.          [FOR] [RETURN]
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio un vector
(evaluar-programa (scan&parse "GLOBALS { int i = 0; vector<int> v = [1, 2]; } PROGRAM { proc main () { return BLOCK { for (i -> 1; v; i -> i + 1) { print(i); } i; }; } }"))
; Resultado: valor-verdadero?: La condicion debe dar un numero o un booleano, pero dio una cadena: "a"
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (string s) { if (s) { return 1; } else { return 0; } } } PROGRAM { proc main () { return f(\"a\"); } }"))

; X88 - Un parametro de tipo proc tiene que recibir un procedimiento. [PROCEDIMIENTOS] [TIPOS DE LOS ARGUMENTOS]
; Resultado: validar-tipo: La variable h es proc y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc aplicar = lambda (proc h, int y) { return h(y); } } PROGRAM { proc main () { return aplicar(5, 4); } }"))

; X89 - A una variable de tipo proc no se le puede asignar un numero.  [PROCEDIMIENTOS] [ASIGNACION]
; Resultado: validar-tipo: La variable f es proc y no puede guardar 5
(evaluar-programa (scan&parse "GLOBALS { proc f = lambda (int x) { return x; } } PROGRAM { proc main () { return BLOCK { f -> 5; f(1); }; } }"))

; X90 - Un proc que vale otro proc (sin lambda) se llena en orden, como
; una variable: no se puede usar antes de su declaracion.            [PROCEDIMIENTOS] [VARIABLES]
; Resultado: apply-env: Error, la variable no existe: g
(evaluar-programa (scan&parse "GLOBALS { int r = g(1); proc g = f; proc f = lambda (int x) { return x; } } PROGRAM { proc main () { return r; } }"))

; X91 - Si una variable se llama values, en ese bloque values ya no es la
; operacion del diccionario: se usa values-dict.                   [DICCIONARIOS]
; Resultado: evaluar-invocaciones: No se puede invocar porque no es un procedimiento: ...
(evaluar-programa (scan&parse "GLOBALS { vector<float> values = [1.0]; dict<string, int> d = {\"x\": 5}; } PROGRAM { proc main () { return values(d); } }"))

; X92 - La asignacion con = revisa lo mismo que la de ->: el tipo y que
; no sea una constante.                                             [ASIGNACION] [TIPOS] [CONSTANTES]
; Resultado: validar-tipo: La variable a es int y no puede guardar "hola"
;            y la segunda: evaluar-expresion: La variable MAX es const y no se puede modificar
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { proc main () { return BLOCK { a = \"hola\"; a; }; } }"))
(evaluar-programa (scan&parse "GLOBALS { const int MAX = 10; } PROGRAM { proc main () { return BLOCK { MAX = 20; MAX; }; } }"))

; X93 - Las operaciones aritmeticas son "Soportadas para int y float": con
; otro valor el error es propio (revisar-numero), no el de Racket.  [PRIMITIVAS BINARIAS]
; Resultado: suma: Solo se aplica a numeros (int o float) y recibio una cadena: "a"
;            y la segunda: resta: Solo se aplica a numeros (int o float) y recibio un booleano: True
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return \"a\" + 1; } }"))
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return True - 1; } }"))

; X94 - longitud solo recibe una cadena y add1 un numero.          [PRIMITIVAS DE CADENAS] [PRIMITIVAS UNARIAS]
; Resultado: longitud: Solo recibe cadenas y recibio un numero: 5
;            y la segunda: add1: Solo se aplica a numeros (int o float) y recibio una cadena: "a"
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return longitud(5); } }"))
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return add1(\"a\"); } }"))

; X95 - Tampoco se divide entre 0.0 ni entre una operacion que da cero.  [PRIMITIVAS BINARIAS]
; Resultado: division: No se puede dividir entre cero: 7 / 0.0
;            y la segunda: division: No se puede dividir entre cero: 10 / 0
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 7 / 0.0; } }"))
(evaluar-programa (scan&parse "GLOBALS { int b = 0; } PROGRAM { proc main () { return 10 / (b * 3); } }"))

|#
