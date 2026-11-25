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
;;  ESPECIFICACION LEXICA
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
;;  ESPECIFICACION GRAMATICAL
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
;;  AMBIENTES
;; ============================================================================

; Tipo de dato ambiente: es la memoria donde viven las variables del programa.
; Ejemplo: int a = 10;  queda guardado en un ambiente como  a -> 10.
(define-datatype ambiente ambiente?

  ; Variante 1: el ambiente vacio, una memoria sin ninguna variable.
  ; Ejemplo: (vacio) es la memoria de un programa con GLOBALS { }.
  (vacio)

  ; Variante 2: el ambiente extendido, pone variables encima de otro ambiente.
  ; Ejemplo: (extendido '(a b) '(10 4) (vacio)) guarda a = 10 y b = 4.
  (extendido

   ; Los nombres de las variables de este nivel, en una lista de simbolos.
   ; Ejemplo: '(a b)
   (variables (list-of symbol?))

   ; Los valores de esas variables, en el mismo orden que los nombres.
   ; Ejemplo: '(10 4), o sea que a vale 10 y b vale 4.
   (valores (list-of valor?))

   ; El ambiente de abajo, donde se sigue buscando si la variable no esta aqui.
   ; Ejemplo: (vacio) cuando este es el primer nivel de variables.
   (ambiente-anterior ambiente?)))


