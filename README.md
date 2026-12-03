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
escribir `(interpretador)` en la ventana de abajo y pegar el programa. Lo que
escribe `print` sale antes del resultado. Los ejemplos 4, 5, 6 y 13 dan error
a propósito; después de un error se vuelve a escribir `(interpretador)`.

### 1. Definiciones: `GLOBALS` y `PROGRAM` (pág. 2)

```
GLOBALS {
    int a = 10;
    float pi = 3.1415;
    string nombre = "Robinson";
    bool docente? = True;
    void sinTipo = 5;
    list<int> nums1 = (1, 2, 3);
    list<float> nums2 = (1.5, 2.3, 3.8);
    vector<int> nums3 = [1, 2, 3];
    vector<float> nums4 = [1.5, 2.3, 3.8];
    const int valor = 10;
    const float valor2 = 20;
    dict<string, int> edades = {"Juan": 25, "Ana": 30};
    dict<string, void> datos = {"Nombre": "Juan", "Edad": 40, "Casado": True};

    proc square = lambda (int x) {
        return x * x;
    }
} % End of Globals
PROGRAM {
    proc main () {
        return square(a);
    }
}
```

Resultado: `100` (`square(10)`).

### 2. Tipos de datos primitivos y compuestos (pág. 2)

```
GLOBALS {
    string name = "LogicFusion";
    bool isActive = True;
    void sinTipo = 5;
    const float pi = 3.1415;
    sat problema = FNC 3 ((1 or -2) and (2));
    list<int> nums = (1, 2, 3);
    vector<float> values = [1.0, 2.5, 3.8];
    dict<string, int> edades = {"Juan": 25, "Ana": 30};
}
PROGRAM {
    proc main () {
        return BLOCK {
            print(name, " ", isActive, " ", sinTipo, " ", pi);
            print(nums, " ", values, " ", edades);
            solve(problema);
        };
    }
}
```

Resultado: escribe

```
LogicFusion True 5 3.1415
(1 2 3) [1.0, 2.5, 3.8] {"Juan": 25, "Ana": 30}
```

y da `(satisfactible (True True True))`.

### 3. Variables mutables y `void` (pág. 4)

```
GLOBALS {
    int a = 5;
    bool b = False;
    void sinTipo = 5;
}
PROGRAM {
    proc main () {
        return BLOCK {
            a ->9;
            b->True;
            sinTipo -> "ahora es una cadena";
            print(a, " ", b, " ", sinTipo);
            a;
        };
    }
}
```

Resultado: escribe `9 True ahora es una cadena` y da `9`. `a ->9;` y `b->True;` son asignaciones válidas y una variable `void` cambia de tipo.

### 4. Asignar un tipo de dato incorrecto (pág. 4)

```
GLOBALS {
    int a = 5;
}
PROGRAM {
    proc main () {
        return BLOCK {
            a ->True ;
            a;
        };
    }
}
```

Resultado: error `validar-tipo: La variable a es int y no puede guardar True`.

### 5. Modificar una constante (pág. 4)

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

Resultado: error `evaluar-expresion: La variable pi es const y no se puede modificar`.

### 6. El tipo no coincide al crear la variable (pág. 2)

```
GLOBALS {
    int a = "hola";
}
PROGRAM {
    proc main () {
        return a;
    }
}
```

Resultado: error `validar-tipo: La variable a es int y no puede guardar "hola"`.

### 7. Primitivas y operaciones básicas (pág. 3)

```
GLOBALS {
    float base = 10.5;
    float height = 6.4;
    float area = 0;
}
PROGRAM {
    proc main () {
        return BLOCK {
            print(7 + 3 * 2 - 10 / 5, " ", 2.5 * 2);
            print(1 == 1.0, " ", 2 != 3, " ", 5 > 3, " ", 2 < 1, " ", 3 >= 3, " ", True > False);
            print(longitud("hola"), " ", concatenar("Logic", "Fusion"));
            area -> base * height / 2;
            area;
        };
    }
}
```

Resultado: escribe

```
11 5.0
True True True False True True
4 LogicFusion
```

y da `33.6` (`area -> base * height / 2`).

### 8. Secuencia `BLOCK` (pág. 3)

