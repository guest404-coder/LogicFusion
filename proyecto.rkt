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
  * primitivas binarias aritmeticas (+ ~ * /), de cadenas (concat) y
    relacionales (== != > < >= <=)
  * primitivas unarias add1, sub1, longitud, neg y print


|#



;; ============================================================================
;; LOGICFUSION - INTERPRETADOR
;; ============================================================================
;;
;; ----------------------------------------------------------------------------
;; LO QUE FALTA EN LA ESPECIFICACION LEXICA
;; ----------------------------------------------------------------------------
;;
;; Casi nada. Las palabras reservadas que vienen despues (sat, FNC, and, or,
;; solve, while, for, switch, BLOCK, LOCALS, list, vector, dict) y el simbolo
;; -> NO se escriben aqui: sllgen las vuelve tokens solo con verlas entre
;; comillas dentro de la gramatica. Queda una sola decision pendiente:
;;
;;   * El guion. Hoy el "-" solo sirve para numeros negativos (-5) y la resta
;;     se escribe con "~". Si se quisiera escribir "a - b" como en el
;;     enunciado, habria que borrar las dos reglas de numero negativo, y
;;     entonces los literales negativos del SAT, como (1 or -2 or 3),
;;     tocaria armarlos desde la gramatica. Dejar el "~" sale mas barato.
;;
;; ----------------------------------------------------------------------------
;; LO QUE FALTA EN LA ESPECIFICACION GRAMATICAL
;; ----------------------------------------------------------------------------
;;
;; Estructura del programa
;;   * PROGRAM { proc main () { return <exp>; } }
;;     Hoy PROGRAM recibe una expresion suelta, sin la funcion principal.
;;
;; Tipos
;;   * sat
;;   * list<T>, vector<T>, dict<T,U>
;;
;; Literales de datos compuestos
;;   * lista        (1, 2, 3)
;;   * vector       [1, 2, 3]
;;   * diccionario  {"Juan": 25, "Ana": 30}
;;
;; Asignacion
;;   * a -> 9;        area -> (base * height);
;;
;; Secuenciacion
;;   * BLOCK { <exp>; <exp>; }         ejecuta varias en orden, devuelve la ultima
;;   * LOCALS { <decls> } { <exps> }   ambiente local mas secuencia
;;     Es el cambio mas grande: hoy el cuerpo de un lambda es UNA sola expresion.
;;
;; Iteracion y control
;;   * while (<exp>) { <exps> }
;;   * for (i->1; i <= num; i->i+1) { <exps> }
;;   * switch, cuya sintaxis el enunciado no da y hay que proponer
;;
;; Instancias SAT
;;   * FNC <entero> ( <clausula> (and <clausula>)* )
;;   * <clausula> ::= ( <literal> (or <literal>)* )
;;   * solve(<exp>)
;;
;; Primitivas nuevas
;;   * de listas: empty?, empty, make-list, list?, head, tail, append,
;;     ref-list y length
;;   * de vectores y diccionarios: las que se propongan
;;   * print con varios argumentos: print("Cuenta: ", count)
;;
;; ----------------------------------------------------------------------------
;;  LA RECURSION NO LE FALTA A LA GRAMATICA
;; ----------------------------------------------------------------------------
;;
;; Esto ya lo acepta la gramatica tal como esta:
;;
;;   proc fact = lambda (int n) {
;;     return if ((n == 0)) { 1 } else { (n * evaluar fact ((n ~ 1)) finEval) };
;;   }
;;
;; porque "fact" dentro del cuerpo es apenas un identificador, y la gramatica
;; no revisa si ese nombre existe. Lo que falta es SEMANTICO: al evaluar la
;; declaracion hay que meter "fact" en el ambiente ANTES de evaluar su cuerpo,
;; con el constructor extendido-recursivo (extend-env-recursively en clase).
;;
;; ----------------------------------------------------------------------------
;; DOS CHOQUES DE LL(1) QUE VAN A APARECER
;; ----------------------------------------------------------------------------
;;
;;   * La lista (1, 2, 3) arranca con el mismo token que la primitiva binaria
;;     (a + b). Habra que darle a la lista un arranque propio, por ejemplo
;;     lista(1, 2, 3).
;;   * En el for, la inicializacion "i->1" y la condicion "i <= num" arrancan
;;     las dos con un identificador; se separan por posicion, no por token.
;;
;; ============================================================================