; Predicado que dice si algo se puede guardar en un ambiente: siempre dice que si.
; Ejemplo: (valor? 5) da #t, (valor? "hola") da #t y (valor? #f) da #t.
(define valor?
  ; Recibe cualquier cosa, porque una variable puede guardar lo que sea.
  ; Ejemplo: un numero, una cadena, un booleano o un procedimiento.
  (lambda (x)
    ; Siempre responde verdadero.
    ; Ejemplo: (valor? 3.14) da #t.
    #t))


; Busca el valor de una variable recorriendo el ambiente de arriba hacia abajo.
; Ejemplo: (apply-env (extendido '(a b) '(10 4) (vacio)) 'a) da 10.
(define apply-env

  ; Recibe el ambiente donde buscar y el nombre de la variable.
  ; Ejemplo: amb = (extendido '(a b) '(10 4) (vacio)), simbolo = b.
  (lambda (amb simbolo)

    ; letrec nos deja definir las dos funciones auxiliares aqui adentro.
    ; Ejemplo: igual que en el Taller III, solo las usa apply-env.
    (letrec

        (

         ; Funcion auxiliar: dice en que posicion esta el simbolo en la lista.
         ; Ejemplo: (buscar-posicion 'c '(a b c d e) 0) da 2, se cuenta desde 0.
         (buscar-posicion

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


         ; Funcion auxiliar: saca el valor que esta en una posicion de la lista.
         ; Ejemplo: (obtener_valor_posicion '(1 2 3 "hola" "FLP") 2) da 3.
         (obtener_valor_posicion

          ; Recibe la lista de valores y la posicion que se quiere.
          ; Ejemplo: lst_valores = (1 2 3 "hola" "FLP"), posicion = 4.
          (lambda (lst_valores posicion)

            ; Revisamos los casos uno por uno.
            (cond

              ; Si la posicion es 0, el valor buscado es el primero de la lista.
              ; Ejemplo: (obtener_valor_posicion '(10 4) 0) da 10.
              [(= posicion 0) (car lst_valores)]

              ; Si no, quitamos el primero y restamos 1 a la posicion.
              ; Ejemplo: (obtener_valor_posicion '(10 4) 1) pasa a buscar en (4) con posicion 0.
              [else

               (obtener_valor_posicion (cdr lst_valores) (- posicion 1))

               ]

              )

            )

          )

         )


      ; cases mira si el ambiente es vacio o extendido.
      ; Ejemplo: (vacio) entra al primer caso; (extendido ...) al segundo.
      (cases ambiente amb

        ; Si llegamos al vacio, la variable no existe en ninguna parte: error.
        ; Ejemplo: buscar w cuando solo existen a y b da el error.
        (vacio ()
               (eopl:error 'apply-env "Error, la variable no existe: ~s" simbolo))

        ; Si es extendido, sacamos sus tres campos para revisarlos.
        ; Ejemplo: variables = (a b), valores = (10 4), ambiente-anterior = (vacio).
        (extendido (variables valores ambiente-anterior)

                   ; Si buscar-posicion da un numero, la variable esta en este nivel.
                   ; Ejemplo: b en (a b) da 1, que es un numero; w da #f, que no lo es.
                   (if (number? (buscar-posicion simbolo variables 0))

                       ; Sacamos el valor que esta en esa misma posicion.
                       ; Ejemplo: b esta en la posicion 1, y en (10 4) la posicion 1 es 4.
                       (obtener_valor_posicion valores (buscar-posicion simbolo variables 0))

                       ; Si no esta aqui, seguimos buscando en el ambiente de abajo.
                       ; Ejemplo: buscar x en (a b) pasa a buscar en ambiente-anterior.
                       (apply-env ambiente-anterior simbolo)

                       )

                   )

        )

      )

    )

  )





; Dice si un valor cuenta como verdadero o como falso en una condicion del if.
; Ejemplo: en if ((4 ~ 4)) { 1 } else { 2 } la resta da 0, que es falso.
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

      ; Cualquier otra cosa, como una cadena, es verdadera.
      ; Ejemplo: (valor-verdadero? "FLP") da #t.
      [else #t]

      )

    )

  )


;; ============================================================================
; PRIMITIVAS BINARIAS
;; ============================================================================

; Hace la operacion de una primitiva binaria con el valor de la izquierda y el
; de la derecha, que ya vienen evaluados.
; Ejemplo: (aplicar-primitiva-binaria (primitiva-suma) 4 5) da 9.
(define aplicar-primitiva-binaria

  ; Recibe la primitiva, el valor de la izquierda y el valor de la derecha.
  ; Ejemplo: en (7 ~ 2) prim = (primitiva-resta), valor1 = 7 y valor2 = 2.
  (lambda (prim valor1 valor2)

    ; cases mira cual de las once primitivas binarias llego.
    ; Ejemplo: en (7 * 2) llega (primitiva-multiplicacion).
    (cases primitiva-binaria prim

      ; Suma: el valor de la izquierda mas el de la derecha.
      ; Ejemplo: (4 + 5) da 9 y (2.5 + 1) da 3.5.
      (primitiva-suma () (+ valor1 valor2))

      ; Resta: el de la izquierda menos el de la derecha.
      ; Ejemplo: (4 ~ -5) da 9.
      (primitiva-resta () (- valor1 valor2))

      ; Multiplicacion: el de la izquierda por el de la derecha.
      ; Ejemplo: (3 * 7) da 21.
      (primitiva-multiplicacion () (* valor1 valor2))

      ; Division: el de la izquierda entre el de la derecha.
      ; Ejemplo: (10 / 2) da 5 y (10 / 4) da 2.5.
      (primitiva-division ()

                          ; Si la division da exacta, devolvemos el resultado tal cual.
                          ; Ejemplo: (/ 10 2) da 5, que es entero.
                          (if (integer? (/ valor1 valor2))

                              ; Se devuelve el entero.
                              ; Ejemplo: 5.
                              (/ valor1 valor2)

                              ; Si no, Racket daria una fraccion; exact->inexact la vuelve decimal.
                              ; Ejemplo: (/ 10 4) daria 5/2 y queda 2.5.
                              (exact->inexact (/ valor1 valor2))

                              )

                          )

      ; Concatenar: pega las dos cadenas en una sola.
      ; Ejemplo: ("hola " concat "mundo") da "hola mundo".
      (primitiva-concatenar () (string-append valor1 valor2))

      ; Igual: True si los dos valores son iguales.
      ; Ejemplo: (2 == 2.0) da #t y ("Ana" == "Luis") da #f.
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
      ; Ejemplo: ("rojo" != "verde") da #t y (3 != 3.0) da #f.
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

      ; Mayor: True si el de la izquierda es mas grande.
      ; Ejemplo: (5 > 9) da #f.
      (primitiva-mayor () (> valor1 valor2))

      ; Menor: True si el de la izquierda es mas pequeno.
      ; Ejemplo: (5 < 9) da #t.
      (primitiva-menor () (< valor1 valor2))

      ; Mayor o igual: True si el de la izquierda es mas grande o igual.
      ; Ejemplo: (18 >= 18) da #t.
      (primitiva-mayor-igual () (>= valor1 valor2))

      ; Menor o igual: True si el de la izquierda es mas pequeno o igual.
      ; Ejemplo: (7 <= 2) da #f.
      (primitiva-menor-igual () (<= valor1 valor2))

      )

    )

  )


;; ============================================================================
;; PRIMITIVAS UNARIAS
;; ============================================================================

; Hace la operacion de una primitiva unaria con un solo valor ya evaluado.
; Ejemplo: (aplicar-primitiva-unaria (primitiva-add1) 4) da 5.
(define aplicar-primitiva-unaria

  ; Recibe la primitiva y el valor sobre el que se aplica.
  ; Ejemplo: en longitud("hola") prim = (primitiva-longitud) y valor = "hola".
  (lambda (prim valor)

    ; cases mira cual de las cinco primitivas unarias llego.
    ; Ejemplo: en add1(x) llega (primitiva-add1).
    (cases primitiva-unaria prim

      ; add1: le suma 1 al numero.
      ; Ejemplo: add1(4) da 5 y add1(2.5) da 3.5.
      (primitiva-add1 () (+ valor 1))

      ; sub1: le resta 1 al numero.
      ; Ejemplo: sub1(4) da 3.
      (primitiva-sub1 () (- valor 1))

      ; longitud: cuenta los caracteres de la cadena.
      ; Ejemplo: longitud("hola") da 4 y longitud("") da 0.
      (primitiva-longitud () (string-length valor))

      ; neg: invierte el valor de verdad, usando la regla de valor-verdadero?.
      ; Ejemplo: neg(True) da #f, neg(False) da #t y neg(0) da #t.
      (primitiva-negacion () (not (valor-verdadero? valor)))

      ; print: muestra el valor en pantalla y ademas lo devuelve.
      ; Ejemplo: print("hola") escribe hola y devuelve "hola".
      (primitiva-print ()

                       ; begin hace varias cosas en orden y devuelve la ultima.
                       ; Ejemplo: primero muestra, luego salta de linea y al final devuelve.
                       (begin

                         ; Si es un booleano, se muestra como en LogicFusion y no como en Racket.
                         ; Ejemplo: #t se muestra True y #f se muestra False.
                         (if (boolean? valor)

                             ; Elegimos que palabra mostrar segun el booleano.
                             ; Ejemplo: si valor es #t se escribe True.
                             (if valor (display "True") (display "False"))

                             ; Cualquier otro valor se muestra tal cual.
                             ; Ejemplo: print(42) escribe 42 y print("hola") escribe hola.
                             (display valor)

                             )

                         ; Saltamos de linea para que lo siguiente salga abajo.
                         ; Ejemplo: dos print seguidos salen en dos lineas distintas.
                         (newline)

                         ; Devolvemos el mismo valor, para poder usar print dentro de otra expresion.
                         ; Ejemplo: ("total: " concat print("5")) muestra 5 y luego concatena.
                         valor

                         )

                       )

      )

    )

  )



;; ============================================================================
;; PROCEDIMIENTOS
;; ============================================================================

; Tipo de dato procval: es el valor que queda guardado cuando se crea un lambda.
; Ejemplo: proc doble = lambda (int x) { return (x * 2); }  guarda una closure en doble.
(define-datatype procval procval?

  ; Unica variante: la closure, una caja con tres casillas.
  ; Ejemplo: (closure '(x) <cuerpo> amb) es el procedimiento doble ya creado.
  (closure

   ; Casilla 1: los nombres de los parametros, en una lista de simbolos.
   ; Ejemplo: en lambda (int x, int y) {...} los parametros son '(x y).
   (parametros (list-of symbol?))

   ; Casilla 2: el cuerpo del lambda, guardado como arbol y SIN evaluar todavia.
   ; Ejemplo: en return (x + y); el cuerpo es (exp-primitiva-binaria ...).
   (cuerpo expresion?)

   ; Casilla 3: el ambiente que existia cuando se creo el lambda.
   ; Ejemplo: si el lambda se crea en GLOBALS, aqui queda guardada la memoria de GLOBALS.
   (amb ambiente?)))




;; ============================================================================
;; EVALUAR EXPRESIONES
;; ============================================================================

; Convierte una expresion (un nodo del arbol) en un valor, buscando las
; variables en el ambiente. Es el corazon del interpretador.
; Ejemplo: (evaluar-expresion (exp-numero 5) (vacio)) da 5.
(define evaluar-expresion

  ; Recibe la expresion a evaluar y el ambiente donde buscar las variables.
  ; Ejemplo: exp = (a + b) y amb = (extendido '(a b) '(10 4) (vacio)).
  (lambda (exp amb)

    ; cases mira cual de las diez variantes de expresion llego.
    ; Ejemplo: 42 llega como (exp-numero 42).
    (cases expresion exp

      ; Un numero se evalua a si mismo.
      ; Ejemplo: (exp-numero 42) da 42.
      (exp-numero (numero) numero)

      ; Una cadena llega con comillas desde el escaner; substring se las quita.
      ; Ejemplo: "\"hola\"" va de la posicion 1 a la 5 y queda "hola".
      (exp-cadena (texto) (substring texto 1 (- (string-length texto) 1)))

      ; La palabra True se guarda como el booleano verdadero de Racket.
      ; Ejemplo: True da #t.
      (exp-verdadero () #t)

      ; La palabra False se guarda como el booleano falso de Racket.
      ; Ejemplo: False da #f.
      (exp-falso () #f)

      ; Una variable se busca en el ambiente con apply-env.
      ; Ejemplo: a con a = 10 da 10.
      (exp-variable (identificador) (apply-env amb identificador))

      ; Primitiva binaria: se evaluan los dos lados y luego se hace la operacion.
      ; Ejemplo: (a + b) con a = 10 y b = 4.
      (exp-primitiva-binaria (exp-izquierda prim exp-derecha)

                             ; let guarda los dos valores ya evaluados.
                             ; Ejemplo: valor1 = 10 y valor2 = 4.
                             (let

                                 (

                                  ; Evaluamos el lado izquierdo.
                                  ; Ejemplo: a da 10.
                                  (valor1 (evaluar-expresion exp-izquierda amb))

                                  ; Evaluamos el lado derecho.
                                  ; Ejemplo: b da 4.
                                  (valor2 (evaluar-expresion exp-derecha amb))

                                  )

                               ; Con los dos valores listos se aplica la primitiva.
                               ; Ejemplo: suma de 10 y 4 da 14.
                               (aplicar-primitiva-binaria prim valor1 valor2)

                               )

                             )

      ; Primitiva unaria: se evalua el operando y luego se hace la operacion.
      ; Ejemplo: longitud(nombre) con nombre = "Ana" da 3.
      (exp-primitiva-unaria (prim exp-operando)

                            ; Se evalua el operando y se le aplica la primitiva.
                            ; Ejemplo: nombre da "Ana" y longitud de "Ana" da 3.
                            (aplicar-primitiva-unaria prim (evaluar-expresion exp-operando amb))

                            )

      ; Condicional: se evalua la condicion y se escoge una sola rama.
      ; Ejemplo: if ((a > b)) { a } else { b } con a = 10 y b = 4 da 10.
      (exp-condicional (condicion exp-verdadera exp-falsa)

                       ; valor-verdadero? decide si la condicion cuenta como verdadera.
                       ; Ejemplo: (10 > 4) da #t, que es verdadero.
                       (if (valor-verdadero? (evaluar-expresion condicion amb))

                           ; Si es verdadera, se evalua solo la rama del if.
                           ; Ejemplo: se evalua a y da 10.
                           (evaluar-expresion exp-verdadera amb)

                           ; Si es falsa, se evalua solo la rama del else.
                           ; Ejemplo: en if (False) { 1 } else { 2 } da 2.
                           (evaluar-expresion exp-falsa amb)

                           )

                       )

      ; Lambda: no se ejecuta nada, solo se arma la closure con el ambiente actual.
      ; Ejemplo: lambda (int x) { return (x * 2); } da (closure '(x) <cuerpo> amb).
      (exp-procedimiento (tipos parametros cuerpo)

                         ; Los tipos no se guardan; la closure lleva parametros, cuerpo y amb.
                         ; Ejemplo: tipos = (int), parametros = (x).
                         (closure parametros cuerpo amb)

                         )

      ; Invocacion: evaluar <procedimiento> (<argumentos>) finEval.
      ; Ejemplo: evaluar doble (21) finEval.
      (exp-aplicacion (operador operandos)

                      ; let guarda el procedimiento y los argumentos ya evaluados.
                      ; Ejemplo: proc = la closure de doble y args = (21).
                      (let

                          (

                           ; Evaluamos el operador: deberia dar una closure.
                           ; Ejemplo: doble se busca en el ambiente y da su closure.
                           (proc (evaluar-expresion operador amb))

                           ; map evalua cada argumento y devuelve la lista de valores.
                           ; Ejemplo: los operandos (a, b) con a = 10 y b = 4 dan (10 4).
                           (args (map (lambda (operando) (evaluar-expresion operando amb)) operandos))

                           )

                        ; Revisamos que de verdad sea un procedimiento.
                        ; Ejemplo: una closure si lo es; el numero 5 no.
                        (if (procval? proc)

                            ; Si lo es, se aplica a los argumentos.
                            ; Ejemplo: doble aplicado a (21) da 42.
                            (aplicar-procedimiento proc args)

                            ; Si no lo es, lanzamos un error.
                            ; Ejemplo: evaluar 5 (2) finEval da este error.
                            (eopl:error 'evaluar-expresion
                                        "No se puede invocar porque no es un procedimiento: ~s" proc)

                            )

                        )

                      )

      )

    )

  )


; Ejecuta una closure con los valores de los argumentos.
; Ejemplo: la closure de doble con args = (21) da 42.
(define aplicar-procedimiento

  ; Recibe la closure y la lista de argumentos ya evaluados.
  ; Ejemplo: proc = (closure '(x) <cuerpo> amb) y args = (21).
  (lambda (proc args)

    ; cases abre la closure para sacar sus tres casillas.
    ; Ejemplo: parametros = (x), cuerpo = (x * 2) y amb = el ambiente guardado.
    (cases procval proc

      ; La unica variante es la closure.
      ; Ejemplo: (closure '(x) <cuerpo> amb).
      (closure (parametros cuerpo amb)

               ; length cuenta elementos: debe haber tantos argumentos como parametros.
               ; Ejemplo: (x) tiene 1 parametro y (21) tiene 1 argumento: esta bien.
               (if (= (length parametros) (length args))

                   ; Se evalua el cuerpo en el ambiente GUARDADO en la closure,
                   ; extendido con cada parametro ligado a su argumento.
                   ; Ejemplo: (x * 2) se evalua con x = 21 y da 42.
                   (evaluar-expresion cuerpo (extendido parametros args amb))

                   ; Si no coinciden, lanzamos un error, como en el Taller III.
                   ; Ejemplo: doble con (1, 2) da "espera 1 argumentos y recibio 2".
                   (eopl:error 'aplicar-procedimiento
                               "El procedimiento espera ~s argumentos y recibio ~s"
                               (length parametros) (length args))

                   )

               )

      )

    )

  )



;; ============================================================================
;; VALIDACION DE TIPOS
;; ============================================================================

; Revisa que el valor de una variable coincida con el tipo que se declaro.
; Si coincide devuelve el mismo valor; si no, lanza un error.
; Ejemplo: int a = 10;  pasa, pero  int a = "hola";  da error.
(define validar-tipo

  ; Recibe el tipo declarado, el valor ya evaluado y el nombre de la variable.
  ; Ejemplo: en int a = 10;  tipo-declarado = (tipo-entero), valor = 10, nombre = a.
  (lambda (tipo-declarado valor nombre)

    ; cases mira cual de los cinco tipos se declaro.
    ; Ejemplo: en string nombre = "Ana";  llega (tipo-cadena).
    (cases tipo tipo-declarado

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

      ; void: no se valida nada, acepta cualquier valor, como dice el enunciado.
      ; Ejemplo: void sinTipo = 5;  y  void sinTipo = "hola";  pasan los dos.
      (tipo-void () valor)

      )

    )

  )


;; ============================================================================
;; EVALUAR PROGRAMAS
;; ============================================================================

; Ambiente con el que arranca todo programa: vacio, sin ninguna variable.
; Ejemplo: las variables de GLOBALS se van poniendo encima de este ambiente.
(define ambiente-inicial (vacio))


; Evalua UNA declaracion de GLOBALS y devuelve el ambiente con esa variable agregada.
; Ejemplo: int a = 10;  pone a = 10 encima del ambiente que recibe.
(define evaluar-declaracion

  ; Recibe la declaracion y el ambiente que ya tiene las declaraciones anteriores.
  ; Ejemplo: dec = int b = (a * 2);  y amb ya tiene a = 10.
  (lambda (dec amb)

    ; cases mira cual de los tres tipos de declaracion llego.
    ; Ejemplo: int a = 10;  llega como (dec-variable ...).
    (cases declaracion dec

      ; Variable: se evalua su valor, se valida el tipo y se agrega al ambiente.
      ; Ejemplo: int a = 10;  da un ambiente nuevo con a = 10.
      (dec-variable (tipo-declarado nombre exp)

                    ; extendido pone la nueva variable encima del ambiente anterior.
                    ; Ejemplo: (extendido '(a) '(10) amb).
                    (extendido

                     ; El nombre de la variable, en una lista de un solo elemento.
                     ; Ejemplo: (a).
                     (list nombre)

                     ; Su valor ya evaluado y revisado por validar-tipo, tambien en una lista.
                     ; Ejemplo: (10); si fuera int a = "hola"; aqui saldria el error.
                     (list (validar-tipo tipo-declarado (evaluar-expresion exp amb) nombre))

                     ; Debajo queda el ambiente con las declaraciones anteriores.
                     ; Ejemplo: el ambiente vacio, si es la primera declaracion.
                     amb)

                    )

      ; Constante: por ahora se guarda igual que una variable, con su tipo validado.
      ; Ejemplo: const float pi = 3.1415;  da un ambiente nuevo con pi = 3.1415.
      (dec-constante (tipo-declarado nombre exp)

                     ; Igual que la variable: nombre, valor validado y ambiente anterior.
                     ; Ejemplo: (extendido '(pi) '(3.1415) amb).
                     (extendido (list nombre)
                                (list (validar-tipo tipo-declarado (evaluar-expresion exp amb) nombre))
                                amb)

                     )

      ; Procedimiento: se evalua el lambda, que da una closure, y se agrega al ambiente.
      ; Ejemplo: proc doble = lambda (int x) {...}  da un ambiente nuevo con doble = closure.
      (dec-procedimiento (nombre exp)

                         ; let guarda el valor que dio la expresion despues de proc.
                         ; Ejemplo: valor = (closure '(x) <cuerpo> amb).
                         (let ((valor (evaluar-expresion exp amb)))

                           ; Revisamos que de verdad sea un procedimiento.
                           ; Ejemplo: una closure si lo es; el numero 5 no.
                           (if (procval? valor)

                               ; Si lo es, lo agregamos al ambiente con su nombre.
                               ; Ejemplo: (extendido '(doble) (list closure) amb).
                               (extendido (list nombre) (list valor) amb)

                               ; Si no, lanzamos un error.
                               ; Ejemplo: proc p = 5  da "p se declaro con proc pero no es un procedimiento".
                               (eopl:error 'evaluar-declaracion
                                           "~s se declaro con proc pero no es un procedimiento: ~s" nombre valor)

                               )

                           )

                         )

      )

    )

  )


; Evalua todas las declaraciones de GLOBALS en orden y devuelve el ambiente final.
; Ejemplo: GLOBALS { int a = 10; int b = (a * 2); }  da un ambiente con a = 10 y b = 20.
(define evaluar-declaraciones

  ; Recibe la lista de declaraciones y el ambiente que se va armando.
  ; Ejemplo: declaraciones = (int a = 10; int b = (a * 2);) y amb = (vacio).
  (lambda (declaraciones amb)

    ; Si ya no quedan declaraciones, el ambiente esta completo.
    ; Ejemplo: GLOBALS { } devuelve el mismo ambiente vacio.
    (if (null? declaraciones)

        ; Devolvemos el ambiente con todas las variables.
        ; Ejemplo: el ambiente con a = 10 y b = 20.
        amb

        ; Si quedan, evaluamos la primera y seguimos con el resto en el ambiente nuevo.
        ; Ejemplo: despues de int a = 10;  sigue int b = (a * 2);  que ya puede ver a.
        (evaluar-declaraciones (cdr declaraciones)
                               (evaluar-declaracion (car declaraciones) amb))

        )

    )

  )


; Punto de entrada: arma el ambiente de GLOBALS y evalua el cuerpo de PROGRAM.
; Ejemplo: GLOBALS { int a = 2; } PROGRAM { (a + 3) }  da 5.
(define evaluar-programa

  ; Recibe el arbol completo que armo scan&parse.
  ; Ejemplo: (un-programa (lista de declaraciones) (cuerpo)).
  (lambda (pgm)

    ; cases abre el programa; solo existe la variante un-programa.
    ; Ejemplo: declaraciones = (int a = 2;) y cuerpo = (a + 3).
    (cases programa pgm

      ; Sacamos las declaraciones de GLOBALS y la expresion de PROGRAM.
      ; Ejemplo: en GLOBALS { int a = 2; } PROGRAM { (a + 3) }.
      (un-programa (declaraciones cuerpo)

                   ; Evaluamos el cuerpo en el ambiente que dejaron las declaraciones.
                   ; Ejemplo: (a + 3) con a = 2 da 5.
                   (evaluar-expresion cuerpo
                                      (evaluar-declaraciones declaraciones ambiente-inicial))

                   )

      )

    )

  )


;; ============================================================================
;;  EJEMPLOS DE CADA PRODUCCION USANDO scan&parse
;; ============================================================================
;; Un ejemplo por cada produccion de la gramatica: 1 de <programa>,
;; 3 de <declaracion>, 5 de <tipo>, 10 de <expresion>, 11 de
;; <primitiva-binaria> y 5 de <primitiva-unaria>.


;; ---------------------------------------------------------------------------
;;  Produccion <programa>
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





;; ============================================================================
;; INTERPRETADOR
;; ============================================================================

; El ciclo que lee un programa, lo evalua y muestra el resultado, una y otra vez.
; Ejemplo: se escribe (interpretador) y luego  GLOBALS { int a = 2; } PROGRAM { (a + 3) }
(define interpretador

  ; make-rep-loop arma el ciclo leer-evaluar-imprimir (read-eval-print loop).
  ; Ejemplo: muestra el prompt, espera un programa, lo evalua y vuelve a empezar.
  (sllgen:make-rep-loop

   ; El texto que aparece cuando el interpretador espera un programa.
   ; Ejemplo: LogicFusion --> GLOBALS { } PROGRAM { 42 }
   "LogicFusion --> "

   ; La funcion que recibe el arbol de cada programa y lo evalua.
   ; Ejemplo: el arbol de  GLOBALS { } PROGRAM { 42 }  da 42.
   (lambda (pgm) (evaluar-programa pgm))

   ; El lector: parte en tokens lo que se escribe y arma el arbol con la gramatica.
   ; Ejemplo: convierte el texto escrito en (un-programa () (exp-numero 42)).
   (sllgen:make-stream-parser lexica gramatica)

   )

  )



;; ============================================================================
;; PRUEBAS DE LA SEMANTICA
;; ============================================================================
;; Cada prueba ejecuta un programa completo con evaluar-programa y muestra el
;; resultado. Encima de cada una esta el resultado que debe salir.


;; ---------------------------------------------------------------------------
;; Valores: numeros, cadenas y booleanos
;; ---------------------------------------------------------------------------

; P01 - Un numero se evalua a si mismo.
; Resultado: 42
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { 42 }")))
(display "\n")

; P02 - Una cadena pierde las comillas que deja el escaner.
; Resultado: hola mundo
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { \"hola mundo\" }")))
(display "\n")

; P03 - True se guarda como el booleano verdadero de Racket.
; Resultado: #t
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { True }")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Variables, constantes y tipos
;; ---------------------------------------------------------------------------

; P04 - Variable int declarada en GLOBALS y usada en PROGRAM.
; Resultado: 10
(display (evaluar-programa (scan&parse "GLOBALS { int a = 10; } PROGRAM { a }")))
(display "\n")

; P05 - Una variable float puede guardar un entero.
; Resultado: 2
(display (evaluar-programa (scan&parse "GLOBALS { float r = 2; } PROGRAM { r }")))
(display "\n")

; P06 - Una constante se declara y se usa igual que una variable.
; Resultado: 3.1415
(display (evaluar-programa (scan&parse "GLOBALS { const float pi = 3.1415; } PROGRAM { pi }")))
(display "\n")

; P07 - Variable string usada con concat.
; Resultado: Hola Robinson
(display (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { (\"Hola \" concat nombre) }")))
(display "\n")

; P08 - Variable bool usada como condicion del if.
; Resultado: si
(display (evaluar-programa (scan&parse "GLOBALS { bool docente = True; } PROGRAM { if (docente) { \"si\" } else { \"no\" } }")))
(display "\n")

; P09 - Una variable void acepta cualquier valor, aqui una cadena.
; Resultado: cualquier cosa
(display (evaluar-programa (scan&parse "GLOBALS { void x = \"cualquier cosa\"; } PROGRAM { x }")))
(display "\n")

; P10 - Cada declaracion ve las anteriores: b usa el valor de a.
; Resultado: 20
(display (evaluar-programa (scan&parse "GLOBALS { int a = 10; int b = (a * 2); } PROGRAM { b }")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Primitivas binarias
;; ---------------------------------------------------------------------------

; P11 - Suma y multiplicacion anidadas: (2 + 3) * 4.
; Resultado: 20
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { ((2 + 3) * 4) }")))
(display "\n")

; P12 - Resta con la virgulilla.
; Resultado: 6
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { (10 ~ 4) }")))
(display "\n")

; P13 - Division que no da exacta: queda en decimal.
; Resultado: 2.5
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { (10 / 4) }")))
(display "\n")

; P14 - == compara un entero y un flotante del mismo valor.
; Resultado: #t
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { (2 == 2.0) }")))
(display "\n")

; P15 - != entre dos cadenas distintas.
; Resultado: #t
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { (\"rojo\" != \"verde\") }")))
(display "\n")

; P16 - Relacional con variables: 18 >= 18.
; Resultado: #t
(display (evaluar-programa (scan&parse "GLOBALS { int edad = 18; } PROGRAM { (edad >= 18) }")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Primitivas unarias
;; ---------------------------------------------------------------------------

; P17 - add1 y sub1 anidados: sub1(5) da 4 y add1(4) da 5.
; Resultado: 5
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { add1(sub1(5)) }")))
(display "\n")

; P18 - longitud de una variable string.
; Resultado: 8
(display (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { longitud(nombre) }")))
(display "\n")

; P19 - neg invierte False.
; Resultado: #t
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { neg(False) }")))
(display "\n")

; P20 - print muestra el valor y ademas lo devuelve, por eso sale dos veces.
; Resultado: Bienvenidos a LogicFusion  (dos veces)
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { print(\"Bienvenidos a LogicFusion\") }")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Condicional
;; ---------------------------------------------------------------------------

; P21 - Condicion verdadera: toma la rama del if.
; Resultado: Mayor
(display (evaluar-programa (scan&parse "GLOBALS { int edad = 20; } PROGRAM { if ((edad >= 18)) { \"Mayor\" } else { \"Menor\" } }")))
(display "\n")

; P22 - Condicion numerica en 0: es falsa y toma el else.
; Resultado: 2
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { if ((4 ~ 4)) { 1 } else { 2 } }")))
(display "\n")

; P23 - if anidado dentro de otro if.
; Resultado: Adolescente
(display (evaluar-programa (scan&parse "GLOBALS { int edad = 15; } PROGRAM { if ((edad < 13)) { \"Nino\" } else { if ((edad < 18)) { \"Adolescente\" } else { \"Adulto\" } } }")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Procedimientos e invocacion
;; ---------------------------------------------------------------------------

; P24 - Procedimiento de un parametro declarado con proc.
; Resultado: 42
(display (evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { evaluar doble (21) finEval }")))
(display "\n")

; P25 - Procedimiento de dos parametros con variables como argumentos.
; Resultado: 14
(display (evaluar-programa (scan&parse "GLOBALS { int a = 10; int b = 4; proc suma = lambda (int x, int y) { return (x + y); } } PROGRAM { evaluar suma (a, b) finEval }")))
(display "\n")

; P26 - Procedimiento sin parametros.
; Resultado: 7
(display (evaluar-programa (scan&parse "GLOBALS { proc siete = lambda () { return 7; } } PROGRAM { evaluar siete () finEval }")))
(display "\n")

; P27 - Lambda escrito e invocado en el mismo lugar.
; Resultado: 10
(display (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { evaluar lambda (int x) { return add1(x); } (9) finEval }")))
(display "\n")

; P28 - El if dentro de un procedimiento: el mayor de dos numeros.
; Resultado: 10
(display (evaluar-programa (scan&parse "GLOBALS { proc mayor = lambda (int x, int y) { return if ((x > y)) { x } else { y }; } } PROGRAM { evaluar mayor (10, 4) finEval }")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Closures y alcance estatico
;; ---------------------------------------------------------------------------

; P29 - La closure recuerda la variable n de GLOBALS.
; Resultado: 15
(display (evaluar-programa (scan&parse "GLOBALS { int n = 10; proc sumarN = lambda (int x) { return (x + n); } } PROGRAM { evaluar sumarN (5) finEval }")))
(display "\n")

; P30 - Un procedimiento que devuelve otro procedimiento: sumador recuerda n = 10.
; Resultado: 15
(display (evaluar-programa (scan&parse "GLOBALS { proc sumador = lambda (int n) { return lambda (int m) { return (n + m); }; } } PROGRAM { evaluar evaluar sumador (10) finEval (5) finEval }")))
(display "\n")

; P31 - Un procedimiento que recibe otro procedimiento como argumento.
; Resultado: 21
(display (evaluar-programa (scan&parse "GLOBALS { proc aplicar = lambda (void f, int x) { return evaluar f (x) finEval; } proc triple = lambda (int m) { return (m * 3); } } PROGRAM { evaluar aplicar (triple, 7) finEval }")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Programa completo
;; ---------------------------------------------------------------------------

; P32 - Variables, constante, procedimiento, if e invocacion juntos.
; Resultado: 20
(display (evaluar-programa (scan&parse "
% Programa de ejemplo del README
GLOBALS {
  int a = 10;
  int b = 4;
  const int c = 2;
  proc mayor = lambda (int x, int y) { return if ((x > y)) { x } else { y }; }
}
PROGRAM {
  (evaluar mayor (a, b) finEval * c)
}")))
(display "\n")


;; ---------------------------------------------------------------------------
;; Casos de error
;; ---------------------------------------------------------------------------
;; Un error detiene el archivo, por eso estas pruebas quedan dentro de #| |#.
;; Para verlas, copiar cada una a la ventana de abajo despues de presionar Run.

#|

; X01 - El tipo no coincide con el declarado.
; Resultado: validar-tipo: La variable a es int y no puede guardar "hola"
(evaluar-programa (scan&parse "GLOBALS { int a = \"hola\"; } PROGRAM { a }"))

; X02 - Un decimal no cabe en un int.
; Resultado: validar-tipo: La variable a es int y no puede guardar 3.5
(evaluar-programa (scan&parse "GLOBALS { int a = 3.5; } PROGRAM { a }"))

; X03 - Un numero no cabe en un bool.
; Resultado: validar-tipo: La variable activo es bool y no puede guardar 1
(evaluar-programa (scan&parse "GLOBALS { bool activo = 1; } PROGRAM { activo }"))

; X04 - Variable que no existe.
; Resultado: apply-env: Error, la variable no existe: w
(evaluar-programa (scan&parse "GLOBALS { int a = 1; } PROGRAM { w }"))

; X05 - Una declaracion no ve las que vienen despues.
; Resultado: apply-env: Error, la variable no existe: a
(evaluar-programa (scan&parse "GLOBALS { int b = a; int a = 1; } PROGRAM { b }"))

; X06 - Mas argumentos de los que espera el procedimiento.
; Resultado: aplicar-procedimiento: El procedimiento espera 1 argumentos y recibio 2
(evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return (x * 2); } } PROGRAM { evaluar doble (1, 2) finEval }"))

; X07 - Invocar algo que no es un procedimiento.
; Resultado: evaluar-expresion: No se puede invocar porque no es un procedimiento: 5
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { evaluar 5 (2) finEval }"))

; X08 - proc exige un lambda.
; Resultado: evaluar-declaracion: p se declaro con proc pero no es un procedimiento: 5
(evaluar-programa (scan&parse "GLOBALS { proc p = 5 } PROGRAM { p }"))

; X09 - Division entre cero.
; Resultado: /: division by zero
(evaluar-programa (scan&parse "GLOBALS { } PROGRAM { (5 / 0) }"))

; X10 - Limitacion conocida: todavia no hay recursion.
; Resultado: apply-env: Error, la variable no existe: fact
(evaluar-programa (scan&parse "GLOBALS { proc fact = lambda (int n) { return if ((n == 0)) { 1 } else { (n * evaluar fact ((n ~ 1)) finEval) }; } } PROGRAM { evaluar fact (5) finEval }"))

|#