```
GLOBALS {
    int a = 10;
    proc square = lambda (int x) {
        return BLOCK {
            print("Funcion square");
            x * x;
        }
    }
} % End of Globals
PROGRAM {
    proc main () {
        return BLOCK {
            print("Bienvenidos a LogicFusion");
            square(a);
        }
    }
}
```

Resultado: escribe

```
Bienvenidos a LogicFusion
Funcion square
```

y da `100`.

### 9. Secuencia `LOCALS` (pág. 4)

```
GLOBALS {
    float base = 10.5;

    proc triangle = lambda (float base, float height) {
        return LOCALS {
            float area = 0;
            float b = base;
            float h = height;
        } {
            print("Esta es la primera instruccion del cuerpo");
            print("Esta es la segunda instruccion y la siguiente es la tercera");
            area -> base * height / 2;
            area;
        } % end of locals returns the area
    } % end of triangle
} % End of Globals
PROGRAM {
    proc main () {
        return triangle(base, 6.4);
    }
}
```

Resultado: escribe

```
Esta es la primera instruccion del cuerpo
Esta es la segunda instruccion y la siguiente es la tercera
```

y da `33.6`.

### 10. Iteración: `while` y `for` (pág. 4)

```
GLOBALS {
    int max_num = 5;
    proc factorial = lambda (int num) {
        return LOCALS {
            int result = 1;
            int i = 1;
        } {
            for (i -> 1; i <= num; i -> i + 1) {
                result -> result * i;
            }
            result; % Retorna el factorial
        } % End of locals
    } % End factorial
} % End globals
PROGRAM {
    proc main () {
        return LOCALS {
            int count = 1;
            int fact = 0;
        } {
            while (count <= max_num) {
                print("Cuenta: ", count);
                count -> count + 1;
            }

            fact -> factorial(5);
            print("El factorial de 5 es: ", fact);
        } % End of locals
    } % end of main
} % end of Program
```

Resultado: escribe

```
Cuenta: 1
Cuenta: 2
Cuenta: 3
Cuenta: 4
Cuenta: 5
El factorial de 5 es: 120
```

y da `120`.

### 11. Instancias SAT, ejemplo 1: satisfactible (pág. 5)

```
GLOBALS {
    sat x = FNC 4 (
        (1 or -2 or 3 or 4) and
        (-2 or 3) and
        (-1 or -2 or -3) and
        (3 or 4) and
        (2)
    );
} % End globals
PROGRAM {
    proc main () {
        return solve(x);
    } % End of main
} % End of Program
```

Resultado: `(satisfactible (False True True True))`.

### 12. Instancias SAT, ejemplo 2: insatisfactible (pág. 6)

```
GLOBALS {
    sat x = FNC 2 (
        (1 or 2) and
        (-1) and
        (-2)
    );
} % End globals
PROGRAM {
    proc main () {
        return solve(x);
    } % End of main
} % End of Program
```

Resultado: `(insatisfactible ())`.

### 13. `solve` con un valor que no es una instancia SAT (pág. 6)

```
GLOBALS {
}
PROGRAM {
    proc main () {
        return solve(5);
    }
}
```

Resultado: error `solve: solve debe recibir una instancia SAT y recibio 5`.

### 14. Adendo de listas (pág. 7)

```
GLOBALS {
    list<int> nums = (10, 20, 30);
    list<int> a = (1, 2);
    list<int> b = (3, 4);
    list<int> vacia = empty;
}
PROGRAM {
    proc main () {
        return LOCALS {
            list<int> lista = make-list(1, empty);
        } {
            print(empty?(empty), " ", empty?([1, 2, 3]));   % True False
            print(list?(empty), " ", list?(42));            % True False
            print(head(nums));                              % 10
            print(tail(nums));                              % (20 30)
            print(append(a, b));                            % (1 2 3 4)
            print(ref-list(nums, 1));                       % 20
            print(length(nums));                            % 3
            lista = make-list(2, lista);
            lista;                                          % (2 1)
        };
    }
}
```

Resultado: escribe

```
True False
True False
10
(20 30)
(1 2 3 4)
20
3
```

y da `(2 1)`.