;; ============================================================================
;; GRAMATICA BNF DEL LENGUAJE
;; ============================================================================
;;
;; <programa>    ::= GLOBALS { {<declaracion>}* } PROGRAM { <expresion> }
;;                   un-programa (declaraciones cuerpo)
;;
;; <declaracion> ::= <tipo> <identificador> = <expresion> ;     dec-variable
;;               ::= const <tipo> <identificador> = <expresion> ;  dec-constante
;;               ::= proc <identificador> = <expresion>         dec-procedimiento
;;
;; <tipo>        ::= int | float | string | bool | void
;;
;; <expresion>   ::= <numero>                                   exp-numero
;;               ::= <texto>                                    exp-cadena
;;               ::= True                                       exp-verdadero
;;               ::= False                                      exp-falso
;;               ::= <identificador>                            exp-variable
;;               ::= ( <exp> <prim-binaria> <exp> )             exp-primitiva-binaria
;;               ::= <prim-unaria> ( <exp> )                    exp-primitiva-unaria
;;               ::= if ( <exp> ) { <exp> } else { <exp> }      exp-condicional
;;               ::= lambda ( {<tipo> <identificador>}*(,) ) { return <exp> ; }
;;                                                              exp-procedimiento
;;               ::= evaluar <exp> ( {<exp>}*(,) ) finEval      exp-aplicacion
;;
;; <prim-binaria> ::= + | ~ | * | / | concat | == | != | > | < | >= | <=
;; <prim-unaria>  ::= add1 | sub1 | longitud | neg | print
;; ============================================================================


;; ============================================================================
;; 1) ESPECIFICACION LEXICA
;; ============================================================================
;; El escaner parte el texto en piezas llamadas tokens. Todavia no entiende
;; que significan: solo dice "esto es un numero", "esto es un identificador".
;; Ejemplo: el texto  int a = 10;  se parte en  int  a  =  10  ;

