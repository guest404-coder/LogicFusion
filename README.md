# LogicFusion

Proyecto del curso **Fundamentos de Lenguajes de Programación (FLP)**
Universidad del Valle — Docente: Robinson Andrey Duque Agudelo

LogicFusion es un lenguaje de programación que combina los paradigmas funcional
e imperativo. Su intérprete está escrito en Racket con `#lang eopl`, usando
SLLGEN para el escáner y el parser.

**Estado del repositorio:** contiene la **especificación léxica y gramatical**
del lenguaje, es decir, cómo se escribe un programa de LogicFusion y qué árbol
de sintaxis abstracta se arma con él, y buena parte de la **semántica**: los
ambientes, el valor de verdad de las condiciones, las primitivas binarias y
unarias, las closures, la aplicación de procedimientos y la evaluación de todas
las expresiones, incluido el condicional. Lo que falta para ejecutar un programa
completo —convertir las declaraciones de `GLOBALS` en variables, validar sus
tipos y el ciclo `interpretador`— entra en los siguientes commits.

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
- primitivas binarias aritméticas (`+ ~ * /`), de cadenas (`concat`) y
  relacionales (`== != > < >= <=`)
- primitivas unarias `add1`, `sub1`, `longitud`, `neg` y `print`

Semántica de las primitivas binarias:

- `aplicar-primitiva-binaria`, que recibe la primitiva y los dos valores ya
  evaluados y hace la operación:
  - aritméticas `+ ~ * /`; la división da un entero si es exacta y un decimal
    si no, por ejemplo `(10 / 4)` da `2.5`
  - `concat`, que pega dos cadenas en una sola
  - relacionales `== != > < >= <=`, que devuelven `True` o `False`; `==` y `!=`
    tratan como iguales un entero y un flotante del mismo valor, por ejemplo
    `(2 == 2.0)` da `True`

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
  - la invocación `evaluar ... finEval`: evalúa el procedimiento y los
    argumentos, y da error si lo invocado no es un procedimiento
- `aplicar-procedimiento`, que revisa que la cantidad de argumentos sea igual
  a la de parámetros y evalúa el cuerpo en el ambiente guardado en la
  `closure`, extendido con cada parámetro ligado a su argumento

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

### Trabajo por repartir

Los bloques que faltan del proyecto, para asignar entre los integrantes:

| Bloque | Qué incluye |
|---|---|
| Intérprete | `evaluar-programa`, la evaluación de las declaraciones de `GLOBALS` y el ciclo `interpretador` (las expresiones ya se evalúan) |
| Validación de tipos | revisar al declarar que el valor coincida con el tipo `int`, `float`, `string` o `bool`; `void` acepta cualquier valor |
| Referencias y asignación | valores denotados como `Ref`, el operador `->` y validación al modificar |
| Bloques y control | `BLOCK`, `LOCALS`, `while`, `for` y `switch` |
| Estructuras de datos | `list<T>`, `vector<T>`, `dict<T,U>` y sus primitivas |
| Recursión | procedimientos que se llaman a sí mismos |
| SAT | el tipo `sat`, la forma normal conjuntiva `FNC` y `solve` |

## Cómo abrirlo