### 15. Adendo de diccionarios (pág. 8)

```
GLOBALS {
    dict<string, int> d = create-dict();
}
PROGRAM {
    proc main () {
        return BLOCK {
            print(dict?(d), " ", dict?(42));    % True False
            set-dict(d, "edad", 34);
            print(ref-dict(d, "edad"));         % 34
            set-dict(d, "edad", 35);
            print(ref-dict(d, "edad"));         % 35
            set-dict(d, "peso", 70);
            print(keys(d));                     % ("edad" "peso")
            values(d);                          % (35 70)
        };
    }
}
```

Resultado: escribe

```
True False
34
35
("edad" "peso")
```

y da `(35 70)`.

### 16. Adendo de vectores (pág. 9)

```
GLOBALS {
    vector<int> v = [10, 20, 30];
    vector<int> w = [10, 20, 30, 40];
    vector<int> u = [10, 20, 30, 40];
    vector<int> ceros = make-vector(3);
}
PROGRAM {
    proc main () {
        return BLOCK {
            print(vector?(v), " ", vector?(42));   % True False
            print(ceros);                          % [0, 0, 0]
            print(ref-vector(v, 1));               % 20
            set-vector(v, 1, 50);
            print(ref-vector(v, 1));               % 50
            append-vector(v, 40);
            print(v);                              % [10, 50, 30, 40]
            print(delete-val-vector(w, 1));        % [10, 30, 40]
            insert-val-vector(u, 1, -5);           % [10, -5, 20, 30, 40]
        };
    }
}
```

Resultado: escribe

```
True False
[0, 0, 0]
20
50
[10, 50, 30, 40]
[10, 30, 40]
```

y da `[10, -5, 20, 30, 40]`.

### 17. `if ... else` (pág. 10)

```
GLOBALS {
    int edad = 20;
}
PROGRAM {
    proc main () {
        return if (edad >= 18) {
            "Mayor de edad"
        } else {
            "Menor de edad"
        };
    }
}
```

Resultado: `Mayor de edad`.

### 18. `if` anidado (pág. 10)

```
GLOBALS {
    int edad = 15;
}
PROGRAM {
    proc main () {
        return if (edad < 13) {
            "Niño"
        } else {
            if (edad < 18) {
                "Adolescente"
            } else {
                "Adulto"
            }
        };
    }
}
```

Resultado: `Adolescente`.

### 19. `switch` (pág. 10)

```
GLOBALS {
    string color = "rojo";
}
PROGRAM {
    proc main () {
        return switch color {
            case "rojo": {
                "Detente"
            }
            case "amarillo": {
                "Precaucion"
            }
            case "verde": {
                "Sigue"
            }
            default: {
                "Color desconocido"
            }
        };
    }
}
```

Resultado: `Detente`.

### 20. `while` (pág. 10)

```
GLOBALS {
    int contador = 0;
}
PROGRAM {
    proc main () {
        return BLOCK {
            while (contador < 5) {
                print("Iteracion: ", contador);
                contador -> contador + 1;
            }
            contador;
        };
    }
}
```

Resultado: escribe

```
Iteracion: 0
Iteracion: 1
Iteracion: 2
Iteracion: 3
Iteracion: 4
```

y da `5`.

### 21. `for` (pág. 11)

```
GLOBALS {
}
PROGRAM {
    proc main () {
        return LOCALS {
            int resultado = 1;
            int i = 1;
        } {
            for (i -> 1; i <= 5; i -> i + 1) {
                resultado -> resultado * i;
            }
            resultado;
        };
    }
}
```

Resultado: `120`.

### 22. Procedimientos y funciones recursivas (pág. 11)

```
GLOBALS {
    proc cuadrado = lambda (int x) {
        return x * x;
    }

    proc factorial = lambda (int n) {
        if (n <= 1) {
            return 1;
        } else {
            return (n * factorial(n - 1));
        }
    }

    int resultado = cuadrado(4);
    int resultado2 = factorial(5);
}
PROGRAM {
    proc main () {
        return BLOCK {
            print(resultado);
            resultado2;
        };
    }
}
```

Resultado: escribe `16` (`cuadrado(4)`) y da `120` (`factorial(5)`).