; Guardamos en esta variable la lista de reglas del escaner.
(define lexica

  ; La comilla simple indica que lo de adentro son datos para sllgen, no codigo.
  '(

    ; Los espacios, tabulaciones y saltos de linea no significan nada;
    ; "whitespace" es el patron que sllgen ya trae y "skip" los descarta.
    (espacio-blanco (whitespace) skip)

    ; Un comentario empieza con porcentaje y llega hasta el fin de la linea.
    ; Ejemplo:  } %End of Globals
    (comentario ("%" (arbno (not #\newline))) skip)

    ; Un identificador empieza con letra y sigue con letras, digitos,
    ; guion bajo o signo de pregunta; "symbol" lo vuelve un simbolo de Racket.
    ; Validos:  a   pi   max_num   edad2   mayor?      Invalido:  2x
    (identificador (letter (arbno (or letter digit "_" "?"))) symbol)

    ; Un entero positivo: un digito seguido de cero o mas digitos.
    ; "number" convierte el texto en un numero de verdad. Ejemplos: 7  2024
    (numero (digit (arbno digit)) number)

    ; Un entero negativo: igual pero con el guion PEGADO al digito.
    ; Ejemplos:  -5   -128      (ojo: "- 5" con espacio no es un numero)
    (numero ("-" digit (arbno digit)) number)

    ; Un flotante positivo lleva punto en la mitad y digitos a los dos lados.
    ; Ejemplos:  3.1415   10.5   0.0
    (numero (digit (arbno digit) "." digit (arbno digit)) number)

    ; Un flotante negativo: el mismo patron con el guion pegado adelante.
    ; Ejemplos:  -2.5   -0.75
    (numero ("-" digit (arbno digit) "." digit (arbno digit)) number)

    ; Una cadena es todo lo que haya entre comillas dobles, comillas incluidas.
    ; "(not #\")" es "cualquier caracter que no sea comilla", asi que adentro
    ; caben espacios y signos. Ejemplo:  "Bienvenidos a LogicFusion"
    (texto ("\"" (arbno (not #\")) "\"") string)

    )
  )


;; ============================================================================
;; 2) ESPECIFICACION GRAMATICAL
;; ============================================================================
;; Aqui decimos como se combinan los tokens. Cada regla termina con el nombre
;; del constructor del arbol de sintaxis abstracta que sllgen va a fabricar.
;; RECORDATORIO: sllgen es LL(1), asi que con el PRIMER token debe saber en
;; cual regla esta parado; por eso casi toda regla arranca con palabra reservada.

; Guardamos en esta variable la lista de producciones de la gramatica.
(define gramatica

  '(

    ; Todo programa tiene dos bloques: GLOBALS y PROGRAM. El "(arbno declaracion)"
    ; junta en una lista todas las declaraciones globales (pueden ser cero).
    ; Ejemplo:  GLOBALS { int a = 10; } PROGRAM { a }
    (programa ("GLOBALS" "{" (arbno declaracion) "}"
               "PROGRAM" "{" expresion "}")
              un-programa)

    ; Declarar una variable mutable: tipo, nombre, igual, valor y punto y coma.
    ; Ejemplos:  int a = 10;      string nombre = "Robinson";
    (declaracion (tipo identificador "=" expresion ";")
                 dec-variable)

    ; Declarar una constante: lo mismo pero con const adelante.
    ; Ejemplo:  const float pi = 3.1415;
    (declaracion ("const" tipo identificador "=" expresion ";")
                 dec-constante)

    ; Declarar un procedimiento: la palabra proc, el nombre y el lambda.
    ; No lleva punto y coma porque el lambda ya cierra con llave.
    ; Ejemplo:  proc square = lambda (int x) { return (x * x); }
    (declaracion ("proc" identificador "=" expresion)
                 dec-procedimiento)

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

    ; Una expresion puede ser un numero suelto, entero o flotante.
    ; Ejemplo:  10  ->  #(struct:exp-numero 10)
    (expresion (numero) exp-numero)

    ; Una expresion puede ser una cadena entre comillas.
    ; Ejemplo:  "Robinson"  ->  #(struct:exp-cadena "\"Robinson\"")
    (expresion (texto) exp-cadena)

    ; La palabra True es el booleano verdadero. Ejemplo: bool activo = True;
    (expresion ("True") exp-verdadero)

    ; La palabra False es el booleano falso. Ejemplo: bool activo = False;
    (expresion ("False") exp-falso)

    ; Una expresion puede ser el nombre de una variable ya declarada.
    ; Ejemplo:  a  ->  #(struct:exp-variable a)
    (expresion (identificador) exp-variable)

    ; Operacion de dos operandos, en notacion infija y SIEMPRE entre parentesis.
    ; Los parentesis son obligatorios para que la gramatica siga siendo LL(1).
    ; Ejemplos:  (x * x)    (base + height)    (count <= max_num)
    (expresion ("(" expresion primitiva-binaria expresion ")")
               exp-primitiva-binaria)

    ; Operacion de un operando, en notacion prefija: nombre y luego parentesis.
    ; Ejemplos:  add1(x)    longitud(nombre)    print("Hola")
    (expresion (primitiva-unaria "(" expresion ")")
               exp-primitiva-unaria)

    ; El condicional: condicion entre parentesis y cada rama entre llaves.
    ; Las dos ramas son obligatorias, como en los ejemplos del enunciado.
    ; Ejemplo:  if (edad >= 18) { "Mayor" } else { "Menor" }
    (expresion ("if" "(" expresion ")" "{" expresion "}"
                "else" "{" expresion "}")
               exp-condicional)

    ; Un procedimiento se crea con lambda: parametros con su tipo entre
    ; parentesis y el cuerpo entre llaves con return.
    ; "(separated-list tipo identificador ",")" arma DOS listas paralelas:
    ; una con los tipos y otra con los nombres.
    ; Ejemplo:  lambda (int x) { return (x * x); }
    (expresion ("lambda" "(" (separated-list tipo identificador ",") ")"
                "{" "return" expresion ";" "}")
               exp-procedimiento)

    ; Invocar un procedimiento: la palabra evaluar, la expresion que debe dar
    ; el procedimiento, los argumentos y la palabra finEval. Se usan palabras
    ; reservadas porque escribir  square(a)  romperia la condicion LL(1).
    ; Ejemplo:  evaluar square (a) finEval
    (expresion ("evaluar" expresion "(" (separated-list expresion ",") ")"
                "finEval")
               exp-aplicacion)

    ; El simbolo + suma dos numeros. Ejemplo:  (a + b)
    (primitiva-binaria ("+") primitiva-suma)

    ; La virgulilla ~ resta. No se usa el guion porque la lexica ya lo tiene
    ; tomado para los numeros negativos, como -5. Ejemplo:  (a ~ b)
    (primitiva-binaria ("~") primitiva-resta)

    ; El asterisco multiplica. Ejemplo:  (x * x)
    (primitiva-binaria ("*") primitiva-multiplicacion)

    ; La barra divide el primero entre el segundo. Ejemplo:  (area / 2)
    (primitiva-binaria ("/") primitiva-division)

    ; concat pega dos cadenas de texto. Ejemplo:  (nombre concat " Duque")
    (primitiva-binaria ("concat") primitiva-concatenar)

    ; El doble igual pregunta si los dos valores son iguales. Ejemplo: (edad == 18)
    (primitiva-binaria ("==") primitiva-igual)

    ; El != pregunta si son distintos. Ejemplo:  (color != "rojo")
    (primitiva-binaria ("!=") primitiva-diferente)

    ; El > pregunta si el primero es mayor. Ejemplo:  (count > 0)
    (primitiva-binaria (">") primitiva-mayor)

    ; El < pregunta si el primero es menor. Ejemplo:  (edad < 13)
    (primitiva-binaria ("<") primitiva-menor)

    ; El >= pregunta si es mayor o igual. Ejemplo:  (edad >= 18)
    (primitiva-binaria (">=") primitiva-mayor-igual)

    ; El <= pregunta si es menor o igual. Ejemplo:  (count <= max_num)
    (primitiva-binaria ("<=") primitiva-menor-igual)

    ; add1 le suma uno al numero. Ejemplo:  add1(count)
    (primitiva-unaria ("add1") primitiva-add1)

    ; sub1 le resta uno al numero. Ejemplo:  sub1(count)
    (primitiva-unaria ("sub1") primitiva-sub1)

    ; longitud cuenta los caracteres de una cadena. Ejemplo: longitud(nombre)
    (primitiva-unaria ("longitud") primitiva-longitud)

    ; neg invierte un booleano: True pasa a False y al reves. Ejemplo: neg(activo)
    (primitiva-unaria ("neg") primitiva-negacion)

    ; print muestra un valor en pantalla y ademas lo devuelve.
    ; Ejemplo:  print("Bienvenidos a LogicFusion")
    (primitiva-unaria ("print") primitiva-print)

    )
  )


;; ============================================================================
;; 3) TIPOS DE DATO DE LA SINTAXIS ABSTRACTA
;; ============================================================================

; Esta sola instruccion le pide a sllgen que construya todos los datatypes
; del lenguaje: programa, declaracion, tipo, expresion y las dos primitivas.
(sllgen:make-define-datatypes lexica gramatica)

; Ayuda para ver en pantalla los datatypes que sllgen acaba de construir;
; sirve para revisar en que orden le quedaron los campos a cada constructor.
(define mostrar-los-tipos
  (lambda () (sllgen:list-define-datatypes lexica gramatica)))


  ;; ============================================================================
;; 4) SCANNER Y PARSER
;; ============================================================================
;; Aqui se conecta la lexica con la gramatica. Sin esto la gramatica queda
;; escrita pero nunca se usa, y un error de sllgen pasaria desapercibido.

; scan&parse recibe el programa como una cadena de texto y devuelve el arbol
; de sintaxis abstracta armado con los constructores de la seccion 3.
; Ejemplo:  (scan&parse "GLOBALS { } PROGRAM { 10 }")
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
;; 5) EJEMPLOS DE CADA PRODUCCION USANDO scan&parse
;; ============================================================================
;; Un ejemplo por cada produccion de la gramatica: 1 de <programa>,
;; 3 de <declaracion>, 5 de <tipo>, 10 de <expresion>, 11 de
;; <primitiva-binaria> y 5 de <primitiva-unaria>.


;; ---------------------------------------------------------------------------
;; 5.1) Produccion <programa>
;; ---------------------------------------------------------------------------

