# Scheduling (Planificación de Procesos)

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

## Índice de temas

- [1. Introducción a la planificación](#tema-1)
  - [1.1 Estados de un proceso (repaso)](#tema-2)
  - [1.2 Scheduling, scheduler, política y algoritmo](#tema-3)
  - [1.3 Comportamiento de los procesos](#tema-4)
  - [1.4 Cuándo hacer scheduling](#tema-5)
  - [1.5 Objetivos generales de la planificación](#tema-6)
- [2. Scheduling en sistemas batch](#tema-7)
  - [Objetivos particulares](#tema-8)
  - [2.1 FCFS — First Come, First Served (FIFO)](#tema-9)
  - [2.2 SJF — Shortest Job First (Trabajo más corto primero)](#tema-10)
  - [2.3 SRTF — Shortest Remaining Time First (Menor tiempo restante primero)](#tema-11)
- [3. Scheduling en sistemas interactivos](#tema-12)
  - [Objetivos particulares](#tema-13)
  - [3.1 Round Robin (RR)](#tema-14)
  - [3.2 Scheduling por Prioridades](#tema-15)
  - [3.3 Múltiples colas con realimentación (Multilevel Feedback Queue, MLFQ)](#tema-16)
- [4. Scheduling en sistemas de tiempo real](#tema-17)
  - [Objetivos particulares](#tema-18)
  - [4.1 Earliest Deadline First (EDF)](#tema-19)
- [5. Política y mecanismo](#tema-20)
- [6. Temas complementarios](#tema-21)
  - [6.1 Scheduling en multiprocesadores (SMP)](#tema-22)
  - [6.2 NUMA — Non-Uniform Memory Access](#tema-23)
  - [6.3 El planificador CFS de Linux](#tema-24)
  - [6.4 Consideraciones Prácticas](#tema-25)
- [7. Comparación de algoritmos y fórmulas](#tema-26)
  - [7.1 Comparación de algoritmos](#tema-27)
  - [7.2 Resumen de fórmulas](#tema-28)
- [Resumen General](#tema-29)
- [Referencias](#tema-30)

---

<a id="tema-1"></a>

## 1. Introducción a la planificación

<a id="tema-2"></a>

### 1.1 Estados de un proceso (repaso)

Para entender cuándo interviene el scheduler, repasemos los estados de un proceso. Un proceso **listo** puede ejecutarse y espera un turno de CPU. Cuando el scheduler lo elige, pasa a **en ejecución**. Si tiene que esperar una operación de E/S u otro evento, pasa a **bloqueado** y vuelve a listo cuando se completa la espera. Si el scheduler lo desaloja, también vuelve a listo. Cuando finaliza, pasa a **terminado**.

Los estados y sus transiciones se desarrollan en la [Teo 1, Estados e implementación de los procesos](teo1-procesos-y-threads.md#3-estados-e-implementación-de-los-procesos).

<a id="tema-3"></a>

### 1.2 Scheduling, scheduler, política y algoritmo

Cuando varios procesos están **listos** (*ready*) y hay una CPU disponible, el sistema operativo debe elegir cuál se ejecuta a continuación.

- El **scheduling** (planificación) es la tarea de decidir qué proceso usa la CPU y cuándo.
- El **scheduler** (planificador) es el componente del kernel que toma esas decisiones.
- La **política de scheduling** establece las reglas que guían la decisión.
- El **algoritmo de scheduling** es el procedimiento que aplica esas reglas.

En **Round Robin**, la política da turnos de hasta un *quantum* a los procesos listos. Para aplicarla, el algoritmo elige el primero de la cola y, si sigue listo cuando vence su turno, lo coloca al final. Por eso se habla tanto de política Round Robin como de algoritmo Round Robin.

La elección de la política influye en el rendimiento del sistema, y algunos sistemas operativos ofrecen varias políticas configurables.

**El Scheduler**

El scheduler usa información sobre los procesos listos para decidir cuál pasa a **en ejecución**. Según la política, puede intervenir cuando el proceso que ocupa la CPU se bloquea o termina, cuando vence su turno o cuando otro proceso pasa a listo.

El scheduler busca repartir el tiempo de CPU de manera **justa** y aprovechar los recursos con **eficiencia**. Cada cambio de proceso tiene un costo. El kernel guarda el estado del proceso saliente, restaura el del entrante y, si cambia el espacio de direcciones, activa el mapa de memoria correspondiente. Si el proceso saliente estaba ejecutándose en modo usuario, primero se pasa a modo kernel. El tiempo dedicado a estas operaciones reduce el tiempo disponible para ejecutar los procesos. El mecanismo se desarrolla en la [Teo 1, Context switch](teo1-procesos-y-threads.md#44-context-switch-cambio-de-contexto).

La eficiencia también puede incluir el consumo de energía. En un teléfono, por ejemplo, el planificador puede tener en cuenta el costo energético de ejecutar una tarea en un núcleo u otro.

<a id="tema-4"></a>

### 1.3 Comportamiento de los procesos

Los procesos suelen alternar **ráfagas de CPU** con períodos de espera por **E/S**. Una ráfaga es el trabajo de CPU que un proceso realiza hasta que se bloquea o termina. Si vence su quantum, una misma ráfaga puede repartirse en varios turnos. El trabajo que la CPU realiza para iniciar o preparar una operación de E/S también cuenta como tiempo de CPU. Si la operación requiere esperar, el proceso pasa a **bloqueado** y la CPU queda disponible para otro proceso.

Un proceso **CPU-bound** suele tener ráfagas largas y pedir E/S con poca frecuencia. Un proceso **I/O-bound** suele tener ráfagas cortas y pedir E/S con frecuencia. La diferencia está en cuánto cómputo hace el proceso entre pedidos de E/S.

Por ejemplo, si un proceso que lee bloques de un archivo vuelve a **listo** y recibe CPU pronto, puede procesar el bloque y pedir el siguiente. Mientras espera esa lectura, otro proceso puede usar la CPU. La mezcla de cargas influye en qué política aprovecha mejor la CPU y los dispositivos de E/S.

#### Diagnóstico de rendimiento

Una máquina muestra las cinco CPU al 100 %. ¿Alcanza ese dato para comprar otra CPU? Conviene mirar **en qué se consume el tiempo** y medir el trabajo completado por segundo.

| Observación sostenida | Hipótesis y decisión |
|---|---|
| Hay hilos listos y los cinco ejecutan cálculos independientes. | Otro procesador puede aumentar la cantidad de trabajos terminados por segundo. |
| Cuatro hilos giran esperando el mismo lock. | Revisar la contención y cuánto dura la sección crítica. Otro hilo esperando aporta poco. |
| El kernel dedica gran parte del tiempo a copiar datos de dispositivos. | Evaluar DMA para liberar CPU durante las transferencias. |
| Hay CPU ociosas y muchas solicitudes pendientes en disco. | Medir la latencia y la cola del dispositivo antes de agregar CPU. |

Para comprobar la mejora, compará el rendimiento con la misma carga. Si interesa la experiencia de un usuario, medí también el tiempo de respuesta de su solicitud.

<a id="tema-5"></a>

### 1.4 Cuándo hacer scheduling

Un aspecto clave relacionado con el *scheduling* es cuándo tomar decisiones. Hay varias situaciones en las que se requiere tomar este tipo de decisiones.

1. Cuando se crea un nuevo proceso, se debe decidir si ejecutar el proceso hijo o el padre, ya que ambos procesos están en **ready**.

2. Se debe tomar una decisión de *scheduling* cuando un proceso termina. El control de la **CPU** debe pasar a algún otro que esté en la cola de **ready**. Si no hay ninguno, se ejecuta un proceso *idle*.

3. Cuando un proceso se bloquea por E/S, en un semáforo o por alguna otra razón, se debe tomar la decisión de qué otro proceso ejecutar, ya que de otra forma estaríamos perdiendo ciclos de **CPU** en no hacer nada.

4. Cuando ocurre una interrupción de E/S, si algún proceso estaba esperando este evento y se desbloquea, podemos tomar la decisión de cambiar a ese proceso, ya que podría tener mayor prioridad.

El algoritmo de *scheduling* puede ser **no apropiativo (Non-preemptive)** o **apropiativo (preemptive)**.

**Scheduling no apropiativo (Non-preemptive):** El algoritmo elige un proceso de la cola de **ready** y este conserva la **CPU** hasta que termina, se bloquea (por ejemplo, por E/S o al esperar a otro proceso en el problema de [productor-consumidor](teo2-ipc.md)) o la cede voluntariamente. Después de atender una interrupción de reloj, se reanuda el proceso que estaba ejecutándose. Si el planificador lo reemplaza mientras todavía puede ejecutarse, por ejemplo porque otro proceso de mayor prioridad pasó a **ready**, eso es un **desalojo**.

**Ventajas frente a preemptive:** Es muy simple de implementar. No requiere una interrupción de reloj, por lo que puede funcionar en sistemas más simples.

**Desventajas frente a preemptive:** Un proceso puede ocupar la CPU durante mucho tiempo si sigue ejecutándose sin bloquearse ni cederla a esto se lo conoce como **efecto convoy** típico del algoritmo de **FCFS** (explicado más adelante).

**Scheduling apropiativo (Preemptive):** Un algoritmo *preemptive* elige un proceso y lo deja ejecutarse por un máximo de algún tiempo fijo. Si todavía se está ejecutando al final del intervalo, es suspendido y el *scheduler* elige otro proceso para ejecutar. Para implementar esta opción, se requiere que el sistema tenga reloj, ya que precisamos de su interrupción para devolver el control al scheduler al final del intervalo.

**Ventajas frente a non-preemptive:** Es muy útil para kernels, sobre todo monolíticos, porque una mala implementación de un driver, por ejemplo, podría acaparar toda la **CPU** si el algoritmo es **non-preemptive**.

**Desventajas frente a non-preemptive:** No le damos garantía de continuidad a los procesos. Pierde en sistemas real-time. El overhead del context switch puede ser perjudicial si el intervalo de tiempo es demasiado corto. Además, requiere de interrupción de reloj para ser implementado.

> En la práctica, los schedulers modernos **combinan ambos enfoques**: usan desalojo por clock, pero también analizan la situación en cada syscall.

<a id="tema-6"></a>

### 1.5 Objetivos generales de la planificación

El diseño de un algoritmo de *scheduling* parte de los objetivos que debe cumplir. La **equidad**, el **cumplimiento de la política** y el **balance** son objetivos comunes a todos los entornos. En general cada categoría de algoritmos de *scheduling* tiene objetivos particulares, pero estos en particular son deseables es todos los escenarios.

- **Equidad (*fairness*).** Dar un servicio comparable a procesos equivalentes. La política puede dar un trato distinto a categorías con necesidades diferentes.
- **Cumplimiento de la política (*policy enforcement*).** Aplicar las reglas de planificación que establece el sistema. Por ejemplo, si el control de seguridad tiene prioridad sobre el cálculo de nóminas, el planificador debe respetarla aunque se retrase el cálculo.
- **Balance.** Mantener ocupados los recursos del sistema cuando hay trabajo disponible. Por ejemplo, la CPU puede ejecutar otro proceso mientras un dispositivo completa una operación de E/S.

Otro objetivo general es mantener ocupados todas las partes del sistema cuando sea posible, ya que esto implica que se realice más trabajo por segundo

---

<a id="tema-7"></a>

## 2. Scheduling en sistemas batch

En un sistema por lotes (*batch*), los trabajos se envían para que se ejecuten sin interacción con el usuario. Algunos ejemplos son el cálculo de intereses bancarios y las copias de seguridad nocturnas. Como estos trabajos pueden esperar más para recibir un turno de CPU, pueden usarse políticas sin desalojo o políticas con desalojo y quantums largos. Esto puede reducir la frecuencia de los cambios de contexto y el tiempo que la CPU dedica a ellos.

<a id="tema-8"></a>

### Objetivos particulares

- **Productividad (*throughput*).** Maximizar la cantidad de trabajos completados por unidad de tiempo, por ejemplo, por hora.
- **Tiempo de retorno (*turnaround time*).** Minimizar el tiempo transcurrido entre el envío de un trabajo al sistema y su finalización. Incluye la espera en cola, el tiempo de CPU y los períodos de bloqueo.
- **Utilización de la CPU.** Reducir el tiempo que la CPU permanece ociosa. Por ejemplo, mientras un trabajo espera una operación de E/S, la CPU puede ejecutar otro.

Estos objetivos pueden entrar en contradicción. Dar preferencia a los trabajos cortos puede aumentar la cantidad de trabajos completados en una hora. Si siguen llegando trabajos cortos, los largos pueden acumular mucha espera y tener un tiempo de retorno alto.

<a id="tema-9"></a>

### 2.1 FCFS — First Come, First Served (FIFO)

Es probablemente el algoritmo más simple, la idea del algoritmo es que a los procesos se les asigna **CPU** en el orden en que la solicitan. Consta de una sola cola de procesos en estado **ready**, cuando ingresa el primer proceso a la cola se le asigna **CPU** y se le permite ejecutarse todo lo que quiera, a medida que llegan otro procesos se colocan al final de la cola.
Cuando un proceso se bloquea se continúa con el siguiente en la fila, una vez que esta pasa nuevamente a **ready** se coloca al final de la fila.

**Fortalezas:** 
  - Fácil de entender y de ser implementado.
  - También es justo en el sentido de que el que llega antes se ejecuta primero.

**Debilidades:** No todo podía ser color de rosas, ¿no?
  - Sufre que lo que denominamos el **efecto convoy** el cual consiste en que uno o varios procesos largos hacen esperar al resto de los procesos en la cola de listos.

---

**Ejemplo FCFS**

Procesos con sus tiempos de llegada y burst:

| Proceso | Llegada | Burst |
|---------|---------|-------|
| P1 | 0 | 10 |
| P2 | 1 | 5 |
| P3 | 2 | 8 |

**Diagrama de Gantt:**

```
  0         10        15              23
  |─────────|─────────|───────────────|
  |   P1    |   P2    |      P3       |
  └─────────┴─────────┴───────────────┘
  0        10        15              23
```

**Cálculo:**

| Proceso | Llegada | Burst | Finalización | Turnaround | Waiting |
|---------|---------|-------|--------------|------------|---------|
| P1 | 0 | 10 | 10 | 10 - 0 = **10** | 10 - 10 = **0** |
| P2 | 1 | 5 | 15 | 15 - 1 = **14** | 14 - 5 = **9** |
| P3 | 2 | 8 | 23 | 23 - 2 = **21** | 21 - 8 = **13** |

- **Turnaround promedio:** (10 + 14 + 21) / 3 = **15 unidades**
- **Waiting time promedio:** (0 + 9 + 13) / 3 = **7.33 unidades**

**Efecto convoy.** P2 y P3 tienen ráfagas más cortas y esperan a que termine P1. Si P2 y P3 necesitan iniciar una operación de E/S después de su ráfaga, el dispositivo puede quedar ocioso mientras esperan la CPU.

<a id="tema-10"></a>

### 2.2 SJF — Shortest Job First (Trabajo más corto primero)

Este es otro algoritmo presente en sistemas *batch*, también *non-preemptive*. Asume que las ráfagas de **CPU** de cada proceso se conocen de antemano. La idea del algoritmo es dar la **CPU** al trabajo con la ráfaga más corta que está en ese instante en la cola de **ready**.

Notemos dos cosas del algoritmo:

1. Si dos trabajos tienen ráfagas de **CPU** de igual duración, se puede desempatar con **FCFS** y ejecutar primero el que llegó antes a la cola de **ready**.

2. Si todos los trabajos están listos al mismo tiempo, SJF minimiza el **turnaround promedio**. Si llegan en distintos momentos, esa garantía se pierde porque, al no contar con desalojo, SJF no puede cambiar a un trabajo más corto que acaba de entrar en la cola de **ready**.

**Problema de la predicción:** estimar la duración de las ráfagas de **CPU** de cada proceso. En sistemas *batch*, los trabajos repetitivos pueden tener duraciones más fáciles de estimar.

**Solución al problema de predicción:** usar el historial. El promedio exponencial (*exponential averaging*) combina la duración de la última ráfaga con la estimación anterior para predecir la siguiente.

---

**Ejemplo SJF (Non-preemptive)**

| Proceso | Llegada | Burst |
|---------|---------|-------|
| P1 | 0 | 7 |
| P2 | 2 | 4 |
| P3 | 4 | 1 |
| P4 | 5 | 4 |

**Razonamiento paso a paso:**
- t=0: Solo P1 disponible → ejecuta P1 (no puede elegir nada más)
- t=7: Disponibles: P2(4), P3(1), P4(4) → elige P3 (burst más corto = 1)
- t=8: Disponibles: P2(4), P4(4) → empate, elige P2 (llegó antes)
- t=12: Disponibles: P4(4) → ejecuta P4
- t=16: Fin

**Diagrama de Gantt:**

```
  0              7   8    12            16
  |──────────────|───|─────|────────────|
  |     P1       | P3|  P2 |     P4     |
  └──────────────┴───┴─────┴────────────┘
```

**Cálculo:**

| Proceso | Llegada | Burst | Inicio | Finalización | Turnaround | Waiting |
|---------|---------|-------|--------|--------------|------------|---------|
| P1 | 0 | 7 | 0 | 7 | 7 - 0 = **7** | 7 - 7 = **0** |
| P2 | 2 | 4 | 8 | 12 | 12 - 2 = **10** | 10 - 4 = **6** |
| P3 | 4 | 1 | 7 | 8 | 8 - 4 = **4** | 4 - 1 = **3** |
| P4 | 5 | 4 | 12 | 16 | 16 - 5 = **11** | 11 - 4 = **7** |

- **Turnaround promedio:** (7 + 10 + 4 + 11) / 4 = **8 unidades**
- **Waiting time promedio:** (0 + 6 + 3 + 7) / 4 = **4 unidades**

---

<a id="tema-11"></a>

### 2.3 SRTF — Shortest Remaining Time First (Menor tiempo restante primero)

SRTF es la variante con desalojo de SJF. Elige el proceso con menos tiempo de CPU restante en su ráfaga. Si pasa a **ready** un proceso cuya ráfaga es más corta que lo que le queda al proceso en ejecución, el scheduler desaloja al actual y ejecuta el nuevo.

Aquí también debemos conocer de antemano el tiempo de las ráfagas de **CPU** de los procesos, pero este algoritmo soluciona el problema de que todos los procesos deban estar en la cola de ready para que sea óptimo al permitir el desalojo siempre se ejecuta el que menos tiempo restante tiene.

**Ejemplo SRTF**

El mismo conjunto de procesos, pero ahora el scheduler puede desalojar si llega un proceso con burst más corto que el restante del actual.

| Proceso | Llegada | Burst |
|---------|---------|-------|
| P1 | 0 | 7 |
| P2 | 2 | 4 |
| P3 | 4 | 1 |
| P4 | 5 | 4 |

**Razonamiento paso a paso:**
- t=0: Llega P1(7) → ejecuta P1. Restante P1 = 7
- t=2: Llega P2(4). Restante P1 = 5. 4 < 5 → desaloja P1, ejecuta P2
- t=4: Llega P3(1). Restante P2 = 2. 1 < 2 → desaloja P2, ejecuta P3
- t=5: Llega P4(4). P3 aún tiene 0 restante (termina en t=5). Disponibles: P1(5), P2(2), P4(4). Elige P2(2)
- t=7: P2 termina. Disponibles: P1(5), P4(4). Elige P4(4)... espera, P1 restante=5, P4=4 → elige P4
- t=11: P4 termina. Solo P1(5) → ejecuta P1
- t=16: P1 termina

**Diagrama de Gantt:**

```
  0   2   4 5   7           11            16
  |───|───|─|───|────────────|─────────────|
  |P1 |P2 |P3|P2|    P4      |     P1      |
  └───┴───┴─┴───┴────────────┴─────────────┘
```

**Cálculo:**

| Proceso | Llegada | Burst | Finalización | Turnaround | Waiting |
|---------|---------|-------|--------------|------------|---------|
| P1 | 0 | 7 | 16 | 16 - 0 = **16** | 16 - 7 = **9** |
| P2 | 2 | 4 | 7 | 7 - 2 = **5** | 5 - 4 = **1** |
| P3 | 4 | 1 | 5 | 5 - 4 = **1** | 1 - 1 = **0** |
| P4 | 5 | 4 | 11 | 11 - 5 = **6** | 6 - 4 = **2** |

- **Turnaround promedio:** (16 + 5 + 1 + 6) / 4 = **7 unidades**
- **Waiting time promedio:** (9 + 1 + 0 + 2) / 4 = **3 unidades**

> SRTF logra menor turnaround y waiting que SJF non-preemptive, pero tiene mayor overhead por los context switches adicionales.

---

<a id="tema-12"></a>

## 3. Scheduling en sistemas interactivos

En un sistema interactivo, el usuario espera que sus acciones reciban una respuesta rápida, incluso cuando hay otras tareas en ejecución. El **desalojo** (*preemption*) permite que el planificador le quite la CPU a un proceso que sigue computando y le dé un turno a otro que está listo. Por ejemplo, una compilación puede seguir avanzando en segundo plano mientras el editor responde a las pulsaciones del teclado.

<a id="tema-13"></a>

### Objetivos particulares

- **Tiempo de respuesta (*response time*).** Reducir el tiempo entre una acción del usuario y la primera respuesta observable del sistema. Por ejemplo, al abrir un sitio web, importa cuánto tarda en aparecer el primer contenido.
- **Proporcionalidad (*proportionality*).** Dar una respuesta en un tiempo acorde con el esfuerzo que el usuario espera de la tarea. Por ejemplo, cerrar una ventana debería sentirse casi inmediato, mientras que el usuario espera que exportar un video lleve más tiempo.

<a id="tema-14"></a>

### 3.1 Round Robin (RR)

Es uno de los algoritmos más antiguos, simples y difundidos. La idea es asignarle a cada proceso el mismo intervalo máximo de tiempo, llamado **quantum**, durante el cual puede ejecutarse. Si al final del quantum el proceso sigue ejecutándose y hay otro listo, se lo desaloja, se lo coloca al final de la cola de **ready** y se le pasa la **CPU** al primero de la cola. Si termina o se bloquea por E/S antes de agotar el quantum, el siguiente proceso puede ejecutar en ese momento. Si el proceso se desbloquea más tarde, vuelve al final de la cola.

**Elección del quantum**

- **Quantum corto.** Los procesos reciben un turno antes, lo que favorece la respuesta interactiva. Si hay varios procesos listos, también hay más cambios de contexto. Cuanto más cuesta cada cambio en relación con el quantum, mayor es el porcentaje de tiempo que la CPU dedica a esos cambios.
- **Quantum largo.** Disminuyen los desalojos por vencimiento y el costo asociado. A cambio, un proceso que necesita poca CPU puede esperar detrás de varios que agotan su turno. Si las ráfagas terminan antes de agotar el quantum, el orden de ejecución coincide con FCFS para esa carga.

Por ejemplo, si un cambio de contexto cuesta **1 ms** y cada proceso agota un quantum de **4 ms**, la CPU dedica al cambio `1 / (4 + 1) = 20 %` del tiempo. Con un quantum de **100 ms**, el costo baja a cerca del **1 %**. Sin embargo, si hay 50 procesos listos y los primeros 49 agotan su turno, el último espera **4,9 segundos** solo por la ejecución de los anteriores, más el tiempo de los cambios de contexto.

Para elegir el quantum importan tanto el costo del cambio de contexto como la duración de las ráfagas. Un proceso que se bloquea antes de agotar su turno libera la CPU enseguida. Por eso, una carga con muchas ráfagas cortas puede producir pocos desalojos incluso con varios procesos listos.

---

**Ejemplo Round Robin (quantum = 4)**

| Proceso | Llegada | Burst |
|---------|---------|-------|
| P1 | 0 | 10 |
| P2 | 1 | 5 |
| P3 | 2 | 8 |

**Simulación paso a paso:**

Cola de listos (en orden de llegada):

- **t=0:** Cola = [P1]. Ejecuta P1 por 4 unidades.
- **t=4:** P1 usó 4 de 10 (restante: 6). Cola = [P2, P3, P1]. Ejecuta P2.
- **t=8:** P2 usó 4 de 5 (restante: 1). Cola = [P3, P1, P2]. Ejecuta P3.
- **t=12:** P3 usó 4 de 8 (restante: 4). Cola = [P1, P2, P3]. Ejecuta P1.
- **t=16:** P1 usó 4 de 6 (restante: 2). Cola = [P2, P3, P1]. Ejecuta P2.
- **t=17:** P2 usó 1 de 1 → **P2 termina**. Cola = [P3, P1]. Ejecuta P3.
- **t=21:** P3 usó 4 de 4 → **P3 termina**. Cola = [P1]. Ejecuta P1.
- **t=23:** P1 usó 2 de 2 → **P1 termina**.

**Diagrama de Gantt:**

```
  0       4       8       12      16 17    21    23
  |───────|───────|───────|───────|──|─────|─────|
  |   P1  |  P2   |   P3  |  P1   |P2| P3  |  P1 |
  └───────┴───────┴───────┴───────┴──┴─────┴─────┘
```

**Cálculo:**

| Proceso | Llegada | Burst | Finalización | Turnaround | Waiting |
|---------|---------|-------|--------------|------------|---------|
| P1 | 0 | 10 | 23 | 23 - 0 = **23** | 23 - 10 = **13** |
| P2 | 1 | 5 | 17 | 17 - 1 = **16** | 16 - 5 = **11** |
| P3 | 2 | 8 | 21 | 21 - 2 = **19** | 19 - 8 = **11** |

- **Turnaround promedio:** (23 + 16 + 19) / 3 = **19.33 unidades**
- **Waiting time promedio:** (13 + 11 + 11) / 3 = **11.67 unidades**

**Comparación con FCFS para los mismos procesos:**
- FCFS turnaround: 15.0 | RR turnaround: 19.33
- FCFS waiting: 7.33 | RR waiting: 11.67

> Round Robin tiene **peor turnaround** que FCFS (aquí), pero mucho mejor **tiempo de respuesta** para los procesos cortos: P2 empieza a ejecutar en t=4 en lugar de t=10.

---

**Ejemplo Round Robin con quantum = 2**

Mismo conjunto de procesos para mostrar el impacto del quantum:

| Proceso | Llegada | Burst |
|---------|---------|-------|
| P1 | 0 | 10 |
| P2 | 1 | 5 |
| P3 | 2 | 8 |

**Diagrama de Gantt (quantum = 2)**

Si un proceso llega justo cuando vence un turno, en este ejemplo se lo agrega a la cola antes de reinsertar al proceso desalojado. Así, en `t = 2` la cola queda `[P2, P3, P1]`.

```text
  0    2    4    6    8   10   12   14   15   17   19   21   23
  | P1 | P2 | P3 | P1 | P2 | P3 | P1 | P2 | P3 | P1 | P3 | P1 |
```

P2 empieza en `t = 2` y P3 en `t = 4`, dos y cuatro unidades antes que con quantum de 4, respectivamente. El diagrama pasa de 6 a 11 cambios entre procesos. Como el ejercicio supone que cada cambio cuesta cero unidades, ambos diagramas terminan en `t = 23`.

<a id="tema-15"></a>

### 3.2 Scheduling por Prioridades

**Idea:** asignar una **prioridad** a cada proceso. Cuando debe elegir, el scheduler toma un proceso **listo** de la prioridad más alta.

**Puede ser:**
- **Preemptive:** si llega un proceso de mayor prioridad, desaloja al actual
- **Non-preemptive:** el proceso de mayor prioridad corre hasta que se bloquea o termina

**Asignación de prioridades**

- **Estáticas.** Se asignan de antemano, por ejemplo, para dar prioridad a la reproducción de video frente a una tarea de fondo.
- **Dinámicas.** El sistema las ajusta durante la ejecución. Por ejemplo, puede favorecer a un proceso que se bloqueó tras usar solo una fracción de su quantum, para que pueda iniciar pronto su siguiente operación de E/S.

**Problema crítico: Inanición (Starvation)**
> Los procesos de mayor prioridad pueden demorar **indefinidamente** a los de menor prioridad, que nunca se ejecutan.

**Solución: Aging (envejecimiento)**
- Aumentar la prioridad de los procesos a medida que **envejecen** (más tiempo esperando = mayor prioridad)
- Puede evitar la inanición si el aumento permite que los procesos que esperan lleguen a competir por la CPU

> **Principio general:** cualquier esquema de prioridades **fijas** corre riesgo de inanición.

**Clases de prioridad con Round Robin**

Se puede agrupar a los procesos en clases de prioridad. El scheduler elige la clase de mayor prioridad que tenga procesos listos y aplica **Round Robin** dentro de ella. Cuando un proceso agota su quantum, vuelve al final de la cola de su clase.

Si una clase superior siempre tiene procesos listos, las inferiores pueden sufrir inanición. Además del *aging*, una política dinámica puede reducir la prioridad de los procesos a medida que consumen CPU, para darles una oportunidad a los que esperan.

---

**Ejemplo Scheduling por Prioridades (Non-preemptive)**

Convención: **menor número = mayor prioridad**

| Proceso | Llegada | Burst | Prioridad |
|---------|---------|-------|-----------|
| P1 | 0 | 10 | 3 |
| P2 | 0 | 1 | 1 |
| P3 | 0 | 2 | 4 |
| P4 | 0 | 1 | 5 |
| P5 | 0 | 5 | 2 |

Todos llegan en t=0. Orden de ejecución por prioridad: P2(1) → P5(2) → P1(3) → P3(4) → P4(5)

**Diagrama de Gantt:**

```
  0 1     6              16    18   19
  |─|─────|──────────────|─────|────|
  |P2| P5 |      P1      |  P3 | P4 |
  └─┴─────┴──────────────┴─────┴────┘
```

**Cálculo:**

| Proceso | Llegada | Burst | Prioridad | Finalización | Turnaround | Waiting |
|---------|---------|-------|-----------|--------------|------------|---------|
| P1 | 0 | 10 | 3 | 16 | 16 | 6 |
| P2 | 0 | 1 | 1 | 1 | 1 | 0 |
| P3 | 0 | 2 | 4 | 18 | 18 | 16 |
| P4 | 0 | 1 | 5 | 19 | 19 | 18 |
| P5 | 0 | 5 | 2 | 6 | 6 | 1 |

- **Turnaround promedio:** (16 + 1 + 18 + 19 + 6) / 5 = **12 unidades**
- **Waiting time promedio:** (6 + 0 + 16 + 18 + 1) / 5 = **8.2 unidades**

**Observación:** P3 y P4 (baja prioridad) tienen tiempos de espera muy altos. Si continuamente llegaran procesos de alta prioridad, nunca ejecutarían → inanición.

<a id="tema-16"></a>

### 3.3 Múltiples colas con realimentación (Multilevel Feedback Queue, MLFQ)

El algoritmo surge para reducir el costo de los cambios de proceso en **CTSS** sin empeorar el tiempo de respuesta de los procesos interactivos. Como solo podía mantener un proceso de usuario en memoria, cambiar de proceso implicaba hacer *swapping* a disco. Para reducir la frecuencia de esos cambios, CTSS daba turnos más largos a los procesos que consumían toda su cuota de CPU y mantenía turnos cortos en las colas de mayor prioridad.

**Problema:** el algoritmo tiene un potencial problema el cual es **starvation** que consiste en que constantemente lleguen procesos de máxima prioridad y deje si **CPU** a los procesos de menor prioridad

**Solución:** la solución al problema planteado anteriormente se conoce como **aging** que consiste en subir de prioridad a los procesos que más tiempo llevan en la cola de **ready** para evitar que se queden sin **CPU**

**Ejemplo clásico:** colas con 1, 2, 4, 8 quanta c/u.

```
Cola 1 (prioridad máxima): quantum = 1  ← procesos interactivos, nueva llegada
Cola 2: quantum = 2
Cola 3: quantum = 4
Cola 4: quantum = 8  ← procesos de cómputo largo
```

**Reglas:**

1. La prioridad la tiene siempre la cola con **menos quanta** (cola 1 primero)
2. Cuando a un proceso **no le alcanza** su cuota de CPU, pasa a la cola siguiente (disminuye su prioridad, pero recibe más tiempo en el próximo turno)
3. Un proceso que termina de hacer E/S **vuelve a la cola de máxima prioridad** (se supone que volverá a ser interactivo)

**Objetivo:** minimizar el tiempo de respuesta para procesos interactivos, suponiendo que los cómputos largos son menos sensibles a demoras.

---

**Ejemplo Múltiples Colas (quantum inicial = 2, luego 4, luego 8)**

| Proceso | Llegada | Burst |
|---------|---------|-------|
| P1 | 0 | 10 |
| P2 | 0 | 3 |
| P3 | 0 | 6 |

**Simulación:**
- t=0: P1, P2, P3 en cola Q1 (quantum=2)
- t=0-2: ejecuta P1. Usó 2 de 10. Pasa a Q2 (quantum=4). Restante P1=8
- t=2-4: ejecuta P2. Usó 2 de 3. Pasa a Q2. Restante P2=1
- t=4-6: ejecuta P3. Usó 2 de 6. Pasa a Q2. Restante P3=4
- Q1 vacía, pasamos a Q2
- t=6-10: ejecuta P1 (quantum=4). Usó 4 de 8. Pasa a Q3. Restante P1=4
- t=10-11: ejecuta P2 (quantum=4, pero solo le falta 1). **P2 termina**
- t=11-15: ejecuta P3 (quantum=4). Usó 4 de 4. **P3 termina**
- Q2 vacía, pasamos a Q3
- t=15-19: ejecuta P1 (quantum=8, pero solo le falta 4). **P1 termina**

**Diagrama de Gantt:**

```
  0   2   4   6       10  11      15          19
  |───|───|───|───────|───|───────|───────────|
  |P1 |P2 |P3 |  P1   |P2 |  P3  |    P1     |
  |Q1 |Q1 |Q1 |  Q2   |Q2 |  Q2  |    Q3     |
  └───┴───┴───┴───────┴───┴───────┴───────────┘
```

**Cálculo:**

| Proceso | Llegada | Burst | Finalización | Turnaround | Waiting |
|---------|---------|-------|--------------|------------|---------|
| P1 | 0 | 10 | 19 | **19** | **9** |
| P2 | 0 | 3 | 11 | **11** | **8** |
| P3 | 0 | 6 | 15 | **15** | **9** |

- **Turnaround promedio:** (19 + 11 + 15) / 3 = **15 unidades**
- **Waiting time promedio:** (9 + 8 + 9) / 3 = **8.67 unidades**

---

<a id="tema-17"></a>

## 4. Scheduling en sistemas de tiempo real

En los **sistemas de tiempo real** (*real-time*), las tareas tienen plazos (*deadlines*). Es tentador pensar que el **desalojo** siempre hace falta para cumplirlos. Sin embargo, en un sistema dedicado, las tareas se conocen de antemano y pueden diseñarse para hacer un trabajo breve y bloquearse. Por ejemplo, una tarea puede leer un sensor, actualizar un controlador y esperar hasta la próxima lectura. Una política sin desalojo puede ser suficiente si todas las tareas cumplen sus plazos aun cuando deban esperar a que otra libere la CPU.

En un sistema interactivo de propósito general, una aplicación puede seguir computando durante mucho tiempo sin ceder la CPU. El desalojo permite que otros procesos listos, como los que atienden una acción del usuario, reciban un turno.

Los sistemas de tiempo real se usan, por ejemplo, en el control de vuelo, las plantas industriales y los dispositivos médicos. En esas aplicaciones, completar una tarea después de su plazo puede tener consecuencias graves.

Podemos categorizar a los sistemas de tiempo real en dos grupos:

1. **Hard real-time:** los plazos deben cumplirse sí o sí.
2. **Soft real-time:** perder un plazo ocasional es indeseable, pero tolerable.

En ambos casos, el programa puede dividirse en tareas cuyo comportamiento y tiempo de ejecución sean lo más previsibles posible. Cuando se activa una tarea, por ejemplo a raíz de un evento externo, el *scheduler* debe planificarla de manera que pueda cumplir su plazo.

Podemos clasificar los eventos de tiempo real de la siguiente manera:

1. **Periódicos:** ocurren a intervalos regulares.
2. **Aperiódicos:** ocurren sin un período fijo.

Por último, podemos clasificar los algoritmos de planificación de tiempo real de la siguiente manera:

1. **Estáticos:** fijan el plan antes de que el sistema comience a ejecutarse, a partir de información conocida de antemano, como los tiempos de ejecución y los plazos.
2. **Dinámicos:** toman decisiones durante la ejecución. Por ejemplo, EDF puede cambiar qué instancia ejecuta cuando queda lista otra con un plazo más próximo.

<a id="tema-18"></a>

### Objetivos particulares

- **Cumplir los plazos.** Si un resultado llega tarde, puede perder utilidad. Según la aplicación, el sistema puede descartar ese resultado o decidir si vale la pena seguir ejecutando la instancia.
- **Previsibilidad.** Buscamos que las tareas respondan con regularidad. Por ejemplo, una tarea de audio debe entregar bloques a intervalos regulares para evitar cortes en la reproducción.

<a id="tema-19"></a>

### 4.1 Earliest Deadline First (EDF)

- Ejecuta la instancia lista con el **deadline absoluto más próximo**.
- En una sola CPU, con tareas independientes y desalojo permitido, EDF puede cumplir todos los plazos si existe una planificación que los cumpla bajo esas condiciones.

---

**Ejemplo EDF**

| Tarea | Período | Tiempo de ejecución | Deadline |
|-------|---------|---------------------|----------|
| T1 | 20 | 3 | 20 |
| T2 | 5 | 2 | 5 |
| T3 | 10 | 2 | 10 |

**Ejecución:**
- t=0: T1(deadline=20), T2(deadline=5), T3(deadline=10). Menor deadline = T2 → ejecuta T2
- t=2: T2 termina su instancia. T1(deadline=20), T3(deadline=10). Menor = T3 → ejecuta T3
- t=4: T3 termina. Solo T1(deadline=20). Ejecuta T1.
- t=5: Nueva instancia T2(deadline=10). T1 restante=2, deadline=20. T2 deadline=10 < 20 → desaloja T1, ejecuta T2
- t=7: T2 termina. T1 restante=2. Ejecuta T1.
- t=9: T1 termina su primera instancia.

**Diagrama de Gantt:**

```text
  0    2    4    5    7    9
  | T2 | T3 | T1 | T2 | T1 |
```

---

<a id="tema-20"></a>

## 5. Política y mecanismo

Hasta aquí vimos cómo el *scheduler* decide qué proceso recibe la **CPU**. A veces, un proceso tiene varios hijos bajo su control y sabe que el trabajo de uno de ellos es más urgente que el de los demás. Si el scheduler desconoce esa información, puede elegir un orden que retrase el trabajo más urgente.

Una forma de resolverlo es separar el **mecanismo de scheduling** de la **política de scheduling**. El mecanismo está en el kernel y se encarga de elegir y ejecutar un proceso según ciertos parámetros. La política define qué trato debe recibir cada proceso. Por ejemplo, el padre puede indicar qué hijo debería tener mayor prioridad, dentro de los límites que impone el sistema operativo. El scheduler usa esa prioridad al decidir a quién darle la **CPU**.

---

<a id="tema-21"></a>

## 6. Temas complementarios

<a id="tema-22"></a>

### 6.1 Scheduling en multiprocesadores (SMP)

En sistemas con múltiples CPUs, el scheduling es un problema diferente.

**El problema del caché:**
- Si un proceso migra de CPU, llega con el **caché vacío** en la nueva CPU
- El tiempo de ejecución aumenta significativamente (cache miss)
- Esto puede negar los beneficios de distribuir la carga

**Afinidad al procesador (Processor Affinity):**
- Intentar que cada proceso use **siempre el mismo procesador**
- **Afinidad dura:** garantizado (el proceso NUNCA migra)
- **Afinidad blanda:** se intenta, pero puede migrar si es necesario

**Balanceo de carga:**
- **Push migration:** un proceso periódicamente verifica la carga y *empuja* procesos desde CPUs sobrecargadas a CPUs ociosas
- **Pull migration:** una CPU ociosa *jala* un proceso de una CPU ocupada

<a id="tema-23"></a>

### 6.2 NUMA — Non-Uniform Memory Access

En sistemas con múltiples procesadores, la memoria puede no ser uniforme:

```
┌─────────────────────────────────────────────┐
│                  Computadora                │
│  ┌────────────────┐     ┌────────────────┐  │
│  │      CPU       │     │      CPU       │  │
│  │       ↓        │     │       ↓        │  │
│  │  fast access   │     │  fast access   │  │
│  │       ↓        │  slow access         │  │
│  │    memoria     │ ←──────────────────> │  │
│  │                │     │    memoria     │  │
│  └────────────────┘     └────────────────┘  │
└─────────────────────────────────────────────┘
```

- Cada CPU accede a su memoria local **rápido**
- El acceso a la memoria de otra CPU es **más lento**
- El scheduler debe tener en cuenta dónde vive la memoria de cada proceso y asignarlo a la CPU correcta

<a id="tema-24"></a>

### 6.3 El planificador CFS de Linux

El **CFS** (Completely Fair Scheduler) es el scheduler estándar de Linux desde 2007. Implementa una forma de Round Robin equitativo usando una estructura de datos eficiente.

**vruntime (Virtual Runtime)**

Cada proceso tiene un atributo llamado **vruntime**: cuánto tiempo de CPU "virtual" ha consumido. El proceso con **menor vruntime** es el que más necesita CPU y ejecuta primero.

**Árbol Rojo-Negro**

Los procesos listos se organizan en un **árbol rojo-negro** (balanced binary search tree) con clave = vruntime:

```
                    T0 (vruntime medio)
                   /                  \
              T1 (menor)          T2 (mayor)
             /         \         /         \
           T3           T4     T5           T6
          /            /      \
        T7            T8      T9

← menor vruntime              mayor vruntime →
(ejecutar primero)            (puede esperar)
```

- El nodo más a la **izquierda** (menor vruntime) = próximo proceso a ejecutar
- Es el proceso que ha recibido **menos tiempo de CPU** proporcionalmente
- Linux cachea el nodo más a la izquierda en `rb_leftmost` para acceso O(1)

**Funcionamiento**

1. El proceso con menor `vruntime` ejecuta
2. Mientras ejecuta, su `vruntime` aumenta
3. Eventualmente, otro proceso tiene menor `vruntime` → context switch
4. Los procesos con alta prioridad tienen su `vruntime` incrementado más lento (reciben más CPU)

<a id="tema-25"></a>

### 6.4 Consideraciones Prácticas

**Fairness: ¿entre procesos o usuarios?**

Un usuario puede tener varios procesos. ¿El scheduling debe ser equitativo entre **procesos** o entre **usuarios**? Si el usuario A tiene 10 procesos y el usuario B tiene 1, ¿el usuario A recibe 10 veces más CPU?

**Procesos hijos**

Si un proceso lanza muchos procesos hijos, ¿cuentan como parte de la cuota del padre? ¿Heredan su prioridad?

**Procesos CPU-intensivos**

Si un proceso consume mucha CPU, ¿lo priorizo (tiene trabajo) o lo castigo (está abusando del sistema)? Tal vez haya usuarios hostiles intentando hacer un ataque de denegación de servicio.

**Heurísticas útiles**

- Si un proceso **abre una terminal**, muy probablemente va a volverse interactivo → darle mayor prioridad
- Se puede usar **análisis estático** para predecir comportamiento
- Los procesos que hacen E/S frecuente son "buenos compañeros" y suelen recibir crédito extra

**Cómo se evalúa un scheduler en la práctica**

- **Modelos matemáticos:** basados en teoría de colas
- **Simulación:** con trazas de carga real o benchmarks estandarizados
- **Prueba en producción:** prueba/error/corrección, ajustando a medida que cambian los patrones de uso

---

<a id="tema-26"></a>

## 7. Comparación de algoritmos y fórmulas

<a id="tema-27"></a>

### 7.1 Comparación de algoritmos

**Resumen numérico**

Usando el ejemplo: P1(burst=10), P2(burst=5), P3(burst=8), todos con llegada ≈ 0:

| Algoritmo | Turnaround Promedio | Waiting Promedio | Respuesta |
|-----------|--------------------|--------------------|-----------|
| FCFS | 15.0 | 7.33 | Malo |
| SJF (NP) | 11.0 | 4.33 | Bueno |
| RR (q=4) | 19.33 | 11.67 | Muy bueno |
| Prioridades (NP) | Variable | Variable | Puede ser malo |

**Tabla de características**

| Algoritmo | Preemptive | Starvation | Overhead | Mejor para |
|-----------|-----------|------------|----------|------------|
| **FCFS** | No | No | Muy bajo | Sistemas simples, batch |
| **SJF** | Opcional | Sí | Bajo-medio | Batch, throughput |
| **Prioridades** | Opcional | Sí (sin aging) | Bajo-medio | Sistemas con clases de procesos |
| **Round Robin** | Sí | No | Medio | Sistemas interactivos, tiempo compartido |
| **Múlt. Colas** | Sí | Posible | Medio-alto | Sistemas de propósito general |
| **EDF** | Sí | No | Alto | Tiempo real |

<a id="tema-28"></a>

### 7.2 Resumen de fórmulas

**Métricas clave**

Para comparar algoritmos usaremos:

- **Tiempo de llegada (arrival time):** cuándo llega el proceso al sistema
- **Tiempo de burst (burst time):** cuánto tiempo de CPU requiere una ráfaga
- **Tiempo de finalización (completion time):** cuándo termina
- **Turnaround time:** `completion time - arrival time` (tiempo total en el sistema)
- **Waiting time:** suma de los intervalos en estado **listo**. En los ejercicios de una sola ráfaga sin bloqueos, equivale a `turnaround time - burst time`.
- **Response time:** tiempo hasta la primera respuesta (útil para sistemas interactivos)

| Métrica | Fórmula |
|---------|---------|
| **Turnaround time** | `completion_time - arrival_time` |
| **Waiting time** | Suma de los intervalos en estado **listo**. En una sola ráfaga sin bloqueos, `turnaround_time - burst_time`. |
| **Response time** | `first_execution_time - arrival_time` |
| **Turnaround promedio** | `Σ turnaround_i / n` |
| **Waiting promedio** | `Σ waiting_i / n` |
| **CPU utilization** | `tiempo_útil / tiempo_total × 100%` |
| **Throughput** | `procesos_completados / unidad_de_tiempo` |

---

<a id="tema-29"></a>

## Resumen General

| Concepto | Descripción |
|----------|-------------|
| **Scheduler** | Componente del kernel que decide qué proceso ejecuta |
| **Preemptive** | El SO puede desalojar un proceso en cualquier momento |
| **Quantum** | Tiempo máximo de CPU antes del próximo context switch |
| **FCFS** | Primero en llegar, primero atendido. Simple pero injusto con procesos cortos |
| **SJF** | El más corto ejecuta primero. Óptimo en teoría, difícil de implementar |
| **Prioridades** | Procesos con mayor prioridad van primero. Riesgo de inanición |
| **Round Robin** | Quantum equitativo para todos. Estándar en sistemas interactivos |
| **Múltiples colas** | Combina prioridades con quantum variable. Más sofisticado |
| **EDF** | El de deadline más cercano primero. Para tiempo real |
| **Inanición** | Un proceso nunca ejecuta porque siempre hay otros de mayor prioridad |
| **Aging** | Aumentar prioridad con el tiempo para evitar inanición |
| **Afinidad** | Preferir que un proceso use siempre el mismo procesador (caché) |
| **CFS** | Completely Fair Scheduler de Linux, usa árbol rojo-negro con vruntime |

---

<a id="tema-30"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 3 sobre planificación de procesos.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulo 2, «Processes and Threads», sección 2.5.