1. Instalar [DrRacket](https://download.racket-lang.org/).
2. Abrir `proyecto.rkt`.
3. Presionar **Run**. En la ventana de abajo aparecen los 44 ejemplos de la
   sección 5, uno por cada producción de la gramática, ya procesados con
   `scan&parse`. Para ver además los constructores que SLLGEN generó, escribir
   `(mostrar-los-tipos)` en esa misma ventana.
4. Para probar la semántica que ya existe, escribir en esa misma ventana:

   ```racket
   (apply-env (extendido '(a b) '(10 4) (vacio)) 'b)                    ; da 4
   (apply-env (extendido '(a b) '(10 4) (vacio)) 'w)                    ; error: la variable no existe
   (valor-verdadero? 0)                                                 ; da #f
   (valor-verdadero? #t)                                                ; da #t
   (aplicar-primitiva-binaria (primitiva-suma) 4 5)                     ; da 9
   (aplicar-primitiva-binaria (primitiva-division) 10 4)                ; da 2.5
   (aplicar-primitiva-binaria (primitiva-concatenar) "hola " "mundo")   ; da "hola mundo"
   (aplicar-primitiva-binaria (primitiva-igual) 2 2.0)                  ; da #t
   (aplicar-primitiva-binaria (primitiva-mayor) 5 9)                    ; da #f
   (aplicar-primitiva-unaria (primitiva-add1) 4)                        ; da 5
   (aplicar-primitiva-unaria (primitiva-longitud) "hola")               ; da 4
   (aplicar-primitiva-unaria (primitiva-negacion) #t)                   ; da #f
   (aplicar-primitiva-unaria (primitiva-print) #t)                      ; escribe True y devuelve #t
   (procval? (closure '(x) (exp-variable 'x) (vacio)))                  ; da #t
   (procval? 5)                                                         ; da #f
   ```

5. Para probar `evaluar-expresion`, en esa misma ventana:

   ```racket
   ; (2 + 3) da 5
   (evaluar-expresion (exp-primitiva-binaria (exp-numero 2) (primitiva-suma) (exp-numero 3)) (vacio))

   ; la variable a, con a = 10, da 10
   (evaluar-expresion (exp-variable 'a) (extendido '(a) '(10) (vacio)))

   ; la cadena "hola" llega sin comillas
   (evaluar-expresion (exp-cadena "\"hola\"") (vacio))

   ; if (False) { 1 } else { 2 } da 2
   (evaluar-expresion (exp-condicional (exp-falso) (exp-numero 1) (exp-numero 2)) (vacio))

   ; evaluar lambda (int x) { return (x * 2); } (21) finEval da 42
   (evaluar-expresion
    (exp-aplicacion
     (exp-procedimiento (list (tipo-entero)) '(x)
                        (exp-primitiva-binaria (exp-variable 'x) (primitiva-multiplicacion) (exp-numero 2)))
     (list (exp-numero 21)))
    (vacio))
   ```

## Cómo se escribe un programa en LogicFusion

Todo programa tiene dos bloques: `GLOBALS`, con las declaraciones, y `PROGRAM`,
con el cuerpo. La gramática ya acepta este programa; ejecutarlo será posible
cuando esté el intérprete.

```
% Un programa de ejemplo
GLOBALS {
  int a = 10;
  int b = 4;
  const string saludo = "El mayor es: ";
  proc mayor = lambda (int x, int y) { return if ((x > y)) { x } else { y }; }
}
PROGRAM {
  (saludo concat print(evaluar mayor (a, b) finEval))
}
```

## Estado actual

### Definido en la gramática

Lo que ya se puede **escribir** en LogicFusion:

| | |
|---|---|
| Especificación léxica | identificadores, enteros, flotantes, cadenas y comentarios con `%` |
| Especificación gramatical | los bloques `GLOBALS` y `PROGRAM` |
| Declaraciones | variables, constantes con `const` y procedimientos con `proc` |
| Tipos primitivos | `int`, `float`, `string`, `bool`, `void` |
| Primitivas binarias | `+` `~` `*` `/` `concat` `==` `!=` `>` `<` `>=` `<=` |
| Primitivas unarias | `add1` `sub1` `longitud` `neg` `print` |
| Control | condicional `if ... else` |
| Procedimientos | creación con `lambda` e invocación con `evaluar ... finEval`, sin recursión |
| Scanner y parser | `scan&parse` y `just-scan`, con un ejemplo de cada una de las 35 producciones |

### Semántica implementada

Lo que ya **funciona** del intérprete:

| | |
|---|---|
| Ambientes | tipo de dato `ambiente` con `vacio` y `extendido`, y `apply-env` para buscar el valor de una variable |
| Valor de verdad | `valor-verdadero?`: `False` y `0` son falsos, todo lo demás es verdadero |
| Primitivas binarias | `aplicar-primitiva-binaria` con las once primitivas: `+ ~ * /`, `concat` y `== != > < >= <=` |
| Primitivas unarias | `aplicar-primitiva-unaria` con las cinco primitivas: `add1`, `sub1`, `longitud`, `neg` y `print` |
| Closures | tipo de dato `procval` con la variante `closure`: parámetros, cuerpo y ambiente donde se creó el procedimiento |
| Evaluación de expresiones | `evaluar-expresion` con las diez variantes: números, cadenas, booleanos, variables, primitivas, condicional, `lambda` e invocación |
| Condicional | `if ... else` evalúa solo la rama que corresponde según `valor-verdadero?` |
| Procedimientos | `aplicar-procedimiento`: revisa la cantidad de argumentos y evalúa el cuerpo con alcance estático |

### Lo que falta en la especificación léxica

Casi nada. Las palabras reservadas que vienen después —`sat`, `FNC`, `and`,
`or`, `solve`, `while`, `for`, `switch`, `BLOCK`, `LOCALS`, `list`, `vector`,
`dict`— y el símbolo `->` **no se escriben en la léxica**: SLLGEN las convierte
en tokens con solo verlas entre comillas dentro de la gramática.

Queda una sola decisión pendiente, la del guion:

| Si se deja `~` para restar | Si se cambia a `-` como pide el enunciado |
|---|---|
| `-5` sigue siendo un número negativo | hay que borrar las dos reglas de número negativo |
| los literales SAT `(1 or -2 or 3)` funcionan solos | los literales SAT negativos hay que armarlos desde la gramática |

Dejar el `~` abarata la implementación del SAT.

### Lo que falta en la especificación gramatical

| Bloque | Qué hay que agregar |
|---|---|
| Estructura del programa | `PROGRAM { proc main () { return <exp>; } }` — hoy `PROGRAM` recibe una expresión suelta |
| Tipos | `sat`, `list<T>`, `vector<T>`, `dict<T,U>` |
| Literales compuestos | lista `(1, 2, 3)`, vector `[1, 2, 3]`, diccionario `{"Juan": 25}` |
| Asignación | `a -> 9;` y `area -> (base * height);` |
| Secuenciación | `BLOCK { <exp>; <exp>; }` y `LOCALS { <decls> } { <exps> }` |
| Iteración y control | `while`, `for` y `switch` |
| Instancias SAT | `FNC <entero> ( <cláusula> (and <cláusula>)* )` y `solve(<exp>)` |
| Primitivas nuevas | de listas (`empty?`, `empty`, `make-list`, `list?`, `head`, `tail`, `append`, `ref-list`, `length`), de vectores, de diccionarios, y `print` con varios argumentos |

La secuenciación es el cambio más grande, porque hoy el cuerpo de un `lambda`
es **una sola** expresión.

### La recursión no le falta a la gramática

La gramática actual ya acepta un procedimiento recursivo:

```
proc fact = lambda (int n) {
  return if ((n == 0)) { 1 } else { (n * evaluar fact ((n ~ 1)) finEval) };
}
```

`fact` dentro del cuerpo es apenas un identificador, y la gramática no revisa
si ese nombre existe. Lo que falta es **semántico**: al evaluar la declaración
hay que meter `fact` en el ambiente *antes* de evaluar su cuerpo, con el
constructor `extendido-recursivo`.

### Dos choques de LL(1) previstos

- La lista `(1, 2, 3)` arranca con el mismo token que la primitiva binaria
  `(a + b)`. Habrá que darle a la lista un arranque propio, como `lista(1,2,3)`.
- En el `for`, la inicialización `i->1` y la condición `i <= num` arrancan las
  dos con un identificador; se separan por posición, no por token.

### Además, pendiente

- **Ejecutar programas completos**: convertir las declaraciones de `GLOBALS`
  en variables, validar sus tipos, `evaluar-programa` y el ciclo
  `interpretador`
- Valores denotados como `Ref(valores expresados)`
- Validación de tipos al modificar una variable, y error al modificar una `const`

## Ajustes de sintaxis frente al enunciado

El enunciado permite «modificar o adaptar levemente la sintaxis para cumplir con
los requerimientos». Estos son los ajustes hechos y la razón de cada uno:

| Enunciado | LogicFusion | Razón |
|---|---|---|
| `a - b` | `(a ~ b)` | el `-` ya lo usa la léxica para los números negativos, como `-5` |
| `square(a)` | `evaluar square (a) finEval` | con `nombre(...)` el parser no puede distinguir, mirando un solo token, entre una variable y una invocación |

Los dos salen de la misma causa: SLLGEN es **LL(1)**, así que debe decidir en
cuál producción está parado viendo únicamente el primer token.