; E01 - <programa> -> un-programa
; GLOBALS vacio: el (arbno declaracion) produce la lista '().
(display (scan&parse "GLOBALS { } PROGRAM { 10 }"))
(display "\n")

; E02 - <programa> -> un-programa, con varias declaraciones
; El arbno las acumula en una lista, en el orden en que fueron escritas.
(display (scan&parse "GLOBALS { int a = 1; int b = 2; } PROGRAM { (a + b) }"))
(display "\n")


;; ---------------------------------------------------------------------------
;; 5.2) Producciones de <declaracion>
;; ---------------------------------------------------------------------------

; E03 - <declaracion> -> dec-variable
; Guarda tres cosas en el arbol: el tipo, el nombre y la expresion inicial.
(display (scan&parse "GLOBALS { int edad = 21; } PROGRAM { edad }"))
(display "\n")

; E04 - <declaracion> -> dec-constante
; Es la palabra "const" la que le dice al parser en cual regla esta.
(display (scan&parse "GLOBALS { const int MAX = 100; } PROGRAM { MAX }"))
(display "\n")

; E05 - <declaracion> -> dec-procedimiento
; No termina en ";" porque el cuerpo del lambda ya cierra con "}".
(display (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { evaluar doble (5) finEval }"))
(display "\n")


;; ---------------------------------------------------------------------------
;; 5.3) Producciones de <tipo>
;; ---------------------------------------------------------------------------

; E06 - <tipo> -> tipo-entero
(display (scan&parse "GLOBALS { int a = 10; } PROGRAM { a }"))
(display "\n")

; E07 - <tipo> -> tipo-flotante
(display (scan&parse "GLOBALS { float pi = 3.14; } PROGRAM { pi }"))
(display "\n")

; E08 - <tipo> -> tipo-cadena
(display (scan&parse "GLOBALS { string nombre = \"Robinson Duque\"; } PROGRAM { nombre }"))
(display "\n")

; E09 - <tipo> -> tipo-booleano
(display (scan&parse "GLOBALS { bool activo = True; } PROGRAM { activo }"))
(display "\n")

; E10 - <tipo> -> tipo-void
(display (scan&parse "GLOBALS { void x = 0; } PROGRAM { x }"))
(display "\n")


;; ---------------------------------------------------------------------------
;; 5.4) Producciones de <expresion>
;; ---------------------------------------------------------------------------

