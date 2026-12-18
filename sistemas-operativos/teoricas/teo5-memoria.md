# Administración de Memoria

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

La administración de memoria presenta una serie de problemas, los cuales son los siguientes:

- Cómo nos aseguramos de que un proceso no lea los datos de otro.
- Cómo sabemos qué pedazos de memoria tenemos libres y en dónde conviene ubicar un programa.

Más concretamente, estos problemas son conocidos como:

- **Reubicación** (cambio de contexto, swapping).
- **Protección** (memoria privada de los procesos).
- **Manejo del espacio libre** (evitando la fragmentación).

Vamos de cabeza con esta última.

---

## Índice de temas

- [1. Espacios de direcciones](#tema-1)
  - [1.1 Fragmentación de Memoria](#tema-2)
  - [1.2 Organización de Memoria](#tema-3)
  - [1.3 Swapping](#tema-4)
  - [1.4 Gestión de la memoria libre](#tema-5)
- [2. Memoria Virtual](#tema-6)
  - [2.1 Paginación](#tema-7)
  - [2.2 Tablas de páginas](#tema-8)
  - [2.3 Memoria Asociativa (TLB)](#tema-9)
  - [2.4 Tablas de páginas multinivel](#tema-10)
- [3. Algoritmos de Reemplazo de Páginas](#tema-11)
  - [3.1 Óptimo (OPT)](#tema-12)
  - [3.2 NRU (Not Recently Used)](#tema-13)
  - [3.3 FIFO (First In, First Out)](#tema-14)
  - [3.4 FIFO Mejorado (Second Chance / Reloj)](#tema-15)
  - [3.5 LRU (Least Recently Used)](#tema-16)
  - [3.6 Comparación General](#tema-17)
- [4. Diseño de sistemas de paginación](#tema-18)
  - [4.1 Ámbito de reemplazo](#tema-19)
  - [4.2 Thrashing](#tema-20)
  - [4.3 Copy-on-Write](#tema-21)
  - [4.4 Control de carga](#tema-22)
  - [4.5 Política de limpieza](#tema-23)
- [5. Implementación de la paginación](#tema-24)
  - [5.1 Manejo del page fault](#tema-25)
  - [5.2 Carga por adelantado](#tema-26)
  - [5.3 Páginas especiales y no swappeables](#tema-27)
- [6. Segmentación](#tema-28)
  - [6.1 Concepto y Propiedades de la Segmentación](#tema-29)
  - [6.2 Segmentación Paginada](#tema-30)
  - [6.3 Mecanismo de Hardware y Protección (Arquitectura Intel/Pentium)](#tema-31)
  - [6.4 Comparación: Segmentación vs. Paginación](#tema-32)
- [7. API de administración de memoria en POSIX / C](#tema-33)
- [Resumen](#tema-34)
- [Referencias](#referencias)

---

<a id="tema-1"></a>

## 1. Espacios de direcciones

Un espacio de direcciones es el conjunto de direcciones que un proceso puede usar para direccionar memoria. Así como el proceso abstrae a la **CPU** física, el *address space* abstrae la memoria física, permitiendo que cada proceso tenga su propio espacio privado.

<a id="tema-2"></a>

### 1.1 Fragmentación de Memoria

La fragmentación es un problema ya que podría generar situaciones donde tenemos suficiente memoria para atender una solicitud, pero no es continua. Esto, con el tiempo, puede volverse muy grave, ya que básicamente se nos licuan los recursos del **SO**.

Una alternativa sería compactar, pero esto requiere reubicación, la cual es muy costosa en tiempo y en un **SO** RT es imposible.

En general tenemos 2 tipos de fragmentación:

| Tipo | Descripción |
|------|-------------|
| **Fragmentación Externa** | Existe suficiente espacio de memoria total pero no es continuo. |
| **Fragmentación Interna** | Se asigna un bloque más grande de lo necesario, desperdiciando parte del mismo. |

Uno de los primeros enfoques realistas, el cual es muy usado, consiste en organizar la memoria de la siguiente manera.

<a id="tema-3"></a>

### 1.2 Organización de Memoria

<p align="center">
  <img src="https://github.com/user-attachments/assets/84d9997d-19f2-41fd-a106-c0c210b3fa83" alt="Organización de memoria">
</p>

Esta organización se relaciona estrechamente con la fragmentación debido a que:

1. **Crecimiento opuesto:** El **Heap** crece hacia direcciones más altas y el **Stack** hacia direcciones más bajas, aprovechando mejor el espacio libre central.
2. **Fragmentación en el Heap:** La fragmentación ocurre principalmente dentro del **Heap**.
3. **Memoria Virtual:** Lo que vemos en la imagen no es más que una ilusión del **SO** hacia cada proceso. El proceso cree que tiene todo ese espacio continuo para él solo, pero en la memoria física real, esos pedazos (páginas) pueden estar separados.

<a id="tema-4"></a>

### 1.3 Swapping

En sistemas reales, la **RAM** total requerida por todos los procesos suele superar a la memoria física disponible. Para manejar esta sobrecarga se suele usar lo que se conoce como **swapping**, esta estrategia consiste en traer los procesos desde disco a la **RAM**, ejecutarlos un tiempo y luego devolverlos a disco/SSD cuando están inactivos.

Esta estrategia tiene un inconveniente al entrar y salir procesos de memoria mediante swapping, se van generando huecos de memoria libre, eso genera fragmentación de la misma.

Una posible solución sería juntar todo en un único hueco grande moviendo todos los procesos hacia abajo, casi nunca se hace porque consume demasiado tiempo de **CPU**.

<a id="tema-5"></a>

### 1.4 Gestión de la memoria libre

A continuación vamos a ver distintos métodos de organización de memoria. Para esta explicación me voy a basar en el libro **Modern Operating Systems, Andrew S. Tanenbaum** junto con las teóricas de la materia.

**Gestión de Memoria con Bitmaps**

Con un bitmap, la memoria se divide en unidades de asignación tan pequeñas como unas pocas palabras o tan grandes como varios **KB**. A cada unidad le corresponde un bit en el bitmap: `0` si está libre, `1` si está ocupada.

<p align="center">
  <img src="https://github.com/user-attachments/assets/a4f5063a-074b-43e7-b03d-957adc0f6816" alt="Representación de un bitmap">
</p>

- **a)** Una parte de la memoria con cinco procesos y tres huecos. Las marcas (*ticks*) muestran las unidades de asignación. Las regiones sombreadas están libres.
- **b)** El mapa de bits correspondiente.
- **c)** La misma información representada como una lista.

El tamaño de la unidad de asignación es una cuestión de diseño importante. Con unidades de 4 bytes, una memoria de **32n** bits usará **n** bits del mapa (solo el 1/32 del total). Si la unidad es muy grande, el bitmap es más pequeño pero puede desperdiciar memoria apreciable.

> **Problema principal:** cuando se debe alojar un proceso de $k$ unidades, el gestor debe buscar en el bitmap una secuencia de $k$ bits libres consecutivos, lo cual es una operación lenta.

**Gestión de Memoria con Listas Enlazadas**

Otra forma de llevar registro de la memoria es mantener una lista enlazada de segmentos asignados y libres, donde cada segmento contiene un proceso o un hueco vacío entre dos procesos.

La lista se mantiene ordenada por dirección, lo que facilita la actualización cuando un proceso termina o es movido al disco. Un proceso que termina normalmente tiene dos vecinos (procesos o huecos), dando lugar a las 4 combinaciones de la imagen.

<p align="center">
  <img src="https://github.com/user-attachments/assets/8e0c6061-f0cc-458f-8129-210e300ac574" alt="Representación de una lista enlazada">
</p>

- Liberar un bloque es $O(1)$: es una simple operación de punteros.
- Asignar es similar, pero hay que encontrar el lugar adecuado.

**Algoritmos de Asignación**

Cuando los procesos y huecos se mantienen en una lista ordenada por dirección, se pueden usar varios algoritmos para asignar memoria:

| Algoritmo | Funcionamiento | Ventajas / Desventajas |
|---|---|---|
| **First Fit (Primer ajuste)** | Busca el primer hueco lo suficientemente grande y lo divide en dos: una parte para el proceso y otra que queda libre. | Es rápido porque termina la búsqueda en el primer hueco que sirve. Suele dejar huecos más grandes en promedio |
| **Next Fit (Siguiente ajuste)** | Funciona como First Fit, pero retoma la búsqueda donde terminó la anterior. | — |
| **Best Fit (Mejor ajuste)** | Busca el hueco donde el proceso entre más justo. | Es más lento que First Fit y deja pequeños bloques inservibles. |
| **Worst Fit (Peor ajuste)** | Elige el hueco más grande disponible para que el espacio sobrante siga siendo útil. | Da malos resultados en simulaciones. |
| **Quick Fit (Ajuste rápido)** | Mantiene listas separadas de bloques libres para los tamaños más solicitados. | Permite una búsqueda más directa. |
| **Buddy System** | Usa bloques de tamaños que son potencias de 2. Para asignar $n$ unidades, divide el bloque disponible más pequeño que pueda contenerlas. Al liberar, fusiona bloques «buddies» adyacentes. | — |

> Todos estos esquemas tienen sus limitaciones: algunos producen fragmentación externa, otros fragmentación interna, ninguno es perfecto.

> **Nota:** los primeros cuatro pueden acelerarse manteniendo listas separadas de procesos y huecos, incluso guardando metadatos dentro de los propios huecos, aunque esto encarece la liberación al tener que mover el segmento de una lista a otra.

---

<a id="tema-6"></a>

## 2. Memoria Virtual

Anteriormente mencionamos el problema de la **reubicación**, el cual va de la mano con otro: si tengo $N$ bytes de memoria y un programa de tamaño $M > N$ pero que no necesita más de $K < N$ bytes a la vez, debería poder correrlo sin recurrir al *swapping* completo. 

La solución es la **memoria virtual**: el espacio de direcciones de cada programa se divide en bloques contiguos llamados **páginas**, que se mapean a memoria física, sin necesidad de que estén todas en **RAM** al mismo tiempo para ejecutar.

Su implementación requiere ayuda del **hardware**, más concretamente una unidad llamada **Memory Management Unit (MMU)**. De manera simplificada, así funciona el acceso a una celda con memoria virtual:

1. El **CPU** calcula la dirección según la arquitectura.
2. El **CPU** le pasa la dirección virtual a la **MMU**.
3. La **MMU** consulta la tabla de traducciones (que tiene un bit indicando si la página está en memoria o no) y calcula la dirección física.
4. La dirección física se pone en el bus que llega hasta la placa de memoria.
5. Se obtiene el contenido.

Con memoria virtual disponemos de "más" direcciones, ya que tenemos el tamaño de la memoria física más el swap. Además, la programación se hace íntegramente mediante direcciones virtuales.

<a id="tema-7"></a>

### 2.1 Paginación

Las direcciones que genera un programa son **direcciones virtuales** (*virtual addresses*). El conjunto de direcciones que puede usar un proceso forma su **espacio de direcciones virtuales**. Para acceder a la RAM, la CPU pasa la dirección virtual a la **MMU**, que la traduce a una dirección física.

**Páginas y marcos**

El espacio de direcciones virtuales de un proceso se divide en bloques de tamaño fijo llamados **páginas** (*pages*).

La memoria física se divide en bloques del mismo tamaño llamados **marcos de página** (*page frames*). Cada marco puede alojar una página.

Las páginas consecutivas en el espacio virtual pueden ocupar marcos separados en RAM. En un sistema paginado, cuando se trae una página desde el almacenamiento o se la escribe de vuelta, se transfiere la página completa. Algunas arquitecturas admiten más de un tamaño de página. Por ejemplo, x86-64 admite páginas de **4 KiB, 2 MiB y 1 GiB**.

**Traducción de direcciones**

La dirección virtual se divide en dos partes:

- **Número de página virtual** (*virtual page number*). Los bits más significativos identifican la página y permiten localizar su entrada en la tabla de páginas.
- **Desplazamiento** (*offset*). Los bits menos significativos indican qué byte se quiere acceder dentro de esa página.

Si la página está presente, la MMU obtiene el **número de marco físico** de la entrada y lo combina con el mismo desplazamiento. Solo cambia el número de bloque: el byte ocupa la misma posición dentro de la página virtual y del marco físico.

Por ejemplo, con páginas de 4 KiB, el desplazamiento ocupa 12 bits. Si la página virtual **3** está en el marco físico **7**, la dirección virtual `3 × 4096 + 100` se traduce a la dirección física `7 × 4096 + 100`.

<p align="center">
  <img src="https://github.com/user-attachments/assets/38c97dac-e406-4b8d-82e9-f9c0da8c6a30" alt="Asignación de páginas">
</p>

**Page fault**

El **bit de presencia** indica si la página está disponible en RAM. Si el programa intenta acceder a una página cuya entrada tiene ese bit en **0**, la MMU genera una **excepción** y el control pasa al sistema operativo.

El manejo de esta excepción se describe en [5.1 Manejo del page fault](#51-manejo-del-page-fault).

<a id="tema-8"></a>

### 2.2 Tablas de páginas

Una tabla de páginas matemáticamente hablando es una función la cual mapea una dirección de página virtual a un marco de página.

**Entradas de la Tabla de Páginas**

Cada entrada de una *page table* contiene:

| Campo | Descripción |
|-------|-------------|
| **Page frame** | La dirección del frame físico correspondiente. |
| **Bit de presencia/ausencia** | Indica si la página está cargada en memoria. |
| **Bits de protección** | Permisos de lectura, escritura y ejecución. |
| **Bit dirty (M)** | Indica que la página fue modificada desde que se cargó del disco. |
| **Bit de referencia (R)** | Indica si la página fue accedida desde que se cargó. Se usa para decidir qué página bajar a disco. |

**Protección mediante Tabla de Páginas**

El mecanismo básico para asegurar la protección consiste en asignar a cada proceso su propia tabla de páginas. Al no existir traducciones hacia marcos físicos pertenecientes a otros procesos, cada programa queda aislado en su propia memoria privada.

<a id="tema-9"></a>

### 2.3 Memoria Asociativa (TLB)

Todo sistema con paginación tiene dos problemas críticos

1. La traducción debe ser extremadamente rápida.
2. Las tablas de páginas no pueden ocupar demasiada **RAM**.

Así que mantener la tabla de páginas en registros de hardware es inviable por el costo y lentitud por el context switch, y tenerlas en **RAM** duplica los accesos a memoria.


**Solución:** Agregar una pieza de **hardware** caché conocida como *Translation Lookaside Buffer* (**TLB**), la cual almacena las traducciones más usadas.

La **TLB** es una memoria caché pequeña pero extremadamente rápida. Es **asociativa**, lo que significa que busca entre todas sus entradas en paralelo mediante una *Matching Unit* (que genera un alto consumo de energía). Se almacena dentro de la **CPU** y guarda las traducciones más recientes.

| Caso | Resultado |
|------|-----------|
| **TLB hit** | La traducción es instantánea. |
| **TLB miss** | Hay que ir a la tabla en RAM. |

La **TLB** funciona porque cumple con el principio de **localidad de referencia**: los programas tienden a acceder a las mismas páginas repetidamente en un período corto, por lo que las traducciones más recientes son las más probables de necesitarse de nuevo.

<a id="tema-10"></a>

### 2.4 Tablas de páginas multinivel

En esencia la **MMU** es la tabla de páginas que se usa para el mapeo. Lo ideal es que la búsqueda sea rápida y que la tabla no ocupe mucho espacio.

Imaginemos el caso donde tenemos 2 GB de RAM y 2 GB de swap, con páginas de 4 KB: necesitaríamos 1 millón de páginas en la tabla, lo cual es inviable tener todo en memoria.

**Solución: tabla de páginas multinivel.** Los primeros bits de la dirección apuntan a una tabla de primer nivel, y el resto opera igual que antes. La ventaja es que no necesitamos tener toda la tabla en memoria simultáneamente.

<p align="center">
  <img src="https://github.com/user-attachments/assets/cfeb43b8-af41-48c2-8742-c63bb590cc60" alt="Esquema de tabla multinivel">
</p>

La distribución de bits de la dirección física funciona así:

- **PT1:** apunta al *page directory*, que indica el comienzo de la *page table* a consultar.
- **PT2 + Offset:** ubica la página dentro de esa tabla y el byte dentro de la página.

---

<a id="tema-11"></a>

## 3. Algoritmos de Reemplazo de Páginas

Cuando ocurre un **page fault** una cuestión de diseño esencial es saber qué página desalojar para dar espacio a la siguiente. Esta decisión determina enormemente el rendimiento del **SO**.

Aquí el objetivo principal es desalojar una página que no se este usando intensamente para evitar tener que traerla de vuelta desde **RAM** de manera inmediata.

<a id="tema-12"></a>

### 3.1 Óptimo (OPT)

Aunque no se puede implementar en la práctica, sirve como referencia teórica. La idea es reemplazar la página que **no se usará por el mayor tiempo en el futuro**. Para implementarlo habría que tener conocimiento del futuro, lo que es imposible en un sistema real. Sin embargo, es útil para comparar el rendimiento de otros algoritmos.

<a id="tema-13"></a>

### 3.2 NRU (Not Recently Used)

La idea es establecer una prioridad para desalojar según dos bits por página:

- **Bit R (Referenced):** se activa cuando la página es leída o escrita.
- **Bit M (Modified / Dirty):** se activa cuando la página es escrita.

Con estos dos bits se forman **4 clases**, ordenadas de menor a mayor costo de desalojo:

| Clase | Bit R | Bit M | Descripción |
|-------|:-----:|:-----:|-------------|
| 0 | 0 | 0 | No referenciada, no modificada → **mejor candidata** |
| 1 | 0 | 1 | No referenciada, modificada |
| 2 | 1 | 0 | Referenciada, no modificada |
| 3 | 1 | 1 | Referenciada, modificada → **peor candidata** |

El algoritmo desaloja una página de la clase más baja disponible. Los bits R se resetean periódicamente para que el sistema "olvide" referencias antiguas.

<a id="tema-14"></a>

### 3.3 FIFO (First In, First Out)

El de toda la vida: las páginas salen en el orden en que entraron. Se mantiene una cola donde la página más antigua es la primera en ser desalojada.

**Problema:** No tiene en cuenta con qué frecuencia se usó la página. Una página muy usada puede ser desalojada simplemente por ser la más vieja, generando muchos *page faults* innecesarios.

> **Anomalía de Bélády:** En ciertos casos, aumentar la cantidad de marcos de memoria disponibles puede *incrementar* la cantidad de *page faults*. Esto es una de las razones por las que FIFO no es muy usado en la práctica.

<a id="tema-15"></a>

### 3.4 FIFO Mejorado (Second Chance / Reloj)

El mismo enfoque que **FIFO**, pero antes de desalojar la página más antigua se revisa su **bit de referencia**. Si está encendido (fue referenciada recientemente), se le da una "segunda oportunidad": se apaga el bit, se la trata como si acabara de llegar y se pasa a la siguiente.

Esto respeta el **principio de localidad de referencia** y mejora notablemente el rendimiento. Una variante popular es el **algoritmo del reloj**, donde las páginas se organizan en un buffer circular y un puntero avanza buscando la primera página con bit de referencia apagado.

<a id="tema-16"></a>

### 3.5 LRU (Least Recently Used)

Es el que mejor funciona en la práctica, aunque es costoso de implementar. La idea es que la página que se usó **menos recientemente** tiene menor probabilidad de volver a usarse pronto, por lo que es la mejor candidata para desalojar.

**Implementación con contador global:** se mantiene un contador global que se incrementa con cada instrucción. Al acceder a una página, se la marca con el valor actual. Al desalojar, se busca la página con el valor más bajo. El problema es que actualizar ese contador en cada acceso a memoria es muy costoso en hardware real.

**Aproximaciones comunes:**

- **Bit de referencia con muestreo periódico:** se mantiene un registro de bits que se va desplazando con el tiempo. La página con el registro de bits más bajo numéricamente es la que se desaloja.
- **LRU con stack:** se mantiene una pila donde la página más recientemente usada siempre está en el tope. Al acceder a una página se mueve arriba; al desalojar, se saca del fondo.

<a id="tema-17"></a>

### 3.6 Comparación General

| Algoritmo | Costo de implementación | Rendimiento | Observaciones |
|-----------|:-----------------------:|:-----------:|---------------|
| OPT | Imposible | Óptimo | Solo sirve como referencia teórica |
| FIFO | Muy bajo | Bajo | Sufre la anomalía de Bélády |
| FIFO Mejorado | Bajo | Moderado | La variante del reloj es muy usada |
| NRU | Bajo | Moderado | Simple y razonablemente eficiente |
| LRU | Alto | Muy alto | Mejor en la práctica, difícil en hardware |

> **Nota:** En la práctica, los **SO** modernos suelen usar variantes del algoritmo del reloj (FIFO mejorado) por su buen balance entre costo de implementación y rendimiento. LRU puro rara vez se implementa directamente en hardware.

---

<a id="tema-18"></a>

## 4. Diseño de sistemas de paginación

Conocer la mecánica básica de paginación y los algoritmos de reemplazo no alcanza para lograr un buen rendimiento.

<a id="tema-19"></a>

### 4.1 Ámbito de reemplazo

Además del algoritmo seleccionado (como LRU o Reloj), el sistema operativo debe considerar diversas políticas y tipos de páginas al gestionar el reemplazo de memoria:

* **Local:** Asigna efectivamente una fracción de memoria a cada proceso. Si su conjunto de trabajo crece, puede caer en *thrashing* aunque haya frames libres; si se achica, desperdicia memoria.

* **Global:** Asigna marcos de página dinámicamente entre los procesos ejecutables y suele rendir mejor, especialmente si el conjunto de trabajo varía mucho. Sin embargo requiere de un mecanismo para decidir cuantos frames dar a cada proceso.

<a id="tema-20"></a>

### 4.2 Thrashing

El **thrashing** ocurre cuando el **SO** se la pasa intercambiando páginas de memoria hacia y desde el disco de manera constante, sin dar abasto.

Es una situación no deseable, ya que el sistema se la pasa haciendo mantenimiento (swapping) en lugar de trabajo productivo. El síntoma es una caída abrupta del rendimiento a medida que aumenta el grado de multiprogramación.

<a id="tema-21"></a>

### 4.3 Copy-on-Write

El **Copy-on-Write** (CoW) es una técnica de optimización que se utiliza principalmente durante la llamada al sistema `fork()`.

Al crear un hijo con `fork()`, el SO puede diferir la copia de las páginas privadas y compartir inicialmente sus marcos físicos.

**¿Cómo funciona?**

1. **Mapeo compartido:** Inicialmente, las tablas de páginas del padre y del hijo apuntan a los mismos frames en memoria física.

2. **Solo lectura:** El SO quita temporalmente el permiso de escritura de las páginas privadas escribibles que se comparten mediante CoW. Los mapeos `MAP_SHARED` siguen otras reglas.

3. **La excepción:** Si cualquiera de los dos procesos intenta escribir en una de esas páginas, el hardware detecta la violación de escritura y dispara un **page fault**.

4. **La copia real:** El SO intercepta ese fallo, se da cuenta de que es una página CoW y recién ahí:
   - Crea una copia física del frame.
   - Actualiza la tabla de páginas del proceso que intentó escribir para que apunte a la nueva copia.
   - Marca la página como lectura/escritura.

#### Ejercicio de final con tres generaciones de procesos

El proceso 100 crea a 101 y 103. A su vez, 101 crea a 102. Suponemos que las letras identifican **marcos físicos** y que cada columna de la terna corresponde a la misma página virtual en todos los procesos. Las páginas son privadas y escribibles.

| Evento | 100 | 101 | 102 | 103 |
|---|---|---|---|---|
| Estado inicial | ABC | — | — | — |
| 100 crea a 101 y a 103 | ABC | ABC | — | ABC |
| 101 crea a 102 | ABC | ABC | ABC | ABC |
| 101 escribe en la segunda y tercera página | ABC | ADE | ABC | ABC |
| 102 escribe en la primera página | ABC | ADE | FBC | ABC |

**¿Cómo puede 102 compartir B y C con su abuelo si su padre ya no las tiene?** Cuando nació 102, su padre todavía apuntaba a B y C. Las escrituras posteriores de 101 cambiaron únicamente sus propias entradas de la tabla de páginas. Así aparecieron D y E. La escritura de 102 generó F.

**Comprobación.** Hay 12 mapeos y 6 marcos físicos distintos. A está en 100, 101 y 103. B y C están en 100, 102 y 103. D, E y F tienen un único usuario cada uno.

Esta es una historia posible. Podríamos cambiar el orden de las escrituras de 101 y 102 después del último `fork()` y obtener el mismo estado final.

<a id="tema-22"></a>

### 4.4 Control de carga

Si la suma de los conjuntos de trabajos de páginas de todos los procesos supera la **RAM** física, el sistema cae en *thrashing*, existen tres enfoques para aliviar la carga:

1. **OOM Killer (Out of Memory killer):** El **SO** se encarga de asignar un puntaje de "*maldad*" a los procesos y mata a la víctima con más puntaje, es una solución drástica.

2. **Swapping:** Solución más amable, consiste en bajar procesos enteros a almacenamiento no volátil y repartir sus pages frames entre los procesos restantes hasta frenar el *thrashing*.

3. **Deduplicación (Same Page Merging):** El **SO** escanea periódicamente la memoria buscando páginas con contenido idéntico, elimina los duplicados y hacer que las page table apunte al mismo frame físico en modo **CoW**.

<a id="tema-23"></a>

### 4.5 Política de limpieza

Los algoritmos de reemplazo funcionan mejor si hay una reserva de marcos de página libres y limpios disponibles ante un page fault.

Para lograrlo, los sistemas utilizan un proceso en segundo plano llamado **paging daemon**, que se despierta periódicamente y, su hay pocos frames libres, desaloja páginas escribiendo a disco las que estén dirty (manteniendo su contenido en caché por si vuelven a pedirla antes de sobreescribir el frame).

---

<a id="tema-24"></a>

## 5. Implementación de la paginación

<a id="tema-25"></a>

### 5.1 Manejo del page fault

De forma simplificada, la secuencia completa al ocurrir un page fault sigue estos pasos:

1. El hardware genera un *trap* al kernel. Guarda el contador de programa (*program counter*, PC) en la pila y el estado de la instrucción en registros especiales.
2. Una rutina en ensamblador guarda los registros generales y llama al manejador del *page fault*.
3. El SO identifica la dirección virtual que provocó el fallo. Según la arquitectura, la obtiene de un registro de hardware o inspecciona la instrucción indicada por el PC.
4. El SO verifica que la dirección sea válida y que el acceso respete los permisos. Si el acceso es inválido, envía una señal o termina el proceso. Si el acceso es válido y la página debe cargarse desde disco, busca un marco libre o elige una página para desalojar mediante el algoritmo de reemplazo.
5. Si la página elegida está modificada (*dirty*), el SO reserva el marco y solicita su escritura a disco o SSD. El proceso que produjo el fallo queda bloqueado y el planificador puede ejecutar otro mientras termina la E/S.
6. Una vez que puede reutilizar el marco, el SO localiza la página solicitada en el almacenamiento y solicita su lectura. El proceso sigue bloqueado.
7. Cuando la interrupción de E/S confirma que terminó la lectura, el SO actualiza la tabla de páginas para marcar la página como presente y quita la marca de ocupado del marco.
8. El SO prepara el reintento. Si la arquitectura lo requiere, deshace los efectos parciales de la instrucción y ajusta el PC para que apunte a su comienzo.
9. El proceso vuelve a estar listo para ejecutar. Cuando el planificador lo selecciona, el kernel retorna a la rutina en ensamblador.
10. La rutina restaura los registros y devuelve el control al espacio de usuario, donde se vuelve a ejecutar la instrucción.

<a id="tema-26"></a>

### 5.2 Carga por adelantado

* **Carga por Adelantado (*Prepaging*):** En lugar de esperar a que cada acceso provoque un *page fault* individual, el sistema operativo carga páginas contiguas por adelantado. Esta estrategia aprovecha la **localidad de referencia**, aprovechando que los programas suelen acceder a direcciones de memoria cercanas entre sí.

<a id="tema-27"></a>

### 5.3 Páginas especiales y no swappeables

* **Páginas Especiales y No *Swappeables*:**
  * **Páginas de solo lectura:** Son más simples y rápidas de desalojar porque no requieren escribirse de nuevo en el disco al estar sin modificaciones.
  * **Páginas no *swappeables* (*Pinning*):** Existen páginas bloqueadas en RAM por motivos de seguridad o porque son utilizadas directamente por operaciones de entrada/salida de hardware, impidiendo que sean enviadas a disco.

    Por ejemplo, un dispositivo puede escribir por **DMA** directamente en los marcos de un búfer. Si el SO desaloja una página del búfer y reasigna su marco durante la transferencia, el dispositivo puede sobrescribir datos de otro proceso. El *pinning* impide desalojar esas páginas hasta que termina la transferencia.

---

<a id="tema-28"></a>

## 6. Segmentación

Para resolver los problemas de **protección** (aislamiento entre procesos) y **reubicación** (capacidad de mover y ejecutar un programa en cualquier dirección de memoria física), el sistema operativo y la arquitectura de hardware emplean distintos mecanismos.

<a id="tema-29"></a>

### 6.1 Concepto y Propiedades de la Segmentación

A diferencia de las páginas (que son bloques invisibles para el programador), los **segmentos son bloques de tamaño variable y visibles en lenguaje ensamblador**.

Una dirección segmentada es un par **(número de segmento, desplazamiento)**. El número identifica el segmento y el desplazamiento indica una posición dentro de él, a partir de cero.

Por ejemplo, un compilador puede necesitar que su tabla de símbolos, su tabla de constantes y su pila de llamadas crezcan a ritmos distintos. Si las ubica en un único espacio lineal, una estructura puede alcanzar la región reservada para otra. Con la segmentación, cada una puede tener su propio espacio de direcciones y crecer de forma independiente.

* **Espacios de direccionamiento independientes:** Permite dividir un programa en múltiples segmentos lógicos (como código `CS`, datos `DS` y *stack*).
* **Crecimiento dinámico:** Cada segmento puede crecer de forma independiente sin necesidad de reubicar el resto del programa.
* **Bibliotecas compartidas (*shared libraries*):** Facilita que distintas bibliotecas compartidas residan en su propio segmento con sus propios permisos.

<a id="tema-30"></a>

### 6.2 Segmentación Paginada

Dado que la segmentación pura vuelve a sufrir de **fragmentación externa** y dificulta el *swapping* por la variabilidad en los tamaños de los bloques, la alternativa habitual consiste en **combinar segmentación con paginación**.

Al paginar un segmento, sus páginas pueden ocupar marcos físicos dispersos. Solo las páginas que se necesitan deben estar en RAM, de modo que se puede usar parte de un segmento sin cargarlo entero ni reservarle un bloque físico contiguo.

<a id="tema-31"></a>

### 6.3 Mecanismo de Hardware y Protección (Arquitectura Intel/Pentium)

En arquitecturas como Intel x86/Pentium, el esquema de segmentación utiliza estructuras y registros dedicados:
* **Tablas de Descriptores:** Se utiliza una tabla local por proceso (**LDT**, *Local Descriptor Table*) para sus segmentos privados y una tabla global (**GDT**, *Global Descriptor Table*) compartida por el sistema.
* **Registros de Segmento:** Los registros `CS` (código) y `DS` (datos) contienen un selector de 16 bits. El selector tiene 13 bits de índice, 1 bit que indica si el descriptor se busca en la GDT o en la LDT, y 2 bits de nivel de privilegio solicitado (**RPL**, *Requested Privilege Level*).
* **Traducción de direcciones:** El descriptor indica la base, el límite y los atributos de acceso del segmento. Si el desplazamiento y el acceso cumplen los controles del segmento, la CPU suma la base y el desplazamiento para obtener una dirección lineal. Si la paginación está habilitada, esa dirección se traduce mediante las tablas de páginas para obtener la dirección física. Con la paginación deshabilitada, la dirección lineal se usa como dirección física.
* **Excepciones de Hardware:** Si un proceso intenta modificar indebidamente estos registros o acceder fuera de sus permisos, la CPU genera una interrupción por trampa (*trap*) para que el sistema operativo penalice o detenga la ejecución.

<a id="tema-32"></a>

### 6.4 Comparación: Segmentación vs. Paginación

| Criterio | Paginación | Segmentación |
| :--- | :--- | :--- |
| **Visibilidad** | Invisible para el programador/assembler | Visible para el programador/assembler |
| **Tamaño de bloque** | Tamaño fijo (ej. 4 KB) | Tamaño variable |
| **Espacio de direcciones** | Un único espacio lineal continuo | Múltiples espacios de direccionamiento lógicos |
| **Impacto en fragmentación** | Genera fragmentación interna | La segmentación pura genera fragmentación externa |
| **Objetivo principal** | Virtualización transparente de memoria física | Organización lógica del programa y aislamiento/compartición |

---

<a id="tema-33"></a>

## 7. API de administración de memoria en POSIX / C

En esta sección vamos a analizar cómo se administra la memoria en sistemas **POSIX**, vamos a empezar por el **heap**:

En esta estructura tenemos maneras de administrar memoria de manera portable y no portable:

- **No portable:**
  Aquí tenemos dos funciones que vienen incluidas en `unistd.h` las cuales son:

  - `int brk(void* ptr)`

  - `void *sbrk(intptr_t increment)`

- **Portable:**

  Por otro lado acá tenemos las funciones que son parte de la `libc` que son las siguientes:
  
  - `void* malloc(size_t size);`

  - `void free(void* ptr);`

  - `void* calloc(size_t nmeb, size_t size);`

  - `void* realloc(void* ptr, size_t size)`

Por otro lado tenemos formas de administrar el stack, son usadas típicamente por el compilador como por ejemplo **gcc** (GNU C COMPILER) la función viene incluida en **alloca.h** y se administra mediante la función `void* alloca(size_t size);`

Por último, tenemos lo que se conoce como **File Mapping** que consiste básicamente en mapear un archivo directamente a memoria.

Su uso típico es para segmentos de programa, bibliotecas compartidas, etc.

Para poder operar de esta manera tenemos las funciones:

- `void* mmap(void* addr, size_t length, int prot, int flags, int fd, off_t offset)`.

- `int munmap(void* addr, size_t length)`

---

<a id="tema-34"></a>

## Resumen

| Concepto | Descripción |
|----------|-------------|
| **Fragmentación externa** | Hay suficiente memoria libre total, pero no contigua. |
| **Fragmentación interna** | Se asigna un bloque más grande de lo necesario, desperdiciando parte. |
| **Bitmap** | Un bit por unidad de asignación indica si está libre u ocupada. |
| **Lista enlazada de segmentos** | Segmentos de procesos y huecos encadenados, ordenados por dirección. |
| **First/Best/Next/Quick Fit** | Algoritmos de asignación sobre la lista de huecos libres. |
| **Memoria virtual** | Abstracción que da a cada proceso la ilusión de memoria continua propia, mapeada por la MMU. |
| **Paginación** | La tabla de páginas traduce el número de página virtual a un marco físico y conserva el desplazamiento. |
| **Page fault** | Excepción que puede ocurrir cuando la página no está presente o el acceso viola los permisos. |
| **Tabla de páginas multinivel** | Evita tener toda la tabla de páginas en memoria simultáneamente. |
| **TLB** | Caché asociativa de traducciones página→frame recientes, dentro de la CPU. |
| **OPT** | Reemplaza la página que no se usará por más tiempo. Óptimo pero irrealizable. |
| **FIFO** | Desaloja la página más antigua. Sufre la anomalía de Bélády. |
| **Second Chance / Reloj** | FIFO mejorado usando el bit de referencia. |
| **NRU** | Clasifica páginas en 4 clases según bits R y M. |
| **LRU** | Desaloja la página menos usada recientemente. El mejor en la práctica, costoso en hardware. |
| **Swapping** | El SO mueve procesos completos entre la RAM y el almacenamiento para liberar memoria y volver a cargarlos cuando deban ejecutarse. |
| **Thrashing** | El SO pasa más tiempo swappeando páginas que haciendo trabajo útil. |
| **Copy-on-Write** | Tras `fork()`, padre e hijo pueden compartir marcos de páginas privadas. Si uno escribe mientras el marco sigue compartido, recibe una copia. |
| **Reemplazo local y global** | El reemplazo local elige una página del proceso que causó el fallo. El global también puede elegir páginas de otros procesos. |
| **Carga por adelantado** | El SO carga páginas que prevé usar pronto para evitar fallos de página. |
| **Limpieza de páginas** | El SO escribe páginas modificadas al almacenamiento en segundo plano para facilitar su reemplazo. |
| **Pinning** | Mantiene páginas en RAM, por ejemplo para impedir que se reutilice el marco de un búfer durante una transferencia DMA. |
| **Segmentación** | Divide el espacio de direcciones en segmentos lógicos de tamaño variable. Cada dirección se expresa como un par (segmento, desplazamiento). |
| **Segmentación paginada** | Divide los segmentos en páginas que pueden ocupar marcos físicos dispersos. |

---

<a id="referencias"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 5 sobre administración de memoria.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulo 3, «Memory Management».
