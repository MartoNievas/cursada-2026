# Sincronización entre Procesos

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

## Índice de temas

- [1. Condiciones de carrera y secciones críticas](#tema-1)
  - [1.1 Motivación](#tema-2)
  - [1.2 Ejemplo del fondo de donaciones](#tema-3)
  - [1.3 Condición de carrera](#tema-4)
  - [1.4 Secciones críticas](#tema-5)
  - [1.5 Requisitos de una solución](#tema-6)
- [2. Exclusión mutua con espera activa](#tema-7)
  - [2.1 Interrupciones, kernels y locks](#tema-8)
  - [2.2 Solución de Peterson](#tema-9)
  - [2.3 Soporte de hardware y TestAndSet](#tema-10)
  - [2.4 Spin locks y operaciones atómicas](#tema-11)
  - [2.5 Costo de la espera activa](#tema-12)
- [3. Bloqueo, productor–consumidor y semáforos](#tema-13)
  - [3.1 Productor–consumidor con `sleep()` y `wakeup()`](#tema-14)
  - [3.2 Semáforos](#tema-15)
  - [3.3 Productor–consumidor con semáforos](#tema-16)
  - [3.4 Lectores y escritores con semáforos](#tema-17)
- [4. Mutex y granularidad de las secciones críticas](#tema-18)
  - [4.1 Mutex reentrante](#tema-19)
  - [4.2 Granularidad de las secciones críticas](#tema-20)
  - [4.3 Cómo elegir una primitiva](#tema-21)
- [5. Monitores y variables de condición](#tema-22)
  - [5.1 Monitor](#tema-23)
  - [5.2 Variables de condición dentro de un Monitor](#tema-24)
  - [5.3 Qué ocurre después de `signal()`](#tema-25)
  - [5.4 Orden de reanudación dentro de un monitor](#tema-26)
  - [5.5 Uso del recurso fuera del monitor](#tema-27)
  - [5.6 Implementación de monitores con semáforos](#tema-28)
- [6. Deadlock, inanición y estrategias de resolución](#tema-29)
  - [6.1 Deadlock](#tema-30)
  - [6.2 Prevención y detección](#tema-31)
  - [6.3 Inversión y herencia de prioridad](#inversion-de-prioridad)
- [Resumen](#tema-32)
- [Referencias](#referencias)

---

<a id="tema-1"></a>

## 1. Condiciones de carrera y secciones críticas

<a id="tema-2"></a>

### 1.1 Motivación

Los procesos con frecuencia requieren sincronizarse y comunicarse con otros procesos, en la teórica 2 vimos todo lo relacionado con [IPC](teo2-ipc.md), en esta vamos a explorar todo lo relacionado con sincronización entre procesos. Dos problemas que buscamos atacar son:

* Que dos procesos o threads no se interpongan en el camino del otro; por ejemplo, dos threads en un sistema de reserva de aerolíneas intentando tomar el último asiento disponible.

* Mantener la secuencia de ejecución correcta cuando existen dependencias entre threads o procesos, por ejemplo si el thread A imprime los datos que produce el thread B este primero debe quedarse bloqueado hasta que B produzca.

Las principales motivaciones para estudiar la sincronización entre procesos son:

- La **contención y concurrencia** son 2 problemas fundamentales en un mundo donde cada vez más se tiende a la programación distribuida y/o paralela.
- Además es importantísimo en el mundo de los **SO** ya que tenemos muchas estructuras compartidas y mucha contención.
- Recordemos que una de las características deseadas de un **SO** es que maneje contención y concurrencia de manera correcta y eficiente.

<a id="tema-3"></a>

### 1.2 Ejemplo del fondo de donaciones

Dos procesos ejecutan `donar()` y comparten el fondo acumulado y el número de ticket.

Contamos con el siguiente código en C y en ASM:

```c
int ticket = 0;
int fondo = 0;
int donar(int donacion) {
  fondo += donacion;
  ticket++;
  return ticket;
}
```

```asm
load fondo
add donacion
store fondo
load ticket
inc ticket
store ticket
return reg
```

**Intercalación de las operaciones.** La diapositiva 7 parte de un fondo de 100 y del ticket 5. P₁ dona 10 y P₂ dona 20. La tabla muestra los pasos en los que se pierden las actualizaciones.

| Estado compartido | Lecturas antes de escribir | Escrituras | Resultado |
|-------------------|----------------------------|------------|-----------|
| `fondo` | Ambos leen 100. | P₁ escribe 110 y luego P₂ escribe 120. | El fondo queda en 120. |
| `ticket` | Ambos leen 5. | Ambos escriben 6. | Los dos reciben el ticket 6. |

Podemos notar que la ejecución terminó con un resultado inválido. En caso de ejecutarse secuencialmente, los resultados posibles eran 130 para el fondo y cada usuario recibiría los tickets 6 y 7 en algún orden. Aquí lo que sucedió fue una **Condición de Carrera**.

<a id="tema-4"></a>

### 1.3 Condición de carrera

**Definición:** Dos o más procesos o threads acceden y modifican datos compartidos al mismo tiempo, y el resultado final depende del orden o interleaving en que se ejecutan esas operaciones.

Se dice que hay una condición de carrera cuando:

- Existe **estado compartido** (por ejemplo la variable `ticket`), este estado compartido puede residir tanto en memoria principal como en disco.
- Hay **accesos concurrentes** (sin sincronización adecuada).
- Al menos uno de esos accesos es de escritura.
- El resultado del programa es **no determinista**.

> Las condiciones de carrera no son un problema menor: bugs de este tipo afectaron sistemas reales como MySQL, Apache, Mozilla y OpenOffice, e incluso causaron fallas en sistemas financieros de alto impacto.

<a id="tema-5"></a>

### 1.4 Secciones críticas

Una **sección crítica** es la parte del programa que accede a un recurso compartido, como una variable o un archivo. La **exclusión mutua** garantiza que solo un proceso a la vez pueda ejecutar una sección crítica que protege ese recurso. Cada proceso ejecuta un protocolo de entrada antes de acceder al recurso y un protocolo de salida cuando termina.

Estructura general de un programa típico:

```c
while(true) {
    entry section
        critical section
    exit section
        remainder section
}
```

<a id="tema-6"></a>

### 1.5 Requisitos de una solución

La solución debe funcionar sin depender de la velocidad relativa de los procesos ni de la cantidad de CPU. Además, debe ofrecer tres garantías:

| Requerimiento | Descripción |
|---------------|-------------|
| **Exclusión mutua** | Si un proceso $P_i$ se está ejecutando en una **sección crítica**, los otros procesos no podrán ejecutar en una **sección crítica**. |
| **Progreso** | Si ningún proceso está ejecutando en su sección crítica y existen procesos que desean entrar, solo aquellos que no están en su sección restante pueden participar en la decisión, y esta no puede postergarse indefinidamente. |
| **Espera acotada** | Existe un límite en la cantidad de veces que otros procesos pueden entrar en sus secciones críticas después de que un proceso haya solicitado entrar y antes de que dicha solicitud sea concedida. |

---

<a id="tema-7"></a>

## 2. Exclusión mutua con espera activa

En esta sección vamos a analizar varias propuestas para lograr la exclusión mutua, de modo que mientras un proceso está ocupado actualizando memoria compartida en su sección crítica, ningún otro proceso entre en la misma y cause problemas.

<a id="tema-8"></a>

### 2.1 Interrupciones, kernels y locks

**Deshabilitar interrupciones.** En un solo núcleo, el kernel puede deshabilitar las interrupciones durante una actualización breve para evitar que un manejador de interrupciones acceda a una estructura a medio actualizar. En un multiprocesador, esto solo afecta a la CPU que ejecuta la instrucción. Las demás CPU pueden seguir accediendo al estado compartido.

Existen dos enfoques generales para manejar secciones críticas en **sistemas operativos**:

- **Kernel preemptivo (con desalojo):** Permite que un proceso pueda ser interrumpido mientras se está ejecutando en modo kernel.
- **Kernel no preemptivo (cooperativo):** No permite que un proceso en modo kernel sea desalojado; dicho proceso se ejecuta hasta salir de modo kernel, bloquearse o ceder voluntariamente la **CPU**.

> Un kernel no preemptivo está prácticamente libre de condiciones de carrera sobre estructuras de datos del kernel, ya que hay solo un proceso de kernel activo a la vez. En los kernels preemptivos ocurre lo contrario: pueden haber múltiples procesos de kernel en simultáneo.

**Variable de bloqueo.** Un proceso lee el valor de `lock`. Si vale `0`, escribe `1` y entra en la sección crítica. Al salir, vuelve a ponerlo en `0`. Como la lectura y la escritura son operaciones separadas, dos procesos pueden leer `0` antes de que cualquiera escriba `1`. Ambos entrarían y se violaría la **exclusión mutua**.

**Alternancia estricta.** Una variable compartida `turn` indica a cuál de los dos procesos le toca entrar. Cuando sale de la sección crítica, le cede el turno al otro. Esto garantiza la exclusión mutua, pero viola el **progreso**. Si el turno es de $P_1$ y este sigue en su sección restante, $P_0$ debe esperar aunque la sección crítica esté libre.

<a id="tema-9"></a>

### 2.2 Solución de Peterson

Peterson combina el turno con un indicador de intención por proceso. El turno desempata cuando ambos quieren entrar en la sección crítica.

La solución de **Peterson** cumple con los 3 requerimientos y hace una correcta implementación de secciones críticas. Se restringe a 2 procesos $P_0$ y $P_1$, que alternan entre sección crítica y sección restante. Para referirse al otro proceso se usa $P_j$, donde $j = 1 - i$.

Se utilizan 2 variables compartidas:

```c
int turn;
bool flag[2];
```

Cada proceso $P_i$ ejecuta:

```c
while(true) {
    flag[i] = true;
    turn = j;
    while(flag[j] && turn == j);
    /* Sección crítica */
    flag[i] = false;
    /* Sección restante */
}
```

| Variable | Descripción |
|----------|-------------|
| `turn` | Indica de quién es el turno para entrar en la sección crítica. |
| `flag` | Indica si el proceso $P_i$ desea entrar. |

> **Problema:** este algoritmo tiene inconvenientes con arquitecturas y compiladores modernos, ya que estos implementan optimizaciones que pueden reorganizar el código, lo que podría provocar que ambos procesos entren en la sección crítica a la vez, generando una condición de carrera.

<a id="tema-10"></a>

### 2.3 Soporte de hardware y TestAndSet

**Test and Set (TAS)** es una operación atómica de hardware que pone un lock en `true` y devuelve su **valor anterior**. Atómica significa que, para los demás procesadores, la lectura y la escritura ocurren como una sola operación indivisible.

| Valor anterior | Valor que deja TAS | ¿Qué hace el hilo que llamó a TAS? |
|---|---|---|
| `false` (libre) | `true` | Adquirió el lock. Sale del bucle y entra en la sección crítica. |
| `true` (ocupado) | `true` | Otro hilo tiene el lock. Sigue intentando. |

#### ¿Por qué el while espera mientras TAS devuelve true?

En C11, `atomic_flag_test_and_set` implementa TAS. Si dos hilos intentan tomar el mismo lock libre, solo uno obtiene `false`. El otro ya encuentra el lock ocupado. Separar la lectura y la escritura en dos instrucciones comunes permitiría que ambos lo vieran libre.

```c
#include <stdatomic.h>

void tomar(atomic_flag *lock) {
    while (atomic_flag_test_and_set(lock)) {
        // Espera activa. El lock ya estaba ocupado.
    }
    // TAS devolvió false. Ahora tenemos el lock.
}

void liberar(atomic_flag *lock) {
    atomic_flag_clear(lock);  // Vuelve a dejarlo en false.
}
```

#### ¿Para qué se usa TAS en un semáforo?

Supongamos que hay una sola impresora. El **contador** indica cuántas impresoras están disponibles. El **lock interno** protege la consulta y la modificación del contador. Sin ese lock, dos hilos podrían observar que queda una impresora antes de que alguno descuente su permiso.

Este ejemplo usa espera activa y cuenta únicamente los permisos disponibles. El código continúa el ejemplo anterior.

```c
typedef struct {
    int disponibles;
    atomic_flag lock;
} Semaforo;

Semaforo impresoras = { .disponibles = 1, .lock = ATOMIC_FLAG_INIT };

void sem_wait_activo(Semaforo *s) {
    for (;;) {
        tomar(&s->lock);
        if (s->disponibles > 0) {
            s->disponibles--;
            liberar(&s->lock);
            return;  // Ya tenemos un permiso para imprimir.
        }
        liberar(&s->lock);  // Dejar que otro hilo devuelva un permiso.
    }
}

void sem_signal(Semaforo *s) {
    tomar(&s->lock);
    s->disponibles++;
    liberar(&s->lock);
}
```

Cada hilo ejecuta esta secuencia para imprimir:

```c
sem_wait_activo(&impresoras);  // Reservar una impresora.
imprimir();                    // El lock interno ya está libre.
sem_signal(&impresoras);       // Devolver el permiso.
```

| Paso | Acción | Permisos al terminar el paso |
|---|---|---|
| 1 | P1 toma el lock, reserva la impresora y libera el lock. Empieza a imprimir. | 0 |
| 2 | P2 toma el lock, ve que no quedan permisos, lo libera y vuelve a intentar. | 0 |
| 3 | P1 termina de imprimir y ejecuta `sem_signal`. Toma el lock, incrementa el contador y lo libera. | 1 |
| 4 | P2 toma el lock, reserva la impresora y libera el lock. Empieza a imprimir. | 0 |

**¿Qué pasaría si P2 esperara con el lock tomado en el paso 2?** P1 nunca podría adquirirlo para incrementar el contador. P2 quedaría esperando un permiso que él mismo impide devolver.

**Para el final.** TAS protege el estado interno del semáforo. El semáforo controla el acceso al recurso. Si hubiera dos impresoras, dos hilos podrían imprimir al mismo tiempo, aunque solo uno por vez podría actualizar el contador.

En un semáforo bloqueante también se protege la cola de espera. Cuando faltan permisos, el SO debe coordinar el encolado, la liberación del lock y el bloqueo para evitar perder un despertar. La sección 3.1 explica el problema con `sleep()` y `wakeup()`.

<a id="tema-11"></a>

### 2.4 Spin locks y operaciones atómicas

Un **spin lock** es un lock que usa **espera activa** (*busy waiting*). Mientras está ocupado, el proceso que intenta adquirirlo sigue ejecutando un bucle hasta que puede tomarlo.

**TASLock.** Los lenguajes de alto nivel modernos proveen objetos atómicos para implementar secciones críticas sin depender del SO. Un objeto atómico básico provee operaciones como `getAndSet()` y `testAndSet()`, implementadas de manera indivisible a nivel de hardware:

```c
atomic bool getAndSet(bool b) {
    bool m = reg;
    reg = b;
    return m;
}

atomic bool testAndSet() {
    return getAndSet(true);
}
```

Con esto se puede construir un **TASLock**, un spin lock implementado con `testAndSet()`:

```c
atomic<bool> reg;

void create()  { reg.set(false); }
void lock()    { while(reg.testAndSet()) {} }
void unlock()  { reg.set(false); }
```

> **Cuidado:** `lock()` no es atómico en sí mismo.

Ejemplo de uso:

```c
TASLock mtx;
int donar(int donacion) {
    int res;
    mtx.lock();
    fondo += donacion;
    mtx.unlock();

    mtx.lock();
    res = ticket; ticket++;
    mtx.unlock();

    return res;
}
```

#### TAS y TTAS — invalidaciones de caché y tráfico de coherencia

**TASLock.** Cada intento de adquirir el lock ejecuta una operación de lectura y escritura, incluso cuando vuelve a escribir `true` sobre `true`. En un multiprocesador con un protocolo de coherencia por invalidación, el núcleo necesita acceso exclusivo a la línea de caché que contiene el lock. Si varios núcleos compiten, la línea puede pasar de un núcleo a otro e invalidar las copias de los demás en cada transferencia. Esto genera tráfico de coherencia en el bus o la interconexión.

**TTASLock (Test and Test and Set).** Antes de ejecutar `testAndSet()`, cada hilo consulta el lock con una lectura atómica. Mientras siga ocupado, varios núcleos pueden leer sus copias locales de la misma línea de caché sin invalidarlas entre sí. Esta técnica se llama *local spinning*.

```c
void lock() {
    while(true) {
        while(mtx.get()) {}         // Espera leyendo caché (cache hit).
        if(!mtx.testAndSet()) return;
    }
}

void unlock() { mtx.set(false); }
```

**¿Por qué hace falta el segundo test?** Cuando el dueño libera el lock, su escritura invalida las copias de los demás núcleos. Dos hilos podrían leer `false` antes de que alguno tome el lock. Solo uno consigue que `testAndSet()` devuelva `false`. El otro vuelve a esperar.

**Para el final.** TTAS reduce las invalidaciones de caché y el tráfico de coherencia mientras el lock está ocupado. Mantiene la espera activa y, al liberarse el lock, varios hilos todavía pueden competir por adquirirlo a la vez.

| Lock | Comportamiento con muchos threads |
|------|----------------------------------|
| **TASLock** | Los intentos de escritura compiten por la línea de caché durante toda la espera. |
| **TTASLock** | Las lecturas se atienden normalmente desde la caché local. La competencia por escribir se concentra al liberarse el lock. |
| **IdealLock** | Tiempo constante (sin overhead) |

**Otras operaciones atómicas.** El hardware también provee registros *Read-Modify-Write* atómicos:

```c
atomic int getAndInc() {
    int res = reg; reg++; return res;
}

atomic int getAndAdd(int v) {
    int res = reg; reg = reg + v; return res;
}

atomic T compareAndSwap(T u, T v) {
    T res = reg;
    if (u == res) reg = v;
    return res;
}
```

Con estos objetos, el problema del fondo de donaciones se puede resolver sin busy waiting ni semáforos:

```c
atomic<int> fondo;
atomic<int> ticket;

fondo.set(0);
ticket.set(0);

int donar(int donacion) {
    fondo.getAndAdd(donacion);
    return 1 + ticket.getAndInc();
}
```

Esta solución es **wait-free**: ningún proceso queda bloqueado esperando a otro, y hay mayor concurrencia que con semáforos.

<a id="tema-12"></a>

### 2.5 Costo de la espera activa

**Problema.** El ciclo interno consume mucho **CPU** ya que está vacío y no hace nada. Una posible solución sería usar la syscall `sleep`, pero ¿cuánto tiempo?

- Si es mucho → perdemos tiempo innecesariamente.
- Si es poco → desperdiciamos **CPU**.

---

<a id="tema-13"></a>

## 3. Bloqueo, productor–consumidor y semáforos

En la espera activa, el proceso sigue usando CPU mientras comprueba si puede avanzar. Con las primitivas de bloqueo, `sleep()` suspende al proceso y `wakeup()` permite reanudarlo cuando cambia el estado compartido.

<a id="tema-14"></a>

### 3.1 Productor–consumidor con `sleep()` y `wakeup()`

Un productor y un consumidor comparten un **buffer acotado** de capacidad `N`. El productor agrega elementos, el consumidor los retira y ambos actualizan `cant`, la cantidad de elementos almacenados.

Si el buffer está lleno (`cant == N`), el productor llama a `sleep()` y espera a que se libere un lugar. Si está vacío (`cant == 0`), el consumidor llama a `sleep()` y espera a que aparezca un elemento. El productor llama a `wakeup()` cuando `cant` pasa de `0` a `1`. El consumidor hace lo mismo cuando `cant` baja de `N` a `N - 1`.

**Pérdida de una notificación (*lost wakeup*).** El consumidor lee `cant == 0`, pero el planificador lo desaloja antes de que llame a `sleep()`. Mientras tanto, el productor agrega un elemento y llama a `wakeup()`. Como el consumidor sigue despierto, el aviso se pierde. Cuando vuelve a ejecutarse, el consumidor se duerme basándose en el valor que había leído. Si el productor termina de llenar el buffer, también se bloquea y ambos quedan esperando.

**Bit de notificación pendiente.** Si `wakeup()` llega antes de que el proceso se duerma, se puede guardar el aviso en un bit. Al llamar a `sleep()`, el proceso limpia el bit y sigue ejecutándose. Si llegan varios avisos, un solo bit los registra como uno. En la solución con semáforos, los contadores permiten registrar cuántos elementos y lugares libres hay disponibles.

<a id="tema-15"></a>

### 3.2 Semáforos

Un **semáforo** es un contador sincronizado que se inicializa con un valor entero no negativo. Cada unidad representa un permiso disponible.

- **`wait()`** (también `P()` o `down()`) toma un permiso. Si el contador está en cero, el proceso se bloquea hasta que pueda tomar uno.
- **`signal()`** (también `V()` o `up()`) devuelve o agrega un permiso. Si hay procesos esperando, permite que uno avance. Si nadie espera, el permiso queda disponible para un `wait()` futuro.

La implementación coordina atómicamente el contador y la cola de espera. En particular, un `signal()` no puede perderse entre la comprobación de que faltan permisos y el registro del proceso como bloqueado.

Un **mutex** es un lock que garantiza la **exclusión mutua**. En los ejemplos con semáforos, usamos un semáforo binario como mutex: `1` significa que está libre y `0` que está ocupado. El proceso hace `wait(&mutex)` antes de entrar a la sección crítica y `signal(&mutex)` al salir, para que otro pueda entrar.

<a id="tema-16"></a>

### 3.3 Productor–consumidor con semáforos

`empty` registra los lugares libres y se inicializa en `N`. `full` registra los elementos disponibles y empieza en `0`. El semáforo binario `mutex` protege las operaciones sobre el buffer.

```c
semaphore mutex = 1;
semaphore empty = N;
semaphore full = 0;

void producer(void) {
    while (true) {
        int item = produce_item();
        wait(&empty);
        wait(&mutex);
        insert_item(item);
        signal(&mutex);
        signal(&full);
    }
}

void consumer(void) {
    while (true) {
        wait(&full);
        wait(&mutex);
        int item = remove_item();
        signal(&mutex);
        signal(&empty);
        consume_item(item);
    }
}
```

Cada proceso reserva primero un lugar o un elemento y luego adquiere `mutex`. Si el consumidor adquiriera `mutex` con el buffer vacío y después esperara en `full`, el productor no podría adquirir `mutex` para insertar el elemento que lo desbloquearía. Ese orden provoca un **deadlock**. Omitir un `signal()` también puede dejar a un proceso esperando indefinidamente.

<a id="tema-17"></a>

### 3.4 Lectores y escritores con semáforos

Varios lectores pueden acceder a una base de datos al mismo tiempo. Un escritor necesita acceso exclusivo. La solución usa un contador `rc` de lectores activos, inicializado en `0`, y dos semáforos binarios inicializados en `1`. `mutex` protege el contador y `db` controla el acceso a la base de datos.

**Lector.** Toma `mutex` e incrementa `rc`. Si es el primero, hace `wait(&db)` para reservar el acceso para el grupo de lectores. Libera `mutex` y lee. Al terminar, vuelve a tomar `mutex` y decrementa `rc`. Si es el último, hace `signal(&db)`. Finalmente libera `mutex`.

**Escritor.** Hace `wait(&db)` antes de escribir y `signal(&db)` al terminar.

Si siguen llegando lectores y siempre queda alguno activo, el último lector nunca libera `db` y un escritor puede esperar indefinidamente. Este caso de **inanición de escritores** se puede evitar haciendo que los lectores nuevos esperen cuando ya hay un escritor en cola.

---

<a id="tema-18"></a>

## 4. Mutex y granularidad de las secciones críticas

Al proteger estado compartido con un lock, importa qué pasa si el mismo proceso vuelve a adquirirlo y qué operaciones deben quedar protegidas juntas.

<a id="tema-19"></a>

### 4.1 Mutex reentrante

Un lock no reentrante, como el TASLock, puede dejar a un proceso en espera de sí mismo. Esto ocurre si el proceso vuelve a llamar a `lock()` antes de liberar el lock que ya adquirió.

```c
void f(bool repetir) {
    mtx.lock();
    if (repetir) {
        f(false);  // Al llamar a f(true), el segundo lock() queda esperando.
    }
    mtx.unlock();
}
```

Un **mutex reentrante** o **recursivo** permite que el mismo proceso lo adquiera varias veces. El mutex registra quién lo tiene y cuántas veces lo adquirió. Cada adquisición requiere su correspondiente `unlock()`. El lock queda libre cuando el contador llega a cero.

```c
int calls;
atomic<int> owner;

void create() { owner.set(-1); calls = 0; }

void lock() {
    if (owner.get() != self) {
        while (owner.compareAndSwap(-1, self) != -1) {}
    }
    calls++;
}

void unlock() {
    if (--calls == 0) owner.set(-1);
}
```

<a id="tema-20"></a>

### 4.2 Granularidad de las secciones críticas

La **granularidad** indica cuánto trabajo se agrupa en cada sección crítica. En el ejemplo de las donaciones, podemos proteger toda la función o proteger cada actualización por separado.

```c
// Opción A: ambas actualizaciones en la misma sección crítica
criticalsection int donar(int donacion) { ... }

// Opción B: una sección crítica por actualización
int donar(int donacion) {
    int tmp;
    criticalsection { fondo += donacion; }
    criticalsection { tmp = ++ticket; }
    return tmp;
}
```

Con secciones separadas, otro proceso puede entrar entre la actualización de `fondo` y la de `ticket`. Si el programa necesita que ambas actualizaciones se observen juntas, deben quedar en la misma sección crítica. Conviene mantener el lock adquirido solo durante las operaciones que deban protegerse juntas.

<a id="tema-21"></a>

### 4.3 Cómo elegir una primitiva

Primero preguntate si la solución garantiza la propiedad buscada. Después evaluá cuánto cuesta esperar y si el hilo puede dormir.

| Situación | Elección y justificación |
|---|---|
| Proteger unos pocos cambios en la cola de un driver | Un spin lock puede servir si la espera es breve y el dueño puede seguir ejecutándose. |
| Reservar el disco durante una operación de E/S | Si el contexto permite dormir, usar exclusión bloqueante. Mantener un spin lock durante la E/S desperdicia CPU y el dueño podría tener que bloquearse. |
| Incrementar un contador compartido | Un semáforo binario inicializado en 1 es correcto si todos protegen la operación completa. Para un incremento aislado puede convenir una operación atómica. |
| Administrar N recursos equivalentes | Un semáforo contador inicializado en N permite hasta N usuarios simultáneos. |

Si el driver inicia una operación asíncrona, hay que distinguir **reservar el recurso** de **esperar la finalización**. Por ejemplo, el hilo puede dormir esperando una señal que el manejador de interrupción emite al terminar la E/S.

---

<a id="tema-22"></a>

## 5. Monitores y variables de condición

<a id="tema-23"></a>

### 5.1 Monitor

Aunque semáforos y mutexes resuelven la sincronización, programar con ellos es muy propenso a errores. Por ejemplo si en el problema de productor-consumidor se invierten por accidente el orden de los dos `wait` en el productor, y el buffer está lleno, el productor se bloquea reteniendo el `mutex` en `0`.

Aquí para facilitar la escritura de programas concurrentes correctos se propuso una primitiva de sincronización de más alto nivel llamada **monitor** el cual nos permite:

* **Encapsulamiento:** Es una colección de procedimientos, variables y estructuras de datos agrupados en un módulo. Los procesos pueden invocar los procedimientos del monitor, pero no puede acceder directamente a sus estructuras internas desde fuera.

* **Exclusión mutua garantizada por el compilador:** Solo un proceso a la vez puede estar activo dentro de un monitor. Al ser un constructo del propio lenguaje es el compilador quien inserta automáticamente el mecanismo de exclusión mutua.

Con estas propiedades basta colocar todas las secciones críticas dentro de procedimientos del monitor.

Pseudodeclaración de un monitor:

```c
monitor monitor_name
{
    /* Declaración de variables compartidas */
    function P1(...) { ... }
    function P2(...) { ... }
    .
    .
    .
    function Pn(...) { ... }

    initialization_code(...) { ... }
}
```

Los procesos acceden al estado compartido a través de las operaciones del monitor. Al invocar una operación, el proceso debe esperar si otro ya está ejecutando dentro del monitor.

<p align="center">
  <img src="https://github.com/user-attachments/assets/1c0f7ea4-1b73-4981-98d7-5825252a4c4d" alt="Esquema de monitor">
</p>

Sin embargo como todo tienen limitaciones y son las siguientes: 

* **Dependencia del lenguaje:** Como requieren soporte del compilador, lenguajes como C o C++ no los tiene de forma nativa.

* **Requieren memoria compartida:** Tanto los monitores como los semáforos están diseñados para sistemas con memoria compartida. No sirven para sistemas distribuidos donde las máquinas tienen memoria privada y se comunican por red.

<a id="tema-24"></a>

### 5.2 Variables de condición dentro de un Monitor

Como la exclusión mutua por si sola no alcanza, los monitores incorporan **variables de condición**.

Una **variable de condición** permite que un proceso espere dentro de un monitor a que se cumpla una condición sobre el estado compartido. Por ejemplo, un proceso puede esperar a que un recurso quede libre. La condición se comprueba en el código del monitor y la variable de condición mantiene la espera.

```plaintext
condition x, y;
```

- **`x.wait()`** suspende al proceso y le cede el monitor a otro. Para continuar, el proceso debe volver a tener acceso exclusivo al monitor.
- **`x.signal()`** avisa a uno de los procesos que espera en `x`. Si nadie está esperando, el aviso se pierde. En un semáforo, un permiso puede quedar disponible para un `wait()` posterior.

<a id="tema-25"></a>

### 5.3 Qué ocurre después de `signal()`

Si $P$ ejecuta `x.signal()` y $Q$ estaba esperando en `x`, la semántica del monitor determina quién sigue ejecutando:

- **Signal and wait.** $Q$ toma el monitor de inmediato. $P$ espera hasta que $Q$ salga o vuelva a suspenderse.
- **Signal and continue.** $P$ conserva el monitor. Cuando $Q$ pueda entrar, debe volver a comprobar la condición porque el estado pudo cambiar. Por eso la comprobación se hace con un `while`.
- **Signal and exit.** $P$ sale del monitor al señalizar y $Q$ puede continuar de inmediato.

<a id="tema-26"></a>

### 5.4 Orden de reanudación dentro de un monitor

Si varios procesos están suspendidos en una condición `x` y se ejecuta `x.signal()`, ¿cuál se reanuda primero? Una solución simple es usar **FCFS** (el que lleva más tiempo esperando se reanuda primero). Sin embargo, en muchos casos esto no es suficiente.

Para estos casos existe la construcción **conditional-wait**:

```c
x.wait(c);
```

Donde `c` es un número entero llamado **número de prioridad**, evaluado al momento de ejecutar `wait()`. Cuando se ejecuta `x.signal()`, se reanuda el proceso con el **menor número de prioridad**.

Un ejemplo de uso es el monitor `ResourceAllocator`, que controla la asignación de un único recurso entre procesos competidores, dando prioridad al proceso que planea usarlo por menos tiempo. El ejemplo usa *signal and wait*, de modo que el proceso señalado recibe el monitor de inmediato:

```c
monitor ResourceAllocator
{
    boolean busy;
    condition x;

    void acquire(int time) {
        if (busy)
            x.wait(time);
        busy = true;
    }

    void release() {
        busy = false;
        x.signal();
    }

    initialization_code() {
        busy = false;
    }
}
```

Los procesos deben usarlo así:

```c
R.acquire(t);
    /* acceso al recurso */
R.release();
```

<a id="tema-27"></a>

### 5.5 Uso del recurso fuera del monitor

El monitor protege el cambio de estado de `busy`. El uso del recurso ocurre entre `acquire()` y `release()`, fuera del monitor. Por eso cada proceso debe respetar ese protocolo. Algunos errores posibles son:

- Un proceso podría acceder al recurso sin haber llamado a `acquire()`.
- Un proceso podría no llamar nunca a `release()` después de adquirir el recurso.
- Un proceso podría intentar liberar un recurso que nunca solicitó.
- Un proceso podría llamar a `acquire()` dos veces sin liberar el recurso.

<a id="tema-28"></a>

### 5.6 Implementación de monitores con semáforos

Los monitores pueden implementarse usando semáforos por debajo. Para cada monitor se usa un semáforo binario `mutex` (inicializado en 1) para garantizar la exclusión mutua. Usamos el esquema *signal and wait*, por lo que se introduce un semáforo binario adicional `next` (inicializado en 0) para que los procesos que hacen `signal()` puedan suspenderse, y un entero `next_count` para contar cuántos procesos están suspendidos en `next`.

Cada función del monitor se reemplaza por:

```c
wait(mutex);
    /* cuerpo de la función */
if (next_count > 0)
    signal(next);
else
    signal(mutex);
```

Cada variable de condición `x` se implementa con un semáforo `x_sem` y un entero `x_count`, ambos inicializados en 0:

```c
// x.wait()
x_count++;
if (next_count > 0) signal(next);
else                signal(mutex);
wait(x_sem);
x_count--;

// x.signal()
if (x_count > 0) {
    next_count++;
    signal(x_sem);
    wait(next);
    next_count--;
}
```

---

<a id="tema-29"></a>

## 6. Deadlock, inanición y estrategias de resolución

<a id="tema-30"></a>

### 6.1 Deadlock

**Condiciones de Coffman.** Coffman et al. (1971) postularon que para que exista un deadlock deben cumplirse **simultáneamente** estas 4 condiciones:

| Condición | Descripción |
|-----------|-------------|
| **Exclusión mutua** | Un recurso no puede estar asignado a más de un proceso a la vez. |
| **Hold and wait** | Los procesos que ya tienen algún recurso pueden solicitar otro sin liberar el primero. |
| **No preemption** | No hay mecanismo para quitarle compulsivamente los recursos a un proceso. |
| **Espera circular** | Existe un ciclo de $N \geq 2$ procesos tal que $P_i$ espera un recurso que tiene $P_{i+1}$. |

> Si se puede eliminar **cualquiera** de estas condiciones, se previene el deadlock.

**Grafo de asignación de recursos.** Se puede usar un **grafo bipartito** para detectar deadlocks en tiempo de ejecución:

- **Nodos:** procesos $P$ y recursos $R$.
- **Arcos:**
  - De $P$ a $R$ si $P$ *solicita* $R$.
  - De $R$ a $P$ si $P$ *adquirió* $R$.

> **Deadlock = ciclo en el grafo.**

<a id="tema-31"></a>

### 6.2 Prevención y detección

Los principales problemas que pueden surgir en sistemas concurrentes son:

- **Race condition:** resultado no determinista por accesos concurrentes sin sincronización.
- **Deadlock:** dos o más procesos se bloquean mutuamente esperando recursos que el otro tiene.
- **Starvation:** un proceso nunca obtiene el recurso que necesita porque otros siempre tienen prioridad.

Existen dos grandes estrategias para lidiar con ellos:

**Prevención:**
- Patrones de diseño y reglas de programación.
- Uso correcto de prioridades.
- Protocolos como la [herencia de prioridad](#inversion-de-prioridad) para limitar la inversión de prioridad.

**Detección:**
- Análisis estático o dinámico de programas.
- En tiempo de ejecución: de forma preventiva (antes que ocurra) o mediante recuperación (*deadlock recovery*).

---

<a id="inversion-de-prioridad"></a>

### 6.3 Inversión y herencia de prioridad

La **inversión de prioridad** (*priority inversion*) ocurre cuando un proceso de alta prioridad queda bloqueado porque necesita un recurso que tiene otro de menor prioridad. El problema se agrava si un tercer proceso de prioridad intermedia impide que el dueño del recurso ejecute y lo libere.

#### Ejemplo con tres procesos

Supongamos una sola CPU y planificación por prioridades con desalojo (*preemptive*). P1 tiene prioridad alta, P2 media y P3 baja. Solo P1 y P3 usan el mutex M.

| Paso | ¿Qué ocurre? | ¿Quién queda ejecutando? |
|---|---|---|
| 1 | P3 es el único proceso listo. Adquiere M y entra en su sección crítica. | P3 |
| 2 | P1 pasa a listo, desaloja a P3 e intenta adquirir M. Como M está ocupado, P1 se bloquea. | P3 |
| 3 | P2 pasa a listo y desaloja a P3 porque tiene mayor prioridad que él. | P2 |
| 4 | P2 termina. P3 retoma su sección crítica y libera M. P1 se desbloquea y desaloja a P3. | P1 |

**¿Dónde se ve la inversión?** En el paso 3, P2 retrasa a P1 aunque tiene menor prioridad y ni siquiera usa M. El scheduler elige a P2 porque P1 está bloqueado y, entre los procesos listos, P2 tiene mayor prioridad que P3. Si siguen llegando procesos de prioridad intermedia, la espera de P1 puede prolongarse indefinidamente.

#### ¿Cómo se limita la espera?

Con **herencia de prioridad** (*priority inheritance*), cuando P1 se bloquea en el paso 2, P3 hereda temporalmente la prioridad de P1. Así, cuando P2 pasa a listo, no puede desalojar a P3. Al liberar M, P3 recupera su prioridad original y P1 puede continuar.

P1 todavía debe esperar a que P3 termine su sección crítica. La herencia evita que P2 prolongue esa espera.

#### ¿En qué se diferencia del aging?

- **Aging.** Para combatir la inanición, aumenta gradualmente la prioridad de un proceso que lleva mucho tiempo esperando en la cola de listos.
- **Herencia de prioridad.** Eleva la prioridad del dueño del mutex en cuanto un proceso de mayor prioridad queda bloqueado por ese mutex. En el ejemplo, se eleva la prioridad de P3 aunque quien necesita avanzar es P1.

---

<a id="tema-32"></a>

## Resumen

| Concepto | Descripción |
|----------|-------------|
| **Condición de carrera** | Resultado no determinista por accesos concurrentes a estado compartido. |
| **Sección crítica** | Segmento de código que solo un proceso puede ejecutar a la vez. |
| **Exclusión mutua** | Garantía de que solo un proceso está en la sección crítica. |
| **TestAndSet (TAS)** | Instrucción atómica de HW: pone `1` y devuelve el valor anterior. |
| **Busy waiting** | Espera activa consumiendo CPU en un loop vacío. |
| **Spin lock** | Lock que usa espera activa mientras está ocupado. |
| **TASLock** | Spin lock implementado con TestAndSet. |
| **TTASLock** | Mejora del TASLock usando local spinning para reducir overhead. |
| **Wait-free** | Solución donde ningún proceso queda bloqueado esperando a otro. |
| **Semáforo** | Variable entera manipulada solo con `wait()` y `signal()`. |
| **Mutex** | Lock para exclusión mutua. Puede implementarse con un semáforo binario inicializado en `1`. |
| **Deadlock** | Dos o más procesos bloqueados mutuamente de forma indefinida. |
| **Starvation** | Un proceso nunca ejecuta por falta de recursos. |
| **Inversión de prioridad** | Un proceso de alta prioridad queda bloqueado por un recurso en manos de otro de menor prioridad. |
| **Herencia de prioridad** | El dueño del mutex hereda temporalmente la prioridad del proceso de mayor prioridad que espera por él. |
| **Condiciones de Coffman** | Las 4 condiciones necesarias para que exista un deadlock. |
| **Mutex reentrante** | Lock que permite ser adquirido múltiples veces por el mismo proceso. |
| **Solución de Peterson** | Algoritmo de exclusión mutua para dos procesos que usa indicadores de intención y una variable de turno. |
| **Pérdida de una notificación** | Una señal llega antes de que el proceso que la necesita se bloquee y se pierde. |
| **Monitor** | Abstracción que agrupa estado y operaciones que se ejecutan con exclusión mutua. |
| **Variable de condición** | Permite suspender un proceso dentro de un monitor y reanudarlo con una señal. |

---

<a id="referencias"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 4 sobre sincronización entre procesos.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulos 2, «Processes and Threads» y 6, «Deadlocks».