; E11 - <expresion> -> exp-numero
(display (scan&parse "GLOBALS { } PROGRAM { 42 }"))
(display "\n")

; E12 - <expresion> -> exp-numero, con numero negativo
; El "-" pegado al digito lo toma la regla lexica del numero.
(display (scan&parse "GLOBALS { } PROGRAM { -7 }"))
(display "\n")

; E13 - <expresion> -> exp-cadena
; El texto llega al arbol con las comillas incluidas.
(display (scan&parse "GLOBALS { } PROGRAM { \"hola mundo\" }"))
(display "\n")

; E14 - <expresion> -> exp-verdadero
(display (scan&parse "GLOBALS { } PROGRAM { True }"))
(display "\n")

; E15 - <expresion> -> exp-falso
(display (scan&parse "GLOBALS { } PROGRAM { False }"))
(display "\n")

; E16 - <expresion> -> exp-variable
(display (scan&parse "GLOBALS { int a = 5; } PROGRAM { a }"))
(display "\n")

; E17 - <expresion> -> exp-primitiva-binaria
; Operador en medio y parentesis obligatorios.
(display (scan&parse "GLOBALS { } PROGRAM { (2 + 3) }"))
(display "\n")

; E18 - <expresion> -> exp-primitiva-binaria, anidada
; Asi se escribe (2+3)*4 en LogicFusion.
(display (scan&parse "GLOBALS { } PROGRAM { ((2 + 3) * 4) }"))
(display "\n")

; E19 - <expresion> -> exp-primitiva-unaria
(display (scan&parse "GLOBALS { } PROGRAM { add1(10) }"))
(display "\n")

; E20 - <expresion> -> exp-condicional
; Los dos parentesis seguidos son normales: uno es del "if" y el otro de la
; primitiva binaria que esta adentro.
(display (scan&parse "GLOBALS { int a = 3; } PROGRAM { if ((a > 0)) { 1 } else { 0 } }"))
(display "\n")

; E21 - <expresion> -> exp-procedimiento
; El separated-list arma dos listas paralelas: una de tipos y otra de nombres.
(display (scan&parse "GLOBALS { } PROGRAM { lambda (int x, int y) { return (x + y); } }"))
(display "\n")

; E22 - <expresion> -> exp-procedimiento, sin parametros
; La lista separada por comas tambien puede quedar vacia.
(display (scan&parse "GLOBALS { } PROGRAM { lambda () { return 7; } }"))
(display "\n")

; E23 - <expresion> -> exp-aplicacion
; "evaluar" abre y "finEval" cierra la lista de argumentos.
(display (scan&parse "GLOBALS { proc suma = lambda (int x, int y) { return (x + y); } } PROGRAM { evaluar suma (3, 4) finEval }"))
(display "\n")

; E24 - <expresion> -> exp-aplicacion, sin argumentos
(display (scan&parse "GLOBALS { proc siete = lambda () { return 7; } } PROGRAM { evaluar siete () finEval }"))
(display "\n")

