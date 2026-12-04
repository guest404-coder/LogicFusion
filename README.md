# LogicFusion

Proyecto del curso **Fundamentos de Lenguajes de Programación (FLP)**
Universidad del Valle - Docente: Robinson Andrey Duque Agudelo

LogicFusion es un lenguaje que combina los paradigmas funcional e imperativo y
resuelve instancias SAT. El intérprete está en `LogicFusion.rkt`, escrito en
Racket con `#lang eopl` y SLLGEN.

## Integrantes

- Sergio Andre Sánchez Ortiz - 2178692-3743 - github: [sergioso22](https://github.com/sergioso22)
- Wilson Camilo Garces Zuñiga - 2310105-3743 - github: [CamilinGarces](https://github.com/CamilinGarces)
- Nicolas Felipe Mosorongo Duarte - 2610121-3743 - github: [Ninfemo](https://github.com/Ninfemo)
- Igino Valencia Mateus - 2110308-3743 - github: [guest404-coder](https://github.com/guest404-coder)

## Funcionalidades que programó cada integrante

### Igino Valencia Mateus

- Especificación léxica y gramatical base: declaraciones de variables y
  constantes, tipos `int`, `float`, `string`, `bool` y `void`, expresiones y
  operaciones con el operador en la mitad y con precedencia (`a + b * c`).
- Primitivas binarias: aritméticas `+ - * /` y relacionales
  `== != > < >= <=`, también con `bool` (`True > False`).
- Validación de tipos al crear variables (`validar-tipo`), evaluación de
  programas completos (`evaluar-programa`) y la función principal `main`.
- Procedimientos recursivos y recursión mutua, como el `letrec` de clase,
  con las declaraciones de `GLOBALS` y `LOCALS` en cualquier orden.
- Secuencias `LOCALS` y `BLOCK`, y `print` con varios argumentos.
- Validaciones de las instancias SAT y la primitiva `solve` (búsqueda
  exhaustiva de las 2ⁿ asignaciones).
- Tipos compuestos `list<T>`, `vector<T>` y `dict<T,U>` y su validación.
- Vectores: `[1, 2, 3]`, `vector?`, `make-vector`, `ref-vector`,
  `set-vector`, `append-vector`, `delete-val-vector` e `insert-val-vector`.
- Invocación `nombre(argumentos)` (también `sumador(10)(5)`) y validación del
  tipo de cada argumento.
- `return` con `;` opcional y cuerpo con un `if` y un `return` en cada rama.
- Ramas del `if` y del `switch` con varias expresiones.
- Condiciones que deben ser numéricas o booleanas.
- `proc` como tipo de dato.
- `keys` y `values` como procedimientos del ambiente inicial.
- Asignación con `=` además de `->`.
- Tipo de los elementos en `make-list` y `append`.
- Resultado de `main` como en el proyecto (`True`, `[10, 30, 40]`,
  `{"Juan": 25}`, `FNC 2 ((1 or -2) and (2))`) y el `interpretador` que lee
  programas de varias líneas.
- Mensajes de error propios (`"a" + 1`, `7 / 0`), que muestran los valores
  como en LogicFusion y no como estructuras de Racket.

### Sergio Andre Sánchez Ortiz

- Scanner y parser: `scan&parse`, `just-scan` y los ejemplos de `scan&parse`
  de cada producción de la gramática.
- Procedimientos: el tipo de dato `procval` con la `closure` (parámetros,
  cuerpo y ambiente, para el alcance estático) y `aplicar-procedimiento`, que
  revisa la cantidad de argumentos.
- Evaluación de expresiones: números, cadenas, booleanos, variables, el
  condicional `if ... else`, `lambda` e invocación.
- Valores denotados por referencia, `Ref(valores expresados)`: el tipo
  `referencia` con `deref` y `setref!`, `apply-env-ref`,
  `extender-ambiente-recursivo` y el paso de parámetros por valor.
- Ciclos `while` (`evaluar-while`) y `for` (`evaluar-for`), que devuelven `1`
  al terminar.

### Wilson Camilo Garces Zuñiga

- Ambientes: el tipo de dato `ambiente` (`vacio` y `extendido`), `apply-env`
  y `valor-verdadero?` (`0` y `False` son falsos).
- El primer `interpretador`, con el prompt `LogicFusion -->`.
- Tipo declarado y `const` guardados en el ambiente (`apply-env-tipo` y
  `apply-env-constante?`).
- Asignación `a -> 9` con `setref!`, que devuelve `1`.
- Validación del tipo al modificar una variable y error al modificar una
  `const`.
- Gramática de las instancias SAT (`FNC n ((1 or -2) and (2))`), la
  estructura propia `instancia-sat` y el tipo `sat`.
- Diccionarios: `{"Juan": 25}`, `create-dict`, `make-dict`, `dict?`,
  `ref-dict`, `set-dict`, `append-dict`, `keys-dict` y `values-dict`, con
  claves únicas y tipos `T` y `U` revisados.

### Nicolas Felipe Mosorongo Duarte

- Primitivas unarias: `add1`, `sub1`, `longitud` y `neg`.
- Primeras pruebas de la semántica y casos de error con `evaluar-programa`.
- Estructura de control `switch` con `case` y `default` (`evaluar-switch`,
  que compara con `==`).
- Listas: `(1, 2, 3)`, `empty`, `empty?`, `make-list`, `list?`, `head`,
  `tail`, `append`, `ref-list` y `length`, inmutables.

## Ejemplos

Para correr un ejemplo: abrir `LogicFusion.rkt` en DrRacket, presionar **Run**,
escribir `(interpretador)` en la ventana de abajo y pegar el programa. Los
ejercicios que tienen varios programas se pegan de a uno. Lo que escribe
`print` sale antes del resultado. El programa 2 del ejercicio 4 y los programas
1 a 4 del ejercicio 11 dan error a propósito; después de un error se vuelve a
escribir `(interpretador)`.

### Ejercicio 2: los diez valores denotados

```
GLOBALS {

    int edad = 20;

    float estatura = 1.75;

    list<int> listaVacia = empty;

    string nombre = "LogicFusion";

    bool esEstudiante = True;

    proc cuadrado = lambda (int numero) {
        return numero * numero;
    }

    list<int> notas = (3, 4, 5);

    dict<string, int> edades = {"Ana": 30, "Juan": 25};

    vector<float> precios = [1.5, 2.5, 3.5];

    sat formula = FNC 2 ((1 or -2) and (2));

}

PROGRAM {

    proc main () {

        return (
            edad,
            estatura,
            listaVacia,
            nombre,
            esEstudiante,
            cuadrado,
            notas,
            edades,
            precios,
            formula
        );

    }

}
```

Resultado:

```
(20 1.75 () "LogicFusion" True <proc> (3 4 5) {"Ana": 30, "Juan": 25} [1.5, 2.5, 3.5] FNC 2 ((1 or -2) and (2)))
```

### Ejercicio 3: variable mutable

```
GLOBALS {

    int numero = 4;

}

PROGRAM {

    proc main () {

        return BLOCK {
            print("Valor inicial: ", numero);
            numero -> 10;
            print("Valor modificado: ", numero);
            numero;
        };

    }

}
```

Resultado:

```
Valor inicial: 4
Valor modificado: 10
10
```

### Ejercicio 4: constantes

#### Programa 1: crear una constante y retornar su valor

```
GLOBALS {

    const float pi = 3.1415;

}

PROGRAM {

    proc main () {

        return pi;

    }

}
```

Resultado:

```
3.1415
```

#### Programa 2: error al tratar de modificar la constante

```
GLOBALS {

    const float pi = 3.1415;

}

PROGRAM {

    proc main () {

        return BLOCK {
            pi -> 3.0;
            pi;
        };

    }

}
```

Resultado:

```
evaluar-expresion: La variable pi es const y no se puede modificar
```

### Ejercicio 5: primitivas aritméticas

```
GLOBALS {

    int numeroA = 20;

    int numeroB = 5;

    float decimalA = 7.5;

    float decimalB = 2.5;

}

PROGRAM {

    proc main () {

        return BLOCK {
            print("Suma de enteros: ", numeroA + numeroB);
            print("Resta de enteros: ", numeroA - numeroB);
            print("Multiplicacion de enteros: ", numeroA * numeroB);
            print("Division de enteros: ", numeroA / numeroB);
            print("Suma de flotantes: ", decimalA + decimalB);
            print("Resta de flotantes: ", decimalA - decimalB);
            print("Multiplicacion de flotantes: ", decimalA * decimalB);
            print("Division de flotantes: ", decimalA / decimalB);
            (
                numeroA + numeroB,
                numeroA - numeroB,
                numeroA * numeroB,
                numeroA / numeroB,
                decimalA + decimalB,
                decimalA - decimalB,
                decimalA * decimalB,
                decimalA / decimalB
            );
        };

    }

}
```

Resultado:

```
Suma de enteros: 25
Resta de enteros: 15
Multiplicacion de enteros: 100
Division de enteros: 4
Suma de flotantes: 10.0
Resta de flotantes: 5.0
Multiplicacion de flotantes: 18.75
Division de flotantes: 3.0
(25 15 100 4 10.0 5.0 18.75 3.0)
```

### Ejercicio 6: primitivas booleanas

```
GLOBALS {

    int edad = 20;

    int limite = 18;

    float nota = 4.5;

    float notaMinima = 3.0;

    bool esEstudiante = True;

}

PROGRAM {

    proc main () {

        return BLOCK {
            print("Menor (<): ", edad < limite, " ", nota < notaMinima);
            print("Mayor (>): ", edad > limite, " ", nota > notaMinima);
            print("Menor o igual (<=): ", edad <= limite, " ", nota <= notaMinima);
            print("Mayor o igual (>=): ", edad >= limite, " ", nota >= notaMinima);
            print("Igual (==): ", edad == 20, " ", nota == 4.5);
            print("Diferente (!=): ", edad != limite, " ", nota != 4.5);
            print("Negacion (neg): ", neg(esEstudiante));
            (
                edad < limite,
                nota > notaMinima,
                edad <= limite,
                nota >= notaMinima,
                edad == 20,
                nota != 4.5,
                neg(esEstudiante)
            );
        };

    }

}
```

Resultado:

```
Menor (<): False False
Mayor (>): True True
Menor o igual (<=): False False
Mayor o igual (>=): True True
Igual (==): True True
Diferente (!=): True False
Negacion (neg): False
(False True False True True False False)
```

### Ejercicio 7: primitivas de cadenas

```
GLOBALS {

    string saludo = "Hola ";

    string nombre = "LogicFusion";

    string mensaje = "";

}

PROGRAM {

    proc main () {

        return BLOCK {
            print("Longitud de nombre: ", longitud(nombre));
            mensaje -> concatenar(saludo, nombre);
            print("Mensaje concatenado: ", mensaje);
            print("Longitud del mensaje: ", longitud(mensaje));
            (longitud(nombre), mensaje, longitud(mensaje));
        };

    }

}
```

Resultado:

```
Longitud de nombre: 11
Mensaje concatenado: Hola LogicFusion
Longitud del mensaje: 16
(11 "Hola LogicFusion" 16)
```

### Ejercicio 8: `registroFactorial`

```
GLOBALS {

    proc factorial = lambda (int numero) {
        if (numero <= 1) {
            return 1;
        } else {
            return numero * factorial(numero - 1);
        }
    }

    proc registroFactorial = lambda (list<int> valores) {
        return LOCALS {
            list<int> pendientes = valores;
            vector<int> factoriales = [];
            dict<string, void> registro = create-dict();
        } {
            while (length(pendientes) > 0) {
                append-vector(factoriales, factorial(head(pendientes)));
                pendientes -> tail(pendientes);
            }
            set-dict(registro, "valores", valores);
            set-dict(registro, "factoriales", factoriales);
            registro;
        }
    }

}

PROGRAM {

    proc main () {

        return registroFactorial((1, 2, 3, 4, 7, 9));

    }

}
```

Resultado:

```
{"valores": (1 2 3 4 7 9), "factoriales": [1, 2, 6, 24, 5040, 362880]}
```

### Ejercicio 9: `map`

```
GLOBALS {

    proc map = lambda (list<void> lista, proc funcion) {
        if (empty?(lista)) {
            return empty;
        } else {
            return make-list(funcion(head(lista)), map(tail(lista), funcion));
        }
    }

    proc doble = lambda (int numero) {
        return numero * 2;
    }

    proc cuadrado = lambda (int numero) {
        return numero * numero;
    }

    list<int> numeros = (1, 2, 3, 4, 5);

}

PROGRAM {

    proc main () {

        return BLOCK {
            print("map con doble: ", map(numeros, doble));
            print("map con cuadrado: ", map(numeros, cuadrado));
            print("map con lista vacia: ", map(empty, doble));
            map(numeros, cuadrado);
        };

    }

}
```

Resultado:

```
map con doble: (2 4 6 8 10)
map con cuadrado: (1 4 9 16 25)
map con lista vacia: ()
(1 4 9 16 25)
```

### Ejercicio 10: ciclos `for` y `while`

#### Programa 1: `for`

```
GLOBALS {

    list<int> numeros = (1, 2, 3, 4, 5);

}

PROGRAM {

    proc main () {

        return LOCALS {
            list<float> reciprocos = empty;
            int i = 0;
        } {
            for (i -> 0; i < length(numeros); i -> i + 1) {
                reciprocos -> append(reciprocos, make-list(1.0 / ref-list(numeros, i), empty));
                print("Original: ", ref-list(numeros, i), "  Reciproco: ", ref-list(reciprocos, i));
            }
            reciprocos;
        };

    }

}
```

Resultado:

```
Original: 1  Reciproco: 1.0
Original: 2  Reciproco: 0.5
Original: 3  Reciproco: 0.3333333333333333
Original: 4  Reciproco: 0.25
Original: 5  Reciproco: 0.2
(1.0 0.5 0.3333333333333333 0.25 0.2)
```

#### Programa 2: `while`

```
GLOBALS {

    proc esPar? = lambda (int numero) {
        if (numero == 0) {
            return True;
        } else {
            if (numero == 1) {
                return False;
            } else {
                return esPar?(numero - 2);
            }
        }
    }

}

PROGRAM {

    proc main () {

        return LOCALS {
            list<bool> resultados = empty;
            int contador = 1;
        } {
            while (contador <= 5) {
                print("esPar?(", contador, "): ", esPar?(contador));
                resultados -> append(resultados, make-list(esPar?(contador), empty));
                contador -> contador + 1;
            }
            resultados;
        };

    }

}
```

Resultado:

```
esPar?(1): False
esPar?(2): True
esPar?(3): False
esPar?(4): True
esPar?(5): False
(False True False True False)
```

### Ejercicio 11: tipos

#### Programa 1: error `int` != `bool`

```
GLOBALS {

    int edad = True;

}

PROGRAM {

    proc main () {

        return edad;

    }

}
```

Resultado:

```
validar-tipo: La variable edad es int y no puede guardar True
```

#### Programa 2: error `string` != `float`

```
GLOBALS {

    string nombre = 3.5;

}

PROGRAM {

    proc main () {

        return nombre;

    }

}
```

Resultado:

```
validar-tipo: La variable nombre es string y no puede guardar 3.5
```

#### Programa 3: error `list` != `vector`

```
GLOBALS {

    list<int> numeros = [1, 2, 3];

}

PROGRAM {

    proc main () {

        return numeros;

    }

}
```

Resultado:

```
validar-tipo: La variable numeros es list<int> y no puede guardar [1, 2, 3]
```

#### Programa 4: error en el tipo interno de un vector

```
GLOBALS {

    vector<int> edades = [18, 20, 25];

}

PROGRAM {

    proc main () {

        return BLOCK {
            append-vector(edades, 30);
            append-vector(edades, "treinta");
            edades;
        };

    }

}
```

Resultado:

```
append-vector: El vector es vector<int> y no puede guardar "treinta"
```

#### Programa 5: `void` no genera errores de tipo

```
GLOBALS {

    void dato = 5;

}

PROGRAM {

    proc main () {

        return BLOCK {
            print("Entero: ", dato);
            dato -> 2.5;
            print("Flotante: ", dato);
            dato -> "LogicFusion";
            print("Cadena: ", dato);
            dato -> True;
            print("Booleano: ", dato);
            dato -> (1, 2, 3);
            print("Lista: ", dato);
            dato -> [4, 5, 6];
            print("Vector: ", dato);
            dato;
        };

    }

}
```

Resultado:

```
Entero: 5
Flotante: 2.5
Cadena: LogicFusion
Booleano: True
Lista: (1 2 3)
Vector: [4, 5, 6]
[4, 5, 6]
```

### Ejercicio 12: objetos `vehiculo` y `moto`

```
GLOBALS {

    proc crearVehiculo = lambda (string marcaInicial, string modeloInicial) {

        return LOCALS {

            string marca = marcaInicial;

            string modelo = modeloInicial;

            proc getMarca = lambda () {

                return marca;

            }

            proc setMarca = lambda (string nuevaMarca) {

                return BLOCK {

                    marca -> nuevaMarca;

                    marca;

                };

            }

            proc getModelo = lambda () {

                return modelo;

            }

            proc setModelo = lambda (string nuevoModelo) {

                return BLOCK {

                    modelo -> nuevoModelo;

                    modelo;

                };

            }

            proc despacho = lambda (string mensaje) {

                return switch mensaje {

                    case "getMarca": { getMarca }

                    case "setMarca": { setMarca }

                    case "getModelo": { getModelo }

                    case "setModelo": { setModelo }

                    default: { "Mensaje desconocido" }

                };

            }

        } {

            despacho;

        };

    }

    proc crearMoto = lambda (string marcaInicial, string modeloInicial, int cilindradaInicial) {

        return LOCALS {

            proc vehiculo = crearVehiculo(marcaInicial, modeloInicial);

            int cilindrada = cilindradaInicial;

            proc getCilindrada = lambda () {

                return cilindrada;

            }

            proc setCilindrada = lambda (int nuevaCilindrada) {

                return BLOCK {

                    cilindrada -> nuevaCilindrada;

                    cilindrada;

                };

            }

            proc despacho = lambda (string mensaje) {

                return switch mensaje {

                    case "getCilindrada": { getCilindrada }

                    case "setCilindrada": { setCilindrada }

                    default: { vehiculo(mensaje) }

                };

            }

        } {

            despacho;

        };

    }

    proc moto1 = crearMoto("Yamaha", "MT-03", 321);

    proc moto2 = crearMoto("Honda", "CB190R", 184);

    proc moto3 = crearMoto("Suzuki", "GN125", 125);

}

PROGRAM {

    proc main () {

        return BLOCK {

            print("Moto 1: ", moto1("getMarca")(), " ", moto1("getModelo")(), " ", moto1("getCilindrada")());

            print("Moto 2: ", moto2("getMarca")(), " ", moto2("getModelo")(), " ", moto2("getCilindrada")());

            print("Moto 3: ", moto3("getMarca")(), " ", moto3("getModelo")(), " ", moto3("getCilindrada")());

            moto1("setMarca")("Kawasaki");

            moto1("setModelo")("Ninja 400");

            moto1("setCilindrada")(399);

            print("Moto 1 modificada: ", moto1("getMarca")(), " ", moto1("getModelo")(), " ", moto1("getCilindrada")());

            print("Moto 2 sin cambios: ", moto2("getMarca")(), " ", moto2("getModelo")(), " ", moto2("getCilindrada")());

            (

                (moto1("getMarca")(), moto1("getModelo")(), moto1("getCilindrada")()),

                (moto2("getMarca")(), moto2("getModelo")(), moto2("getCilindrada")()),

                (moto3("getMarca")(), moto3("getModelo")(), moto3("getCilindrada")())

            );

        };

    }

}
```

Resultado:

```
Moto 1: Yamaha MT-03 321
Moto 2: Honda CB190R 184
Moto 3: Suzuki GN125 125
Moto 1 modificada: Kawasaki Ninja 400 399
Moto 2 sin cambios: Honda CB190R 184
(("Kawasaki" "Ninja 400" 399) ("Honda" "CB190R" 184) ("Suzuki" "GN125" 125))
```

### Ejercicio 13: instancias SAT

```
GLOBALS {

    sat problemaA = FNC 1 ((1 or 1 or 1) and (-1 or -1 or -1));

    sat problemaB = FNC 2 ((1 or 2) and (-1 or -2));

}

PROGRAM {

    proc main () {

        return BLOCK {

            print("Problema a: ", problemaA, "  Solucion: ", solve(problemaA));

            print("Problema b: ", problemaB, "  Solucion: ", solve(problemaB));

            (solve(problemaA), solve(problemaB));

        };

    }

}
```

Resultado:

```
Problema a: FNC 1 ((1 or 1 or 1) and (-1 or -1 or -1))  Solucion: (insatisfactible ())
Problema b: FNC 2 ((1 or 2) and (-1 or -2))  Solucion: (satisfactible (True False))
((insatisfactible ()) (satisfactible (True False)))
```
