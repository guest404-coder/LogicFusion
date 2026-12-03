# LogicFusion

Proyecto del curso **Fundamentos de Lenguajes de Programación (FLP)**
Universidad del Valle — Docente: Robinson Andrey Duque Agudelo

LogicFusion es un lenguaje de programación que combina los paradigmas funcional
e imperativo. Su intérprete está escrito en Racket con `#lang eopl`, usando
SLLGEN para el escáner y el parser.

**Estado del repositorio:** contiene la **especificación léxica y gramatical**
del lenguaje, es decir, cómo se escribe un programa de LogicFusion y qué árbol
de sintaxis abstracta se arma con él, y la **semántica** de todo lo que la
gramática acepta hoy: ambientes con **valores denotados por referencia**
(`Ref(valores expresados)`), valor de verdad, primitivas binarias y
unarias, closures, aplicación de procedimientos, **procedimientos recursivos y
recursión mutua**, las secuencias **`LOCALS`** (también con procedimientos
recursivos adentro) y **`BLOCK`**, la **asignación** `a -> 9`, los ciclos
**`while`** y **`for`**, la estructura de control **`switch`**, evaluación de
expresiones, validación de tipos, evaluación
de programas completos con la **función principal `main`** y el ciclo
`interpretador`. **Un programa de LogicFusion ya se puede ejecutar**, con
`evaluar-programa` o escribiéndolo directamente en el `interpretador`, y toda
esa semántica está comprobada con **140 pruebas** y **69 casos de error**. Lo que sigue son las características
más avanzadas del enunciado.

## Integrantes

- Sergio Andre Sánchez Ortiz — 2178692-3743
- Wilson Camilo Garces Zuñiga — 2310105-3743
- Nicolas Felipe Mosorongo Duarte — 2610121-3743
- Igino Valencia Mateus — 2110308-3743

## Tareas desempeñadas de cada integrante del grupo

### Igino Valencia Mateus

Especificación gramatical y léxica de las siguientes características del
lenguaje:

- declaración de variables, constantes y procedimientos
- tipos de datos `int`, `float`, `string`, `bool`, `void`
- definición de expresiones como números, cadenas, booleanos, variables,
  primitivas binarias, primitivas unarias, condicionales, procedimientos e
  invocación de procedimientos
- primitivas binarias aritméticas (`+ - * /`) y relacionales
  (`== != > < >= <=`), sin paréntesis obligatorios y con precedencia
- primitivas de cadenas `longitud` y `concatenar`
- primitivas unarias `add1`, `sub1`, `longitud`, `neg` y `print`

Semántica de las primitivas binarias:

- `aplicar-primitiva-aditiva`, `aplicar-primitiva-multiplicativa` y
  `aplicar-primitiva-relacional` (al principio era una sola,
  `aplicar-primitiva-binaria`), que reciben la primitiva y los dos valores ya
  evaluados y hacen la operación:
  - aritméticas `+ - * /`; la división da un entero si es exacta y un decimal
    si no, por ejemplo `10 / 4` da `2.5`
  - relacionales `== != > < >= <=`, que devuelven `True` o `False`; `==` y `!=`
    tratan como iguales un entero y un flotante del mismo valor, por ejemplo
    `2 == 2.0` da `True`
- `concatenar`, que pega dos cadenas en una sola (al principio era el
  operador `concat`)

Validación de tipos y evaluación de programas:

- `validar-tipo`, que revisa al declarar que el valor coincida con el tipo
  declarado y da error si no; devuelve el mismo valor cuando todo está bien:
  - `int` exige un entero exacto, sin punto: `int a = 3.5;` da error
  - `float` acepta cualquier número, también enteros, como en
    `const float valor2 = 20;` del enunciado
  - `string` exige una cadena y `bool` exige `True` o `False`
  - `void` no valida nada y acepta cualquier valor
- `ambiente-inicial`, el ambiente vacío con el que arranca todo programa
- `evaluar-declaracion`, que evalúa una declaración de `GLOBALS` y devuelve el
  ambiente con esa variable agregada:
  - variables y constantes: evalúa el valor, lo valida con `validar-tipo` y lo
    guarda
  - procedimientos: los guarda con su nombre para poder invocarlos
- `evaluar-declaraciones`, que recorre las declaraciones de `GLOBALS` en orden,
  de modo que cada una puede usar las anteriores: en
  `int a = 10; int b = (a * 2);` la variable `b` ya ve a `a`
- `evaluar-programa`, el punto de entrada: arma el ambiente de `GLOBALS` y
  evalúa en él lo que devuelve la función principal `main`

Función principal `main`, como en todos los ejemplos del enunciado
(*"PROGRAM contiene la función principal y el código ejecutable"*):

- la producción de `<programa>` pasó a ser
  `GLOBALS { ... } PROGRAM { proc main () { return <expresion>; } }`; las
  palabras fijas no se guardan en el árbol, así que el constructor sigue siendo
  `un-programa (declaraciones cuerpo)` y `evaluar-programa` no tuvo que cambiar
- todos los ejemplos de `scan&parse`, las pruebas, los casos de error, el
  archivo `lenguaje.txt` y este README se reescribieron con `main`
- la prueba `P43`, con `main` escrito en varias líneas, y el caso de error
  `X11`, un programa sin `main`

Procedimientos recursivos y recursión mutua, siguiendo el `letrec` de los
ejemplos del docente (`extend-env-recursively`). Con los valores denotados por
referencia, `extendido-recursivo` se cambió después por
`extender-ambiente-recursivo` (ver la sección de Sergio):

- la variante `extendido-recursivo` del ambiente, que guarda los nombres de
  los procedimientos, sus parámetros y sus cuerpos sin evaluar
- su caso en `apply-env`: cuando se busca un procedimiento recursivo, arma la
  `closure` en ese momento con el mismo ambiente recursivo, así que el
  procedimiento se ve a sí mismo y puede llamarse las veces que necesite
- los procedimientos como un `letrec` en la gramática: el programador los
  escribe como pide el enunciado, `proc nombre = lambda (...) { return ...; }`,
  pero la producción de `<programa>` junta **todos** los `proc` de `GLOBALS`
  en un solo grupo, con cuatro listas paralelas (nombres, tipos, parámetros y
  cuerpos), igual que `letrec {<id> ({<id>}*(,)) = <exp>}* in <exp>`
- en `evaluar-programa`, un solo `extendido-recursivo` con todo el grupo,
  encima de las variables de `GLOBALS`. Así **todo `proc` es recursivo por
  defecto**, como pide el enunciado, y la **recursión mutua sale sola**, sin
  programarla aparte: `par` puede llamar a `impar` e `impar` a `par`, y un
  procedimiento puede usar a cualquier otro, declarado antes o después
- con esto se quitaron el caso `proc` de `evaluar-declaracion` y las seis
  funciones auxiliares de la versión anterior (`es-proc-lambda?`,
  `procs-seguidos`, `despues-de-procs`, `nombre-proc`, `parametros-proc` y
  `cuerpo-proc`)
- las pruebas `P33`–`P42` (factorial, Fibonacci, sumatoria, potencia,
  recursión con cadenas, combinaciones, máximo común divisor, `par`/`impar` y
  un procedimiento que usa a otro declarado después) y los casos de error
  `X08` y `X10`
- la sección de recursión y de recursión mutua del archivo de ejemplos
  `lenguaje.txt`
- comentarios del código organizados por característica del lenguaje, con
  un índice al inicio del archivo

