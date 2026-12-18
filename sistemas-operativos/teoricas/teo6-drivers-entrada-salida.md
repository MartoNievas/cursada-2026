# Entrada/Salida - Drivers
**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

## Índice de temas

- [1. Arquitectura de entrada/salida](#tema-1)
  - [1.1 Categorías de dispositivos](#tema-2)
  - [1.2 Drivers y controladores](#tema-3)
  - [1.3 Capas de software de E/S](#tema-4)
  - [1.4 Software a nivel de usuario](#tema-5)
  - [1.5 Subsistema de E/S del kernel](#tema-6)
- [2. E/S síncrona y asíncrona](#tema-7)
  - [2.1 E/S Síncrona](#tema-8)
  - [2.2 E/S Asíncrona](#tema-9)
- [3. Polling, interrupciones y DMA](#tema-10)
  - [3.1 Polling (Espera Activa)](#tema-11)
  - [3.2 Interrupciones (Manejo por Eventos)](#tema-12)
  - [3.3 Handlers de interrupciones](#tema-13)
  - [3.4 Acceso directo a memoria (DMA)](#tema-14)
- [4. Implementación de drivers](#tema-15)
  - [4.1 Funciones del driver](#tema-16)
  - [4.2 API del driver y servicios del kernel](#tema-17)
  - [4.3 Consideraciones de implementación](#tema-18)
- [5. E/S de almacenamiento](#tema-19)
  - [5.1 Planificación de disco](#tema-20)
  - [5.2 Redundancia de almacenamiento (RAID)](#tema-21)
- [Resumen](#tema-22)
- [Referencias](#referencias)

---

<a id="tema-1"></a>

## 1. Arquitectura de entrada/salida

<a id="tema-2"></a>

### 1.1 Categorías de dispositivos

Los dispositivos E/S pueden dividirse en dos grandes categorías:

1. **Block devices:** son aquellos que almacenan información en bloques de tamaño fijo, cada uno con su propia dirección, todas las transferencias se realizan en unidades de uno o más bloques enteros. La propiedad esencial es que es posible escribir o leer cada bloque de manera independiente, el ejemplo de block device más conocido son los discos SSD o rígidos.

2. **Character device:** estos aceptan o entregan un stream de caracteres, sin tener en cuenta ninguna estructura de bloques. No es direccionable y no tiene una operación `seek`, un buen ejemplo de estos son las impresoras, interfaces de red, etc.

Este esquema de clasificación no es perfecto, por ejemplo los relojes no encajan en ninguna de las dos categorías, ya que no son direccionables por bloques y tampoco generan ni aceptan un flujo de caracteres.


<a id="tema-3"></a>

### 1.2 Drivers y controladores

Dos definiciones importantes:
*   **Drivers:** Módulos de software que pueden ser añadidos al **SO** para manejar los dispositivos de E/S.
*   **Controllers:** Componente mecánico y/o electrónico que trabaja como una interfaz entre un dispositivo y el driver.
A continuación, una representación gráfica de cómo se conectan ambas capas y cómo se comunican:

<p align="center">
<img src="https://github.com/user-attachments/assets/6e06ec3d-bbfe-4155-ab0c-ff0970a9e607" alt="Representación de comunicación entre Controllers y Drivers">
</p>

<a id="tema-4"></a>

### 1.3 Capas de software de E/S

El software de E/S se organiza en capas para abstraer la complejidad del hardware al usuario. Algunos ejemplos clave:
*   **Bibliotecas a nivel de usuario:** Interfaces de alto nivel como **stdio** en C/C++. Ofrecen funciones como printf() o scanf(), que permiten realizar operaciones de E/S sin conocer los detalles físicos del dispositivo.
*   **Módulos a nivel del Kernel (Drivers):** El núcleo del software de E/S. Residen en el espacio del kernel y son los únicos capaces de comunicarse directamente con los controladores de hardware mediante registros e interrupciones.
*   **Hardware (Firmware):** El software de nivel más bajo, generalmente embebido en el dispositivo. Gestiona las operaciones internas del hardware y expone una interfaz (registros) que el driver puede manipular.

| Capa de Software | Responsabilidad Principal |
| ------ | ------ |
| **Usuario** | Realizar llamadas al sistema y formatear datos (E/S independiente). |
| **Kernel (Driver)** | Gestionar el hardware específico y manejar interrupciones. |
| **Hardware** | Ejecutar físicamente la operación de E/S. |

<a id="tema-5"></a>

### 1.4 Software a nivel de usuario

El software en este nivel tiene una interfaz simple: consiste en procedimientos/funciones alojadas en bibliotecas que residen en el espacio del usuario.

<a id="tema-6"></a>

### 1.5 Subsistema de E/S del kernel

El kernel cuenta con el siguiente subsistema de E/S:
*   **Scheduling:** Administra y reordena la cola de solicitudes de E/S para optimizar el rendimiento y minimizar los tiempos de acceso al hardware.
*   **Buffering:** es la técnica de colocar los datos en un output buffer por adelantado para desacoplar la tasa a la cual el buffer se llena de la tasa a la cual se vacía, con el fin de evitar buffer underruns.
*   **Caching:** técnica que consiste en guardar copias de los datos en memoria más rápida, para evitar tener que acceder a dispositivos más lentos.
*   **Spooling:** Un *spool* es un buffer que mantiene los datos enviados a un dispositivo que no acepta envíos intercalados, sino solo solicitudes completas. Es decir, si alguien está esperando un dato, no se puede hacer otra solicitud hasta que se complete esa entrega. Se usa típicamente para el servicio de impresión: mantiene una cola de archivos enviados que se atienden de a uno a la vez.
*   **Manejo de errores:** en general los errores deberían manejarse tan cerca del hardware como se puede, en muchos casos la recuperación de errores se realiza de manera transparente, se debe informar a las capas superiores solo si las capas inferiores no pueden lidiar con el error.

---

<a id="tema-7"></a>

## 2. E/S síncrona y asíncrona

La entrada/salida de un **SO** puede funcionar de dos maneras:
*   **Síncrona:** La ejecución de la **CPU** que solicita la E/S espera a que esta se complete.
*   **Asíncrona:** Cada E/S procede concurrentemente con la ejecución de la **CPU** que la solicita.

<a id="tema-8"></a>

### 2.1 E/S Síncrona

El proceso solicita una operación de E/S y se **bloquea**: el control no vuelve al programa del usuario hasta que la E/S se completa totalmente.
*   **Flujo:** El proceso realiza una llamada al sistema → el kernel pone el proceso en estado de espera (*waiting*) → el dispositivo realiza la tarea → una interrupción despierta al proceso.
*   **Ventaja:** Muy sencillo de programar, ya que el código sigue un orden lineal y predecible.
*   **Desventaja:** La **CPU** "pierde" tiempo que podría usar en otras tareas, ya que queda bloqueada esperando al hardware.

<a id="tema-9"></a>

### 2.2 E/S Asíncrona

El proceso solicita la E/S y **continúa su ejecución inmediatamente**, sin esperar a que los datos estén listos.
*   **Flujo:** El proceso inicia la syscall → el kernel le devuelve el control casi al instante → el proceso sigue haciendo otros cálculos → cuando la E/S termina, el SO le avisa al proceso (o el proceso consulta periódicamente mediante *polling*).
*   **Ventaja:** Máxima eficiencia. Se pueden procesar datos, actualizar una interfaz o atender otras conexiones mientras el disco lee un archivo pesado.
*   **Desventaja:** Mucho más complejo de implementar. Se deben gestionar estados y saber exactamente cuándo los datos están disponibles para no intentar usarlos antes de tiempo.

---

<a id="tema-10"></a>

## 3. Polling, interrupciones y DMA

Estas tres técnicas son las vías principales para detectar la llegada de cualquier tipo de entrada desde el hardware. Permiten a la **CPU** atender eventos que suceden en cualquier momento, sin estar necesariamente relacionados con los procesos en ejecución.

<a id="tema-11"></a>

### 3.1 Polling (Espera Activa)

Es el método más simple de implementar; la jerarquía de control recae totalmente en el procesador.
*   **Mecánica:** Consiste en una revisión periódica del estado del dispositivo. La CPU ejecuta un bucle para leer un registro de estado específico en el controlador de E/S.
*   **Implementación:** Utiliza un registro de estado para determinar si el periférico tiene datos listos o si ha finalizado una tarea.
*   **Carga de CPU:** Al ser una "espera activa", el procesador desperdicia ciclos de reloj preguntando constantemente si el dispositivo está listo, lo que puede ser ineficiente si el hardware es lento.

Este método puede resultar conveniente cuando el evento que se espera es periódico y se resuelve de manera casi inmediata, y también en sistemas embebidos donde la **CPU** no tiene otras tareas que realizar.

<a id="tema-12"></a>

### 3.2 Interrupciones (Manejo por Eventos)

El flujo de trabajo es inverso: el dispositivo es quien notifica a la CPU cuando ocurre un evento relevante.
*   **Mecánica:** El controller envía la señal de finalización o notifica cuando necesita atención de la **CPU**, esta señal es atendida por el **interrupt controller** en la motherboard. Esto permite que la CPU realice otras tareas mientras el hardware trabaja en segundo plano.
*   **Implementación:** El SO utiliza **handlers** o rutinas de software específicas (ISR - *Interrupt Service Routines*) para manejar cada tipo de interrupción de forma aislada.
*   **Eficiencia:** Es el mecanismo base para la multitarea moderna, ya que libera al procesador de la vigilancia constante del hardware, permitiendo una mejor gestión de los recursos del sistema.

Este método puede no ser conveniente cuando el evento se dispara de manera muy frecuente y tiene un tiempo de duración muy corto, debido a que el overhead de guardar el contexto para atender la interrupción resulta más caro que tener espera activa.

| Característica | Polling | Interrupciones |
| ------ | ------ | ------ |
| **Iniciativa** | CPU (Software) | Dispositivo (Hardware) |
| **Eficiencia** | Baja (desperdicia ciclos) | Alta (uso bajo demanda) |
| **Complejidad** | Baja | Alta (requiere soporte de hardware/kernel) |

<a id="tema-13"></a>

### 3.3 Handlers de interrupciones

Una **ISR** (*Interrupt Service Routine*) es la rutina que atiende una interrupción. El mecanismo por el cual la CPU selecciona la ISR se vio en **AyOC**. En E/S, la ISR permite que el driver atienda eventos del dispositivo, como la finalización de una lectura por DMA.

<a id="tema-14"></a>

### 3.4 Acceso directo a memoria (DMA)

El **DMA** (*Direct Memory Access*) permite que el hardware transfiera bloques de datos entre un dispositivo de E/S y la RAM.
*   **Mecánica.** La CPU configura la transferencia y puede realizar otras tareas mientras el controlador DMA mueve los datos. Al finalizar, el controlador puede avisarle mediante una interrupción.
*   **Implementación.** El driver indica la dirección del búfer en memoria, la cantidad de bytes y el sentido de la transferencia. El controlador DMA puede estar integrado en el dispositivo o ser un componente separado.
*   **Eficiencia.** En la E/S programada, la CPU copia los datos palabra por palabra. Delegar esa tarea al controlador DMA ahorra ciclos de CPU, especialmente al transferir bloques grandes.

**Ejemplo de lectura de disco**

1. El driver configura el DMA para transferir el bloque a la RAM y ordena al controlador de disco que lea el bloque.
2. El controlador de disco lee el bloque en su búfer interno y verifica su integridad. El búfer permite acumular los datos aunque el bus esté ocupado.
3. Cuando los datos están listos, el hardware DMA los transfiere del búfer del controlador a la RAM. A medida que avanza, actualiza la dirección de destino y la cantidad de bytes pendientes.
4. Al terminar, el hardware puede generar una interrupción. El driver verifica el resultado y puede despertar al proceso que esperaba la lectura. Los datos ya están en RAM.

**Uso del bus y direcciones**

- **Robo de ciclos (*cycle stealing*).** El DMA toma el bus para transferir una palabra a la vez, intercalando sus accesos con los de la CPU.
- **Modo ráfaga (*burst mode*).** El DMA transfiere varias palabras cada vez que obtiene el bus. Aprovecha mejor el bus, aunque la CPU y otros dispositivos pueden esperar más para acceder a él.
- **Direcciones de DMA.** El SO prepara el búfer y le da al dispositivo una dirección que pueda usar. Según el sistema, puede ser una dirección física o una dirección de E/S que una **IOMMU** traduce a una dirección física. El SO debe mantener disponibles los marcos del búfer durante la transferencia (véase [*pinning* en la teórica de memoria](teo5-memoria.md#53-páginas-especiales-y-no-swappeables)).

#### ¿Qué medir antes de agregar DMA?

Separá el tiempo que tarda el dispositivo en preparar los datos del tiempo de CPU dedicado a moverlos. Para eso, observá el volumen transferido, el tamaño de los bloques y cuánto tiempo pasa la CPU ejecutando las rutinas de copia del driver.

* **Transferencias grandes y frecuentes.** Si la CPU mueve datos palabra por palabra, DMA puede liberar ciclos para otros hilos. El ahorro debe compensar el costo de configurar y completar la transferencia.
* **Dispositivo lento y poca copia.** Si casi toda la espera corresponde al dispositivo, DMA puede ahorrar CPU aunque la solicitud tarde prácticamente lo mismo.

**Ejemplo.** Si una lectura tarda 10 ms y la CPU solo dedica 0,2 ms a copiar, delegar la copia puede liberar como máximo esos 0,2 ms de CPU por lectura, antes de descontar la gestión del DMA. Una interrupción avisa que ocurrió un evento. El DMA se encarga de mover los datos.

---

<a id="tema-15"></a>

## 4. Implementación de drivers

<a id="tema-16"></a>

### 4.1 Funciones del driver

Los **drivers** (o manejadores de dispositivos) son piezas críticas de software diseñadas para un hardware específico. Su función principal es actuar como traductor entre el sistema operativo y el controlador del dispositivo.
*   **Interacción con los Controllers:** Aceptan solicitudes genéricas de lectura o escritura enviadas por el SO o el usuario, y las traducen en comandos específicos que el controlador del hardware puede entender.
*   **Abstracción de Dispositivos:** Permiten que el SO trate distintos tipos de hardware (como diferentes marcas de discos rígidos) de manera uniforme.
*   **Manejo de Errores:** Detectan y gestionan errores durante la comunicación, como fallos en la lectura de un bloque o tiempos de espera agotados (*timeouts*).
*   **Control de Estado:** Se aseguran de que las solicitudes se ejecuten exitosamente, gestionando el estado del dispositivo (ocupado, listo o en error) y reportando el resultado al proceso que realizó la petición.

<a id="tema-17"></a>

### 4.2 API del driver y servicios del kernel

Dos preguntas importantes:
1. ¿Cuándo el código de usuario necesita hacer uso del driver del dispositivo?
2. ¿Qué funciones debería proveer el driver que programemos?
Para responder la segunda pregunta, la API del driver debería proveer los siguientes procedimientos para ser cargado por el sistema operativo:
| Función | Invocación |
| ------ | ------ |
| int driver_init() | Durante la carga del **SO** |
| int driver_open() | Al solicitar un open |
| int driver_close() | Al solicitar un close |
| int driver_read(int *data) | Al solicitar un read |
| int driver_write(int *data) | Al solicitar un write |
| int driver_remove() | Durante la descarga del **SO** |

Por otro lado, el Kernel debe implementar una serie de procedimientos para los drivers:
| Función | Descripción |
| ------ | ------ |
| void OUT(int IO_address, int data) | Escribe data en el registro de E/S |
| int IN(int IO_address) | Devuelve el valor almacenado en el registro de E/S |
| int request_irq(int irq, void* handler) | Asocia el procedimiento handler a la interrupción IRQ. Devuelve IRQ_ERROR si ya está asociado a otro handler |
| int irq_free(int irq) | Libera la interrupción IRQ del procedimiento asociado |

**Ejemplo con polling**

Una primera implementación de driver_write usando polling podría verse así:
```c
int driver_write(void* data) {
    OUT(LOC_TARGET, *data);
    OUT(LOC_CTRL, START);

    // Esperamos hasta que el dispositivo esté ocupado y luego listo
    while (IN(LOC_STATUS) != BUSY) {}
    while (IN(LOC_STATUS) != READY) {}

    // Leemos el resultado
    int res = IN(LOC_CTRL);

    if (res == JOYA) {
        return 1;
    } else if (res == BAJON) {
        return 0;
    }
    return -1;
}
```

Sin embargo, este código tiene dos problemas: no es seguro con los punteros que pasa el usuario y no contempla la concurrencia. La versión corregida:
```c
int driver_write(void* data) {
    // Copio los datos que me pasa el usuario de forma segura
    int codigo;
    copy_from_user(&codigo, data, sizeof(int));

    // Sección crítica
    mutex.lock();

    OUT(LOC_TARGET, codigo);
    OUT(LOC_CTRL, START);

    while (IN(LOC_STATUS) != BUSY) {}
    while (IN(LOC_STATUS) != READY) {}

    int resultado = IN(LOC_CTRL);
    mutex.unlock(); // Fin sección crítica

    if (resultado == JOYA) {
        return 1;
    } else if (resultado == BAJON) {
        return 0;
    } else {
        return -1;
    }
}
```

**Ejemplo con interrupciones**

También podemos implementar el driver usando interrupciones. La ventaja es que el procesador no queda ocioso y es el dispositivo quien avisa cuando está listo; la desventaja es que requiere más código:
```c
mutex acceso;
semaforo listo;
bool esperando;

int driver_init() {
    acceso = mutex_create();
    listo = semaforo_create(0);
    esperando = false;
    request_irq(CHINBOT_INT, handler);
}

void handler(int sig) {
    (void) sig;
    if (esperando && IN(LOC_STATUS) == READY) {
        // Si está esperando y el dispositivo está listo, salimos del estado de espera
        esperando = false;
        listo.signal(); // Señalamos que el driver puede utilizarse
    }
}

int driver_write(void* data) {
    int codigo;
    copy_from_user(&codigo, data, sizeof(int));

    // Bloqueamos el acceso al resto de procesos
    acceso.lock();

    OUT(LOC_TARGET, codigo);
    OUT(LOC_CTRL, START);

    // Esperamos a que el dispositivo esté listo (sin hacer polling)
    esperando = true;
    listo.wait();

    // Una vez listo, leemos el resultado
    int resultado = IN(LOC_CTRL);
    acceso.unlock(); // Fin sección crítica

    if (resultado == JOYA) {
        return 1;
    } else if (resultado == BAJON) {
        return 0;
    }
    return -1;
}
```

<a id="tema-18"></a>

### 4.3 Consideraciones de implementación

*   **Contexto de proceso:** Un driver siempre corre dentro del contexto de un proceso, lo que significa que puede acceder a sus datos. Hay que tener extremo cuidado con los punteros que pasa el usuario.
*   **Concurrencia:** Muchos procesos pueden querer utilizar el driver al mismo tiempo, por lo que se debe serializar su utilización para evitar *race conditions*.
*   **Inicialización:** Las primitivas de sincronización y las estructuras que requiere el driver se inicializan cuando se carga en el kernel con driver_init().
*   **Sin bibliotecas externas:** El driver no se linkea contra bibliotecas, por lo que solo puede usar funciones que sean parte del kernel.

---

<a id="tema-19"></a>

## 5. E/S de almacenamiento

<a id="tema-20"></a>

### 5.1 Planificación de disco

La planificación de E/S busca gestionar de manera eficiente la cola de solicitudes enviadas a los dispositivos de almacenamiento (especialmente discos rígidos / HDD), minimizando los tiempos mecánicos de acceso.

**Métricas de E/S a disco**

*   **Tiempo de búsqueda (*seek time*):** El tiempo más crítico; es el tiempo necesario para posicionar la cabeza lectora/escritora sobre el cilindro/pista correspondiente.
*   **Latencia rotacional:** El tiempo que tarda el disco en rotar hasta que el sector deseado queda bajo la cabeza lectora.
*   **Ancho de banda:** La cantidad total de bytes transferidos dividida por el tiempo total entre la primera solicitud y la última transferencia.

**Algoritmos de planificación de disco**

*   **FCFS / FIFO (*First Come, First Served*):**
    *   **Mecánica:** Atiende las solicitudes en el orden en que llegan a la cola.
    *   **Ventaja:** Sencillo de implementar e imparcial (no produce inanición).
    *   **Desventaja:** Ineficiente. La cabeza oscila salvajemente entre pistas distantes ("como bola sin manija"), resultando en un alto *seek time*.
*   **SSTF (*Shortest Seek Time First*):**
    *   **Mecánica:** Selecciona la solicitud que requiera el menor movimiento de la cabeza desde su posición actual (algoritmo goloso).
    *   **Ventaja:** Reduce sustancialmente el tiempo de búsqueda promedio en comparación con FCFS.
    *   **Desventaja:** No es óptimo y puede provocar **inanición (*starvation*)** en solicitudes lejanas si continúan llegando peticiones cercanas.
*   **SCAN (Algoritmo del Ascensor):**
    *   **Mecánica:** La cabeza se mueve continuamente de un extremo a otro del disco, atendiendo las solicitudes que encuentra en la dirección actual. Al llegar al extremo, invierte el sentido y atiende las demás.
    *   **Ventaja:** Evita la inanición y ofrece una distribución de tiempo de espera más uniforme.
    *   **Desventaja:** Las solicitudes que ingresan justo detrás del paso de la cabeza deben esperar a que esta realice el recorrido completo de ida y vuelta.

> **Nota:** En la práctica, los sistemas operativos combinan estas políticas con esquemas de prioridades (por ejemplo, para swapping de páginas de memoria o vaciado de cachés).

<a id="tema-21"></a>

### 5.2 Redundancia de almacenamiento (RAID)

**RAID** (*Redundant Array of Inexpensive Disks*) es un esquema que combina múltiples discos rígidos físicos en una única unidad lógica. Sus objetivos principales son mejorar el rendimiento (ancho de banda) y/o brindar tolerancia a fallos mediante redundancia de datos.

#### Técnicas de RAID

* **Striping (distribución por bandas).** Reparte bloques consecutivos del volumen lógico entre varios discos para que puedan trabajar en paralelo. El sistema de archivos determina qué bloques pertenecen a cada archivo. RAID solo ve direcciones de bloques.
* **Mirroring (espejado).** Mantiene copias idénticas de los datos en distintos discos. Si falla uno, se puede seguir leyendo desde otra copia.
* **Paridad.** Guarda información calculada a partir de los bloques de datos para poder reconstruir bloques perdidos. RAID 4 y RAID 5 usan XOR.

En los esquemas, cada columna representa un disco físico y cada fila de un arreglo con *striping* representa una franja (*stripe*). Suponemos que cada unidad de distribución (*chunk*) ocupa un bloque, aunque puede abarcar varios.

#### RAID 0 y RAID 1

Si A ocupa tres bloques consecutivos y B ocupa los tres siguientes, la distribución en dos discos queda así.

```text
 RAID 0             RAID 1
 D1   D2            D1   D2
 A1   A2            A1   A1
 A3   B1            A2   A2
 B2   B3            A3   A3
                    B1   B1
                    B2   B2
                    B3   B3
```

* **RAID 0 (striping puro).** Aprovecha toda la capacidad y permite leer A1 y A2 en paralelo. Si falla D2, se pierde el acceso al volumen completo. A1 y A3 siguen en D1, pero falta A2 y no hay redundancia para reconstruirlo.
* **RAID 1 (mirroring puro).** Cada disco contiene una copia completa. Las lecturas concurrentes pueden repartirse entre las copias y cada escritura debe actualizar todas. Con dos discos se aprovecha el 50 % de la capacidad total y con tres, el 33,3 %.

#### RAID 0+1 y RAID 10

Ambos requieren al menos cuatro discos y una cantidad par en las configuraciones siguientes. El orden de los niveles determina qué grupo queda afectado cuando falla un disco.

```text
    RAID 0+1 (espejo de franjas)       RAID 10 (franjas sobre espejos)
             RAID 1                               RAID 0
         /            \                       /            \
      RAID 0        RAID 0                 RAID 1        RAID 1
      D1  D2        D3  D4                 D1  D2        D3  D4
      A1  A2        A1  A2                 A1  A1        A2  A2
      A3  A4        A3  A4                 A3  A3        A4  A4
      A5  A6        A5  A6                 A5  A5        A6  A6
```

* **RAID 0+1.** Se forman dos grupos RAID 0 de igual tamaño y se espejan mediante RAID 1. Si falla D1, el primer grupo queda fuera de servicio. El arreglo depende de que el segundo grupo permanezca completo.
* **RAID 10 (1+0).** Se forman parejas en RAID 1 y se aplica RAID 0 entre ellas. Si falla D1, D2 conserva todos los bloques de esa pareja. La otra pareja sigue teniendo dos copias.

**Si D1 ya falló y todavía no se reconstruyó el arreglo**, estas son las consecuencias de una segunda falla en el esquema anterior.

| Segundo disco que falla | RAID 0+1 | RAID 10 |
|---|---|---|
| D2 | Sigue funcionando con el segundo grupo | Falla al perder ambas copias de la primera pareja |
| D3 o D4 | Falla al quedar ambos grupos incompletos | Sigue funcionando con un disco de cada pareja |

RAID 10 tolera más combinaciones de fallas. Con cuatro discos, sobrevive a cuatro de las seis parejas posibles de fallas. RAID 0+1 sobrevive a dos.

#### RAID 2 y RAID 3

* **RAID 2.** Distribuye los datos a nivel de bits y usa discos adicionales para almacenar códigos de corrección de errores (*ECC*, como los códigos de Hamming).
* **RAID 3.** Distribuye los datos a nivel de bytes y reserva un disco para la paridad. Los discos de datos trabajan en conjunto en cada transferencia.

#### RAID 4 y RAID 5

Ambos distribuyen datos por bloques, toleran la falla de un disco y destinan el equivalente a un disco a la paridad. La diferencia está en dónde se guardan los bloques de paridad.

```text
 RAID 4 (dedicada)       RAID 5 (distribuida)
 D1   D2   D3            D1   D2   D3
 A1   A2   P1            A1   A2   P1
 A3   A4   P2            A3   P2   A4
 A5   A6   P3            P3   A5   A6
```

* **RAID 4.** Cada escritura que modifica datos requiere actualizar la paridad en D3. Ese disco puede convertirse en un cuello de botella.
* **RAID 5.** Se configura un único arreglo de al menos tres discos. La posición de la paridad rota entre las franjas, lo que reparte las escrituras de paridad entre los discos. Calcular y actualizar la paridad sigue teniendo un costo, especialmente en escrituras pequeñas.

**Ejemplo de recuperación con XOR**

Cada bit del resultado de XOR vale 1 si los bits de entrada son distintos y 0 si son iguales. Para la primera franja, usamos valores de cuatro bits para simplificar.

```text
Cálculo de P1           Recuperación de A1 si falla D1
    A1 = 1010               P1 = 0110
XOR A2 = 1100           XOR A2 = 1100
         ----                    ----
    P1 = 0110               A1 = 1010
```

En el esquema de RAID 5, si falla D1 se reconstruye un bloque por franja.

| Franja | Bloque perdido | Cálculo |
|---|---|---|
| 1 | A1 (datos) | `P1 XOR A2` |
| 2 | A3 (datos) | `P2 XOR A4` |
| 3 | P3 (paridad) | `A5 XOR A6` |

El arreglo sigue funcionando en **modo degradado** y reconstruye los datos faltantes a medida que se necesitan. Al reemplazar D1, se reconstruye su contenido (*rebuild*), lo que puede reducir el rendimiento. Si también falla D2 antes de terminar, en la primera franja solo queda P1. Hay varios pares de valores de A1 y A2 que producen la misma paridad, por lo que no se pueden recuperar de forma unívoca.

#### RAID 6

Usa **dos cálculos de paridad independientes** por franja y distribuye ambos resultados entre los discos. Esto permite recuperar dos bloques perdidos por franja y tolerar la falla simultánea de dos discos. Guardar dos copias del mismo XOR no aportaría la segunda ecuación necesaria.

#### Comparación de niveles

Suponemos **N** discos de igual capacidad **C**, sin discos de reserva. La capacidad útil se calcula antes del formateo. En RAID 1 todos los discos forman un único espejo. En RAID 0+1 y RAID 10 se usan las configuraciones convencionales de dos grupos o de parejas, respectivamente.

| Nivel | Mínimo de discos | Capacidad útil | Fallas toleradas antes de reconstruir |
|---|---:|---:|---|
| RAID 0 | 2 | N × C | Ninguna |
| RAID 1 | 2 | C | Hasta N − 1 |
| RAID 0+1 | 4 (N par) | (N/2) × C | 1 garantizada, hasta N/2 si todas ocurren en el mismo grupo |
| RAID 10 | 4 (N par) | (N/2) × C | 1 garantizada, hasta N/2 si falla como máximo un disco por pareja |
| RAID 4 | 3 | (N − 1) × C | 1 |
| RAID 5 | 3 | (N − 1) × C | 1 |
| RAID 6 | 4 | (N − 2) × C | 2 |

Por ejemplo, con cuatro discos de 1 TB, RAID 0+1 y RAID 10 ofrecen 2 TB útiles, mientras que RAID 5 ofrece 3 TB.

> **Importante.** Los niveles con redundancia permiten seguir operando ante determinadas fallas de discos. RAID **no reemplaza a las copias de seguridad**. Si se borra un archivo por error, el arreglo también registra ese cambio.

---

<a id="tema-22"></a>

## Resumen

| Concepto | Descripción |
| ------ | ------ |
| **Driver** | Módulo de software del SO que maneja un dispositivo de E/S específico. |
| **Controller** | Componente HW que hace de interfaz entre el dispositivo y el driver. |
| **E/S síncrona** | El proceso se bloquea hasta que la E/S se completa. |
| **E/S asíncrona** | El proceso continúa ejecutando mientras la E/S ocurre en paralelo. |
| **Polling** | Espera activa: la CPU consulta periódicamente el estado del dispositivo. |
| **Interrupciones** | El dispositivo notifica a la CPU cuando termina, sin desperdiciar ciclos. |
| **ISR** | Interrupt Service Routine: handler que atiende una interrupción específica. |
| **DMA** | El hardware transfiere datos entre el dispositivo y la RAM después de que el driver configura la operación. Puede avisar mediante una interrupción al terminar. |
| **Spooling** | Buffer que serializa solicitudes a un dispositivo que no acepta envíos intercalados (ej. impresoras). |
| **Scheduling de E/S** | Reordena la cola de solicitudes (FCFS, SSTF, SCAN) para minimizar el tiempo de búsqueda (*seek time*) en disco. |
| **API del driver** | Conjunto de funciones (init, open, close, read, write, remove) que el driver expose al kernel. |
| **RAID** | Arreglo redundante de discos que combina *striping* (rendimiento), *mirroring* y/o paridad (tolerancia a fallos). No reemplaza a los backups. |

---

<a id="referencias"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 6 sobre entrada/salida y drivers.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulo 5, «Input/Output».