; E25 - <expresion> -> exp-aplicacion sobre un lambda escrito ahi mismo
; Funciona porque despues de "evaluar" va una <expresion> cualquiera.
(display (scan&parse "GLOBALS { } PROGRAM { evaluar lambda (int x) { return add1(x); } (9) finEval }"))
(display "\n")


;; ---------------------------------------------------------------------------
;; 5.5) Producciones de <primitiva-binaria>
;; ---------------------------------------------------------------------------

; E26 - <primitiva-binaria> -> primitiva-suma
(display (scan&parse "GLOBALS { } PROGRAM { (7 + 2) }"))
(display "\n")

; E27 - <primitiva-binaria> -> primitiva-resta
(display (scan&parse "GLOBALS { } PROGRAM { (7 ~ 2) }"))
(display "\n")

; E28 - <primitiva-binaria> -> primitiva-multiplicacion
(display (scan&parse "GLOBALS { } PROGRAM { (7 * 2) }"))
(display "\n")

; E29 - <primitiva-binaria> -> primitiva-division
(display (scan&parse "GLOBALS { } PROGRAM { (8 / 2) }"))
(display "\n")

; E30 - <primitiva-binaria> -> primitiva-concatenar
(display (scan&parse "GLOBALS { } PROGRAM { (\"hola \" concat \"mundo\") }"))
(display "\n")

; E31 - <primitiva-binaria> -> primitiva-igual
(display (scan&parse "GLOBALS { } PROGRAM { (7 == 2) }"))
(display "\n")

; E32 - <primitiva-binaria> -> primitiva-diferente
(display (scan&parse "GLOBALS { } PROGRAM { (7 != 2) }"))
(display "\n")

; E33 - <primitiva-binaria> -> primitiva-mayor
(display (scan&parse "GLOBALS { } PROGRAM { (7 > 2) }"))
(display "\n")

; E34 - <primitiva-binaria> -> primitiva-menor
(display (scan&parse "GLOBALS { } PROGRAM { (7 < 2) }"))
(display "\n")

; E35 - <primitiva-binaria> -> primitiva-mayor-igual
(display (scan&parse "GLOBALS { } PROGRAM { (7 >= 2) }"))
(display "\n")

; E36 - <primitiva-binaria> -> primitiva-menor-igual
(display (scan&parse "GLOBALS { } PROGRAM { (7 <= 2) }"))
(display "\n")


;; ---------------------------------------------------------------------------
;; 5.6) Producciones de <primitiva-unaria>
;; ---------------------------------------------------------------------------

; E37 - <primitiva-unaria> -> primitiva-add1
(display (scan&parse "GLOBALS { } PROGRAM { add1(5) }"))
(display "\n")

; E38 - <primitiva-unaria> -> primitiva-sub1
(display (scan&parse "GLOBALS { } PROGRAM { sub1(5) }"))
(display "\n")

; E39 - <primitiva-unaria> -> primitiva-longitud
(display (scan&parse "GLOBALS { } PROGRAM { longitud(\"hola\") }"))
(display "\n")

; E40 - <primitiva-unaria> -> primitiva-negacion
(display (scan&parse "GLOBALS { } PROGRAM { neg(True) }"))
(display "\n")

; E41 - <primitiva-unaria> -> primitiva-print
(display (scan&parse "GLOBALS { } PROGRAM { print(\"hola\") }"))
(display "\n")


;; ---------------------------------------------------------------------------
;; 5.7) just-scan, para ver los tokens
;; ---------------------------------------------------------------------------

; E42 - los tokens en que el escaner parte el texto, antes de que la
; gramatica opine nada.
(display (just-scan "GLOBALS { int a = 10; } PROGRAM { (a + 1) }"))
(display "\n")

; E43 - los comentarios con "%" los borra el escaner por la regla "skip",
; por eso no aparece ningun token del comentario.
(display (just-scan "% esto es un comentario
GLOBALS { } PROGRAM { 1 }"))
(display "\n")


;; ---------------------------------------------------------------------------
;; 5.8) Un programa completo
;; ---------------------------------------------------------------------------

; E44 - variables, constante, procedimiento, condicional e invocacion juntos.
(display (scan&parse "
% Programa de prueba de LogicFusion
GLOBALS {
  int a = 10;
  int b = 4;
  const string saludo = \"resultado: \";
  proc mayor = lambda (int x, int y) { return if ((x > y)) { x } else { y }; }
}
PROGRAM {
  (saludo concat print(evaluar mayor (a, b) finEval))
}"))
(display "\n")