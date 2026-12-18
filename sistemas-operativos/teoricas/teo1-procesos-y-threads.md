# Procesos, Threads y API del Sistema Operativo

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

## Índice de temas

- [1. Procesos](#tema-1)
  - [1.1 Componentes de un Proceso en Memoria](#tema-2)
  - [1.2 ¿Qué puede hacer un proceso?](#tema-3)
- [2. Ciclo de vida de un proceso](#tema-4)
  - [2.1 fork() y exec()](#tema-5)
  - [2.2 Jerarquía de procesos](#tema-6)
  - [2.3 Ejemplo: pstree](#tema-7)
  - [2.4 Terminación](#tema-8)
- [3. Estados e implementación de los procesos](#tema-9)
  - [3.1 Los tres estados fundamentales](#tema-10)
  - [3.2 El PCB (Process Control Block)](#tema-11)
- [4. Planificación y uso de la CPU](#tema-12)
  - [4.1 Multiprogramación y Conceptos Relacionados](#tema-13)
  - [4.2 El Scheduler (Solo mención)](#tema-14)
  - [4.3 Ejecutar en la CPU: el Quantum (Solo mención)](#tema-15)
  - [4.4 Context Switch (Cambio de Contexto)](#tema-16)
- [5. Entrada/Salida (E/S) y bloqueo](#tema-17)
  - [5.1 Modos de E/S](#tema-18)
  - [5.2 E/S Bloqueante vs No Bloqueante desde el código](#tema-19)
- [6. Threads](#tema-20)
  - [6.1 Uso de los threads](#tema-21)
  - [6.2 Modelo clásico de threads](#tema-22)
  - [6.3 Threads vs Procesos](#tema-23)
- [7. Interfaz con el sistema operativo](#tema-24)
  - [7.1 System Calls (Llamadas al Sistema)](#tema-25)
  - [7.2 Señales (Signals)](#tema-26)
  - [7.3 POSIX](#tema-27)
- [Resumen](#tema-28)
- [Referencias](#tema-29)

---

<a id="tema-1"></a>

## 1. Procesos

Un **programa** es una secuencia de pasos escrita en algún lenguaje (C, Python, ensamblador, etc.) que eventualmente se compila en **código objeto** (lenguaje de máquina). Cuando ese programa se pone a ejecutar en la CPU, tenemos un **proceso**.

> **Definición clave:** Un proceso es una instancia de programa en ejecución.

Esta definición incluye los valores actuales del **program counter**, registros y variables. Conceptualmente cada proceso tiene su **CPU** virtual.

A cada proceso se le asigna un identificador numérico único llamado **PID** (Process ID).

**Programa vs. Proceso:**
- **Pasivo vs. Activo:** Un programa es una entidad pasiva almacenada en disco; un proceso es una actividad (tiene programa, *input*, *output* y estado).
- **Múltiples instancias:** Si ejecutás el mismo programa dos veces al mismo tiempo (ej. dos instancias de un editor de texto), son **dos procesos distintos** con distinto PID. Aunque el SO puede compartir el área de texto (código) en memoria como optimización, conceptualmente siguen siendo independientes.

**Abstracción del SO:**
- **CPU virtual:** Conceptualmente, cada proceso tiene su propia CPU virtual y su propio flujo de control (*program counter* lógico).
- **Realidad física:** Solo existe un *program counter* físico por núcleo. Al cambiar de proceso, el SO guarda el valor físico en el *program counter* lógico del proceso en memoria (en el PCB) y carga el del siguiente.

<a id="tema-2"></a>

### 1.1 Componentes de un Proceso en Memoria

Visto desde la memoria, un proceso está compuesto por:

| Región | Descripción |
|--------|-------------|
| **Área de texto** | El código de máquina del programa (instrucciones) |
| **Área de datos / Heap** | Memoria dinámica asignada en tiempo de ejecución (`malloc`, `new`) |
| **Stack** | Variables locales, parámetros de funciones, direcciones de retorno |

> Las variables locales se almacenan en el **stack**. El stack crece hacia abajo en la mayoría de las arquitecturas.

<a id="tema-3"></a>

### 1.2 ¿Qué puede hacer un proceso?

- **Terminar** (`exit()`)
- **Lanzar procesos hijos** (`system()`, `fork()`, `exec()`)
- **Ejecutar en la CPU** (operaciones entre registros y memoria)
- **Hacer system calls** (llamadas al kernel)
- **Realizar E/S** (entrada/salida a dispositivos)

---

<a id="tema-4"></a>

## 2. Ciclo de vida de un proceso

Los sistemas operativos necesitan mecanismos para crear y terminar procesos. Cuatro eventos principales pueden dar lugar a la creación de procesos.

1. Inicialización del sistema.

2. Ejecución de una **system call** de creación de procesos por parte de un proceso en ejecución.

3. Una solicitud del usuario para crear un nuevo proceso.

4. Iniciación de un trabajo por lotes (batch job).

Todas estas formas de crear procesos tienen en común que debe haber un proceso previo para poder crear nuevos, puede ser un proceso de usuario, un proceso del sistema invocado desde el teclado, etc. Pero para poder tener todo en marcha el primer proceso se construye manualmente (hard-crafted) cuando arranca el sistema.

<a id="tema-5"></a>

### 2.1 fork() y exec()

`fork()` es una llamada al sistema que crea un proceso **exactamente igual** al actual (copia completa del padre). Retorna:
- **0** en el proceso hijo
- **El PID del hijo** en el proceso padre
- **-1** en caso de error

Después de `fork()`, padre e hijo tienen espacios de direcciones separados. El hijo hereda descriptores que apuntan a las mismas descripciones de archivos abiertos. Para las páginas privadas, el SO puede usar **Copy-on-Write** y compartir los marcos físicos hasta que alguno escriba. Los mapeos explícitamente compartidos conservan su carácter compartido.

`exec()` reemplaza el código binario del proceso actual por otro programa, sin crear un nuevo proceso.

**Cuando lanzamos un programa desde el shell:**
1. El shell hace un `fork()`
2. El hijo hace un `exec()` con el programa deseado
3. El padre puede llamar a `wait()` para suspenderse hasta que el hijo termine

```
         fork()
           |
    ┌──────┴──────┐
  padre          hijo
    |              |
  wait()        exec()
    |              |
  resumes       exit()
```

<a id="tema-6"></a>

### 2.2 Jerarquía de procesos

Todos los procesos están organizados **jerárquicamente**, como un árbol. Cuando el SO inicia, lanza un proceso raíz llamado **`init`** o **`systemd`** (PID = 1), un proceso tiene solo un padre.

En UNIX, un proceso y todos sus hijos y descendientes forman juntos un grupo de procesos (process group), cuando el usuario envía una señal ya sea mediante el teclado con **CTRL-C** o mediante la **syscall** `kill` esta se entrega a cada proceso del grupo



<a id="tema-7"></a>

### 2.3 Ejemplo: pstree

```
-+= 00001 root /sbin/launchd
 \-+= 00708 user /Applications/.../Terminal
    \-+= 00711 root login -pf user
       \-+= 00712 user -bash
          \-+= 00789 user pstree -u user
             \--- 00790 root ps -axwwo user,pid,ppid,...
```

Cada proceso tiene un **padre** (PPID — Parent PID).

<a id="tema-8"></a>

### 2.4 Terminación

Una vez creado, el proceso comienza a ejecutarse y realiza su trabajo. Por lo general, termina por alguna de las siguientes causas.

1. Salida normal (voluntaria)
2. Salida por error (voluntaria)
3. Error fatal (involuntaria)
4. Eliminado por otro proceso (involuntaria)

La primera situación suele ser la más común de todas debido a que los programa suelen terminar de manera correcta.

La segunda razón para terminación es que el proceso descubre un error fatal por ejemplo se ejecuta:

```bash
cc foo.c
```

Para compilar el archivo `foo.c` pero este mismo no existe, el compilador anuncia el código de error y sale.

La tercera razón para la terminación es un error causado por el proceso, a menudo debido a bug en el programa.

Por último, la cuarta razón se debe a que otro proceso mediante una **syscall** como kill le envía una señal para que se mate.

Cuando un proceso llama a `exit(status)`:
- Indica al SO que puede liberar todos sus recursos
- Reporta el **código de status** (número) al proceso padre
- El padre lo recibe mediante `wait()` o `waitpid()`

Por convención:
- `exit(0)` → terminación exitosa
- `exit(distinto de 0)` → algún error ocurrió

---

<a id="tema-9"></a>

## 3. Estados e implementación de los procesos

Aunque cada proceso es una entidad independiente, con su propio program counter lógico y estado interno a menudo necesitan interactuar con otros procesos, las actividades de E/S dan origen al concepto de **estado de un proceso**. Consideremos el siguiente código para poder ilustrar mejor

```bash
cat capitulo1 capitulo2 capitulo3 | grep tree
```

El primer proceso `cat` concatena y saca por pantalla tres archivos. El segundo proceso, que ejecuta `grep`, selecciona todas las líneas que contienen la palabra "tree", dependiendo de las velocidades relativas de los procesos puede pasar que `grep` esté listo antes para ser ejecutado que `cat`, de esta manera no tendría input, por lo tanto se bloquea, y se desbloquea en el momento que hay input disponible.

<a id="tema-10"></a>

### 3.1 Los tres estados fundamentales

```
              ┌─────────────┐
              │   Running   │──────────────────> TERMINADO
              └─────────────┘
               ↑         |
    scheduler  |         | E/S o evento
    dispatch   |         ↓
              ┌─────────────┐    I/O completada    ┌──────────────┐
              │    Ready    │<─────────────────────│   Blocked    │
              └─────────────┘                      └──────────────┘
```

| Estado | Descripción |
|--------|-------------|
| **Running** | Está usando la CPU activamente |
| **Ready** | No está bloqueado, pero espera turno de CPU |
| **Blocked** | No puede correr hasta que algo externo suceda (E/S lista, señal, etc.) |

> **Nota:** La **carga del sistema** = cantidad de procesos en estado **Ready**.

Lógicamente los dos primeros estados resultan similares. En ambos casos el proceso está dispuesto a ejecutarse, solo que en el segundo temporalmente no hay **CPU** disponible para el. El tercer estado es fundamentalmente diferente, ya que el proceso no puede ejecutarse incluso si la **CPU** está idle (no está haciendo nada).

<a id="tema-11"></a>

### 3.2 El PCB (Process Control Block)

Para la implementación de procesos, el sistema operativo mantiene una tabla (un array de structs) llamada **tabla de procesos**, con una entrada por proceso, la cual se conoce comúnmente como **Process Control Block (PCB)**. Esta contiene información importante sobre el estado del proceso, la cual es la siguiente:

| Gestión de procesos | Gestión de memoria | Gestión de archivos |
|---|---|---|
| Registros | Puntero a la información del segmento de código | Directorio raíz |
| Contador de programa (PC) | Puntero a la información del segmento de datos | Directorio de trabajo |
| Palabra de estado del programa (PSW) | Puntero a la información del segmento de pila | Descriptores de archivos |
| Puntero de pila (SP) | | ID de usuario (UID) |
| Estado del proceso | | ID de grupo (GID) |
| Prioridad | | |
| Parámetros de planificación | | |
| ID del proceso (PID) | | |
| Proceso padre | | |
| Grupo de procesos | | |
| Señales | | |
| Tiempo de inicio del proceso | | |
| Tiempo de CPU utilizado | | |
| Tiempo de CPU de los procesos hijos | | |
| Tiempo de la próxima alarma | | |

---

<a id="tema-12"></a>

## 4. Planificación y uso de la CPU

<a id="tema-13"></a>

### 4.1 Multiprogramación y Conceptos Relacionados

| Término | Definición |
|---------|------------|
| **Multiprocesador** | Equipo con más de un procesador físico |
| **Multiprogramación** | Capacidad del SO de tener varios procesos en ejecución (alternando) |
| **Multiprocesamiento** | Procesamiento real en paralelo en multiprocesadores |
| **Multitarea** | Multiprogramación con conmutación tan rápida que parece simultánea |
| **Multithreaded** | Procesos con varios "mini-procesos" (threads) internos |

Cuando un proceso se bloquea esperando E/S, el sistema operativo puede ejecutar otro que esté listo. En un sistema con una sola CPU, si hay $n$ procesos en memoria y cada uno pasa una fracción $p$ del tiempo esperando E/S, la probabilidad de que todos estén bloqueados a la vez es $p^n$, suponiendo que sus esperas son independientes. En ese caso, la CPU queda ociosa. La utilización aproximada es

$$
U = 1 - p^n
$$

El número $n$ de procesos en memoria se llama **grado de multiprogramación**. Con $p = 0{,}8$, pasar de 3 a 7 procesos en memoria eleva la utilización estimada del **49 % al 79 %**. Pasar de 7 a 11 la eleva al **91 %**. Cada proceso adicional aporta una mejora menor.

El modelo es aproximado. Si varios procesos están listos al mismo tiempo, compiten por la CPU y solo uno puede ejecutarse.

#### ¿Cuándo conviene pasar de cinco procesadores a seis?

Observá durante un intervalo representativo cuántos hilos están ejecutándose, cuántos esperan CPU (**Ready**) y cuántos esperan un evento (**Blocked**). Suponemos que cada procesador ejecuta un hilo a la vez.

| En ejecución | Ready | Blocked | ¿Qué haría el sexto procesador? |
|---|---|---|---|
| 5 | 3 | 0 | Podría ejecutar uno de los tres hilos que esperan. |
| 5 | 0 | 3 | Quedaría ocioso hasta que aparezca trabajo listo. |
| 2 | 0 | 6 | Ya hay tres procesadores libres. Conviene investigar qué bloquea a los hilos. |

La mejora es probable si los cinco están ocupados de forma sostenida y queda trabajo independiente listo para ejecutar. La fórmula anterior estima la utilización de **una sola CPU**.

<a id="tema-14"></a>

### 4.2 El Scheduler (Solo mención)

El **scheduler** (planificador) elige qué proceso listo pasa a ejecutar en la CPU.

- Es parte fundamental del **kernel**
- Su función: decidir a qué proceso le corresponde ejecutar en cada momento
- Pocas cosas tienen mayor impacto en el rendimiento de un SO que su política de scheduling

<a id="tema-15"></a>

### 4.3 Ejecutar en la CPU: el Quantum (Solo mención)

Solo **un proceso a la vez** puede estar en la CPU (en sistemas con un único núcleo). La pregunta es: ¿por cuánto tiempo?

Opciones:
- **Hasta que termina:** Ideal para el proceso, pero bloquea al resto. Además, podría no terminar nunca.
- **Un "ratito" llamado quantum:** Los SO modernos usan esto.

Los SO modernos implementan **preemption** (desalojo): cuando se acaba el quantum, le toca el turno al siguiente proceso. Esto se implementa colgándose de la **interrupción del clock** del hardware.

<a id="tema-16"></a>

### 4.4 Context Switch (Cambio de Contexto)

Para cambiar de proceso en la CPU, el SO debe:

1. Guardar los registros del proceso actual
2. Guardar el IP (Instruction Pointer / Program Counter)
3. Cargar los registros del nuevo proceso
4. Poner el valor del IP del nuevo proceso

> El estado de cada proceso se guarda en una estructura llamada **PCB (Process Control Block)**.

**El tiempo de context switch es tiempo muerto** — el sistema no está haciendo trabajo productivo. Esto tiene dos consecuencias importantes:

1. **Impacto en hardware:** motivó el diseño de procesadores RISC (pocos registros, cambio de contexto más rápido).
2. **Quantum apropiado:** si el quantum es muy corto, el sistema pasa mucho tiempo en overhead de context switch.

```
Proceso P0          SO              Proceso P1
   |           interrupt/syscall        |
   |─────────────────>|                 |
   |           save PCB0               idle
   |           ...                      |
   |           load PCB1                |
   |                  |─────────────────>|
  idle          interrupt/syscall       |
   |           <─────────────────|      |
   |           save PCB1                |
   |           load PCB0                |
   |<─────────────────|                idle
   |                                    |
```

---

<a id="tema-17"></a>

## 5. Entrada/Salida (E/S) y bloqueo

Cuando una operación de E/S bloquea a un proceso, este vuelve al estado listo cuando la operación termina.

La E/S es **muy lenta** comparada con la CPU. Quedarse esperando activamente (busy waiting) es un desperdicio de ciclos de CPU.

<a id="tema-18"></a>

### 5.1 Modos de E/S

**Busy waiting:**
- El proceso no libera la CPU
- Sigue ejecutando instrucciones mientras espera
- Solo un proceso efectivo a la vez
- Sencillo pero ineficiente

**Polling:**
- El proceso libera la CPU periódicamente
- Verifica si la E/S terminó
- Aún desperdicia quantum hasta que la E/S esté lista

**Interrupciones (el modo correcto):**
- El SO no le otorga más quantum al proceso hasta que su E/S esté lista
- El hardware comunica que la E/S terminó mediante una **interrupción**
- La interrupción es atendida por el SO, que "despierta al proceso" (lo mueve de BLOQUEADO a LISTO)
- Permite la **multiprogramación** real

<a id="tema-19"></a>

### 5.2 E/S Bloqueante vs No Bloqueante desde el código

**Bloqueante:**
```c
// El proceso se bloquea hasta que la lectura completa
ssize_t bytes = read(fd, buffer, size);
// Llegamos aquí solo cuando la E/S terminó
```

**No bloqueante (usando `select()`):**
```c
fd_set lectura;
FD_ZERO(&lectura);
FD_SET(fd, &lectura);

struct timeval timeout = {5, 0}; // 5 segundos

int resultado = select(fd+1, &lectura, NULL, NULL, &timeout);
if (resultado > 0 && FD_ISSET(fd, &lectura)) {
    // fd está listo para leer
    read(fd, buffer, size);
}
// Mientras tanto, podemos hacer otras cosas
```
---

<a id="tema-20"></a>

## 6. Threads

En los sistemas tradicionales, cada proceso tiene un espacio de direcciones y un único thread. Sin embargo, en muchas situaciones resulta útil tener múltiples threads de control en el mismo espacio de direcciones ejecutándose en cuasiparalelo.

<a id="tema-21"></a>

### 6.1 Uso de los threads

La razón principal para usar threads (hilos) es que permiten realizar varias actividades de forma concurrente dentro de un mismo proceso. Si un thread queda bloqueado esperando una operación de E/S, otro puede seguir ejecutándose, incluso en un sistema con un solo núcleo. Los threads comparten el espacio de direcciones del proceso y cada uno tiene su propia pila y sus propios registros.

Una segunda razón es que crear y destruir threads suele ser más barato que crear y destruir procesos, porque los threads reutilizan recursos del proceso, como su espacio de direcciones.

Una tercera razón es que pueden mejorar el rendimiento cuando la aplicación combina mucho cómputo con mucha E/S. Mientras un thread espera que termine una operación de E/S, otro puede aprovechar la CPU para hacer cálculos.

Por ejemplo, en un editor de texto con un solo thread, si el autoguardado espera a que termine una escritura en disco, el editor deja de atender los eventos del teclado durante esa espera. Con dos threads, uno puede seguir atendiendo el teclado mientras el otro guarda el documento en segundo plano.

Como ambos threads comparten el espacio de direcciones, el de autoguardado puede acceder al documento directamente. Si el usuario sigue editándolo, los threads deben coordinarse para que el autoguardado obtenga una copia consistente. También se podría usar un segundo proceso para guardar el documento, usando memoria compartida o enviándole una copia.

Otro ejemplo donde los threads pueden resultar superiores a los procesos es para servidores. En un servidor web llegan requests de páginas todo el tiempo y la página solicitada se envía de vuelta al cliente, una forma de organizar el servidor puede ser poniendo un thread llamado **dispatcher**, lee la red de requests entrantes. Después de examinar el request entrante elige un worker thread inactivo y le entrega la request, el dispatcher despierta al worker, este resuelve la request y se bloque/duerme.

Este esquema es superior a tener un proceso por cada request ya que los threads son más económicos que un proceso.

<a id="tema-22"></a>

### 6.2 Modelo clásico de threads

El modelo clásico de threads distingue dos funciones que reúne un proceso tradicional con un solo hilo. El **proceso** agrupa los recursos y el **thread** representa un flujo de ejecución.

- **Proceso.** Tiene un espacio de direcciones que contiene el código y los datos del programa. También agrupa otros recursos, como los archivos abiertos, que pueden usar los threads del proceso.
- **Thread.** Tiene su propio contador de programa, que indica la próxima instrucción a ejecutar, sus propios registros y su propio stack, donde se guardan datos como las variables locales de las llamadas a funciones. Ese estado permite suspender su ejecución y retomarla más adelante.

El planificador asigna tiempo de **CPU** a los threads que están listos para ejecutarse. Un mismo proceso puede tener varios threads, cada uno en un punto distinto del programa, que acceden al mismo espacio de direcciones. Por ejemplo, en el servidor web de la sección anterior, el *dispatcher* puede recibir una solicitud mientras un *worker* procesa otra. Ambos pueden acceder a la misma cola de solicitudes y deben sincronizarse al modificarla.

El **kernel** planifica sus threads y puede ejecutar varios en paralelo si hay más de un núcleo. Una biblioteca o un *runtime* también puede planificar **threads en espacio de usuario** y distribuirlos entre uno o más threads del kernel. Si todos dependen de un único thread del kernel y una llamada bloquea a ese thread, los threads de usuario tienen que esperar a que se desbloquee para seguir ejecutándose.

Cada proceso tiene su propio espacio de direcciones. Los procesos pueden usar los mismos recursos físicos, como la memoria y el disco, a través del sistema operativo. Para compartir una región de memoria entre procesos, pueden pedirle al sistema operativo que la mapee en el espacio de direcciones de cada uno.

Los diferentes threads en un proceso no son tan independientes como los diferentes procesos. Todos los threads al tener el mismo espacio de direcciones comparten variables globales. Dado que cada thread puede acceder a cada dirección de memoria dentro del espacio de direcciones del proceso, un thread puede leer, escribir o incluso borrar el stack de otro thread, no existe protección entre threads (1) porque es imposible y (2) no debería ser necesaria.

La protección entre threads se dice que no es necesaria ya que un thread pertenece a un único usuario ya que pertenece a un único proceso, por lo tanto están ahí porque el usuario lo quiso y los hizo para cooperar no para que compitan por los recursos.

A continuación una tabla comparativa de elementos de procesos y threads:

| Elementos por proceso (Per-process ítems) | Elementos por thread (Per-thread ítems) |
|---|---|
| Espacio de direcciones (Address space) | Contador de programa (Program counter) |
| Variables globales (Global variables) | Registros (Registers) |
| Archivos abiertos (Open files) | Pila (Stack) |
| Procesos hijos (Child processes) | Estado (State) |
| Alarmas pendientes (Pending alarms) |  |
| Señales y manejadores de señales (Signal handlers) |  |
| Información de contabilidad (Accounting information) |  |

Los elementos de la primera columna son propiedades de los procesos, no propiedades del thread. Esto es lógico ya que el proceso es la unidad de gestión de recursos, no el thread, lo que se intenta lograr con este concepto de thread es la capacidad de múltiples threads de ejecución compartan un conjunto de recursos para que puedan trabajar juntos relacionados en alguna tarea.

Al igual que un proceso tradicional, un thread puede tener distintos estados: *running*, *ready*, *blocked* o *terminated*. Estos estados tienen la misma semántica que en un proceso. Por ejemplo, un thread que está en *running* tiene actualmente la **CPU** y está activo. Por otro lado, si realiza una syscall para leer el teclado se pone en estado *blocked* hasta que se suministre el input.

Es importante darse cuenta de que cada thread tiene su propio stack, cada stack contiene un frame de cada procedimiento llamado que aún no ha retornado. Este frame contiene las variables locales del procedimiento y la dirección de retorno a utilizar cuando el procedimiento finalice. Esto es así porque cada thread pude tener un flujo de ejecución distinto, con diferentes llamados de otra manera no se podría saber a donde retorna cada thread.

#### Creación, terminación y espera

Un programa suele arrancar con un thread inicial. En POSIX, cualquier thread del proceso puede llamar a `pthread_create()` para crear otro. La llamada recibe una función de inicio y su argumento. El nuevo thread ejecuta esa función con su propia pila dentro del mismo espacio de direcciones, y el creador obtiene un identificador para referirse a él.

El nuevo thread termina cuando retorna de su función de inicio o llama a `pthread_exit()`. Si el thread se creó como *joinable*, otro puede usar su identificador para llamar a `pthread_join()`. Si el thread objetivo sigue ejecutándose, la llamada bloquea al que espera hasta que el otro termine. Si ya terminó, la espera se completa de inmediato.

Un thread también puede **ceder la CPU voluntariamente** (*yield*) y seguir listo para ejecutarse. En un modelo cooperativo, los demás threads pueden tomar la CPU cuando el actual cede, se bloquea o termina. En un modelo preventivo, el planificador también puede interrumpirlo para darle la CPU a otro. [Manual de `sched_yield()`](https://man7.org/linux/man-pages/man2/sched_yield.2.html)

#### Coordinación al compartir recursos

Supongamos que dos threads comprueban si un búfer está lleno y, al verlo lleno, deciden ampliarlo. Si ambos comprueban el estado antes de que alguno termine de ampliarlo, pueden intentar modificar el mismo búfer a la vez. Un **mutex** puede proteger la comprobación y la ampliación como una sola operación. `pthread_join()` sirve para esperar la terminación de un thread. Para esperar una condición mientras los threads siguen trabajando, se pueden usar mecanismos como una variable de condición.

#### `fork()` en un proceso con varios threads

En Linux, el proceso hijo que crea `fork()` arranca con un solo thread, el que llamó a `fork()`. El hijo recibe una copia del estado de la memoria del padre. Si otro thread tenía tomado un mutex, el hijo puede encontrarse con ese mutex bloqueado y el thread que podía liberarlo sigue en el padre. Por eso, después de `fork()` en un proceso con varios threads, el hijo solo puede llamar con seguridad a funciones *async-signal-safe* hasta ejecutar un nuevo programa con `execve()`. [Manual de `fork()`](https://man7.org/linux/man-pages/man2/fork.2.html)

<a id="tema-23"></a>

### 6.3 Threads vs Procesos

#### Proceso (concurrencia con varios procesos)
- Cada proceso tiene su **propio espacio de memoria**
- Aislamiento total: un proceso no puede acceder a la memoria de otro
- Mayor overhead en context switch
- Comunicación requiere IPC (pipes, sockets, memoria compartida)

#### Thread (hilo de ejecución)
- Múltiples threads **comparten** el espacio de memoria del proceso
- Cada thread tiene sus propios **registros** y **stack**
- Menor overhead en context switch
- Comunicación directa a través de variables compartidas (pero requiere sincronización)

```
Proceso con 3 threads:
┌──────────────────────────────────────────────────┐
│ Espacio de dirs.  │Reg+Stack│Reg+Stack│Reg+Stack │
│ Archivos          │ Thread1 │ Thread2 │ Thread3  │
├──────────────────────────────────────────────────┤
│ Código (compartido por todos los threads)        │
├──────────────────────────────────────────────────┤
│ Datos (compartidos por todos los threads)        │
└──────────────────────────────────────────────────┘
```

---

<a id="tema-24"></a>

## 7. Interfaz con el sistema operativo

<a id="tema-25"></a>

### 7.1 System Calls (Llamadas al Sistema)

Las syscalls proveen una interfaz a los servicios del SO: la **API del SO**.

#### 7.1.1 ¿Por qué son especiales?

A diferencia de una llamada a función normal, una syscall:
- Requiere **cambiar el nivel de privilegio** (user mode → kernel mode)
- Implica un **cambio de contexto**
- A veces involucra una **interrupción** del hardware

Todo esto **toma tiempo extra** (overhead).

#### 7.1.2 Implementación en Linux

En Linux (32 bits), las syscalls se invocan mediante la **interrupción 0x80**. El número de syscall va en el registro `EAX` (o `RAX` en 74 bits).

**Ejemplo en ensamblador:**
```asm
section .data
hello: db 'Hola SO!', 10
hello_len: equ $-hello

section .text
global _start
_start:
    mov eax, 4          ; syscall write (número 4)
    mov ebx, 1          ; stdout (fd = 1)
    mov ecx, hello      ; puntero al mensaje
    mov edx, hello_len  ; longitud
    int 0x80            ; invocar al kernel

    mov eax, 1          ; syscall exit
    mov ebx, 0          ; código de retorno 0
    int 0x80
```

**El mismo ejemplo en C (usando wrapper functions):**
```c
#include <unistd.h>

int main(int argc, char* argv[]) {
    write(1, "Hola SO!\n", 9);
    return 0;
}
```

Las **wrapper functions** permiten usar syscalls con mayor portabilidad y sin programar en ensamblador. Por ejemplo, `printf()` internamente invoca a la syscall `write()`.

#### 7.1.3 Overhead medido

En MacOS 10.3.3, Intel Core i7 (2012) 2.9 GHz, con 10.000.000 iteraciones:

| Tipo de operación | Ciclos de reloj |
|---|---|
| System call | 1.319.374.911 |
| Llamada a función | 993.981.671 |
| Asignación en arreglos | 584.898.656 |

- Una llamada a función es **1.7× más cara** que una asignación
- Una system call es **1.3× más cara** que una llamada a función

#### 7.1.4 Ejemplos de System Calls

| Categoría | Windows | Unix/Linux |
|-----------|---------|------------|
| Control de procesos | `CreateProcess()`, `ExitProcess()`, `WaitForSingleObject()` | `fork()`, `exit()`, `wait()` |
| Manipulación de archivos | `CreateFile()`, `ReadFile()`, `WriteFile()`, `CloseHandle()` | `open()`, `read()`, `write()`, `close()` |
| Manipulación de dispositivos | `SetConsoleMode()`, `ReadConsole()` | `ioctl()`, `read()`, `write()` |
| Información del sistema | `GetCurrentProcessID()`, `SetTimer()` | `getpid()`, `alarm()`, `sleep()` |
| Comunicación | `CreatePipe()`, `CreateFileMapping()` | `pipe()`, `shmget()`, `mmap()` |
| Protección | `SetFileSecurity()` | `chmod()`, `umask()`, `chown()` |

<a id="tema-26"></a>

### 7.2 Señales (Signals)

Las **señales** son un mecanismo POSIX para notificar a un proceso la ocurrencia de un evento.

#### 7.2.1 Funcionamiento

Cuando un proceso recibe una señal:
1. Su ejecución se **interrumpe**
2. Se ejecuta un **handler** (manejador) para esa señal
3. Al terminar el handler, el proceso retoma su ejecución

Cada tipo de señal tiene un **handler por defecto** que puede ser reemplazado con `signal()` o `sigaction()`.

#### 7.2.2 Señales comunes

| Señal | Número | Causa | Handler por defecto |
|-------|--------|-------|---------------------|
| `SIGINT` | 2 | Ctrl+C | Terminar proceso |
| `SIGKILL` | 9 | Muerte forzada | Terminar (no se puede interceptar) |
| `SIGTERM` | 15 | Terminación "amable" | Terminar proceso |
| `SIGSEGV` | 11 | Segmentation fault | Terminar + core dump |
| `SIGCHLD` | 17 | Hijo terminó | Ignorar |
| `SIGSTOP` | 19 | Pausar proceso | Pausar (no se puede interceptar) |

> **Importante:** `SIGKILL` y `SIGSTOP` **no pueden** ser bloqueadas ni se puede reemplazar su handler. Son las señales "irresistibles" del SO.

#### 7.2.3 Ejemplo de uso

```c
#include <signal.h>
#include <stdio.h>

void handler(int sig) {
    printf("Recibi señal %d, ignorando Ctrl+C\n", sig);
}

int main() {
    // Reemplazar handler de SIGINT
    signal(SIGINT, handler);
    
    while(1) {
        printf("Corriendo...\n");
        sleep(1);
    }
    return 0;
}
```

Para enviar señales desde terminal:
```bash
kill -9 1234    # SIGKILL al proceso con PID 1234
kill -2 1234    # SIGINT (equivalente a Ctrl+C)
```

<a id="tema-27"></a>

### 7.3 POSIX

**POSIX** (Portable Operating System Interface, X = UNIX) es un estándar IEEE (1003.1/2008) que define una API portable entre sistemas tipo UNIX.

Sus **Core Services** incluyen:
- Creación y control de procesos (`fork`, `exec`, `wait`, `exit`)
- Pipes (`pipe`, `mkfifo`)
- Señales (`signal`, `kill`)
- Operaciones de archivos y directorios
- Excepciones y errores del bus
- Biblioteca C estándar
- Instrucciones de E/S y control de dispositivos (`ioctl`)

POSIX garantiza que un programa escrito para Linux compilará y funcionará en macOS, FreeBSD, y otros sistemas UNIX-like sin modificaciones (en teoría).

---

<a id="tema-28"></a>

## Resumen

| Concepto | Descripción |
|----------|-------------|
| **Proceso** | Programa en ejecución, tiene PID único |
| **Espacio de memoria** | Incluye código, datos, heap y pila |
| **Thread** | Hilo de ejecución con sus propios registros y pila, que comparte el espacio de memoria del proceso con los demás hilos |
| **fork()** | Crea un proceso hijo a partir del proceso que lo llama |
| **exec()** | Reemplaza el programa que ejecuta el proceso actual |
| **Árbol de procesos** | Representa las relaciones padre-hijo. Se puede consultar con `pstree` |
| **exit()** | Termina el proceso y deja un estado de salida para que lo recoja el padre |
| **wait()** | Espera la terminación de un hijo y recoge su estado de salida |
| **Estados del proceso** | En ejecución cuando usa la CPU, listo cuando espera turno y bloqueado cuando espera un evento |
| **PCB** | Process Control Block — estado completo del proceso |
| **Multiprogramación** | Permite que varios procesos progresen alternando el uso de la CPU |
| **Multiprocesamiento** | Permite ejecutar procesos en paralelo en distintas CPU o núcleos |
| **Scheduler** | Componente del SO que elige qué proceso listo ejecuta |
| **Quantum** | Tiempo máximo de CPU asignado a un proceso en un turno |
| **Desalojo (preemption)** | El SO puede interrumpir al proceso en ejecución, por ejemplo, al vencer su quantum |
| **Context switch** | Guardar/restaurar estado al cambiar de proceso |
| **E/S bloqueante y no bloqueante** | Con E/S bloqueante, el proceso puede quedar bloqueado hasta que la operación pueda continuar. Con E/S no bloqueante, la llamada retorna de inmediato si tendría que esperar |
| **Espera activa, polling e interrupciones** | La espera activa consulta continuamente. El polling consulta periódicamente. Con interrupciones, el dispositivo avisa cuando requiere atención |
| **Syscall** | Permite a un programa solicitar un servicio al kernel desde modo usuario |
| **Signal** | Notificación asíncrona de eventos a procesos |
| **POSIX** | Estándar que define interfaces para escribir programas portables entre sistemas compatibles |

---

<a id="tema-29"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 1 sobre procesos, threads y API del sistema operativo.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulos 1, «Introduction» y 2, «Processes and Threads».