La secuencia `LOCALS` y los procedimientos recursivos dentro de ella, como pide
el enunciado (*"Contiene un espacio para creación de cualquier cantidad de
variables locales (también funciones)"*):

- la producción `LOCALS { {<declaracion>}* {<procedimiento>}* } { <exp>; {<exp>;}* }`,
  que es una expresión, así que sirve dentro de `main` y dentro de funciones
- `ambiente-de-declaraciones`, la misma función para `GLOBALS` y `LOCALS`: las
  variables en orden y encima un solo `extendido-recursivo` con todos los
  procedimientos, como el `letrec` de clase. Así los `proc` de `LOCALS`
  también son recursivos por defecto, con recursión mutua, y ven las
  variables de afuera
- `evaluar-secuencia`, que evalúa el cuerpo en orden y devuelve la última
  expresión
- el error cuando `LOCALS` no tiene ninguna declaración local, porque el
  enunciado dice que *"debe contener por lo menos una declaración local"*
- los ejemplos `E45`–`E46`, las pruebas `P44`–`P51`, los casos de error
  `X12`–`X14` y las secciones 13 y 14 de `lenguaje.txt`

La secuencia `BLOCK`, como pide el enunciado (*"Permite ejecutar una
secuencia de expresiones en orden y retornar el resultado de la última (debe
tener mínimo una expresión)"*) y como el `begin` del intérprete de asignación
de la clase 16 (`begin <expresion> {; <expresion>}* end`):

- la producción `BLOCK { <expresion> ; {<expresion> ;}* }`, constructor
  `exp-block`: la primera expresión es obligatoria y el `arbno` junta las
  demás, igual que el cuerpo de `LOCALS`. Así el mínimo de una expresión lo
  revisa el parser
- su caso en `evaluar-expresion`: junta la primera expresión con las demás
  con `cons` y las evalúa en orden con la misma `evaluar-secuencia` de
  `LOCALS`, que devuelve el valor de la última (el `begin-exp` de clase). A
  diferencia de `LOCALS`, no tiene declaraciones ni crea un ambiente nuevo:
  todo se evalúa en el ambiente donde está escrito el `BLOCK`, así que sus
  asignaciones cambian las variables de afuera
- como es una expresión, sirve dentro de funciones y dentro de `main`, como en
  el ejemplo del enunciado
- el ejemplo `E48` de `scan&parse`, las pruebas `P61`–`P63` (el ejemplo
  `square` del enunciado con un `BLOCK` en la función y otro en `main`,
  asignaciones en orden que cambian una variable de `GLOBALS`, y un `BLOCK`
  de una sola expresión) y el caso de error `X20` (un `BLOCK` vacío)
- no se usó nada nuevo: solo `cons` y la `evaluar-secuencia` que ya existía

`print` con varios argumentos, como en los ejemplos del enunciado
(`print("Cuenta : ", count)` en el `while` y
`print("El factorial de 5 es: ", fact)`):

- `print` dejó de ser una primitiva unaria, que solo recibe un argumento, y
  pasó a tener su propia producción,
  `print ( <expresion> {, <expresion>}* )`, constructor `exp-print`. El
  primer argumento es obligatorio y el `arbno` junta los demás, así que un
  `print()` vacío lo rechaza el parser. Las primitivas unarias quedaron en
  cuatro: `add1`, `sub1`, `longitud` y `neg`
- `mostrar-valor`, que escribe un valor sin saltar de línea; los booleanos
  salen como `True` y `False`, igual que antes
- `imprimir-valores`, que recorre la lista de valores con `null?`, `car` y
  `cdr`: los escribe uno detrás del otro en la misma línea, salta de línea al
  final con `(display "\n")` y devuelve el último valor, para poder usar
  `print` dentro de otra expresión. Con un solo argumento hace exactamente lo
  mismo que antes, así que las pruebas que ya usaban `print` no cambiaron
- su caso en `evaluar-expresion`: evalúa todos los argumentos en orden con
  `map`, igual que los argumentos de una invocación, y llama a
  `imprimir-valores`
- el ejemplo `E41` ahora muestra `print("Cuenta : ", count)`, y se agregaron
  las pruebas `P64`–`P66` (dos argumentos como en el `while` del enunciado,
  valores de varios tipos con un booleano, y varios `print` en un `BLOCK` con
  una asignación en medio) y el caso de error `X21` (`print()` sin
  argumentos)
- no se usó nada nuevo: `map`, `cons`, `car`, `cdr`, `null?`, `let`,
  `display` y `boolean?`, que ya estaban en el intérprete

Relacionales con `bool`, como pide el enunciado (*"Las comparaciones
funcionan con int, bool y float"*):

- `==` y `!=` ya funcionaban con booleanos; los que daban error eran los de
  orden, `>`, `<`, `>=` y `<=`, porque Racket solo los acepta con números
- `bool-a-numero`, una función auxiliar que vuelve un booleano número con la
  misma regla del enunciado para las condiciones (*"el valor 0 se interpreta
  como falso"*): `False` da `0` y `True` da `1`. Los números se devuelven tal
  cual, así que `int` y `float` se comparan igual que antes
- en `aplicar-primitiva-binaria`, los cuatro relacionales de orden pasan
  primero sus dos valores por `bool-a-numero`. Así `(True > False)` da
  `True`, `(False >= 0.5)` da `False` y el resultado de una comparación se
  puede volver a comparar, como en `((3 > 2) > False)`
- las pruebas `P67`–`P70` (`>` entre dos variables `bool`, `<` y `<=` entre
  booleanos, `>=` entre un booleano y un flotante, y una comparación de
  comparaciones) y el caso de error `X22` (comparar una cadena con `>`, que
  el enunciado no pide)
- solo se usaron `if` y `boolean?`, que ya estaban en el intérprete

Validaciones de las instancias SAT, `solve` y su error, como pide el enunciado
(*"Se deberá implementar una operación primitiva denominada solve, que reciba
una instancia SAT y realice su evaluación mediante búsqueda exhaustiva"*):

- **validaciones** (*"El número de variables de la instancia debe ser un
  entero positivo"* y *"Los índices de las variables deben estar entre 1 y
  n"*): `validar-instancia-sat` revisa la instancia apenas se evalúa el
  `FNC`, con `validar-clausulas-sat` y `validar-literales-sat`, que recorren
  las cláusulas y los literales con `null?`, `car` y `cdr`. El índice de un
  literal es su valor absoluto (`valor-absoluto`), porque el signo solo dice
  si es la variable o su negación. Las demás condiciones (una o más
  cláusulas, uno o más literales) ya las revisa la gramática, y una misma
  variable puede aparecer varias veces, incluso con signos diferentes
- **`solve`** es una primitiva unaria más (`primitiva-solve`), porque el
  enunciado la llama *"operación primitiva"* con la forma `solve(x)`.
  `resolver-sat` hace la búsqueda exhaustiva con `buscar-asignacion`, que le
  da valor a las variables 1, 2, …, n en orden, primero `True` y después
  `False`, con recursión. Cuando tiene las n variables revisa la fórmula con
  `formula-verdadera?` (todas las cláusulas), `clausula-verdadera?` (algún
  literal) y `literal-verdadero?` (`list-ref` saca el valor de la variable;
  un literal negativo vale lo contrario). Se detiene en la primera
  asignación que sirve, y si ninguna de las 2ⁿ sirve, la instancia es
  insatisfactible
- el resultado es una lista: `(satisfactible (False True True True))` o
  `(insatisfactible ())`, como en el enunciado. Para el ejemplo 1 del
  enunciado da justo la misma asignación, `(False True True True)`
- `solve` no usa `set` ni `setref!`, así que *"no deberá modificar las
  variables, listas, vectores o diccionarios definidos en el programa"*
- **error** (*"Si recibe un valor de otro tipo, deberá generar un error"*):
  si el valor no cumple `instancia-sat?`, sale el error
  `solve debe recibir una instancia SAT y recibio 5`
- `mostrar-valor`, el que usa `print`, ahora también escribe listas entre
  paréntesis (con `mostrar-elementos`) y los booleanos de adentro como `True`
  y `False`, así que `print(solve(x))` muestra el resultado igual que el
  enunciado
- el ejemplo `E55` de `scan&parse`, las pruebas `P89`–`P93` (los dos ejemplos
  del enunciado, satisfactible e insatisfactible; `solve` con la instancia
  escrita como argumento; el resultado guardado en una variable `void` sin
  que la instancia cambie; y validaciones que sí pasan) y los casos de error
  `X30`–`X33` (`FNC 0`, un literal mayor que n, el literal `0` y `solve(5)`)
- solo se usaron `cond`, `let`, `if`, `cases`, `list`, `list-ref`, `append`
  (que aparece en el intérprete de chequeo de tipos de clase), `null?`,
  `car`, `cdr` y `pair?`

Los vectores, como pide el enunciado y su adendo 7 (*"Los vectores en
LogicFusion son estructuras de datos mutables que almacenan elementos de un
mismo tipo"*), **representados con el vector nativo de Racket**:

- cada vector (`vector-lf`) guarda sus elementos en un **vector de Racket**,
  que es la estructura que le corresponde: el adendo pide que los vectores
  sean mutables y que las posiciones se lean y se cambien por su índice, y
  con `vector-ref` y `vector-set!` eso es una sola operación sobre la
  posición, sin recorrer ni volver a armar nada. Como se escribe sobre el
  mismo vector, el cambio lo ven todas las variables que lo estén apuntando
- ese vector de elementos va dentro de una **casilla**, que es otro vector de
  Racket de dos posiciones, como las referencias de la clase 16: en la 0 el
  vector de los elementos y en la 1 el tipo `T` de `vector<T>`, que se guarda
  cuando el vector pasa la validación de una declaración. Así *"Todas las
  operaciones deben garantizar que los elementos almacenados respeten el tipo
  declarado en vector<T>, excepto cuando se utiliza el tipo de dato void"*
- la casilla hace falta porque un vector de Racket tiene **tamaño fijo**:
  `append-vector`, `insert-val-vector` y `delete-val-vector` cambian el
  tamaño, así que arman un vector nuevo y lo dejan en la casilla. `set-vector`
  no cambia el tamaño, así que escribe directamente en la posición
- **el literal `[1, 2, 3]`**, igual que en el enunciado: la producción
  `"[" {<expresion>}*(,) "]"` (`exp-vector`); no choca con nada porque ninguna
  otra regla empieza con `[`. Puede estar vacío: `[]`
- las primitivas de un argumento `vector?` y `make-vector`, las de dos
  argumentos `ref-vector`, `append-vector` y `delete-val-vector`, y una
  producción nueva para las de tres argumentos,
  `<primitiva-tres-argumentos> ( <exp> , <exp> , <exp> )`, con `set-vector` e
  `insert-val-vector` (`aplicar-primitiva-tres-argumentos`)
- cada primitiva hace lo del adendo: `vector?` dice si es un vector (una
  lista no lo es); `make-vector(n)` crea `n` posiciones y, al guardarlo en
  una variable `vector<T>`, `preparar-vector` las llena con el valor inicial
  de `T` (`valor-inicial`: `0`, `0.0`, `""`, `False`…), porque *"La
  inicialización de sus posiciones debe respetar el tipo de dato declarado"*;
  `ref-vector` da el elemento de una posición; `set-vector` lo cambia;
  `append-vector` agrega al final; `delete-val-vector` quita uno y corre los
  de la derecha a la izquierda; e `insert-val-vector(vec, pos, val)` inserta
  y corre los demás a la derecha (con `pos` igual al tamaño, queda al final)
- las cuatro operaciones *"modifican directamente el vector recibido"*,
  también si el vector se pasó a un procedimiento, y devuelven el mismo
  vector ya cambiado, pero por dos caminos distintos: `set-vector` escribe en
  la posición con `cambiar-elemento-vector!` (una sola escritura, el tamaño
  no cambia), mientras que `append-vector`, `insert-val-vector` y
  `delete-val-vector` arman un vector de Racket nuevo con
  `vector-con-final`, `vector-con-insertado` y `vector-sin-posicion`, y lo
  dejan en la casilla con `cambiar-elementos-vector!`
- los vectores nuevos se arman con `copiar-posiciones!`, una función
  recursiva que copia un tramo de un vector de Racket en otro, escrita solo
  con `make-vector`, `vector-ref`, `vector-set!` y `vector-length`, que son
  las que se usan en clase. `llenar-sin-inicializar!` hace lo mismo para
  `make-vector(n)`: escribe el valor inicial de `T` directamente en las
  posiciones que quedaron vacías
- errores: posición fuera de rango (`revisar-posicion`), un valor que no
  respeta el tipo del vector (`revisar-valor-vector`), algo que no es un
  vector (`revisar-vector`) y un tamaño negativo en `make-vector`
- `print` escribe los vectores como en el enunciado, entre corchetes y con
  comas: `[10, 30, 40]`. `mostrar-elementos` ahora recibe el separador
  (espacio para las listas y `, ` para los vectores)
- los ejemplos `E69`–`E76` de `scan&parse`, las pruebas `P110`–`P119` (cada
  ejemplo del adendo 7: los literales, `vector?`, `make-vector` con `int` y
  `bool`, `ref-vector`, `set-vector`, `append-vector`, `delete-val-vector`,
  `insert-val-vector`, que el vector se modifica dentro de un procedimiento y
  un `vector<void>`) y los casos de error `X43`–`X50`
- `P95` ahora muestra el tipo guardado en el vector:
  `#(struct:un-vector #(#(1.5 2.3 3.8) #(struct:tipo-flotante)))`
  (hoy las pruebas muestran el resultado con `mostrar-valor` y sale
  `[1.5, 2.3, 3.8]`)
- funciones de Racket por defecto que se usaron, comentadas en el código:
  `vector-set!` (cambia lo que hay en una posición de un vector de Racket,
  como en `setref!`), `vector-ref` (saca lo que hay en una posición, como en
  `deref`), `vector-length` (el tamaño de un vector de Racket), `vector`
  (arma un vector con los valores dados), `make-vector` (un vector de
  tamaño `n` lleno con un valor, como en `extender-ambiente-recursivo`),
  `list->vector` y `vector->list`. Lo demás es de clase: `cons`, `car`,
  `cdr`, `null?`, `map`, `cases`, `cond`, `let` y `eopl:error`

Revisión de lo usado en el intérprete: todo es lo visto en clase o funciones
de Racket por defecto. Además, `print` usa `let` en vez de `begin` y
`(display "\n")` en vez de `newline`, y el número de argumentos se cuenta con
`tamano-lista` (como el `tamano_lista` del Taller III) en vez de `length`.

Invocación de procedimientos como la escribe el enunciado
(*"Una llamada a un procedimiento se realiza utilizando su identificador y
suministrando los argumentos correspondientes"*: `int resultado = cuadrado(4);`):

- antes se escribía `evaluar cuadrado (4) finEval`; ahora se escribe
  `cuadrado(4)`, y las palabras `evaluar` y `finEval` ya no existen
- la variable `a` y la invocación `cuadrado(4)` empiezan las dos con un
  identificador, y SLLGEN es LL(1). Se resolvió igual que la lista y la
  primitiva binaria: se factoriza el comienzo común. La producción de las
  variables pasó a ser
  `<identificador> { ( {<expresion>}*(,) ) }*`, constructor `exp-variable`
  con el identificador y una lista de listas de argumentos (como el `idss`
  del `letrec` de clase). Con cero listas es una variable; con una es una
  invocación; con dos o más, cada lista invoca lo que devolvió la anterior:
  `sumador(10)(5)`
- no queda choque: en ninguna regla de la gramática viene un `(` después de
  una expresión, así que al ver `(` después del identificador SLLGEN sabe que
  es una lista de argumentos
- se quitó la producción `exp-aplicacion` y su caso en `evaluar-expresion`;
  el caso `exp-variable` busca el identificador con `apply-env` y llama a
  `evaluar-invocaciones`, que hace lo mismo que el `app-exp` de clase:
  evalúa los argumentos con `map` (el `eval-rands` de clase), revisa con
  `procval?` que sea un procedimiento y llama a `aplicar-procedimiento`.
  Recorre las listas de argumentos con `null?`, `car` y `cdr`
- como el operador ahora es siempre un nombre, un `lambda` ya no se invoca en
  el mismo lugar donde se escribe: se guarda en una variable y se invoca por
  su nombre (`P27`). La prueba `P30` y el ejemplo `E25` muestran
  `sumador(10)(5)`, y el caso de error `X07` es `a(2)` con `a = 5`
- todos los ejemplos de `scan&parse`, las pruebas, los casos de error y este
  README se reescribieron con la sintaxis nueva; los resultados de las
  pruebas no cambiaron

Validación del tipo de los argumentos al invocar un procedimiento:

- al invocar, cada parámetro es una variable nueva cuyo valor inicial es el
  argumento, y el enunciado pide que *"al momento de la creación de variables
  se deberá verificar que el tipo de dato indicado para una variable ...
  coincida con su valor inicial asignado"*. Antes solo se revisaba si después
  se modificaba el parámetro con `set`; ahora se revisa al invocar
- la función nueva `validar-argumentos` hace la misma revisión del
  intérprete de chequeo de tipos de clase (Clase19): en `type-of-application`,
  si el operador tiene tipo `(t1 t2 ... tn -> t)`, *"el tipo del i-ésimo
  operando debe ser ti"*, y eso se hace con
  `(for-each check-equal-type! rand-types arg-types rands)`. Aquí los
  argumentos ya son valores, así que en lugar de `check-equal-type!` se usa
  `validar-tipo`, la misma de las declaraciones, con `map` sobre las tres
  listas paralelas (tipos, argumentos y nombres de los parámetros)
- `aplicar-procedimiento` liga los parámetros con lo que devuelve
  `validar-argumentos`, después de revisar que la cantidad de argumentos sea
  la correcta. Como se usa `validar-tipo`, un parámetro `void` acepta
  cualquier argumento y uno `float` acepta un entero
- se revisa en toda invocación: en `GLOBALS`, en `LOCALS` y en cada llamada
  recursiva
- las pruebas `P130`–`P133` (un `float` que recibe enteros, un `void` que
  recibe un número y una cadena, un `list<int>` en una función recursiva y un
  `sat`) y los casos de error `X59`–`X64` (una cadena y un flotante para un
  `int`, una lista de cadenas para un `list<int>`, un número para un `sat`,
  una llamada recursiva con un booleano y un `proc` de `LOCALS`). Las pruebas
  que ya existían dan los mismos resultados

Operaciones, asignación y cadenas escritas como en el enunciado:

- antes la resta se escribía con `~` y toda operación binaria iba entre
  paréntesis: `(n ~ 1)`, `((b * h) / 2)`. Ahora se escribe como en los
  ejemplos del enunciado: `n - 1`, `count + 1`, `base * height / 2`,
  `while (count <= max_num)`
- la léxica ya no tiene reglas de número negativo: el guion es siempre un
  token aparte. Entre dos operandos es la resta; adelante de un factor es el
  menos unario (`exp-negativo`, que solo acepta números), así que `-5` sigue
  dando `-5` y `4-5` da `-1`. Los literales negativos del SAT,
  `(1 or -2 or 3)`, se arman en la gramática con `<literal>`
  (`literal-positivo` y `literal-negativo`), y `literal->numero` los vuelve
  los mismos números de antes
- sin paréntesis obligatorios hace falta la precedencia. La gramática se
  partió en niveles, uno por cada grupo de operadores: `<expresion>`
  (relacionales `== != > < >= <=`), `<suma>` (`+ -`), `<producto>` (`* /`) y
  `<factor>` (todo lo demás: números, variables, invocaciones, `if`,
  `LOCALS`...). Cada nivel junta operandos del nivel de abajo con un `arbno`,
  que arma dos listas paralelas (operadores y operandos), así que
  `2 + 3 * 4` da `14`; dentro de un mismo nivel se opera de izquierda a
  derecha (`10 - 4 - 3` da `3`). No hay choque de LL(1): en ninguna regla
  viene un operador después de una expresión
- `primitiva-binaria` se partió en `primitiva-aditiva`,
  `primitiva-multiplicativa` y `primitiva-relacional`, cada una con su
  función (los diccionarios y el `switch` usan `aplicar-primitiva-relacional`
  con `primitiva-igual`). `evaluar-expresion`, `evaluar-suma` y
  `evaluar-producto` evalúan cada nivel con `evaluar-operaciones`, que
  recorre las dos listas con `null?`, `car` y `cdr` y recibe como argumentos
  la función que evalúa los operandos y la que aplica los operadores (en
  Racket los procedimientos son valores, como las closures del lenguaje). El
  `cases` grande de antes quedó en `evaluar-factor`
- los paréntesis ahora agrupan: `(2 + 3) * 4` da `20` y
  `return (n * factorial(n - 1));` se escribe como en el enunciado.
  `exp-parentesis` se quedó con dos restos: `)` (`resto-agrupacion`) o una
  coma (`resto-lista`), así que una lista escrita con paréntesis tiene por lo
  menos dos elementos: `(5)` es el `5` agrupado y una lista de un elemento se
  escribe `make-list(5, empty)`
- la asignación ya no lleva `set`: se escribe `a -> 9`, como en el
  enunciado (también `a ->9` y `b->True`, sin espacios), y el `for` queda
  `for (i -> 1; i <= num; i -> i + 1)`. Como `a` sola ya es una variable, se
  factorizó igual que la lista y la invocación: primero se lee la operación y
  después `resto-asignacion` decide; si sigue `->` (`con-asignacion`) es una
  asignación. `variable-de-asignacion` revisa que a la izquierda haya solo el
  nombre de una variable (si no, da error) y `evaluar-asignacion` hace lo
  mismo que antes el caso `exp-asignacion`: error si es `const`,
  `validar-tipo` y `setref!`, y devuelve `1`
- `concat` se cambió por `concatenar`, el nombre que usa el enunciado
  (*"Cadenas: deben soportar las primitivas longitud y concatenar"*). Se
  escribe en notación prefija como `longitud`: `concatenar("Hola ", nombre)`;
  es una primitiva de dos argumentos y usa `string-append`
- los ejemplos de `scan&parse`, las pruebas y los casos de error se
  reescribieron con la sintaxis nueva y sin los paréntesis que ya no hacen
  falta; los resultados de las pruebas no cambiaron. Nuevos: los ejemplos
  `E88`–`E93` (las producciones nuevas, la precedencia, el menos unario y
  `a ->9; b->True`), las pruebas `P134`–`P140` y los casos de error
  `X65`–`X69` (una operación o una invocación a la izquierda del `->`,
  `-activo` con un `bool`, `concatenar` con un número y `(5)` en un
  `list<int>`)
- las secciones de los demás integrantes cuentan cómo quedó cada parte en su
  momento; donde dicen `set a -> 9`, `(a ~ b)` o `(a concat b)`, hoy se
  escribe `a -> 9`, `a - b` y `concatenar(a, b)`

Ciclos `while` y `for` escritos como en el enunciado:

- con la corrección anterior la condición ya no llevaba doble paréntesis
  (`while (count <= max_num)`) y el `for` ya no llevaba `set`
  (`for (i -> 1; i <= num; i -> i + 1)`). Lo que faltaba era el `;`: en los
  ejemplos del enunciado, después de la `}` de un `while` o de un `for` no
  hay `;` (`while (...) { ... count -> count + 1; }` y en la línea siguiente
  `fact -> factorial(5);`), y el intérprete lo exigía
- el `;` no se podía volver opcional después de cualquier expresión: la
  gramática dejaría de ser LL(1), porque en `a - b` SLLGEN no sabría si el
  `-` es la resta o el menos unario de una instrucción nueva. Por eso se
  agregó `<instruccion>`, lo que va en el cuerpo de `BLOCK`, `LOCALS`,
  `while` y `for`, con tres variantes que se distinguen por la primera
  palabra: `instruccion-while`, `instruccion-for` e `instruccion-expresion`
  (una expresión con su `;`, como antes)
- el `while` y el `for` pasaron de `<factor>` a `<instruccion>` y terminan
  en `<fin-ciclo>`: `con-punto-y-coma` (`;`) o `sin-punto-y-coma` (vacía,
  como `sin-asignacion`). Así se aceptan las dos formas, `while (...) { ... }`
  y `while (...) { ... };`. No hay choque de LL(1): después de un ciclo
  viene otra instrucción o la `}` del cuerpo, y ninguna empieza con `;`
- `evaluar-instruccion` evalúa cada instrucción con `cases`, como
  `evaluar-expresion`: el `while` llama a `evaluar-while`, el `for` hace la
  inicialización y llama a `evaluar-for` (los mismos casos que antes
  estaban en `evaluar-factor`), y la expresión con `;` llama a
  `evaluar-expresion`. `evaluar-secuencia` ahora llama a
  `evaluar-instruccion`; `evaluar-while` y `evaluar-for` no cambiaron
- como el `while` y el `for` son instrucciones, ya no van solos después de
  `return`: se escriben dentro de un `BLOCK` o un `LOCALS`, como en todos los
  ejemplos del enunciado. Siguen devolviendo `1`
- los ejemplos `E49` y `E50` y la prueba `P75` se reescribieron con el ciclo
  dentro de un `BLOCK`. Nuevos: los ejemplos `E94`–`E96` (una expresión con
  `;` y un ciclo sin y con `;` después de la `}`), las pruebas `P141`–`P143`
  (el programa de iteración del enunciado, el `for` y el `while` del adendo
  escritos tal cual, y un `while` dentro de otro) y el caso de error `X70`
  (`return while ...`). Las demás pruebas dan los mismos resultados
- en la sección de Sergio, donde dice `while ((count <= max_num))` y
  `for (set i -> 1; (i <= num); set i -> (i + 1))`, hoy se escribe
  `while (count <= max_num) { ... }` y
  `for (i -> 1; i <= num; i -> i + 1) { ... }`, sin `;` después de la `}`

`make-list` y `append` revisan el tipo de los elementos, como pide el adendo
de listas (*"Ambos deben tener elementos del mismo tipo"* y *"Las listas deben
tener el mismo tipo de elementos"*):

- antes `make-list("a", nums)` daba `("a" 1 2)` y `append((1, 2), ("x"))`
  daba `(1 2 "x")` sin error; el error solo salía si el resultado se guardaba
  en una variable `list<int>`
- una lista de Racket no guarda el tipo con el que se declaró, así que
  `tipo-de-elementos` lo averigua con su contenido: prueba con
  `todos-coinciden?` los tipos que el enunciado permite en `list<T>`
  (*"int, float, string, bool"*), en ese orden. Primero `int` y después
  `float`, porque un `float` acepta enteros, como en `validar-tipo`. Si la
  lista está vacía o mezcla tipos (una lista `void`) da `void`, que acepta
  todo
- `revisar-make-list` revisa con `tipo-coincide?` que el elemento nuevo sea
  del tipo de los elementos de la lista, y `revisar-append` que los
  elementos de una lista sean del tipo de los de la otra (en cualquiera de
  los dos sentidos, así que `(1, 2)` se une con `(1.5, 2.5)`). Si no, lanzan
  un error, como `check-equal-type!` del intérprete de chequeo de tipos de
  clase. Usan `tipo-coincide?`, `todos-coinciden?` y `nombre-tipo`, las
  mismas funciones de las declaraciones
- las pruebas `P144`–`P147` (cadenas y booleanos, un entero en una lista de
  `float`, la lista vacía como caso base de una función recursiva y una
  lista `void` que mezcla tipos) y los casos de error `X71`–`X73` (una
  cadena y un decimal en una lista de `int`, y `append` de una lista de
  `int` con una de `string`). Las demás pruebas dan los mismos resultados

`make-list` y `append` usan el tipo con el que se declaró la lista, para que
una `list<void>` no se revise, como dice el enunciado: las listas
*"almacenan elementos de un mismo tipo (salvo que se definan de tipo void)"*
y a las variables `void` *"no se les debe hacer validación de tipo alguna"*:

- antes, con `list<void> l = (1, 2);`, `make-list("a", l)` y
  `append(l, ("x", "y"))` daban error, porque `tipo-de-elementos` miraba que
  todos los elementos eran `int`. Lo mismo pasaba con
  `list<float> f = (1, 2);` y `make-list(1.5, f)`, y al revés
  `list<int> n = empty;` dejaba meter `"a"`
- la lista de Racket sigue sin guardar su tipo, pero la variable sí lo tiene
  en el ambiente. `tipo-declarado-lista` mira el argumento sin evaluar: si es
  el nombre de una variable `list<T>` busca `T` con `apply-env-tipo` (la
  misma función que usa la asignación `->`, como en la clase 16); si la
  variable es `void` da `void`; si es un `make-list(e, lst)` busca el tipo de
  `lst` y si es un `append(lst1, lst2)` el de `lst1` (o el de `lst2`). Así
  también sirve `make-list("a", make-list(1, l))`, con parámetros
  `list<void>` y con variables de `LOCALS`
- si el argumento es otra cosa (una lista escrita `(1, 2, 3)` o lo que
  devuelve un procedimiento) el tipo se sigue averiguando por los elementos
  con `tipo-de-elementos`. `tipo-para-revisar` escoge cuál de los dos usar
- para mirar el argumento, la función que sacaba la variable a la izquierda
  del `->` se partió en tres: `factor-solo` (dice si una operación es un solo
  factor, sin operadores), `variable-sola` (dice si ese factor es una
  variable) y `variable-de-asignacion` (da el error de la asignación, igual
  que antes). `factor-de-expresion` hace lo mismo con una expresión completa
- `aplicar-primitiva-dos-argumentos` recibe ahora los dos tipos y se los
  pasa a `revisar-make-list` y `revisar-append`; las demás primitivas de dos
  argumentos no los usan
- las pruebas `P148`–`P151` (los dos casos de `list<void>`, una `list<float>`
  con enteros, un parámetro `list<void>`, una variable de `LOCALS`, un
  `make-list` dentro de otro y una variable `void`) y los casos de error
  `X74`–`X75` (una `list<int>` vacía y un parámetro `list<int>`). Las demás
  pruebas dan los mismos resultados

El `;` después del `return` es opcional, como en el enunciado: la forma
general es `proc <nombre> = lambda(...) { return <cuerpo> }` (pág. 2) y los
ejemplos de `BLOCK` (pág. 3), `LOCALS` (pág. 4) y de iteración (pág. 4)
terminan el `return` en la `}` del `BLOCK` o del `LOCALS`, sin `;`:

- antes los tres ejemplos, copiados tal cual del enunciado, daban error de
  parsing (`looking for ";", found "}"`), y solo funcionaban agregándoles un
  `;` que el enunciado no tiene
- en la gramática, una regla nueva `<fin-return>`, igual a `<fin-ciclo>` del
  `while` y el `for`: `return-con-punto-y-coma` se lleva el `;` y
  `return-sin-punto-y-coma` no lee nada, como la regla vacía de
  `resto-asignacion`. Se usa en los cuatro lugares donde hay un `return`:
  los `proc` de `GLOBALS`, el `main`, el `lambda` y los `proc` de `LOCALS`.
  No hay choque de LL(1): después del `return` solo puede venir la `}` que
  cierra el cuerpo, y no empieza con `;`
- en el árbol, `un-programa` y `exp-locals` reciben una lista más
  (`fines-procs`, el `fin-return` de cada `proc`), `un-programa` recibe
  además `fin-main` y `exp-procedimiento` recibe `fin`. Como el `;` no cambia
  nada al evaluar, `evaluar-programa` y `evaluar-expresion` los reciben y no
  los usan, igual que el `fin-ciclo` en `evaluar-instruccion`
- con `;` sigue funcionando igual, así que todos los programas anteriores
  dan los mismos resultados; también se pueden mezclar en un mismo programa.
  `return 5;;` (dos `;`) y `return` sin expresión siguen dando error
- los ejemplos `E97` y `E98` (un `return` sin y con `;`), las pruebas
  `P152`–`P156` (los ejemplos de `BLOCK`, `LOCALS` e iteración del
  enunciado copiados tal cual, con sus saltos de línea y sus comentarios con
  `%`, la forma general sin `;` en un `proc`, un `lambda`, un `proc` de
  `LOCALS` y `main`, y `;` mezclados con recursión) y los casos de error
  `X76`–`X77` (`return 5;;` y `return` sin expresión). Las demás pruebas dan
  los mismos resultados

El cuerpo de un procedimiento puede ser un `if` con un `return` en cada rama,
como el factorial recursivo del adendo (pág. 11):

```
proc factorial = lambda (int n) {
  if (n <= 1) {
    return 1;
  } else {
    return (n * factorial(n - 1));
  }
}
```

- antes daba error de parsing (`looking for "return", found "if"`), porque
  entre las llaves de un `proc` solo podía ir `return <expresion>`; solo
  funcionaba escribiéndolo como `return if (...) { 1 } else { ... };`
- en la gramática, una regla nueva `<cuerpo-proc>` para lo que va entre las
  llaves de un `proc`, un `lambda` y `main`: `cuerpo-return`
  (`return <expresion> <fin-return>`, lo que había antes) o `cuerpo-if`
  (`if ( <expresion> ) { <cuerpo-proc> } else { <cuerpo-proc> }`). Cada rama
  es otra vez un `<cuerpo-proc>`, así que puede tener un `return` u otro
  `if`, como `<expresion>` en `exp-condicional`. No hay choque de LL(1):
  SLLGEN mira la primera palabra, `return` o `if`
- es distinto del `if` que ya había (`exp-condicional`): allá las ramas son
  expresiones y el `if` devuelve un valor (`return if (...) { 1 } else { 2 }`,
  que sigue funcionando igual); acá las ramas son cuerpos y cada una dice
  con su `return` qué devuelve el procedimiento
- `evaluar-cuerpo` evalúa un `<cuerpo-proc>` con `cases`, como
  `evaluar-instruccion`: el `cuerpo-return` evalúa su expresión y el
  `cuerpo-if` hace lo mismo que `exp-condicional` (`valor-verdadero?` y
  solo la rama escogida), pero evalúa la rama con `evaluar-cuerpo`.
  `aplicar-procedimiento` y `evaluar-programa` llaman a `evaluar-cuerpo` en
  vez de `evaluar-expresion`, y la closure guarda un `cuerpo-proc?`
- como el `fin-return` quedó dentro de `cuerpo-return`, ya no llegan aparte:
  `un-programa` y `exp-locals` vuelven a tener cuatro listas de
  procedimientos (sin `fines-procs`), `un-programa` ya no tiene `fin-main` y
  `exp-procedimiento` ya no tiene `fin`
- el `if` del cuerpo necesita su `else` y cada rama necesita su `return` (o
  otro `if`), porque el procedimiento siempre tiene que devolver algo
- los ejemplos `E99` y `E100` (el factorial del adendo y un `if` anidado en
  `main`), las pruebas `P157`–`P161` (el factorial del adendo tal cual, un
  `if` dentro del `else` con `return` sin `;`, `main` con un `if`, recursión
  mutua en `LOCALS` y un `lambda` con `if`, y una rama que devuelve un
  `BLOCK` con recursión de 1000 niveles) y los casos de error `X78`–`X79`
  (un `if` sin `else` y una rama sin `return`). Las demás pruebas dan los
  mismos resultados

En `GLOBALS` y en `LOCALS` las variables, constantes y procedimientos se
escriben en cualquier orden, y una variable puede llamar un `proc` del mismo
bloque, como en el adendo (pág. 11) y en `LOCALS` (*"variables locales
(también funciones)"*, pág. 4):

```
GLOBALS {
  proc cuadrado = lambda (int x) {
    return x * x;
  }
  int resultado = cuadrado(4);
}
```

- antes las variables tenían que ir antes que los `proc`: `int resultado`
  después del `proc` daba error de parsing, y una variable no podía llamar un
  `proc` del mismo bloque (`la variable no existe: cuadrado`)
- en la gramática, el `proc` pasó a ser una declaración más,
  `dec-procedimiento`, junto a `dec-variable` y `dec-constante` (después un
  `proc` pasó a ser un `dec-variable` con el tipo `proc`). `GLOBALS` y
  `LOCALS` quedan con un solo `(arbno declaracion)`, y `un-programa` y
  `exp-locals` ya no tienen las cuatro listas de los procedimientos. No hay
  choque de LL(1): SLLGEN mira la primera palabra, `proc`, `const` o un tipo
- en la semántica, todo el bloque queda en un solo ambiente, como un
  `letrec`. `extender-ambiente-recursivo` (el `extend-env-recursively` de la
  clase 16) ahora recibe todas las declaraciones: crea un `extendido` con una
  casilla por declaración (nombres, tipos y marcas de `const` con
  `nombre-declaracion`, `tipo-declaracion` y `constante-declaracion?`), llena
  con `'sin-valor` y pone en la casilla de cada `proc` su `closure`, que
  guarda ese mismo ambiente. Después `evaluar-declaraciones` evalúa las
  variables y constantes en orden y guarda cada valor en su casilla con
  `setref!` (`casilla-del-bloque` da la referencia). Así cada `proc` ve a
  todos los demás y a todas las variables del bloque, y una variable puede
  llamar un `proc` escrito antes o después de ella
- las variables siguen funcionando como antes, en orden: `posicion-en-nivel`
  hace que `apply-env-ref`, `apply-env-tipo` y `apply-env-constante?` salten
  las casillas que todavía tienen `'sin-valor`. Por eso
  `int a = b + 1; int b = 2;` sigue dando `la variable no existe: b` y
  `LOCALS { int a = a + 10; } { a; }` sigue usando la `a` de afuera
- `revisar-nombres-repetidos` da error si un nombre se declara dos veces en
  el mismo bloque (antes `int a = 1; int a = 2;` dejaba `a = 2`), porque las
  dos declaraciones quedarían en el mismo ambiente
- el ejemplo `E101` (un `proc` y una variable que lo llama), las pruebas
  `P162`–`P166` (los dos ejemplos del adendo tal cual, que dan `16` y `120`,
  variables de `LOCALS` que llaman un `proc` local escrito antes o después,
  un `proc` que usa una variable escrita después, recursión mutua con una
  variable en medio, una `const` después del `proc` que la usa y más) y los
  casos de error `X80`–`X81` (un nombre repetido y un `proc` llamado antes de
  que tenga valor la variable que usa). `X10` ahora muestra el error de usar
  una variable antes de su declaración, porque el que mostraba (una variable
  después de un `proc`) ya no es un error. Las demás pruebas dan los mismos
  resultados

Las ramas del `if` y los `case` y el `default` del `switch` tienen un bloque
de expresiones, como dice el adendo (pág. 10): *"Cada rama contiene un bloque
de expresiones. La evaluación de la estructura retorna el resultado del bloque
correspondiente a la condición seleccionada"*:

```
if (edad >= 18) { print("rama si"); "Mayor de edad" } else { "Menor de edad" }
```

- antes cada rama tenía una sola expresión, y `{ print("rama si"); "Mayor de
  edad" }` daba error de parsing; había que escribir un `BLOCK` dentro de la
  rama
- en la gramática, el `if` y el `switch` usan la misma regla nueva `<rama>`:
  `"{" <expresion> <resto-rama> "}"`. `<resto-rama>` mira si viene `;` y
  `<despues-de-punto-y-coma>` mira si viene otra expresión o la `}`, igual
  que `resto-asignacion`. Así las expresiones se separan con `;` y la última
  puede llevar `;` o no, y los ejemplos del adendo, que no tienen `;`, se
  escriben tal cual. No hay choque de LL(1)
- en la semántica, `evaluar-rama` y `evaluar-resto-rama` evalúan las
  expresiones en orden y devuelven el valor de la última, como el `begin` de
  clase. El `exp-condicional` y `evaluar-switch` llaman a `evaluar-rama` en
  vez de `evaluar-expresion`; se sigue evaluando solo la rama escogida
- los ejemplos `E102`–`E104`, las pruebas `P167`–`P170` (los tres ejemplos
  del adendo tal cual, que dan `Mayor de edad`, `Adolescente` y `Detente`,
  ramas con varias expresiones con y sin `;` al final, una asignación dentro
  de una rama, un `if` al final de una rama y `case` y `default` con varias
  expresiones) y los casos de error `X82`–`X83` (una rama vacía y dos `;`
  seguidos). Las demás pruebas dan los mismos resultados

Las condiciones del `if`, del `while` y del `for` tienen que ser numéricas,
como dice el adendo (pág. 10): *"el valor 0 se interpreta como falso y
cualquier otro valor como verdadero. La expresión condicional debe tener un
resultado numérico"*:

- antes `valor-verdadero?` tomaba como verdadero cualquier valor que no fuera
  número ni booleano: `if ("hola")` y `if ((1, 2))` entraban a la rama del
  `if`, y `while ("a")` se quedaba en un ciclo infinito
- ahora `valor-verdadero?` da error si el valor no es un número ni un
  booleano (`True` y `False` son lo que dan las comparaciones, y `False`
  vale como el `0`). Como todas las condiciones pasan por `valor-verdadero?`
  (`exp-condicional`, el `if` del cuerpo de un `proc`, `evaluar-while` y
  `evaluar-for`), el error sale en todas; `neg` también usa esa regla, así
  que `neg("a")` también da error
- `describir-valor` arma el mensaje con la clase del valor (`una cadena:
  "hola"`, `una lista`, `un vector`, `un diccionario`, `un procedimiento` o
  `una instancia SAT`), para no mostrar la estructura de Racket
- la prueba `P171` (`0`, `0.0`, un negativo, una resta que da `0`, una
  comparación de cadenas y un `while` con un número como condición) y los
  casos de error `X84`–`X87` (`if ("hola")`, `while ("a")`, `if ((1, 2))`,
  un vector en el `for` y una cadena en el `if` de un `proc`). Las demás
  pruebas dan los mismos resultados

`proc` es un tipo de dato, como sugiere el enunciado (pág. 2 y 3): *"Se le
sugiere que las funciones proc las utilice como un tipo de dato más en el
lenguaje"* y *"Las funciones pueden ser definidas como valores de tipo
proc"*:

```
GLOBALS {
  proc f = lambda (int x) { return x + 1; }
  proc g = f;
  proc aplicar = lambda (proc h, int y) { return h(y); }
}
```

- antes `proc g = f;` y `lambda (proc h, int y)` daban error de parsing: el
  `proc` solo podía ir seguido de un `lambda` y los parámetros que reciben un
  procedimiento se tenían que declarar `void`
- en la gramática, `proc` es una variante más de `<tipo>` (`tipo-proc`), así
  que sirve al declarar, en los parámetros de un `lambda` y dentro de un tipo
  compuesto (`list<proc>`). Para que no haya choque de LL(1) con un tipo que
  empieza con `proc`, ya no hay una producción aparte para los
  procedimientos: `proc f = lambda (...) { ... }` es un `dec-variable` con
  el tipo `proc` y un `lambda` como valor. Como en el enunciado ese `proc`
  no lleva `;` después de la `}`, el `;` del final de una declaración pasó a
  ser opcional (`fin-declaracion`), igual que el del `return`
- en la semántica, `validar-tipo` revisa con `procval?` que una variable o
  un parámetro de tipo `proc` reciba un procedimiento, así que `proc p = 5`
  da error, `f -> g` se acepta y `f -> 5` da error.
  `extender-ambiente-recursivo` sigue poniendo desde el comienzo la
  `closure` de cada `proc` cuyo valor es un `lambda` (`proc-con-lambda?`,
  con `lambda-sola?`), como el `letrec`, así que la recursión, la recursión
  mutua y llamar un `proc` antes de su declaración siguen igual. Un `proc`
  con otro valor (`proc g = f;` o `proc sumar10 = sumador(10);`) se evalúa
  en orden, como una variable
- el ejemplo `E105`, las pruebas `P172`–`P175` (un `proc` que vale otro
  `proc` escrito antes o después, con y sin `;`, un `proc` que vale lo que
  devuelve otro, parámetros `proc` con un `lambda` escrito en la llamada,
  `f -> g`, una `list<proc>`, `proc` en `LOCALS`, `const proc` y el ejemplo
  de `GLOBALS` de la pág. 2 tal cual, que da `100`) y los casos de error
  `X88`–`X90` (un parámetro `proc` que recibe `5`, `f -> 5` y un `proc` sin
  `lambda` usado antes de su declaración). `X08` (`proc p = 5`) ahora da el
  error de tipo en vez del de parsing, y la prueba que hacía `f -> 5` ahora
  da error. Las demás pruebas dan los mismos resultados

`values` y `keys` se pueden usar como nombres, como en el enunciado
(pág. 2): `vector<float> values = [1.0, 2.5, 3.8];`, y `keys(dic)` y
`values(dic)` del adendo 6 siguen funcionando:

- antes `keys` y `values` eran palabras reservadas, porque eran primitivas
  de la gramática, y `vector<float> values = ...` daba error de parsing.
  SLLGEN no deja que una palabra sea a la vez reservada e identificador
- en la gramática se quitaron `primitiva-keys` y `primitiva-values`; quedan
  `keys-dict` y `values-dict`, los nombres de la sección 2.2.1
- en la semántica, `ambiente-inicial` ya no es vacío: como el `init-env` de
  clase, trae dos procedimientos escritos en LogicFusion,
  `proc keys = lambda (void dic) { return keys-dict(dic) }` y lo mismo con
  `values`, armados con `scan&parse` y `ambiente-de-declaraciones`. Así
  `keys(d)` es una invocación normal. Como `GLOBALS` va encima de ese
  ambiente, una variable, un parámetro o una declaración de `LOCALS` que se
  llame `values` lo tapa, como cualquier variable de afuera
- la prueba `P176` (el vector `values` de la pág. 2, una `list` llamada
  `keys`, un `int values` de `LOCALS`, un parámetro `values` y `values ->`),
  la prueba `P177` (`keys(d)` y `values(d)` con `set-dict`, dentro de un
  `proc` y `values-dict` cuando `values` es un vector) y el caso de error
  `X91` (`values(d)` cuando `values` es un vector). `X58` ahora dice
  `keys-dict` en el error, y un `closure` que se muestra completo incluye el
  ambiente inicial. Las demás pruebas dan los mismos resultados

La asignación también se escribe con `=`, como en el adendo 5 (pág. 7):
`nums = make-list(2, nums);`:

- antes solo se aceptaba `->` (el de la sección de operaciones,
  `area -> base * height / 2`) y `nums = make-list(2, nums);` daba error de
  parsing
- en la gramática, `resto-asignacion` ahora lleva un `operador-asignacion`
  que puede ser `->` (`asignacion-flecha`) o `=` (`asignacion-igual`). Sigue
  siendo LL(1): ninguna otra regla pone un `=` después de una expresión (el
  `=` de las declaraciones va después del nombre, no de una expresión) y el
  escáner lee `==` como un solo símbolo, así que la comparación no cambia
- en la semántica, `evaluar-expresion`, `con-asignacion?` y el tipo declarado
  de las listas leen el operador pero no lo usan: `a = 5` y `a -> 5` hacen
  lo mismo (validan el tipo, dan error con una `const` y devuelven `1`). El
  error de lo que va a la izquierda ahora dice *"A la izquierda de -> o de =
  solo puede ir el nombre de una variable"*
- el ejemplo `E106` de `scan&parse`, la prueba `P178` (el ejemplo de la
  pág. 7 tal cual, con `nums` en `LOCALS` y en `GLOBALS`; da `(2 1)`), la
  prueba `P179` (`=` junto con `->`, `==` sigue comparando, el `for` y el
  `while` con `=`, una rama del `if`, `f = g` entre `proc`, un `float` que
  recibe un `int` y `a = b = 3`) y el caso de error `X92` (`a = "hola"` con
  `int a` y `MAX = 20` con `const int MAX`). Las demás pruebas dan los
  mismos resultados

El resultado de `main` se muestra como en el enunciado (`# True`,
`[10, 30, 40]`), y no como lo guarda Racket:

- antes el `interpretador` y las pruebas de **Run** mostraban lo que
  devuelve `main` tal como lo guarda Racket: `#t` y `#f`, y los vectores y
  diccionarios como estructuras
  (`#(struct:un-vector #(#(1.5 2.3 3.8) #(struct:tipo-flotante)))`). Solo
  con `print` salían `True`, `[10, 20]` y `{Juan: 25}`
- ahora se usa la misma función de `print`, `mostrar-valor`: las pruebas de
  **Run** escriben `(mostrar-valor (evaluar-programa ...))` en vez de
  `(display (evaluar-programa ...))`. `evaluar-programa` no cambió: sigue
  devolviendo el valor de Racket, que es lo que usan las demás funciones
- el `interpretador` ya no usa `sllgen:make-rep-loop`, porque ese ciclo
  escribe el resultado con `write` y `write` muestra `#t`. Se armó con la
  misma idea (mostrar el prompt, leer, evaluar, mostrar y volver a empezar):
  `leer-programa` lee con `read-char` hasta que se cierra la llave de
  `PROGRAM` (sin contar las llaves de las cadenas ni de los comentarios `%`),
  así que el programa puede ir en una línea o en varias; después
  `scan&parse`, `evaluar-programa` y `mostrar-valor`. Una cadena sale sin
  comillas, como con `print`
- las pruebas `P180` (los ejemplos de los adendos que dan un booleano:
  `empty?`, `list?`, `dict?` y `vector?`, y una lista con booleanos) y `P181`
  (`delete-val-vector`, `insert-val-vector` y `append-vector` del adendo 7
  tal cual, `make-vector`, un vector vacío y diccionarios). Los resultados
  escritos encima de las pruebas ahora dicen `True`, `False`, `[...]` y
  `{...}`, y los valores de las pruebas no cambiaron

Los errores de las operaciones tienen mensajes propios, como los demás
errores del intérprete:

- antes `"a" + 1`, `concatenar("x", 20)` y `7 / 0` daban error, pero con el
  mensaje de Racket (`+: contract violation`, `string-append: contract
  violation` y `/: division by zero`), y `7 / 0.0` daba `+inf.0`
- `revisar-numero` revisa que el valor de una operación aritmética sea un
  número, como pide el enunciado (*"Soportadas para int y float"*); si lo es
  lo devuelve y si no da el error con el nombre de la operación. Es como
  `revisar-lista`. La usan la suma, la resta, la multiplicación, la división,
  `add1` y `sub1`: `"a" + 1` da *"suma: Solo se aplica a numeros (int o
  float) y recibio una cadena: "a""*
- `revisar-cadena` hace lo mismo para `longitud` y `concatenar`:
  `concatenar("x", 20)` da *"concatenar: Solo recibe cadenas y recibio un
  numero: 20"*
- la división revisa el divisor con `zero?` antes de dividir: `7 / 0` da
  *"division: No se puede dividir entre cero: 7 / 0"*. También `7 / 0.0`
- `bool-a-numero` (los relacionales de orden) ahora recibe el nombre de la
  comparación y da error propio si el valor no es `int`, `float` ni `bool`:
  `"hola" > 1` da *"mayor: Solo compara int, float y bool y recibio una
  cadena: "hola""*
- `describir-valor` (la del error de las condiciones) ahora también describe
  números y booleanos (`un numero: 20`, `un booleano: True`)
- los casos de error `X09`, `X22` y `X68` ahora dicen el mensaje nuevo, y
  se agregaron `X93` (`"a" + 1` y `True - 1`), `X94` (`longitud(5)` y
  `add1("a")`) y `X95` (`7 / 0.0` y dividir entre `b * 3` con `b = 0`). Las
  pruebas dan los mismos resultados

### Sergio Andre Sánchez Ortiz

Scanner y parser del lenguaje, sobre la gramática actual:

- `scan&parse`, que recibe el texto de un programa y devuelve su árbol de
  sintaxis abstracta
- `just-scan`, que muestra los tokens en que el escáner parte el texto
- ejemplos de cada producción de la gramática usando `scan&parse`: las
  declaraciones de variables, constantes y procedimientos, los cinco tipos, las
  diez formas de expresión, las once primitivas binarias y las cinco unarias
- ejemplos adicionales de un programa completo y del descarte de los
  comentarios con `%`

Semántica de los procedimientos, de las expresiones y del condicional:

- el tipo de dato `procval`, el valor que queda guardado cuando se crea un
  `lambda`, con su única variante `closure`, una caja de tres casillas:
  - los nombres de los parámetros, por ejemplo `(x y)`
  - el cuerpo del `lambda`, guardado como árbol y sin evaluar todavía
  - el ambiente que existía cuando se creó el `lambda`; gracias a esta casilla
    el procedimiento recuerda las variables de donde fue creado, y por eso el
    lenguaje tiene alcance estático
- `procval?`, que dice si un valor es un procedimiento, para poder dar error
  cuando se intenta invocar algo que no lo es
- `evaluar-expresion`, el corazón del intérprete, con un caso por cada una de
  las diez variantes de expresión:
  - números, cadenas (les quita las comillas que deja el escáner), `True` y
    `False`
  - variables, que se buscan con `apply-env`
  - primitivas binarias y unarias: evalúa los operandos y llama a
    `aplicar-primitiva-binaria` o `aplicar-primitiva-unaria`
  - el condicional `if ... else`: evalúa la condición con `valor-verdadero?`
    y evalúa solo la rama que corresponde
  - `lambda`: no ejecuta nada, solo arma la `closure` con el ambiente actual
  - la invocación `nombre(argumentos)`: evalúa los argumentos y da error si
    lo invocado no es un procedimiento (hoy lo hace `evaluar-invocaciones`)
- `aplicar-procedimiento`, que revisa que la cantidad de argumentos sea igual
  a la de parámetros y evalúa el cuerpo en el ambiente guardado en la
  `closure`, extendido con cada parámetro ligado a su argumento

Valores denotados por referencia, como pide el enunciado
(*"Valores denotados: Ref(valores expresados)"*) y como el intérprete de
asignación de la clase 16 (`interpretador_asign`):

- el tipo de dato `referencia`, con su única variante `a-ref (posicion vec)`:
  una caja que dice en qué casilla de qué vector está guardado un valor
- `deref`, que lee el valor guardado donde apunta la referencia, y `setref!`,
  que lo cambia con `vector-set!`; `setref!` es la que va a usar la
  asignación `->`
- la variante `extendido` del ambiente ahora guarda los valores en un
  **vector** en vez de una lista, para que cada casilla se pueda cambiar, y
  `extender-ambiente` (el `extend-env` de clase) lo crea pasando la lista de
  valores a vector con `list->vector`; la usan `evaluar-declaracion` y
  `aplicar-procedimiento`
- `apply-env-ref`, que recorre el ambiente igual que antes pero devuelve la
  **referencia** de la variable, y `apply-env`, que ahora es
  `(deref (apply-env-ref amb simbolo))`; `evaluar-expresion` no cambió. Con
  esto `obtener_valor_posicion` ya no hizo falta y se quitó
- los procedimientos recursivos pasaron a hacerse como el
  `extend-env-recursively` de la clase 16: `extender-ambiente-recursivo` crea
  un `extendido` cuyo vector guarda las closures, y cada closure guarda ese
  mismo ambiente, así que la recursión y la recursión mutua siguen saliendo
  solas. Se quitó la variante `extendido-recursivo` y su caso en `apply-env`,
  y se agregó `iota`, como en clase
- el paso de parámetros sigue siendo **por valor**: cada invocación crea un
  vector nuevo para sus parámetros con `extender-ambiente`
- las 51 pruebas y los 14 casos de error dan lo mismo que antes del cambio

El ciclo `while`, como pide el enunciado (*"Ejecuta repetidamente un bloque de
expresiones mientras la condición especificada sea verdadera"*):

- la producción `while ( <expresion> ) { <expresion> ; {<expresion> ;}* }`,
  constructor `exp-while`. La condición va entre paréntesis, como en el `if`
  (si es una primitiva binaria lleva sus propios paréntesis:
  `while ((count <= max_num))`), y el cuerpo se escribe como el de `BLOCK`:
  una o más expresiones terminadas en `;`. Un `while` con el cuerpo vacío lo
  rechaza el parser
- `evaluar-while`, que hace el ciclo con recursión, en el orden del enunciado:
  evalúa la condición antes de cada vuelta con `valor-verdadero?` (la misma
  regla del `if`: `False` y `0` son falsos); si es verdadera ejecuta el cuerpo
  con `evaluar-secuencia` y se vuelve a llamar, y si es falsa termina. Es el
  mismo esquema del `loop` del `begin-exp` y del `iota` de la clase 16, y como
  la llamada recursiva es lo último que hace, un ciclo largo no llena la
  memoria
- el cuerpo se ejecuta en el mismo ambiente donde está el `while`, así que
  puede cambiar con `set` las variables de la condición; si la condición es
  falsa desde el principio, el cuerpo no se ejecuta
- el `while` solo causa efectos, así que al terminar devuelve `1`, como la
  asignación `set` (*"cualquier valor simbólico"* de clase)
- su caso en `evaluar-expresion`, el ejemplo `E49` de `scan&parse`, las
  pruebas `P71`–`P75` (el ejemplo del enunciado que cuenta hasta `max_num`
  con `print("Cuenta : ", count)`, un factorial con `while` dentro de un
  procedimiento, una condición falsa desde el inicio, una condición que es
  una variable `bool` y el `1` que devuelve) y el caso de error `X23` (un
  `while` con el cuerpo vacío)
- solo se usaron `if`, `let`, `cons` y funciones que ya existían
  (`valor-verdadero?`, `evaluar-expresion` y `evaluar-secuencia`)

El ciclo `for`, como pide el enunciado (*"Los tres componentes se escriben
entre paréntesis y se separan mediante punto y coma. Las asignaciones utilizan
el operador -> de LogicFusion"*):

- la producción
  `for ( <expresion> ; <expresion> ; <expresion> ) { <expresion> ; {<expresion> ;}* }`,
  constructor `exp-for`, con la inicialización, la condición y la
  actualización. Como la asignación lleva `set`, el `for` del enunciado
  `for (i -> 1; i <= num; i -> i + 1) { result -> result * i; }` se escribe
  `for (set i -> 1; (i <= num); set i -> (i + 1)) { set result -> (result * i); }`.
  Los tres componentes son obligatorios y el cuerpo, como el de `while`,
  tiene por lo menos una expresión
- su caso en `evaluar-expresion` hace el paso 1 del enunciado: ejecuta la
  inicialización una sola vez con `let` y después llama a `evaluar-for`
- `evaluar-for`, que hace los pasos 2 a 4 con recursión, igual que
  `evaluar-while`: evalúa la condición con `valor-verdadero?`; si es
  verdadera ejecuta el cuerpo con `evaluar-secuencia`, después la
  actualización, y se vuelve a llamar; si es falsa termina y devuelve `1`. Si
  la condición es falsa desde la primera evaluación, el cuerpo no se ejecuta
- todo se evalúa en el mismo ambiente donde está el `for`, así que la
  variable de control y las demás se cambian con `set` y se ven afuera
- el ejemplo `E50` de `scan&parse`, las pruebas `P76`–`P79` (el programa de
  iteración completo del enunciado, con el `while` que cuenta hasta
  `max_num` y el `factorial` hecho con `for`; el `for` del adendo; el orden
  cuerpo-actualización; y una condición falsa desde el inicio) y el caso de
  error `X24` (un `for` sin su condición)
- solo se usaron `if`, `let`, `cons` y funciones que ya existían

Tipos compuestos `list<T>`, `vector<T>` y `dict<T,U>`, como pide el enunciado
(*"list<T>: Lista inmutable"*, *"vector<T>: Estructura de datos mutable"* y
*"dict<T,U>: ... T representa el tipo de las claves (inmutables) y U el tipo
de los valores mutables"*):

- en la gramática, tres producciones nuevas de `<tipo>`:
  `list "<" <tipo> ">"` (`tipo-lista`), `vector "<" <tipo> ">"`
  (`tipo-vector`) y `dict "<" <tipo> , <tipo> ">"` (`tipo-diccionario`).
  Adentro de los `< >` va otro tipo, así que también se puede escribir
  `list<list<int>>` o `dict<string, list<int>>`
- **cada uno se guarda con la estructura de Racket que le corresponde**:
  - `list<T>`: la lista misma de Racket, porque las listas del enunciado son
    inmutables y las de Racket también. `(1, 2, 3)` se guarda como `(1 2 3)`
  - `vector<T>`: un **vector de Racket** con sus elementos, guardado a su vez
    en una **casilla**, porque los vectores son mutables y cambian de tamaño
    (`append-vector`, `delete-val-vector`, `insert-val-vector`). El vector de
    Racket es el que permite leer y cambiar una posición por su índice en una
    sola operación; la casilla, un vector de Racket de dos posiciones como
    las referencias de la clase 16, es la que permite cambiar el tamaño, y en
    su posición 1 guarda el tipo `T`. `[10, 20, 30]` se guarda como
    `(un-vector #(#(10 20 30) #f))`, y ya declarado como `vector<int>`,
    `(un-vector #(#(10 20 30) #(struct:tipo-entero)))`
  - `dict<T,U>` (en la etapa de diccionarios la casilla pasó a guardar
    también los tipos `T` y `U`): la lista de sus pares `(clave valor)`, cada par como una
    lista de dos elementos, también en una casilla porque los valores se
    pueden cambiar. `{"Juan": 25, "Ana": 30}` se guarda como
    `(un-diccionario #((("Juan" 25) ("Ana" 30))))`
- los vectores y los diccionarios tienen su propio `define-datatype`
  (`vector-lf` con `un-vector`, y `diccionario` con `un-diccionario`) para
  distinguirlos de las listas, porque `vector?`, `dict?` y `list?` deben
  responder distinto. `crear-vector`, `elementos-vector`, `crear-diccionario`
  y `pares-diccionario` arman los valores y sacan su lista
- en `validar-tipo`, los tres tipos compuestos pasan por
  `validar-tipo-compuesto`, que usa `tipo-coincide?`: una versión de las
  reglas de `validar-tipo` que responde `#t` o `#f` en vez de lanzar error,
  para revisar cada elemento con `todos-coinciden?` y cada par con
  `pares-coinciden?`. Por eso `list<void>` y `dict<string, void>` aceptan
  elementos de cualquier tipo, como en el enunciado
- `nombre-tipo` escribe el tipo completo en los mensajes de error, por
  ejemplo `La variable nums es list<int> y no puede guardar (1 "dos")`
- los ejemplos `E56`–`E58` de `scan&parse` (los tres tipos en parámetros de
  `lambda`), las pruebas `P94`–`P99` (`list<int>`, el `vector<float>` y los
  dos diccionarios del enunciado, `list<list<int>>` y el resultado de `solve`
  guardado en una variable `list<void>`) y los casos de error `X34`–`X37`
- los literales `(1, 2, 3)`, `[1, 2, 3]` y `{"Juan": 25}` y las primitivas
  de cada estructura son los ítems siguientes; por eso `P94`–`P98` llaman
  directamente a `validar-tipo` con valores armados como los va a guardar el
  intérprete
- funciones de Racket por defecto que se usaron, comentadas en el código:
  `list?` (dice si algo es una lista), `vector?` (si es un vector de Racket),
  `list->vector` (pasa una lista a un vector de Racket, como en
  `extender-ambiente`), `vector-ref` (saca lo que hay en una posición, como
  en `deref`), `cadr` (el segundo elemento de una lista), `string?` (si es
  una cadena) y `string-append` (pega cadenas, como `concat`)

### Wilson Camilo Garces Zuñiga

Ambientes y valor de verdad, el inicio de la semántica del lenguaje:

- el tipo de dato `ambiente`, la memoria donde viven las variables, con sus
  dos variantes: `vacio`, sin ninguna variable, y `extendido`, que pone una
  lista de variables y sus valores encima de otro ambiente
- `valor?`, el predicado que acepta cualquier valor que se guarde en un
  ambiente: números, cadenas, booleanos o procedimientos
- `apply-env`, que busca el valor de una variable recorriendo el ambiente de
  arriba hacia abajo y da error si la variable no existe; usa las funciones
  auxiliares `buscar-posicion` y `obtener_valor_posicion`
- `valor-verdadero?`, que decide si el valor de una condición cuenta como
  verdadero: `False` y el número `0` son falsos y todo lo demás es verdadero
  (después pasó a dar error si la condición no es numérica, ver la sección
  de Igino)

Interpretador:

- `interpretador`, el ciclo leer-evaluar-imprimir hecho con
  `sllgen:make-rep-loop`, como el de los ejemplos del docente y el del
  Taller III (después se cambió por un ciclo propio que muestra el resultado
  con `mostrar-valor`; ver la parte de Igino):
  - muestra el prompt `LogicFusion -->` y espera un programa escrito en la
    consola
  - lo convierte en árbol con `sllgen:make-stream-parser`, usando la misma
    léxica y la misma gramática del lenguaje
  - lo ejecuta con `evaluar-programa`, muestra el resultado y vuelve a esperar
    otro programa

Tipo declarado y `const` guardados en el ambiente, como pide el enunciado
(validar con *"el tipo de la variable registrada en los ambientes"* y dar
error al *"modificar una variable inmutable (const)"*). Es la base que
necesita la asignación `->`:

- la variante `extendido` del ambiente tiene dos campos nuevos, en el mismo
  orden que los nombres: `tipos`, con el tipo declarado de cada variable, y
  `constantes`, con `#t` si la variable es `const` y `#f` si se puede
  modificar. Por ejemplo, `int a = 10; const int b = 4;` queda como
  `(extendido '(a b) (list (tipo-entero) (tipo-entero)) '(#f #t) (vector 10 4) (vacio))`
- `extender-ambiente` recibe también los tipos y las marcas de `const`
- `evaluar-declaracion` guarda el tipo de cada declaración, con `#f` para las
  variables y `#t` para las constantes
- `apply-env-tipo` y `apply-env-constante?`, que recorren el ambiente igual
  que `apply-env-ref` y devuelven el tipo registrado de una variable y si es
  `const`; usan `list-ref`, como el `apply-env` del intérprete de chequeo de
  tipos de clase. Los va a usar la asignación `->`
- `buscar-posicion` salió del `letrec` de `apply-env-ref` y quedó como
  función propia, porque ahora la usan las tres búsquedas
- los parámetros también quedan con su tipo: la `closure` tiene una casilla
  nueva, `tipos`, con los tipos declarados en el `lambda`, y
  `aplicar-procedimiento` liga cada parámetro con su tipo y con `#f`, porque
  un parámetro se puede modificar. Para eso `tipos-procs` llega desde
  `evaluar-programa` y `LOCALS` hasta `ambiente-de-declaraciones` y
  `extender-ambiente-recursivo`
- los nombres de los procedimientos (`proc`) se guardan con tipo `void`,
  porque la gramática no tiene un tipo `proc`, y con `#f`, porque el enunciado
  solo hace inmutables las declaraciones `const` (después `proc` pasó a ser
  un tipo, ver la sección de Igino)
- las 51 pruebas y los 14 casos de error dan lo mismo que antes del cambio

Asignación de variables con el operador `->` del enunciado (*"Permiten cambiar
valores a variables existentes"*), como el `set-exp` del intérprete de
asignación de la clase 16:

- la producción `set <identificador> -> <expresion>`, constructor
  `exp-asignacion`. Lleva la palabra `set` adelante, como el
  `set <identificador> = <expresion>` de clase: sin ella la asignación
  empezaría con un identificador, igual que `exp-variable`, y SLLGEN, que es
  LL(1), no sabría con el primer token cuál de las dos es. El enunciado permite
  estos *"leves ajustes"* de sintaxis
- su caso en `evaluar-expresion`: evalúa la expresión de la derecha y con
  `setref!` cambia el valor guardado en la referencia que da `apply-env-ref`.
  Como se cambia la casilla y no se crea una variable nueva, el cambio lo ve
  todo el que use esa variable, por ejemplo un procedimiento que la recuerda
  en su closure
- la asignación solo causa un efecto, así que devuelve `1`, como el `set` de
  clase (*"cualquier valor simbólico"*); se usa `let` en vez de `begin`, como
  en `print`
- el ejemplo `E47` de `scan&parse`, las pruebas `P52`–`P56` (el ejemplo
  `triangle` del enunciado con `area`, un procedimiento que cambia una
  variable de `GLOBALS`, asignar desde `LOCALS` a una variable de afuera, el
  `1` que devuelve la asignación y una variable `void` que cambia de tipo) y
  el caso de error `X15` (asignar a una variable que no existe)
- la validación del tipo del valor nuevo y la protección de las `const` se
  agregaron después (ver la sección de Nicolas)

La estructura de control `switch`, con la sintaxis del adendo del enunciado
(*"Permite seleccionar una alternativa entre varias opciones, comparando el
resultado de una expresión con los valores especificados en las cláusulas
case. Debe incluir una cláusula default"*):

- la producción
  `switch <expresion> { {case <expresion> : { <expresion> }}* default : { <expresion> } }`,
  constructor `exp-switch`, escrita igual que en el enunciado:
  `switch color { case "rojo": { "Detente" } ... default: { "Color desconocido" } }`.
  El `arbno` junta los `case` en dos listas paralelas, la de los valores y la
  de los cuerpos; el `default` es obligatorio, así que un `switch` sin él lo
  rechaza el parser. Cada rama tiene un cuerpo entre llaves, como las ramas
  del `if` (después cada cuerpo pasó a ser una `<rama>` con varias
  expresiones, ver la sección de Igino)
- su caso en `evaluar-expresion` evalúa la expresión una sola vez y llama a
  `evaluar-switch`
- `evaluar-switch`, que recorre las dos listas con `null?`, `car` y `cdr`,
  como las funciones recursivas sobre listas de clase: si el valor coincide
  con el del primer `case` ejecuta **solo** ese cuerpo, si no sigue con los
  demás, y si se acaban los `case` ejecuta el `default`. Así se cumple que
  *"Se ejecuta únicamente el bloque correspondiente a la primera
  coincidencia"*. Para comparar usa la misma primitiva `==` del lenguaje
  (`aplicar-primitiva-binaria` con `primitiva-igual`), así que `2.0` coincide
  con `case 2` y las cadenas se comparan por su contenido
- el ejemplo `E51` de `scan&parse`, las pruebas `P80`–`P84` (el ejemplo del
  semáforo del enunciado, el `default` cuando ningún `case` coincide, un
  `switch` con números, que solo se ejecuta la primera coincidencia y un
  `switch` dentro de un procedimiento con un `BLOCK` en un `case`) y el caso
  de error `X25` (un `switch` sin `default`)
- solo se usaron `cond`, `null?`, `car`, `cdr` y funciones que ya existían
  (`evaluar-expresion` y `aplicar-primitiva-binaria`)

Los diccionarios, como pide el enunciado y su adendo 6 (*"Los diccionarios en
LogicFusion son estructuras que almacenan pares (clave, valor). Cada clave es
única e inmutable, mientras que los valores asociados pueden modificarse"*),
**representados con listas de Racket**:

- se eligieron listas y no árboles: una lista de pares `(clave valor)` sirve
  para claves de cualquier tipo (incluso `dict<void, …>` o `bool`, que no se
  pueden ordenar como pide un árbol de búsqueda), conserva el orden en que
  se agregan las claves (*"values ... conservando el orden correspondiente a
  las claves"*), es justo lo que describe la nota semántica del adendo
  (*"una colección de pares (clave, valor)"*) y se recorre con funciones
  recursivas sobre listas, como en clase
- cada diccionario guarda la lista de pares en una casilla que se puede
  cambiar. La casilla ahora tiene tres posiciones: la lista de pares, el
  tipo `T` de las claves y el tipo `U` de los valores, que se guardan cuando
  el diccionario pasa la validación de una declaración `dict<T,U>`. Así
  *"Cualquier adición o modificación al diccionario debe coincidir con la
  definición inicial de su tipo de datos"* (`revisar-par-diccionario`)
- **el literal `{"Juan": 25, "Ana": 30}`**, igual que en el enunciado:
  `"{" {<expresion> : <expresion>}*(,) "}"` (`exp-diccionario`). No choca con
  las llaves de los bloques: en ellos la `{` va después de una palabra
  reservada, y ninguna otra expresión empieza con `{`. Puede estar vacío: `{}`
- `create-dict()`, el diccionario vacío del adendo (`exp-create-dict`), y
  `make-dict(claves, valores)`, que crea uno *"con claves y valores
  específicos"* a partir de una lista de claves y una de valores
- las primitivas `dict?`, `keys` y `values` (y también `keys-dict` y
  `values-dict`, los nombres de la sección 2.2.1), `ref-dict` y `make-dict`
  (dos argumentos), y `set-dict` y `append-dict` (tres argumentos). Después
  `keys` y `values` dejaron de ser palabras de la gramática y pasaron al
  `ambiente-inicial` (ver la sección de Igino)
- cada primitiva hace lo del adendo: `ref-dict` da el valor de una clave y
  error si no existe; `set-dict` inserta un par nuevo o cambia el valor de
  una clave existente (`poner-par`); `append-dict` agrega un par nuevo y da
  error si la clave ya existe; `keys` y `values` dan las listas de claves y
  de valores en el mismo orden. Las claves se comparan con la misma regla de
  `==` (`misma-clave?`) y deben ser únicas, también en el literal
  (`armar-pares`)
- `set-dict` y `append-dict` cambian la casilla, así que modifican el mismo
  diccionario, también si se pasó a un procedimiento. Devuelven el mismo
  diccionario, ya cambiado
- `print` escribe los diccionarios entre llaves, con cada par como
  `clave: valor` (`mostrar-pares`): `{Juan: 25, Ana: 30}`
- los ejemplos `E77`–`E87` de `scan&parse`, las pruebas `P120`–`P129` (los
  dos diccionarios del enunciado, cada ejemplo del adendo 6, `append-dict`,
  `make-dict`, la modificación dentro de un procedimiento y claves `int` con
  un diccionario dentro de un `if`) y los casos de error `X51`–`X58`
- `P96`, `P97` y el mensaje de `X37` ahora muestran los tipos guardados en
  el diccionario
- funciones de Racket por defecto que se usaron, comentadas en el código:
  `vector-set!` y `vector-ref` (la casilla), `list->vector`, `cadr` (el
  segundo elemento de una lista: el valor de un par) y `append`. Lo demás es
  de clase: `cons`, `car`, `cdr`, `null?`, `map`, `cases`, `cond`, `let` y
  `eopl:error`

### Nicolas Felipe Mosorongo Duarte

Semántica de las primitivas unarias:

- `aplicar-primitiva-unaria`, que recibe la primitiva y un valor ya evaluado y
  hace la operación:
  - `add1` y `sub1`, que le suman o le restan 1 a un número
  - `longitud`, que cuenta los caracteres de una cadena, por ejemplo
    `longitud("hola")` da `4`
  - `neg`, que invierte el valor de verdad usando la misma regla del `if`:
    `neg(True)` da `False` y `neg(0)` da `True`
  - `print`, que muestra el valor en pantalla y además lo devuelve, para poder
    usarlo dentro de otra expresión; los booleanos se muestran como `True` y
    `False`

Pruebas de la semántica:

- 32 pruebas, de `P01` a `P32`, que ejecutan programas completos de
  LogicFusion con `evaluar-programa` y muestran su resultado al presionar
  **Run**; encima de cada una está el resultado que debe salir
- las pruebas recorren la semántica: valores, variables, constantes y tipos,
  primitivas binarias y unarias, condicional, procedimientos, closures con
  alcance estático y un programa completo
- 9 casos de error, de `X01` a `X09`, dentro de `#| |#` para que no detengan
  el archivo: tipo que no coincide, variable que no existe, cantidad de
  argumentos equivocada, invocar algo que no es un procedimiento, `proc` sin
  `lambda` y división entre cero

Validación de tipos al modificar, constantes inmutables y paso por valor en la
asignación `set`, como pide el enunciado:

- **validar el tipo al modificar** (*"si se intenta modificar el contenido de
  una variable, se deberá validar que el tipo de la variable registrada en los
  ambientes coincida con el tipo del nuevo valor asignado"*): en el caso
  `exp-asignacion` de `evaluar-expresion`, antes del `setref!`, el valor nuevo
  pasa por `validar-tipo` con el tipo que devuelve `apply-env-tipo`. Es la
  misma función de las declaraciones, así que `int` exige un entero, `float`
  acepta cualquier número y `void` acepta todo. `set a -> True` con `int a`
  da error, como el ejemplo del enunciado
- **error al modificar una `const`** (*"El intento de modificar una variable
  inmutable (const), deberá generar un error"*): antes de todo se pregunta
  `apply-env-constante?`; si la variable es `const` sale el error
  `La variable pi es const y no se puede modificar`, también para las
  constantes de `LOCALS`
- **paso de parámetros por valor** (*"El paso de parámetros será por valor"*):
  se comprobó con el ejemplo de la clase 16. Como cada invocación crea un
  vector nuevo para sus parámetros con `extender-ambiente`, un `set` sobre un
  parámetro cambia solo la copia del procedimiento y no la variable que se le
  pasó. Los parámetros también validan su tipo al modificarlos
- las pruebas `P57`–`P58` (un `float` que recibe un entero y un `string` de
  `LOCALS` que se modifica), `P59`–`P60` (paso por valor: la variable de
  afuera sigue en `3` aunque el parámetro cambie a `4`) y los casos de error
  `X16`–`X19` (`set a -> True` con `int a`, modificar una `const` de `GLOBALS`
  y una de `LOCALS`, y darle una cadena a un parámetro `int`)
- solo se usaron `if`, `let` y `eopl:error`, además de las funciones que ya
  existían (`apply-env-constante?`, `apply-env-tipo`, `validar-tipo`,
  `apply-env-ref` y `setref!`)

Gramática de las instancias SAT, la que propone el enunciado
(*"La gramática deberá incorporar esta construcción como una expresión del
lenguaje"*), adaptada a SLLGEN:

- la producción `FNC <numero> ( <clausula> {and <clausula>}* )`, constructor
  `exp-fnc`: después de `FNC` va el número de variables y, entre paréntesis,
  las cláusulas unidas con `and`. La primera cláusula es obligatoria y el
  `arbno` junta las demás. Como es una `<expresion>`, se puede usar donde vaya
  cualquier expresión: valor inicial de una variable, argumento o valor de
  retorno
- el no terminal nuevo `<clausula>`, con la producción
  `( <numero> {or <numero>}* )`, constructor `una-clausula`: entre
  paréntesis, uno o más literales unidos con `or`
- los literales son números: positivos para la variable y negativos para su
  negación. No hubo que tocar la especificación léxica: los enteros
  negativos como `-2` ya los reconoce la regla de número negativo, que es la
  razón por la que la resta se escribe con `~`
- se escribe igual que en el enunciado, por ejemplo
  `FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2))`
- los ejemplos `E52` (la instancia satisfactible del enunciado) y `E53` (la
  insatisfactible, con cláusulas de un solo literal), y los casos de error
  `X26` (una instancia sin cláusulas) y `X27` (una cláusula sin literales)
- no se usó nada nuevo: solo `arbno` en la gramática

La instancia SAT como estructura de datos propia y el tipo `sat`, como pide el
enunciado (*"Las instancias SAT deberán representarse mediante una estructura
de datos propia dentro del interpretador. No deberán tratarse simplemente como
cadenas de caracteres"*):

- el tipo de dato `instancia-sat`, hecho con `define-datatype` igual que
  `procval` para los procedimientos, con su única variante
  `una-instancia-sat`: una caja con el número de variables y la lista de
  cláusulas, cada cláusula como la lista de sus literales. Por ejemplo,
  `FNC 2 ((1 or 2) and (-1) and (-2))` queda como
  `(una-instancia-sat 2 '((1 2) (-1) (-2)))`
- `clausula->literales`, que con `cases` saca de una cláusula del árbol
  (`una-clausula`) la lista de sus literales
- el caso `exp-fnc` de `evaluar-expresion` ya no da error: arma la
  `una-instancia-sat` con el número de variables y, con `map`, la lista de
  literales de cada cláusula. Así una instancia SAT es un **valor
  expresado**, como pide el enunciado, y se puede guardar en una variable,
  pasar como argumento o devolver
- el tipo `sat` en la gramática (`(tipo ("sat") tipo-sat)`) y su caso en
  `validar-tipo`, que exige que el valor cumpla `instancia-sat?`, el
  predicado que crea `define-datatype`. Como `validar-tipo` se usa al declarar
  y al modificar, `sat x = 5;` y `set x -> "hola"` dan error
- el ejemplo `E54` (el `sat problema = FNC 3 ((1 or -2) and (2));` del
  enunciado), las pruebas `P85`–`P88` (la instancia del enunciado en una
  variable `sat`, que `instancia-sat?` la reconoce, una instancia como
  argumento y valor de retorno de un procedimiento con parámetro `sat`, y
  una variable `sat` modificada con otra instancia) y los casos de error
  `X28` (`sat x = 5;`) y `X29` (`set x -> "hola"` con `sat x`)
- solo se usaron `define-datatype`, `cases`, `cons`, `map` e `if`, como en
  clase

Las listas, como pide el enunciado y su adendo 5 (*"Las listas en LogicFusion
son estructuras de datos inmutables que almacenan elementos de un mismo
tipo"*), **representadas como listas de Racket**:

- **el literal `(1, 2, 3)`, escrito igual que en el enunciado.** Como empieza
  con `(`, igual que la primitiva binaria `(a + b)`, se factorizó el comienzo
  común para que la gramática siga siendo LL(1): la producción
  `( <expresion> <resto-parentesis>` (constructor `exp-parentesis`) y dos
  formas de `<resto-parentesis>`: `<primitiva-binaria> <expresion> )`
  (`resto-binaria`, una operación) y `{, <expresion>}* )` (`resto-lista`,
  una lista). Lo que viene después de la primera expresión decide cuál es.
  `(5)` es una lista de un solo elemento. Las primitivas binarias funcionan
  igual que antes (todas las pruebas dan lo mismo); lo único que cambia es su
  árbol, que ahora sale como `exp-parentesis` con `resto-binaria`
- al evaluar una lista, `map` evalúa cada elemento en orden y queda una lista
  de Racket: `(1, (2 + 3), x)` con `x = 7` da `(1 5 7)`
- `empty`, la lista vacía (`exp-vacia`, que da `'()`)
- las primitivas de un argumento, nuevas en `primitiva-unaria`: `empty?`,
  `list?`, `head`, `tail` y `length`. SLLGEN reconoce `empty?` y `list?` como
  palabras reservadas aunque tengan `?`, igual que el `zero?` de los
  intérpretes de clase
- las primitivas de dos argumentos, con una producción nueva,
  `<primitiva-dos-argumentos> ( <expresion> , <expresion> )`: `make-list`,
  `append` y `ref-list`, que hace `aplicar-primitiva-dos-argumentos`
- cada primitiva hace lo del adendo: `empty?(lst)` da `True` si está vacía;
  `make-list(elem, lst)` pone `elem` al inicio con `cons`; `list?(x)` dice si
  es una lista (un vector, un diccionario o una instancia SAT no lo son);
  `head` y `tail` dan el primero y el resto con `car` y `cdr`, y dan error si
  la lista está vacía; `append` une dos listas; `ref-list(lst, pos)` da el
  elemento de la posición `pos` desde 0 con `list-ref`, y da error si está
  fuera de rango; y `length` cuenta con `tamano-lista`
- `revisar-lista` da error si una primitiva de listas recibe algo que no es
  una lista
- como son listas de Racket, `make-list`, `tail` y `append` *"generan nuevas
  listas sin modificar las originales"*, como dice la nota semántica del
  adendo. El tipo de los elementos se revisa con `validar-tipo` al guardar la
  lista en una variable `list<T>`
- los ejemplos `E59`–`E68` de `scan&parse` (una por cada producción nueva),
  las pruebas `P100`–`P109` (cada ejemplo del adendo 5: `(1, 2, 3)`, `empty`,
  `empty?`, `make-list`, `list?`, `head`, `tail`, `append`, `ref-list`,
  `length`, la inmutabilidad y listas de listas) y los casos de error
  `X38`–`X42` (`head` y `tail` de la lista vacía, `ref-list` fuera de rango,
  `length(5)` y un `list<int>` con una cadena)
- funciones de Racket por defecto que se usaron, comentadas en el código:
  `list?` (dice si algo es una lista), `append` (une dos listas, también está
  en el intérprete de chequeo de tipos de clase) y `list-ref` (saca el
  elemento de una posición, como en el `apply-env` de chequeo). Lo demás es
  de clase: `cons`, `car`, `cdr`, `null?`, `map`, `cases` y `eopl:error`

### Trabajo por repartir

Los bloques que faltan del proyecto, para asignar entre los integrantes:

| Bloque | Qué incluye |
|---|---|
| Asignación | ✅ terminada: valores denotados como `Ref`, tipo y `const` en el ambiente, `a -> 9` y `a = 9`, validación de tipo al modificar, error al modificar una `const` y paso por valor comprobado |
| Bloques y control | ✅ terminado: `BLOCK`, `while`, `for` y `switch` |
| Estructuras de datos | ✅ terminado: tipos `list<T>`, `vector<T>` y `dict<T,U>`, su validación, y las listas, los vectores y los diccionarios completos |
| SAT | ✅ terminado: gramática `FNC`, estructura propia `instancia-sat`, tipo `sat`, validaciones, `solve` y su error |

## Cómo abrirlo

1. Instalar [DrRacket](https://download.racket-lang.org/).
2. Abrir `proyecto.rkt`.
3. Presionar **Run**. En la ventana de abajo aparecen primero los 106 ejemplos
   de `scan&parse`, por lo menos uno por cada producción de la gramática, y
   después los resultados de las 181 pruebas de la semántica. Para ver además los
   constructores que SLLGEN generó, escribir `(mostrar-los-tipos)` en esa
   misma ventana.
4. Para probar la semántica que ya existe, escribir en esa misma ventana:

   ```racket
   ; a es int y b es const float
   (define amb (extender-ambiente '(a b) (list (tipo-entero) (tipo-flotante)) '(#f #t) '(10 4.5) (vacio)))
   (apply-env amb 'b)                                                   ; da 4.5
   (apply-env amb 'w)                                                   ; error: la variable no existe
   (apply-env-ref amb 'b)                                               ; da la referencia (a-ref 1 #(10 4.5))
   (apply-env-tipo amb 'a)                                              ; da (tipo-entero)
   (apply-env-constante? amb 'a)                                        ; da #f
   (apply-env-constante? amb 'b)                                        ; da #t
   (deref (a-ref 1 (vector 10 4)))                                      ; da 4
   (valor-verdadero? 0)                                                 ; da #f
   (valor-verdadero? #t)                                                ; da #t
   (valor-verdadero? "hola")                                            ; error: la condicion no es numerica
   (aplicar-primitiva-aditiva (primitiva-suma) 4 5)                     ; da 9
   (aplicar-primitiva-aditiva (primitiva-resta) 4 -5)                   ; da 9
   (aplicar-primitiva-multiplicativa (primitiva-division) 10 4)         ; da 2.5
   (aplicar-primitiva-relacional (primitiva-igual) 2 2.0)               ; da #t
   (aplicar-primitiva-relacional (primitiva-mayor) 5 9)                 ; da #f
   (aplicar-primitiva-dos-argumentos (primitiva-concatenar) "hola " "mundo")  ; da "hola mundo"
   (aplicar-primitiva-unaria (primitiva-add1) 4)                        ; da 5
   (aplicar-primitiva-unaria (primitiva-longitud) "hola")               ; da 4
   (aplicar-primitiva-unaria (primitiva-negacion) #t)                   ; da #f
   (imprimir-valores (list "Activo: " #t))                              ; escribe Activo: True y devuelve #t
   (procval? (closure (list (tipo-entero)) '(x)
                      (exp-operacion (una-suma (un-producto (exp-variable 'x '()) '() '()) '() '()) '() '() (sin-asignacion))
                      (vacio)))                                         ; da #t
   (procval? 5)                                                         ; da #f
   (validar-tipo (tipo-flotante) 20 'valor2)                            ; da 20
   (validar-tipo (tipo-entero) "hola" 'a)                               ; error: a es int
   ```

5. Para probar `evaluar-expresion` y `evaluar-factor`, en esa misma ventana.
   Una expresión lleva sus tres niveles (`exp-operacion`, `una-suma` y
   `un-producto`); lo de abajo del todo es un factor y se evalúa con
   `evaluar-factor`:

   ```racket
   ; 2 + 3 da 5
   (evaluar-expresion
    (exp-operacion (una-suma (un-producto (exp-numero 2) '() '())
                             (list (primitiva-suma))
                             (list (un-producto (exp-numero 3) '() '())))
                   '() '() (sin-asignacion))
    (vacio))

   ; 10 - 4 - 3 da 3: evaluar-operaciones va de izquierda a derecha
   (evaluar-operaciones 10
                        (list (primitiva-resta) (primitiva-resta))
                        (list (un-producto (exp-numero 4) '() '()) (un-producto (exp-numero 3) '() '()))
                        evaluar-producto
                        aplicar-primitiva-aditiva
                        (vacio))

   ; factores: un numero, el menos unario y una cadena (llega sin comillas)
   (evaluar-factor (exp-numero 42) (vacio))                             ; da 42
   (evaluar-factor (exp-negativo (exp-numero 5)) (vacio))               ; da -5
   (evaluar-factor (exp-cadena "\"hola\"") (vacio))                    ; da "hola"

   ; la variable a, con a = 10, da 10
   (evaluar-factor (exp-variable 'a '()) (extender-ambiente '(a) (list (tipo-entero)) '(#f) '(10) (vacio)))
   ```

6. Para ejecutar programas completos con `evaluar-programa`, en esa misma
   ventana. Así se ve el valor tal como lo guarda Racket (`#t`, `#f`, la
   estructura de un vector); para verlo como en el enunciado se escribe
   `(mostrar-valor (evaluar-programa ...))`, como en las pruebas, o se usa el
   `interpretador`:

   ```racket
   (evaluar-programa (scan&parse "GLOBALS { int a = 2; } PROGRAM { proc main () { return a + 3; } }"))                            ; da 5
   (evaluar-programa (scan&parse "GLOBALS { int a = 10; int b = a * 2; } PROGRAM { proc main () { return b; } }"))                ; da 20
   (evaluar-programa (scan&parse "GLOBALS { } PROGRAM { proc main () { return 2 + 3 * 4; } }"))                                  ; da 14
   (evaluar-programa (scan&parse "GLOBALS { string nombre = \"Robinson\"; } PROGRAM { proc main () { return concatenar(\"Hola \", nombre); } }"))  ; da "Hola Robinson"
   (evaluar-programa (scan&parse "GLOBALS { proc doble = lambda (int x) { return x * 2; } } PROGRAM { proc main () { return doble(21); } }"))  ; da 42
   (evaluar-programa (scan&parse "GLOBALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } } PROGRAM { proc main () { return fact(5); } }"))  ; da 120
   (evaluar-programa (scan&parse "GLOBALS { int a = \"hola\"; } PROGRAM { proc main () { return a; } }"))                         ; error: a es int
   ```

7. Para usar el interpretador, escribir `(interpretador)` en esa misma ventana.
   Aparece `LogicFusion -->`; ahí se escribe un programa completo, con comillas
   normales, y se presiona Enter. El programa puede ir en una línea o en
   varias: el interpretador espera hasta la última `}` de `PROGRAM`. En el
   archivo `lenguaje.txt` hay programas de ejemplo listos para copiar.

   ```
   LogicFusion --> GLOBALS { int a = 2; } PROGRAM { proc main () { return a + 3; } }
   5
   LogicFusion --> GLOBALS { string nombre = "Ana"; } PROGRAM { proc main () { return concatenar("Hola ", nombre); } }
   Hola Ana
   LogicFusion --> GLOBALS { proc fact = lambda (int n) { return if (n == 0) { 1 } else { n * fact(n - 1) }; } } PROGRAM { proc main () { return fact(5); } }
   120
   LogicFusion --> GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main () { return delete-val-vector(v, 1); } }
   [10, 30, 40]
   LogicFusion --> GLOBALS { } PROGRAM { proc main () { return list?(empty); } }
   True
   ```

   El resultado sale como con `print`: `True` y `False`, los vectores entre
   corchetes y los diccionarios entre llaves.

   Para salir, presionar el botón **Stop** de DrRacket.

## Cómo se escribe un programa en LogicFusion

Todo programa tiene dos bloques: `GLOBALS`, con las declaraciones, y `PROGRAM`,
con la función principal `main`, que no recibe parámetros; lo que devuelve su
`return` es el resultado del programa. Este programa se puede ejecutar con
`evaluar-programa` o escribiéndolo en el `interpretador`:

```
% Un programa de ejemplo
GLOBALS {
  int a = 10;
  int b = 4;
  const int c = 2;
  proc mayor = lambda (int x, int y) { return if (x > y) { x } else { y }; }
}
PROGRAM {
  proc main () {
    return mayor(a, b) * c;
  }
}
```

Resultado: `20`. `mayor` devuelve `10`, el mayor entre `a` y `b`, y luego se
multiplica por la constante `c`.

Un procedimiento también puede llamarse a sí mismo:

```
GLOBALS {
  proc fact = lambda (int n) {
    return if (n == 0) { 1 } else { n * fact(n - 1) };
  }
}
PROGRAM {
  proc main () {
    return fact(5);
  }
}
```

Resultado: `120`, es decir 5 * 4 * 3 * 2 * 1.

Y dos procedimientos pueden llamarse entre sí (recursión mutua):

```
GLOBALS {
  proc par   = lambda (int n) { return if (n == 0) { True }  else { impar(n - 1) }; }
  proc impar = lambda (int n) { return if (n == 0) { False } else { par(n - 1) }; }
}
PROGRAM {
  proc main () {
    return par(4);
  }
}
```

Resultado: `True`, porque 4 es par.

Las operaciones se escriben como en el enunciado, con el operador en la mitad
y sin paréntesis obligatorios; el `*` y el `/` se hacen antes que el `+` y el
`-`, y estos antes que los relacionales. La asignación usa `->`:

```
GLOBALS {
  int max_num = 5;
}
PROGRAM {
  proc main () {
    return LOCALS { int count = 1; int result = 1; int i = 0; } {
      while (count <= max_num) { print("Cuenta: ", count); count -> count + 1; }
      for (i -> 1; i <= max_num; i -> i + 1) { result -> result * i; }
      result;
    };
  }
}
```

Resultado: escribe `Cuenta: 1` hasta `Cuenta: 5` y da `120`.

## Pruebas de la semántica

Están al final de `proyecto.rkt`, después del `interpretador`. Cada prueba
ejecuta un programa completo con `evaluar-programa` y muestra el resultado;
encima de cada una hay un comentario `; Resultado:` con lo que debe salir.

| Grupo | Pruebas | Qué comprueba |
|---|---|---|
| Valores | `P01`–`P03` | números, cadenas sin comillas y `True` |
| Variables, constantes y tipos | `P04`–`P10` | los cinco tipos, `const`, y que cada declaración ve las anteriores |
| Primitivas binarias | `P11`–`P16` | paréntesis que agrupan, resta con `-`, división con decimal, `==` entre entero y flotante, `!=` y relacionales |
| Primitivas unarias | `P17`–`P20` | `add1` y `sub1` anidados, `longitud`, `neg` y `print` |
| Condicional | `P21`–`P23` | rama verdadera, condición `0` que es falsa e `if` anidado |
| Procedimientos | `P24`–`P28` | uno, dos y cero parámetros, `lambda` invocado en su lugar e `if` dentro del cuerpo |
| Closures y alcance estático | `P29`–`P31` | la closure recuerda variables de `GLOBALS`, un procedimiento que devuelve otro y uno que recibe otro |
| Programa completo | `P32` | el programa de ejemplo de este README, que da `20` |
| Procedimientos recursivos | `P33`–`P39` | factorial, Fibonacci, sumatoria, potencia, recursión con cadenas, combinaciones y máximo común divisor |
| Recursión mutua | `P40`–`P42` | `par` e `impar` que se llaman entre sí, y un procedimiento que usa a otro declarado después |
| Función principal | `P43` | `main` escrito en varias líneas, con un `if` en su `return` |
| `LOCALS` | `P44`–`P47` | variables locales en `main`, cuerpo de varias expresiones que devuelve la última, `LOCALS` dentro de una función y alcance de `LOCALS` anidados |
| Procedimientos recursivos dentro de `LOCALS` | `P48`–`P51` | factorial local, `par`/`impar` locales, un `proc` local que usa uno de `GLOBALS` y una función global que se vuelve a llamar desde un `proc` local |
| Asignación | `P52`–`P56` | `area -> base * height / 2` como en el ejemplo `triangle` del enunciado, un procedimiento que cambia una variable de `GLOBALS`, asignar desde `LOCALS` a una variable de afuera, el `1` que devuelve la asignación y una variable `void` que cambia de tipo |
| Validación de tipos al modificar | `P57`–`P58` | un `float` que recibe un entero con `->` y un `string` de `LOCALS` que se modifica con otro `string` |
| Paso de parámetros por valor | `P59`–`P60` | un procedimiento cambia su parámetro a `4`, pero la variable que se le pasó sigue en `3` |
| `BLOCK` | `P61`–`P63` | el ejemplo `square` del enunciado (un `BLOCK` en la función y otro en `main`), asignaciones en orden que cambian una variable de `GLOBALS` y un `BLOCK` de una sola expresión |
| `print` con varios argumentos | `P64`–`P66` | `print("Cuenta : ", count)` como en el `while` del enunciado, valores de varios tipos con un booleano que sale como `True`, y varios `print` en un `BLOCK` con una asignación en medio |
| Relacionales con `bool` | `P67`–`P70` | `>` entre dos variables `bool`, `<` y `<=` entre booleanos, `>=` entre un booleano y un flotante, y una comparación de comparaciones |
| `while` | `P71`–`P75` | el ejemplo del enunciado que cuenta hasta `max_num`, un factorial con `while` dentro de un procedimiento, una condición falsa desde el inicio, una condición `bool` que cambia el cuerpo y el `1` que devuelve |
| `for` | `P76`–`P79` | el programa de iteración completo del enunciado (`while` que cuenta y `factorial` con `for`), el `for` del adendo, el orden cuerpo-actualización y una condición falsa desde el inicio |
| `while` y `for` sin `;` después de la `}` | `P141`–`P143` | el programa de iteración del enunciado, el `for` del adendo y el `while` del adendo escritos tal cual, y un `while` dentro de otro |
| Tipo de los elementos en `make-list` y `append` | `P144`–`P147` | `make-list` con cadenas y con booleanos, un entero en una lista de `float` y una lista de `int` unida con una de `float`, la lista vacía como caso base de una función recursiva y una lista `void` que mezcla tipos |
| Tipo declarado de la lista en `make-list` y `append` | `P148`–`P151` | `make-list("a", l)` y `append(l, ("x", "y"))` con `list<void> l = (1, 2)`, `make-list(1.5, f)` con `list<float> f = (1, 2)`, un parámetro `list<void>`, una `list<void>` de `LOCALS` cambiada con `->`, un `make-list` dentro de otro y una variable `void` que guarda una lista |
| `return` sin `;` | `P152`–`P156` | los ejemplos de `BLOCK` (pág. 3), `LOCALS` (pág. 4) e iteración (pág. 4) del enunciado copiados tal cual (dan `100`, `33.6` y `120`), `{ return <cuerpo> }` sin `;` en un `proc`, en un `lambda` que se devuelve, en un `proc` de `LOCALS` y en `main`, y `return` con y sin `;` mezclados en un factorial recursivo |
| `return` dentro de las ramas del `if` | `P157`–`P161` | el factorial recursivo del adendo (pág. 11) copiado tal cual (da `120`), un `if` dentro del `else` con `return` sin `;`, `main` con un `if` y un `return` en cada rama, recursión mutua en `LOCALS` y un `lambda` con `if`, y una rama que devuelve un `BLOCK` con recursión de 1000 niveles |
| Declaraciones en cualquier orden | `P162`–`P166` | los dos ejemplos del adendo (pág. 11) tal cual (`int resultado = cuadrado(4);` y `int resultado = factorial(5);` después del `proc`, dan `16` y `120`), variables de `LOCALS` que llaman un `proc` local escrito antes o después, un `proc` que usa una variable escrita después, recursión mutua con una variable en medio, una variable de `LOCALS` que usa la de afuera con el mismo nombre, un `proc` que cambia una variable al declarar otra, una `const` después del `proc` que la usa y un vector llenado por un `proc` |
| Ramas del `if` y del `switch` con varias expresiones | `P167`–`P170` | los tres ejemplos del adendo (pág. 10) tal cual (dan `Mayor de edad`, `Adolescente` y `Detente`), una rama con `print` y un valor con y sin `;` al final, que solo se ejecuta la rama escogida, una asignación dentro de una rama, un `if` al final de una rama, y `case` y `default` con varias expresiones |
| Condiciones numéricas | `P171` | `if (0)` e `if (0.0)` van al `else`, un negativo es verdadero, una resta que da `0` es falsa, una comparación de cadenas da `True` y un `while (c)` que termina cuando `c` llega a `0` |
| `proc` como tipo de dato | `P172`–`P175` | `proc g = f;` con `f` escrito antes o después, con y sin `;`, `proc sumar10 = sumador(10);`, parámetros `proc` (uno, dos y un `lambda` escrito en la llamada), `f -> g`, una `list<proc>`, `proc g = f;` en `LOCALS`, `const proc` y el ejemplo de `GLOBALS` de la pág. 2 tal cual (da `100`) |
| `values` y `keys` como nombres | `P176`–`P177` | `vector<float> values = [1.0, 2.5, 3.8];` de la pág. 2 (escribe el vector y da `2.5`), una `list` llamada `keys`, un `int values` de `LOCALS`, un parámetro `values`, `values -> values + 4`, y `keys(d)` y `values(d)` del adendo con `set-dict`, dentro de un `proc` y junto a un vector `values` (con `values-dict`) |
| Asignación con `=` | `P178`–`P179` | `nums = make-list(2, nums);` del adendo 5 (pág. 7) tal cual, con `nums` en `LOCALS` y en `GLOBALS` (da `(2 1)`), `=` junto con `->`, `a == 9` sigue comparando, `for (i = 1; i <= 4; i = i + 1)`, un `while` con `c = c + 1`, `=` en una rama del `if`, `f = g` entre `proc`, un `float` que recibe un `int` y `a = b = 3` |
| Resultado de `main` como en el enunciado | `P180`–`P181` | `empty?(empty)`, `empty?([1, 2, 3])`, `list?(empty)`, `list?(42)`, `dict?(d)`, `dict?(42)`, `vector?(v)` y `vector?(42)` de los adendos (dan `True` y `False`), una lista `(True False 3)`, `delete-val-vector(v, 1)`, `insert-val-vector(v, 1, -5)` y `append-vector(v, 40)` del adendo 7 (dan `[10, 30, 40]`, `[10, -5, 20, 30, 40]` y `[10, 20, 30, 40]`), `make-vector(3)`, un vector vacío `[]`, `{Juan: 25, Ana: 30}` y `{}` |
| `switch` | `P80`–`P84` | el ejemplo del semáforo del enunciado, el `default` cuando ningún `case` coincide, un `switch` con números (`2.0` coincide con `case 2`), que solo se ejecuta la primera coincidencia y un `switch` dentro de un procedimiento con un `BLOCK` en un `case` |
| Instancias SAT | `P85`–`P88` | la instancia del enunciado en una variable `sat` (queda `una-instancia-sat`), que `instancia-sat?` la reconoce, una instancia como argumento y valor de retorno, y una variable `sat` modificada con otra instancia |
| Validaciones y `solve` | `P89`–`P93` | los dos ejemplos del enunciado (`(satisfactible (False True True True))` y `(insatisfactible ())`), `solve` con la instancia como argumento, el resultado en una variable `void` sin que la instancia cambie, y validaciones que sí pasan |
| Tipos compuestos | `P94`–`P99` | `list<int>`, el `vector<float>` y los dos diccionarios del enunciado (`dict<string, int>` y `dict<string, void>`), `list<list<int>>` y el resultado de `solve` en una variable `list<void>`; `P94`–`P98` llaman directamente a `validar-tipo` con valores armados a mano |
| Listas (adendo 5) | `P100`–`P109` | el literal `(1, 2, 3)`, `list<float>` con elementos que son expresiones, `empty` y `empty?`, `make-list`, `list?`, `head` y `tail`, `append`, `ref-list` y `length`, la inmutabilidad (las operaciones dan listas nuevas) y listas de listas |
| Vectores (adendo 7) | `P110`–`P119` | los literales `[1, 2, 3]` y `[1.5, 2.3, 3.8]`, `vector?`, `make-vector` (con `0` y `False` según el tipo), `ref-vector`, `set-vector`, `append-vector`, `delete-val-vector`, `insert-val-vector`, que un procedimiento modifica el mismo vector y un `vector<void>`; cada una muestra el vector con `print`, como en el enunciado: `[10, 30, 40]` |
| Diccionarios (adendo 6) | `P120`–`P129` | los dos diccionarios del enunciado (`{"Juan": 25, "Ana": 30}` y el `dict<string, void>`), `create-dict` y `dict?`, `ref-dict`, `set-dict` dos veces sobre la misma clave, `keys` y `values` (y `keys-dict` y `values-dict`), `append-dict`, `make-dict`, que un procedimiento modifica el mismo diccionario y claves `int`; cada una muestra el diccionario con `print`: `{Juan: 25, Ana: 30}` |
| Tipos de los argumentos | `P130`–`P133` | un parámetro `float` que recibe enteros, un parámetro `void` que recibe un número y después una cadena, un parámetro `list<int>` en cada llamada recursiva y un parámetro `sat` que recibe una instancia |
| Operaciones y precedencia | `P134`–`P140` | `2 + 3 * 4` da `14` y `(2 + 3) * 4` da `20`, izquierda a derecha (`10 - 4 - 3` y `100 / 10 / 4`), el área `base * height / 2` del enunciado, el menos unario (`-5 + 3`, `4-5`, `4 - -5`, `-x`), relacionales con operaciones a cada lado, `a ->9; b->True` y `longitud` de lo que da `concatenar` |

Los programas de las pruebas usan `proc main () { return ...; }`, menos
`P152`–`P156`, que escriben el `return` sin `;`, como el enunciado.
Al presionar **Run** salen 333 renglones de pruebas, porque `P20`, `P45`, `P46`, `P61`,
`P64`–`P66`, `P68`, `P71`, `P76`, `P78`, `P83`, `P84`, `P89`, `P90`, `P92`, `P108`,
`P109`, `P110`, `P112`, `P114`–`P122`, `P124`, `P126`–`P128`, `P134`, `P135`,
`P137`–`P141`, `P143`–`P145`, `P148`, `P150`, `P151`, `P152`–`P155`, `P158`, `P160`, `P161`, `P163`–`P166`, `P168`–`P170`, `P176`, `P177` y `P179` usan `print` y ese texto
también aparece en pantalla, `P86`, `P162`, `P168`, `P169` y `P178` muestran dos
resultados, `P167`, `P170`, `P172` y `P173` muestran tres, `P174` muestra
cuatro, `P177` muestra cuatro (con lo que escribe `print`), `P176` muestra siete,
`P171` muestra seis, `P179` muestra nueve (con lo que escribe `print`),
`P180` muestra nueve y `P181` muestra siete.

Los casos de error `X01`–`X95` están dentro de `#| |#`, porque un error detiene
el archivo. Para verlos, copiar cada línea `(evaluar-programa ...)`, `(scan&parse ...)` o `(validar-tipo ...)` a la
ventana de abajo después de presionar **Run**:

| Caso | Qué provoca el error |
|---|---|
| `X01`–`X03` | el valor no coincide con el tipo: `int a = "hola"`, `int a = 3.5` y `bool activo = 1` |
| `X04` | una variable que no existe |
| `X05` | una declaración que usa una variable declarada después |
| `X06` | invocar un procedimiento con más argumentos de los que espera |
| `X07` | invocar algo que no es un procedimiento |
| `X08` | `proc p = 5`: una variable de tipo `proc` tiene que guardar un procedimiento |
| `X09` | dividir entre cero: *"division: No se puede dividir entre cero: 5 / 0"* |
| `X10` | `int a = b + 1; int b = 2;`: una variable existe desde que se evalúa su declaración |
| `X11` | un programa sin la función principal `main`: error de sintaxis de SLLGEN |
| `X12` | un `LOCALS` sin ninguna declaración local |
| `X13` | usar una variable de `LOCALS` afuera de su `LOCALS` |
| `X14` | una variable de `LOCALS` cuyo valor no coincide con su tipo |
| `X15` | asignar a una variable que no existe |
| `X16` | `a -> True` con `int a`: el valor nuevo no coincide con el tipo registrado |
| `X17` | modificar una `const` de `GLOBALS` |
| `X18` | modificar una `const` de `LOCALS` |
| `X19` | darle una cadena con `->` a un parámetro `int` |
| `X20` | un `BLOCK` sin ninguna expresión: error de sintaxis de SLLGEN |
| `X21` | un `print()` sin argumentos: error de sintaxis de SLLGEN |
| `X22` | comparar una cadena con `>`: los relacionales de orden solo funcionan con `int`, `bool` y `float` (mensaje propio de `bool-a-numero`) |
| `X23` | un `while` con el cuerpo vacío: error de sintaxis de SLLGEN |
| `X24` | un `for` sin su condición: error de sintaxis de SLLGEN |
| `X25` | un `switch` sin `default`: error de sintaxis de SLLGEN |
| `X26` | una instancia SAT sin cláusulas: error de sintaxis de SLLGEN |
| `X27` | una cláusula sin literales: error de sintaxis de SLLGEN |
| `X28` | `sat x = 5;`: una variable `sat` solo acepta instancias SAT |
| `X29` | `x -> "hola"` con `sat x`: también se valida al modificar |
| `X30` | `FNC 0 (...)`: el número de variables debe ser un entero positivo |
| `X31` | el literal `3` con `n = 2`: los índices deben estar entre 1 y n |
| `X32` | el literal `0`, que no es ninguna variable |
| `X33` | `solve(x)` con `int x = 5`: `solve` solo recibe instancias SAT |
| `X34` | `list<int>` con el resultado de `solve`, que tiene la palabra `satisfactible` |
| `X35` | `list<int> nums = 5;`: un número no es una lista |
| `X36` | una lista en un `vector<int>`: una lista no es un vector |
| `X37` | un `dict<string,int>` con un valor que no es `int` |
| `X38` | `head(empty)`: la lista está vacía |
| `X39` | `tail(empty)`: la lista está vacía |
| `X40` | `ref-list(nums, 3)` con 3 elementos: posición fuera de rango |
| `X41` | `length(5)`: las primitivas de listas solo reciben listas |
| `X42` | `list<int> nums = (1, "dos")`: un elemento no es `int` |
| `X43` | `ref-vector(v, 3)` con 3 elementos: posición fuera de rango |
| `X44` | `set-vector(v, 0, "hola")` en un `vector<int>`: el valor no respeta el tipo |
| `X45` | `append-vector(v, 2.5)` en un `vector<int>`: el valor no respeta el tipo |
| `X46` | `delete-val-vector(v, 4)` con 4 elementos: posición fuera de rango |
| `X47` | `insert-val-vector(v, 5, 1)` con 4 elementos: la posición va de 0 a 4 |
| `X48` | `make-vector(-1)`: el tamaño no puede ser negativo |
| `X49` | `vector<int> v = [1, "dos"]`: un elemento no es `int` |
| `X50` | `ref-vector((1, 2), 0)`: una lista no es un vector |
| `X51` | `ref-dict(d, "Luis")` con una clave que no existe |
| `X52` | `set-dict(d, "b", "dos")` en un `dict<string, int>`: el valor no respeta `U` |
| `X53` | `append-dict(d, 5, 2)` en un `dict<string, int>`: la clave no respeta `T` |
| `X54` | `append-dict(d, "a", 2)` con una clave que ya existe |
| `X55` | `{"Juan": 25, "Juan": 30}`: las claves deben ser únicas |
| `X56` | `dict<string, int> edades = {"Juan": "veinte"}`: un valor no es `int` |
| `X57` | `make-dict(("a", "b"), make-list(1, empty))`: las listas deben tener el mismo tamaño |
| `X58` | `keys((1, 2))`: una lista no es un diccionario (el error sale como `keys-dict`, porque `keys` la llama) |
| `X59` | `doble("hola")` con `doble = lambda (int x)`: el argumento no es `int` |
| `X60` | `doble(2.5)`: un flotante tampoco es `int` |
| `X61` | `sumar(("a", "b"))` con un parámetro `list<int>` |
| `X62` | `resolver(5)` con un parámetro `sat` |
| `X63` | `f(True)` en una llamada recursiva de `f = lambda (int n)` |
| `X64` | `saludar(7)` con un parámetro `string`, en un `proc` de `LOCALS` |
| `X65` | `a + 1 -> 5`: a la izquierda del `->` (o del `=`) solo puede ir una variable |
| `X66` | `f(2) -> 5`: una invocación tampoco |
| `X67` | `-activo` con `bool activo`: el menos unario solo se aplica a números |
| `X68` | `concatenar("Edad: ", 20)`: `concatenar` solo recibe cadenas (mensaje propio de `revisar-cadena`) |
| `X69` | `list<int> l = (5);`: `(5)` es el número `5` agrupado, no una lista |
| `X70` | `return while (...) { ... };`: el `while` es una instrucción y va dentro de un `BLOCK` o un `LOCALS` |
| `X71` | `make-list("a", nums)` con `list<int> nums`: el elemento no es del tipo de los de la lista |
| `X72` | `make-list(1.5, nums)` con `list<int> nums`: un decimal no entra en una lista de `int` |
| `X73` | `append(a, b)` con `list<int> a` y `list<string> b`: las listas no tienen el mismo tipo de elementos |
| `X74` | `make-list("a", nums)` con `list<int> nums = empty`: la lista vacía sigue siendo de `int` |
| `X75` | `append(l, (True, True))` con un parámetro `list<int> l`: se revisa con el tipo del parámetro |
| `X76` | `return 5;;`: el `;` después del `return` es opcional, pero solo puede ir uno |
| `X77` | `{ return }`: el `return` necesita una expresión |
| `X78` | `{ if (n > 0) { return 1; } }`: el `if` del cuerpo de un `proc` necesita su `else` |
| `X79` | `{ if (n > 0) { 1 } else { return 0; } }`: cada rama necesita su `return` (u otro `if`) |
| `X80` | `int f = 1; proc f = ...`: el mismo nombre declarado dos veces en un bloque |
| `X81` | `proc f` usa `base`, pero se llama en `int r = f();` antes de `int base = 21;` |
| `X82` | `if (True) { } else { 1 }`: una rama necesita por lo menos una expresión |
| `X83` | `case 1: { 1;; }`: las expresiones de una rama se separan con un solo `;` |
| `X84` | `if ("hola")`: la condición tiene que ser numérica |
| `X85` | `while ("a")`: antes era un ciclo infinito, ahora da error en la primera vuelta |
| `X86` | `if ((1, 2))`: una lista no es una condición |
| `X87` | un vector como condición del `for` y una cadena en el `if` del cuerpo de un `proc` |
| `X88` | `aplicar(5, 4)` con `lambda (proc h, int y)`: un parámetro `proc` necesita un procedimiento |
| `X89` | `f -> 5` con `proc f`: una variable `proc` solo guarda procedimientos |
| `X90` | `int r = g(1); proc g = f;`: un `proc` sin `lambda` se llena en orden, como una variable |
| `X91` | `values(d)` cuando `values` es un vector: ese nombre ya no es la operación del diccionario (se usa `values-dict`) |
| `X92` | `a = "hola"` con `int a` y `MAX = 20` con `const int MAX`: el `=` revisa el tipo y la `const` igual que el `->` |
| `X93` | `"a" + 1` y `True - 1`: las operaciones aritméticas solo son para `int` y `float` (mensaje propio de `revisar-numero`) |
| `X94` | `longitud(5)` y `add1("a")`: `longitud` solo recibe cadenas y `add1` solo números |
| `X95` | `7 / 0.0` y `10 / (b * 3)` con `b = 0`: tampoco se divide entre `0.0` ni entre una operación que da cero |

## Estado actual

### Definido en la gramática

Lo que ya se puede **escribir** en LogicFusion:

| | |
|---|---|
| Especificación léxica | identificadores, enteros, flotantes, cadenas y comentarios con `%` |
| Especificación gramatical | los bloques `GLOBALS` y `PROGRAM`, con la función principal `proc main () { return <exp> }` |
| `return` | `{ return <exp> }` en `main`, en los `proc` y en los `lambda`; el `;` después de la expresión es opcional (`fin-return`), como en el enunciado. El cuerpo también puede ser un `if` con un `return` en cada rama (`cuerpo-if`), como el factorial del adendo |
| Declaraciones | variables, constantes con `const` y procedimientos con `proc`, en cualquier orden, en `GLOBALS` y en `LOCALS` (todo el bloque en un solo ambiente, como un `letrec`) |
| Tipos primitivos | `int`, `float`, `string`, `bool`, `void`, `sat` y `proc` (los procedimientos son un tipo de dato más) |
| Tipos compuestos | `list<T>`, `vector<T>` y `dict<T,U>`, que se pueden anidar: `list<list<int>>` |
| Operaciones | con el operador en la mitad y sin paréntesis obligatorios, como en el enunciado: `count + 1`, `n - 1`, `base * height / 2`, `count <= max_num`; precedencia en la gramática (`exp-operacion`, `una-suma`, `un-producto`) y paréntesis para agrupar: `(2 + 3) * 4` |
| Primitivas binarias | `+` `-` `*` `/` `==` `!=` `>` `<` `>=` `<=`, y el menos unario `-x` |
| Primitivas unarias | `add1` `sub1` `longitud` `neg` `solve` `empty?` `list?` `head` `tail` `length` `vector?` `make-vector` `dict?` `keys-dict` `values-dict`; `keys` y `values` son procedimientos del `ambiente-inicial` que llaman a `keys-dict` y `values-dict` |
| Primitivas de dos argumentos | `make-list` `append` `ref-list` `ref-vector` `append-vector` `delete-val-vector` `ref-dict` `make-dict` `concatenar` |
| Primitivas de tres argumentos | `set-vector` `insert-val-vector` `set-dict` `append-dict` |
| Listas | el literal `(1, 2, 3)` (de dos o más elementos; `(5)` es el `5` agrupado) y la lista vacía `empty` |
| Vectores | el literal `[1, 2, 3]` (también `[]`) |
| Diccionarios | el literal `{"Juan": 25, "Ana": 30}` (también `{}`) y `create-dict()` |
| `print` | `print(<exp>, <exp>, ...)` con uno o varios argumentos |
| Control | condicional `if ... else` y `switch <exp> { case <valor>: { ... } ... default: { ... } }`; cada rama es un bloque de expresiones separadas por `;` |
| Procedimientos | creación con `lambda` e invocación con `nombre(argumentos)`, como `cuadrado(4)`, incluidos los recursivos y la recursión mutua |
| Asignación | `<variable> -> <expresion>` o `<variable> = <expresion>`, como en el enunciado: `area -> base * height / 2` y `nums = make-list(2, nums);` (adendo 5) |
| Secuenciación | `LOCALS { <declaraciones> <procs> } { <exp>; <exp>; ... }` y `BLOCK { <exp>; <exp>; ... }`; el cuerpo es una lista de `<instruccion>`: una expresión terminada en `;`, un `while` o un `for` |
| Iteración | `while ( <condición> ) { <exp>; <exp>; ... }` y `for ( <inicialización>; <condición>; <actualización> ) { <exp>; <exp>; ... }`, como instrucciones del cuerpo de `BLOCK`, `LOCALS`, `while` y `for`; después de su `}` el `;` es opcional, como en el enunciado |
| Instancias SAT | `FNC <número de variables> ( (<literal> or ...) and ... )`, por ejemplo `FNC 2 ((1 or 2) and (-1) and (-2))`, y `solve(<instancia>)` |
| Scanner y parser | `scan&parse` y `just-scan`, con un ejemplo de cada una de las 100 producciones |

### Semántica implementada

Lo que ya **funciona** del intérprete:

| | |
|---|---|
| Ambientes | tipo de dato `ambiente` con `vacio` y `extendido` (los valores en un vector), `extender-ambiente` para crearlo y `apply-env` para buscar el valor de una variable |
| Valores denotados | cada variable está ligada a una `Ref(valor expresado)`: tipo `referencia` con `a-ref`, `deref`, `setref!` y `apply-env-ref`, como en la clase 16 |
| Tipo y `const` en el ambiente | cada variable guarda su tipo declarado y si es `const` (`#t`/`#f`); `apply-env-tipo` y `apply-env-constante?` los consultan. Los parámetros quedan con el tipo del `lambda` y los `proc` con tipo `void` |
| Valor de verdad | `valor-verdadero?`: `False` y `0` son falsos, los demás números y `True` son verdaderos, y cualquier otro valor da error porque la condición debe ser numérica |
| Operaciones y precedencia | `evaluar-expresion` (relacionales), `evaluar-suma` (`+ -`) y `evaluar-producto` (`* /`), cada nivel con `evaluar-operaciones`, de izquierda a derecha; el menos unario cambia el signo de un número |
| Primitivas binarias | `aplicar-primitiva-aditiva` (`+ -`), `aplicar-primitiva-multiplicativa` (`* /`) y `aplicar-primitiva-relacional` (`== != > < >= <=`); los relacionales funcionan con `int`, `float` y `bool` (`bool-a-numero`: `False` = 0 y `True` = 1). Con otro valor, o al dividir entre cero, el error es propio (`revisar-numero`, `revisar-cadena`), no el de Racket |
| Primitivas unarias | `aplicar-primitiva-unaria` con las quince primitivas: `add1`, `sub1`, `longitud`, `neg`, `solve`, `empty?`, `list?`, `head`, `tail`, `length`, `vector?`, `make-vector`, `dict?`, `keys-dict` y `values-dict` |
| Diccionarios | el literal `{"Juan": 25}` y `make-dict` arman la lista de pares `(clave valor)` con claves únicas (`armar-pares`); al guardarlo en `dict<T,U>` se guardan `T` y `U`; `ref-dict` busca una clave (`buscar-par`), `set-dict` inserta o cambia (`poner-par`), `append-dict` agrega uno nuevo, todos revisan los tipos, y `keys` y `values` dan las listas en el mismo orden; son mutables y `print` los muestra como `{Juan: 25, Ana: 30}` |
| Vectores | el literal `[1, 2, 3]` crea un `vector-lf` con sus elementos en un vector de Racket, guardado en una casilla; al guardarlo en `vector<T>` se guarda `T` y `make-vector` llena sus posiciones con el valor inicial de `T`; `ref-vector` y `set-vector` leen y escriben la posición directamente, mientras que `append-vector`, `delete-val-vector` e `insert-val-vector` cambian el tamaño y dejan un vector nuevo en la casilla; todas revisan la posición y el tipo, y `print` los muestra como `[10, 20, 30]` |
| Listas | el literal `(1, 2, 3)` da una lista de Racket (cada elemento evaluado con `map`), `empty` da `'()`, y `aplicar-primitiva-dos-argumentos` hace `make-list` (`cons`), `append` y `ref-list` (`list-ref`, con error fuera de rango); `make-list` y `append` revisan que los elementos sean del mismo tipo (`revisar-make-list` y `revisar-append`, con el tipo con que se declaró la variable, que da `tipo-declarado-lista`, o si no es una variable con el que da `tipo-de-elementos`), así que una `list<void>` no se revisa; `head` y `tail` dan error con la lista vacía; son inmutables |
| Cadenas | `longitud` (`string-length`) y `concatenar` (`string-append`), como pide el enunciado |
| `print` | `imprimir-valores` escribe todos los argumentos en una misma línea (los booleanos como `True`/`False`, también dentro de listas), salta de línea y devuelve el último |
| Closures | tipo de dato `procval` con la variante `closure`: parámetros, cuerpo y ambiente donde se creó el procedimiento |
| Evaluación de expresiones | `evaluar-expresion` con las operaciones y la asignación, y `evaluar-factor` con las veintiuna variantes de `<factor>`: números, menos unario, cadenas, booleanos, variables e invocación, paréntesis y listas, primitivas, vectores, diccionarios, `print`, condicional, `lambda`, `LOCALS`, `BLOCK`, `switch` y `FNC` |
| Evaluación de instrucciones | `evaluar-instruccion` con las tres variantes de `<instruccion>`: `while`, `for` y una expresión con `;` (que evalúa con `evaluar-expresion`) |
| Asignación | `a -> 9` o `a = 9` (`evaluar-asignacion`) evalúa el valor nuevo y lo guarda con `setref!` en la referencia que da `apply-env-ref`, como el `set` de la clase 16; devuelve `1`. A la izquierda del `->` o del `=` solo puede ir una variable (`variable-de-asignacion`). Antes da error si la variable es `const` y valida el valor nuevo con el tipo registrado |
| Paso por valor | cada invocación liga los parámetros en un vector nuevo, así que una asignación a un parámetro no cambia la variable de quien llamó |
| Condicional | `if ... else` evalúa solo la rama que corresponde según `valor-verdadero?`; `evaluar-rama` evalúa sus expresiones en orden y da el valor de la última |
| Procedimientos | `aplicar-procedimiento`: revisa la cantidad de argumentos y evalúa el cuerpo con alcance estático; `evaluar-cuerpo` evalúa el `return`, o el `if` y solo el `return` de la rama escogida |
| Procedimientos recursivos | todas las declaraciones de `GLOBALS`, y las de cada `LOCALS`, quedan en un solo ambiente que arma `extender-ambiente-recursivo`, como un `letrec`: cada `proc` puede llamarse a sí mismo, como pide el enunciado, y una variable puede llamar un `proc` del bloque escrito antes o después de ella |
| Recursión mutua | sale sola del `letrec`: como todos los `proc` de un bloque están en el mismo grupo, cada uno ve a todos los demás |
| `LOCALS` | ambiente local con `ambiente-de-declaraciones` sobre el ambiente actual y cuerpo evaluado en orden con `evaluar-secuencia`; error si no tiene declaraciones |
| `BLOCK` | evalúa sus instrucciones en orden con `evaluar-secuencia` (cada una con `evaluar-instruccion`), en el mismo ambiente donde está escrito, y devuelve la última, como el `begin` de la clase 16 |
| `while` | `evaluar-while` evalúa la condición antes de cada vuelta con `valor-verdadero?`, ejecuta el cuerpo con `evaluar-secuencia` y se vuelve a llamar; al terminar devuelve `1` |
| `for` | ejecuta la inicialización una vez; después `evaluar-for` evalúa la condición, ejecuta el cuerpo y la actualización y se vuelve a llamar; al terminar devuelve `1` |
| `switch` | evalúa la expresión una vez y `evaluar-switch` ejecuta solo la rama del primer `case` que coincide (comparando con `==`), o el `default` si ninguno coincide, con `evaluar-rama` |
| Validación de tipos | `validar-tipo` al declarar variables y constantes, al modificarlas con `->` y al invocar un procedimiento (`validar-argumentos` revisa cada argumento contra el tipo de su parámetro): `int`, `float`, `string`, `bool`, `sat` y `proc` se revisan, `void` acepta todo, y `list<T>`, `vector<T>` y `dict<T,U>` revisan la estructura y el tipo de cada elemento con `tipo-coincide?` |
| Representación de los tipos compuestos | cada uno con la estructura de Racket que le corresponde: `list<T>` es la lista misma; `vector<T>` (`vector-lf`) guarda sus elementos en un vector de Racket, dentro de una casilla que permite cambiar el tamaño; `dict<T,U>` (`diccionario`) guarda su lista de pares `(clave valor)` en una casilla que se puede cambiar |
| Instancias SAT | evaluar `FNC` da la estructura propia `una-instancia-sat` (tipo de dato `instancia-sat`), con el número de variables y una lista de literales por cláusula; es un valor expresado que se guarda, se pasa y se devuelve. Se valida al crearla (n positivo y literales entre 1 y n) |
| `solve` | `resolver-sat` prueba las 2ⁿ asignaciones con recursión (primero `True`, después `False`) y se detiene en la primera que satisface todas las cláusulas; da `(satisfactible (...))` o `(insatisfactible ())`, no modifica nada y da error si no recibe una instancia SAT |
| Constantes | modificar con `->` una variable `const`, de `GLOBALS` o de `LOCALS`, da error |
| Programas completos | `evaluar-programa`: arma el ambiente de `GLOBALS` en orden y evalúa lo que devuelve `main` |
| Interpretador | `interpretador`: el ciclo con el prompt `LogicFusion -->` para escribir y ejecutar programas desde la consola, en una o varias líneas; el resultado de `main` sale como en el enunciado (`True`, `[10, 30, 40]`, `{Juan: 25}`) |
| Pruebas | 181 pruebas y 95 casos de error que cubren toda la semántica anterior |

### Limitaciones conocidas

- **Un vector o un diccionario guarda el tipo de su primera declaración.**
  Si el mismo vector o diccionario se guarda después en otra variable con
  otro tipo (por ejemplo `vector<void> w = v;`), sigue revisando con el tipo
  de la primera.
- **Una lista escrita directamente no tiene tipo declarado.** `make-list` y
  `append` usan el tipo de la variable (`list<void>` acepta todo), pero si
  el argumento es una lista escrita como `(1, 2)` o lo que devuelve un
  procedimiento, el tipo se averigua por sus elementos
  (`tipo-de-elementos`): `make-list("a", (1, 2))` da error porque `(1, 2)`
  tiene solo enteros. Para mezclar tipos se guarda primero la lista en una
  variable `list<void>`.
- **Una instancia SAT se muestra como estructura de Racket**, por ejemplo
  `#(struct:una-instancia-sat 2 ((1 2) (-1) (-2)))`, porque el enunciado no
  dice cómo se escribe. El resultado de `solve` sí sale como en el
  enunciado: `(satisfactible (False True True True))`.

- **En un mismo bloque no se puede declarar dos veces el mismo nombre.**
  Todas las declaraciones de `GLOBALS` (o de un `LOCALS`) quedan en el mismo
  ambiente, así que `int a = 1; int a = 2;` da error (`X80`). Un `LOCALS`
  sí puede declarar un nombre que ya existe afuera.
- **Una variable existe desde que se evalúa su declaración.** Los `proc` se
  pueden usar desde cualquier parte del bloque, pero una variable no se
  puede usar en una declaración anterior: `int a = b + 1; int b = 2;` da
  error (`X10`), igual que un `proc` que la use si se llama antes (`X81`).
- **Un `proc` sin `lambda` existe desde su declaración.** `proc g = f;` y
  `proc sumar10 = sumador(10);` se evalúan en orden, como una variable, así
  que no se pueden usar en una declaración anterior (`X90`); los `proc` con
  `lambda` sí se pueden usar desde cualquier parte del bloque.
- **El `;` después de una declaración es opcional.** Para que
  `proc f = lambda (...) { ... }` siga sin `;`, como en el enunciado, ahora
  que es una declaración con el tipo `proc`, también se acepta
  `int a = 10` sin `;`.
- **Solo se invoca un nombre.** Un `lambda` no se invoca en el mismo lugar
  donde se escribe: se guarda en una variable (por ejemplo `void f = lambda
  (int x) { return add1(x); };`) y se invoca como `f(9)`.
- **`concatenar` solo acepta cadenas.** `concatenar("Total: ", 10)` da error
  porque `10` es un número.
- **Los nombres de los procedimientos se pueden reasignar con otro
  procedimiento.** Un `proc` queda en el ambiente con tipo `proc` y sin
  marca de `const`, así que `f -> g` se acepta y `f -> 5` da error (`X89`);
  `const proc` no se puede cambiar.
- **Lo que va a la izquierda del `->` o del `=` se revisa al evaluar, no al leer.**
  Como la asignación se lee después de una operación completa (para que la
  gramática siga siendo LL(1)), `a + 1 -> 5` pasa el parser y da error al
  evaluarlo (`X65`).
- **Una lista de un solo elemento no se escribe `(5)`**, porque los
  paréntesis también agrupan, como en `(n * factorial(n - 1))`; se escribe
  `make-list(5, empty)`.

### Lo que falta en la especificación léxica

Nada. Las palabras reservadas que vienen después —`sat`, `FNC`, `and`,
`or`, `solve`, `while`, `for`, `switch`, `BLOCK`, `list`, `vector`,
`dict`— y los símbolos `-` y `->` **no se escriben en la léxica**: SLLGEN los
convierte en tokens con solo verlos entre comillas dentro de la gramática.

La decisión del guion ya se tomó: la resta se escribe con `-`, como pide el
enunciado. Para eso se borraron las dos reglas de número negativo (si el
guion fuera parte del número, `n -1` se leería como dos valores seguidos);
los negativos salen del menos unario (`exp-negativo`) y los literales
negativos del SAT, como `(1 or -2 or 3)`, se arman en la gramática con
`<literal>`.

### Lo que falta en la especificación gramatical

| Bloque | Qué hay que agregar |
|---|---|
| Literales compuestos | ✅ ya están la lista `(1, 2, 3)`, el vector `[1, 2, 3]` y el diccionario `{"Juan": 25}` |
| Primitivas nuevas | ✅ ya están las de listas, vectores y diccionarios |
| Operaciones como en el enunciado | ✅ resta con `-`, sin paréntesis obligatorios y con precedencia |
| Asignación como en el enunciado | ✅ `a -> 9` y `a = 9`, sin `set` |
| Primitivas de cadenas | ✅ `longitud` y `concatenar` |

El cuerpo de un `lambda` es un `return` con **una sola** expresión, igual que
el de `main` (o un `if` con un `return` en cada rama), pero esa expresión
puede ser un `LOCALS` o un `BLOCK` con varias instrucciones.

### Cómo se hicieron los procedimientos recursivos

Igual que el `letrec` de clase:

```
letrec {<identificador> ({<identificador>}*(,)) = <expresion>}* in <expresion>
```

El programador escribe los procedimientos como pide el enunciado, sin la
palabra `letrec`, mezclados con las variables en cualquier orden. Todo el
bloque `GLOBALS` (o `LOCALS`) queda en un solo ambiente, como un `letrec`:

| Parte | Qué hace |
|---|---|
| Producción de `<declaracion>` | `proc <id> = lambda ( {<tipo> <id>}*(,) ) { <cuerpo-proc> }` es un `dec-variable` con el tipo `proc`, una declaración más junto a las variables y constantes |
| `extender-ambiente-recursivo` | es el `extend-env-recursively` de la clase 16, pero con una casilla por cada declaración del bloque: crea un `extendido` con todos los nombres, sus tipos y sus marcas de `const` (`nombre-declaracion`, `tipo-declaracion` y `constante-declaracion?`) y un vector lleno de `'sin-valor`, y llena con `vector-set!` la casilla de cada `proc` con `lambda` (`proc-con-lambda?`) con su `closure`, que guarda ese mismo ambiente |
| `ambiente-de-declaraciones` | revisa que no haya nombres repetidos, llama a `extender-ambiente-recursivo` y después `evaluar-declaraciones` evalúa las variables y constantes en orden y guarda cada valor en su casilla con `setref!`. La usan `evaluar-programa` (para `GLOBALS`) y el caso `exp-locals` de `evaluar-factor` (para `LOCALS`) |
| Búsqueda con `apply-env` | cuando alguien busca `fact`, encuentra su referencia en ese vector y `deref` devuelve la `closure`, cuyo ambiente contiene a `fact`, a todos los demás procedimientos y a las variables del bloque. `posicion-en-nivel` salta las casillas que todavía tienen `'sin-valor`, así que una variable existe desde que se evalúa su declaración |

La recursión mutua no se programó aparte: como dijo el docente, es la
naturaleza del `letrec`. En el código, todas las partes se encuentran
buscando `PROCEDIMIENTOS RECURSIVOS`.

### Choques de LL(1) previstos

- La lista `(1, 2, 3)` arranca con el mismo token que una agrupación
  `(a + b)`. **Resuelto sin cambiar la sintaxis del enunciado**: las dos
  comparten el comienzo `( <expresion>` (`exp-parentesis`) y lo que sigue
  (`resto-parentesis`) decide: si sigue `)` es una agrupación y si sigue una
  coma es una lista.
- La asignación `a -> 9` arranca con un identificador, igual que la variable
  `a` y la invocación `f(2)`. **Resuelto sin cambiar la sintaxis del
  enunciado**: primero se lee la operación y después `resto-asignacion`
  decide; si sigue `->` o `=` es una asignación. Así el `for` del enunciado,
  `for (i -> 1; i <= num; i -> i + 1)`, se escribe tal cual.
- Las operaciones sin paréntesis obligatorios. **No hubo choque**: con la
  gramática partida en niveles (`exp-operacion`, `una-suma`, `un-producto`),
  en ninguna regla viene un operador después de una expresión.
- El guion es la resta (`n - 1`), el menos unario (`-5`) y el literal
  negativo del SAT (`-2`). **No hubo choque**: la resta solo aparece después
  de un operando, el menos unario al comienzo de un factor y el literal
  negativo adentro de una cláusula. El escáner separa `->` de `-` porque toma
  el token más largo.
- El diccionario `{"Juan": 25}` usa `{`, igual que los bloques. **No hubo
  choque**: en los bloques la `{` va después de una palabra reservada, y
  ninguna otra expresión empieza con `{`.
- La invocación `cuadrado(4)` arranca con un identificador, igual que la
  variable `a`. **Resuelto sin cambiar la sintaxis del enunciado**, igual que
  la lista: las dos quedan en `exp-variable`, que lleva el identificador y
  después cero o más listas de argumentos entre paréntesis.

### Además, pendiente

- La FASE 1 (valores denotados, asignación, validación al modificar,
  constantes y paso por valor) y la FASE 2 (`BLOCK`, `print` con varios
  argumentos, relacionales con `bool`, `while`, `for` y `switch`) quedaron
  completas, y también la FASE 3, las instancias SAT (gramática `FNC`,
  estructura propia `instancia-sat`, tipo `sat`, validaciones, `solve` y su
  error). De la FASE 4 ya están los tipos `list<T>`, `vector<T>` y
  `dict<T,U>`, su validación y las listas completas (literal `(1, 2, 3)`,
  `empty` y sus nueve primitivas) y los vectores completos (literal
  `[1, 2, 3]` y sus siete primitivas) y los diccionarios completos (literal
  `{"Juan": 25}`, `create-dict`, `make-dict` y sus primitivas). Con eso la
  FASE 4 quedó completa; sigue la FASE 5, la entrega: revisar que haya un
  ejemplo de `scan&parse` por cada producción, el archivo `lenguaje.txt` con
  programas de ejemplo y subir las etapas al repositorio `LogicFusion` en
  GitHub.

## Ajustes de sintaxis frente al enunciado

El enunciado permite «modificar o adaptar levemente la sintaxis para cumplir con
los requerimientos». Estos son los ajustes hechos y la razón de cada uno:

| Enunciado | LogicFusion | Razón |
|---|---|---|
| una lista de un solo elemento (el enunciado solo muestra `(1, 2, 3)`) | `make-list(5, empty)` | `(5)` es el `5` agrupado, como los paréntesis de `(n * factorial(n - 1))` |

Antes había otros dos: la resta se escribía `(a ~ b)` y la asignación
`set a -> 9`. Los dos venían de que SLLGEN es **LL(1)**; ahora se escriben
como en el enunciado, `a - b` y `a -> 9`, factorizando la gramática (ver
*Choques de LL(1) previstos*).
