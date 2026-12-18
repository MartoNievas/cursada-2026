# Ejemplos de sincronización entre procesos

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

## Índice de temas

- [1. Siempre los mismos problemas](#tema-1)
- [2. Turnos](#tema-2)
- [3. Razonamiento en paralelo](#tema-3)
- [4. Tipos de propiedades](#tema-4)
  - [4.1 Safety (Seguridad)](#tema-5)
  - [4.2 Liveness (Progreso)](#tema-6)
  - [4.3 Fairness (Equidad)](#tema-7)
- [5. Volvemos a turnos](#tema-8)
  - [5.1 Demostración por el absurdo (Safety)](#tema-9)
- [6. Rendezvous](#tema-10)
- [7. Modelo de proceso](#tema-11)
- [8. WAIT-FREEDOM](#tema-12)
- [9. Rendezvous: solución](#tema-13)
- [10. Formalizando](#tema-14)
- [11. Livelock](#tema-15)
- [12. Sección crítica de a M procesos (SCM)](#tema-16)
- [13. Lectores/Escritores](#tema-17)
  - [13.1 Solución con 2 semáforos y un contador](#tema-18)
  - [13.2 Problema: inanición de escritores](#tema-19)
- [14. Filósofos que cenan](#tema-20)
  - [14.1 Solución naive con semáforos](#tema-21)
  - [14.2 Resultado fundamental](#tema-22)
- [15. El Barbero](#tema-23)
  - [15.1 Solución](#tema-24)
- [16. Ejercicio de final sobre un contador compartido](#tema-25)
- [Resumen](#tema-26)
- [Referencias](#referencias)

---

<a id="tema-1"></a>

## 1. Siempre los mismos problemas

En muchas áreas de la computación hay problemas clásicos. Eso significa que aparecen un sinfín de veces bajo diferentes formas o apariencias, pero en esencia son los mismos problemas.

En el caso de la sincronización entre procesos también sucede que muchos de estos problemas nos suelen inducir a "soluciones" incorrectas.

<a id="tema-2"></a>

## 2. Turnos

Tenemos una serie de procesos ejecutando en simultáneo:

$$
P_i, \quad i \in [0 \dots N-1]
$$

* Cada proceso $P_i$ ejecuta una tarea $s_i$. Supongamos que consiste en imprimir: "Soy el proceso $i$".
* Qué queremos:
  * **Sí queremos:** Soy el proceso 0. ... Soy el proceso N-1.
  * **No queremos:** Soy el proceso 2. Soy el proceso 1. ... Soy el proceso N-1.

La mejor solución aquí es utilizar semáforos. Vamos con un pseudocódigo:

```c
semaphore sem[N];

proc init() {
  for (int i = 0; i < N; i++) {
    sem[i] = 0;
  }

  for (int i = 0; i < N; i++) {
    spawn P(i);
  }

  sem[0].signal();
}

proc P(int i) {
  sem[i].wait();
  printf("Soy el proceso %d\n", i);
  if (i + 1 < N) {
    sem[i + 1].signal();
  }
}
```

Por ejemplo, con tres procesos, aunque $P_2$ llegue primero a su `wait()`, espera a que $P_1$ le dé la señal. A su vez, $P_1$ espera la señal de $P_0$. La salida queda en orden 0, 1, 2.

Ahora la pregunta del millón: ¿es correcto este programa?

<a id="tema-3"></a>

## 3. Razonamiento en paralelo

En el caso de los programas en paralelo, la noción de "correcto" deja de ser unívoca para transformarse en un conjunto de propiedades que se plantean sobre toda la ejecución.

La manera de lidiar con la corrección de este tipo de sistemas suele ser:

* Plantear propiedades de **safety** (seguridad): que cosas malas, como los **deadlocks**, no sucedan.
* Plantear propiedades de **progreso** (o **liveness**): que las cosas buenas eventualmente pasen.

<a id="tema-4"></a>

## 4. Tipos de propiedades

Un contraejemplo común para demostrar que no se cumple alguna de las propiedades es dar una sucesión de pasos que muestre una ejecución del sistema que viola cierta propiedad.

<a id="tema-5"></a>

### 4.1 Safety (Seguridad)
Garantiza que **"nada malo sucederá"** durante la ejecución. Si esta propiedad se viola, el error ocurre en un instante específico de la ejecución y es irremediable.
* **Ejemplos:** Exclusión mutua (evitar que dos procesos entren a la misma sección crítica al mismo tiempo), evitar deadlocks, seguridad de memoria.

<a id="tema-6"></a>

### 4.2 Liveness (Progreso)
Hace referencia al conjunto de propiedades que un sistema debe satisfacer para garantizar que los procesos **avancen** en el tiempo (que "algo bueno eventualmente pase"). 
* **Fallas de liveness:** Ciclos infinitos, espera activa (*busy wait*), inanición (*starvation*). Por lo general, se caracterizan por un bajo rendimiento y pobre capacidad de respuesta.

<a id="tema-7"></a>

### 4.3 Fairness (Equidad)
La intuición de esta propiedad es que los procesos reciban su turno con infinita frecuencia.
* **Incondicional:** El proceso es ejecutado "regularmente" si está habilitado siempre.
* **Fuerte:** El proceso es ejecutado "regularmente" si está continuamente habilitado con infinita frecuencia.
* **Débil:** El proceso es ejecutado "regularmente" si está continuamente habilitado a partir de determinado momento.

---

<a id="tema-8"></a>

## 5. Volvemos a turnos

Ahora, con nuestras nuevas herramientas, podemos argumentar si la solución propuesta es correcta.

Primero formalicemos. Tenemos una serie de procesos ejecutando en simultáneo $P_i, i \in [0 \dots N-1]$ y cada proceso ejecuta una tarea $s_i$. Debemos asegurar la siguiente propiedad: las tareas $s_i$ se ejecutan en estricto orden: $s_0, s_1, \dots, s_{N-1}$.

<a id="tema-9"></a>

### 5.1 Demostración por el absurdo (Safety)

Supongamos que **no** se cumple la propiedad de orden. Esto implica que existen por lo menos dos índices $j, k \in [0 \dots N-1]$ tales que $k > j$, pero la tarea $s_k$ se ejecuta antes que la tarea $s_j$.

1. Para que el proceso $P_k$ pueda ejecutar su tarea $s_k$, primero debe superar con éxito la instrucción `sem[k].wait()`.
2. Esto significa que el valor del semáforo `sem[k]` debió ser mayor a 0 en ese instante.
3. Al observar el código, la única instrucción que puede incrementar `sem[k]` es `sem[k].signal()`, la cual es ejecutada exclusivamente por el proceso anterior $P_{k-1}$.
4. Dicha señal solo se envía **después** de que $P_{k-1}$ haya completado su propia tarea $s_{k-1}$. Por lo tanto, existe una dependencia causal: $s_{k-1}$ ocurre antes que $s_k$.
5. Aplicando este razonamiento de forma inductiva hacia atrás, para que $s_k$ ocurra, debieron ocurrir $s_{k-1}, s_{k-2}, \dots, s_{j+1}$ y, finalmente, $s_j$.

**Conclusión:** Hemos demostrado que $s_j$ debe ocurrir necesariamente antes que $s_k$. Esto contradice nuestra suposición inicial de que $s_k$ se ejecutaba antes que $s_j$. Al llegar a una contradicción, la premisa de que el orden puede violarse es falsa. Por lo tanto, la solución cumple con la propiedad de orden establecida.

---

<a id="tema-10"></a>

## 6. Rendezvous

Rendezvous (punto de encuentro) o barrera de sincronización es el siguiente problema:

Cada $P_i \in [0 \dots N-1]$ tiene que ejecutar $a(i)$ y luego $b(i)$, y se debe garantizar la propiedad de **BARRERA**:

La tarea $b(j)$ se ejecuta después de **todos** los $a(i)$.

Vamos con una solución incorrecta al problema:

```c
atomic<int> cant = 0;
semaphore barrera = 0;

proc P(i) {
  a(i);

  if (cant.getAndInc() < N-1) { 
    barrera.wait();
  } else {
    barrera.signal();
  } 
  b(i);
}
```

Con tres procesos, supongamos que $P_0$ y $P_1$ completan `a(i)` y se bloquean. Cuando $P_2$ completa su primera fase, emite una sola señal. Si esa señal libera a $P_0$, entonces $P_0$ y $P_2$ pueden ejecutar `b(i)`, pero $P_1$ queda bloqueado. La barrera respeta el orden entre las dos fases (*safety*) y falla en garantizar que todos pasen (*liveness*).

---

<a id="tema-11"></a>

## 7. Modelo de proceso

Para demostrar formalmente propiedades, podemos modelar el ciclo de vida de un proceso basándonos en la formalización de Nancy Lynch (*Distributed Algorithms*):

<p align="center">
  <img src="https://github.com/user-attachments/assets/1791ac24-014f-4cf1-94c3-05d4180a2f2c" alt="Modelo de proceso">
</p>

* **REM (Remainder):** El proceso ejecuta código local, sin interés en acceder a recursos compartidos. Corresponde a la sección restante.
* **TRY (Trying):** El proceso necesita entrar a la sección crítica y ejecuta el protocolo de entrada (espera su turno).
* **CRIT (Critical):** El proceso logró entrar y tiene acceso exclusivo al recurso compartido.
* **EXIT (Exit):** El proceso terminó de usar el recurso y ejecuta el protocolo de salida para liberar a otros.

Formalizando matemáticamente:

* **Estado Global ($\sigma$):** Es una función que mapea cada proceso a su estado actual.
  $$\sigma : [0 \dots N-1] \to \{ REM, TRY, CRIT, EXIT \}$$
* **Transición ($\xrightarrow{\ell}$):** Define cómo el sistema pasa de un estado a otro mediante una acción $\ell$.
  $$\sigma \xrightarrow{\ell} \sigma', \quad \ell \in \{rem, try, crit, exit\}$$
* **Ejecución ($\tau$):** Es la secuencia infinita de estados y transiciones que describen el historial del sistema.
  $$\tau = \sigma_0 \xrightarrow{\ell} \sigma_1 \xrightarrow{\ell} \sigma_2 \dots$$

<a id="tema-12"></a>

## 8. WAIT-FREEDOM

Todo proceso que intenta acceder a la sección crítica, en algún momento lo logra, cada vez que lo intenta. A esta propiedad se la llama **WAIT-FREEDOM**:

$$
\forall \tau. \forall k. \forall i. \tau_k(i) = TRY \Rightarrow \exists k' > k. \tau_{k'}(i) = CRIT
$$

En palabras simples, el sistema te garantiza matemáticamente que, en algún momento finito, vas a tener el recurso disponible. Nadie se queda tocando la puerta para siempre.

<a id="tema-13"></a>

## 9. Rendezvous: solución

La solución para una barrera de un solo uso es sacar el `else` de la solución original para que cada proceso le pase la señal al siguiente:

```c
atomic<int> cant = 0;
semaphore barrera = 0;

proc P(i) {
  a(i);
  
  if (cant.getAndInc() < N-1) {
    barrera.wait();
  }
  
  barrera.signal();
  
  b(i);
}
```

Si llegan en orden $P_0$, $P_1$, $P_2$, el último emite la primera señal. El proceso que se desbloquea emite otra señal para que el que todavía espera también pueda pasar. El orden en que ejecutan `b(i)` puede variar, porque todos ya completaron `a(i)`.

<a id="tema-14"></a>

## 10. Formalizando

El modelo de Lynch puede ayudar a formalizar algunas propiedades:

* **FAIRNESS:** Para toda ejecución $\tau$ y todo proceso $i$, si $i$ puede hacer una transición $\ell_i$ en una cantidad infinita de estados de $\tau$, entonces existe un $k$ tal que $\tau_k \xrightarrow{\ell_i} \tau_{k+1}$.
* **Exclusión mutua:** Para toda ejecución $\tau$ y estado $\tau_k$, no puede haber más de un proceso $i$ tal que $\tau_k(i) = CRIT$.
* **Progreso:** Para toda ejecución $\tau$ y estado $\tau_k$, si en $\tau_k$ hay un proceso $i$ en $TRY$ y ningún $i'$ en $CRIT$, entonces $\exists j > k$ tal que en el estado $\tau_j$ algún proceso $i'$ está en $CRIT$.

Predicados auxiliares:

* **Lograr entrar:**
  Def.: $IN(i) \equiv i \in TRY \Longrightarrow \Diamond i \in CRIT$
* **Salir:**
  Def.: $OUT(i) \equiv i \in CRIT \Longrightarrow \Diamond i \in REM$

<a id="tema-15"></a>

## 11. Livelock

El primo olvidado del deadlock. Un conjunto de procesos está en **Livelock** si estos continuamente cambian su estado en respuesta a los cambios de estado de los otros, sin avanzar realmente.

A diferencia del deadlock (donde los procesos se bloquean sin hacer nada), en el Livelock los procesos están activos pero su actividad no produce progreso útil.

**Ejemplo:** Queda poco espacio en disco. El proceso A detecta la situación y notifica al proceso B (bitácora del sistema). B registra el evento en disco, disminuye el espacio libre, lo que hace que A detecte la situación nuevamente y vuelva a notificar... indefinidamente.

<a id="tema-16"></a>

## 12. Sección crítica de a M procesos (SCM)

Generalización del problema de exclusión mutua: se permite que hasta $M \leq N$ procesos estén en la sección crítica simultáneamente. La propiedad a garantizar es:

$$
1) \quad \#\{i \mid \tau_k(i) = \text{CRIT}\} \leq M \quad \forall \tau, \forall k
$$

$$
2) \quad \forall i.\ \tau_k(i) = \text{TRY} \land \#\{j \mid \tau_k(j) = \text{CRIT}\} < M \Rightarrow \exists k' > k.\ \tau_{k'}(i) = \text{CRIT}
$$

La condición 1 es de safety (no más de M en $CRIT$) y la condición 2 es la de liveness (si hay lugar, quien espera entra). La solución es directa con un semáforo inicializado en M:

```c
semaphore sem = M;

proc P(i) {
  sem.wait();
  sc(i);
  sem.signal();
}
```

Cuando $M = 1$ se recupera el problema clásico de exclusión mutua.

<a id="tema-17"></a>

## 13. Lectores/Escritores

Problema clásico en bases de datos. Hay una variable compartida con dos tipos de acceso: los **escritores** necesitan acceso exclusivo (nadie más puede leer ni escribir), pero los **lectores** pueden leer simultáneamente entre sí.

La propiedad a garantizar es **SWMR** (Single-Writer / Multiple-Readers):

$$
\forall \tau, \forall k. \exists i. writer(i) \land \tau_k(i) = CRIT \Rightarrow \forall j \neq i. \tau_k(j) \neq CRIT
$$

Es decir: si hay un escritor en $CRIT$, nadie más puede estar en $CRIT$. La segunda condición es que si hay un lector en $CRIT$, todos los demás procesos en $CRIT$ también deben ser lectores.

<a id="tema-18"></a>

### 13.1 Solución con 2 semáforos y un contador

```c
semaphore wr = 1;
semaphore rd = 1;
int readers = 0;

proc writer(i) {
  wr.wait();
  write();
  wr.signal();
}

proc reader(i) {
  rd.wait();
  readers++;
  if (readers == 1) {
    wr.wait(); 
  }
  rd.signal();
  
  read();
  
  rd.wait();
  readers--;

  if (readers == 0) {
    wr.signal(); 
  }

  rd.signal();
}
```

El semáforo `rd` protege la variable `readers`. El primer lector que llega toma el semáforo `wr` bloqueando a los escritores; el último lector en salir lo libera.

<a id="tema-19"></a>

### 13.2 Problema: inanición de escritores

Esta solución **cumple SWMR** (safety) pero puede violar **STARVATION-FREEDOM**. Si siempre hay al menos un lector activo, los escritores nunca podrán acceder. Se dice que los lectores tienen prioridad implícita sobre los escritores. Por ejemplo, L1 empieza a leer y E1 pide escribir. Si L2 empieza a leer antes de que termine L1, y L3 entra antes de que termine L2, el contador puede mantenerse por encima de cero indefinidamente y E1 sigue esperando.

<a id="tema-20"></a>

## 14. Filósofos que cenan

Dijkstra, 1965. Hay 5 filósofos en una mesa circular, 5 platos de fideos y un tenedor entre cada par de platos adyacentes. Para comer, cada filósofo necesita los 2 tenedores que tiene a sus lados. El ciclo de vida de cada filósofo es:

```c
proc Filosofo(i) {
  while(true) {
    pensar();            
    tomar_tenedores(i);  
    comer();             
    soltar_tenedores(i); 
  }
}
```

Las propiedades a satisfacer son:

* **EXCL-FORK:** Los tenedores son de uso exclusivo (safety).
* **WAIT-FREEDOM:** No hay deadlock (liveness).
* **STARVATION-FREEDOM:** No hay inanición (liveness).
* **EAT:** Más de un filósofo puede estar comiendo a la vez, variante de **SCM** (liveness).

<a id="tema-21"></a>

### 14.1 Solución naive con semáforos

```c
#define izq(i) i
#define der(i) ((i + 1) % N)
semaphore tenedores[N] = 1;

void tomar_tenedores(int i) {
  tenedores[izq(i)].wait();
  tenedores[der(i)].wait();
}

void soltar_tenedores(int i) {
  tenedores[izq(i)].signal();
  tenedores[der(i)].signal();
}
```

Esta solución cumple **EXCL-FORK** pero falla en las demás propiedades. El problema de deadlock ocurre si todos los filósofos toman su tenedor izquierdo simultáneamente: cada uno queda esperando el derecho, que está tomado por su vecino, formando un ciclo de espera infinito.

| Propiedad | ¿Se cumple? |
| :---: | :---: |
| EXCL-FORK | SÍ |
| WAIT-FREEDOM | NO |
| STARVATION-FREEDOM | NO |
| EAT | NO |

<a id="tema-22"></a>

### 14.2 Resultado fundamental

Según Lynch (*Distributed Algorithms*, cap. 11), no existe ninguna solución simétrica al problema de los filósofos, es decir, no existe solución en la que todos los filósofos ejecuten exactamente el mismo código sin distinguirse de alguna manera.

<a id="tema-23"></a>

## 15. El Barbero

En una peluquería hay un único peluquero y dos salas: una de espera con N sillas y otra con la única silla de corte. El comportamiento es: 

* Cuando no hay clientes, el peluquero duerme.
* Cuando entra un cliente, si no hay lugar en la sala de espera, se va; si el peluquero está dormido, lo despierta.

<a id="tema-24"></a>

### 15.1 Solución

Se usan 2 semáforos y un objeto atómico:

```c
semaphore un_cliente = 0;
semaphore siguiente = 0;
atomic<int> clientes = 0;

void proc Peluquero() {
  while(true) {
    un_cliente.wait();
    siguiente.signal();
    cortar_pelo();
  }
}

void proc Cliente() {
  if (clientes.getAndInc() >= N + 1) {
    clientes.getAndDec();
    return;
  }
  
  un_cliente.signal();
  siguiente.wait();
  
  hacerse_cortar_el_pelo();
  
  clientes.getAndInc();
}
```

El semáforo `un_cliente` sincroniza la llegada de un cliente con el peluquero dormido. El semáforo `siguiente` sincroniza el momento en el que el peluquero está listo para atender con el momento en el que el cliente pasa a la silla. El contador atómico `clientes` controla la capacidad de la sala de espera.

<a id="tema-25"></a>

## 16. Ejercicio de final sobre un contador compartido

Dos hilos ejecutan `contador++` una vez cada uno. El contador empieza en 7. Suponemos que el incremento se descompone en lectura, suma y escritura.

| Paso | Hilo A | Hilo B | Contador compartido |
|---|---|---|---|
| 1 | Lee 7 | | 7 |
| 2 | | Lee 7 | 7 |
| 3 | Calcula 8 y escribe 8 | | 8 |
| 4 | | Calcula 8 y escribe 8 | 8 |

Se perdió un incremento. Incluso si se protege solo la escritura, ambos hilos pueden haber leído 7 antes de tomar el semáforo.

```text
mutex = Semaphore(1)       # Se inicializa una vez y se comparte.

# Cada hilo ejecuta
mutex.wait()
contador = contador + 1
mutex.signal()
```

El primer hilo escribe 8 antes de liberar el semáforo. El segundo lee 8 y escribe **9**, cualquiera sea el orden de entrada. Si el semáforo empezara en 0, ambos quedarían esperando porque ninguno podría alcanzar el primer `signal()`.

---

<a id="tema-26"></a>

## Resumen

Hasta ahora vimos problemas clásicos de sincronización, las propiedades que deben garantizar (safety, liveness, fairness) y cómo razonar formalmente sobre programas paralelos.

| Concepto | Descripción |
|----------|-------------|
| **Safety** | Garantiza que "nada malo sucederá" (ej. exclusión mutua). |
| **Liveness** | Garantiza que "algo bueno eventualmente pasará" (ej. progreso). |
| **Fairness** | Los procesos reciben su turno con infinita frecuencia. |
| **WAIT-FREEDOM** | Todo proceso que intenta entrar a la sección crítica, en algún momento lo logra. |
| **Rendezvous** | Barrera de sincronización: ningún $b(i)$ ocurre antes de que todos los $a(i)$ hayan ocurrido. |
| **Livelock** | Los procesos cambian de estado continuamente pero no progresan realmente. |
| **SCM** | Generalización de exclusión mutua: hasta $M$ procesos pueden estar en la sección crítica a la vez. |
| **Lectores/Escritores (SWMR)** | Un escritor requiere exclusión total; varios lectores pueden coexistir. |
| **Filósofos que cenan** | Problema clásico de deadlock por espera circular de recursos (tenedores). |
| **El Barbero** | Problema clásico de sincronización productor-consumidor con capacidad limitada. |

---

<a id="referencias"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 4 sobre sincronización entre procesos.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulos 2, «Processes and Threads» y 6, «Deadlocks».
