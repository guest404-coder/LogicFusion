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