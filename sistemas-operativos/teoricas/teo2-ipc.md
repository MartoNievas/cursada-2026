# Comunicación entre Procesos (IPC)

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**
---

## Índice de temas

- [1. Introducción](#tema-1)
  - [1.1 ¿Qué es IPC y para qué sirve?](#tema-2)
  - [1.2 Motivación con el ejemplo de Chrome](#tema-3)
  - [1.3 Los dos modelos de IPC](#tema-4)
  - [1.4 Comparación](#tema-5)
- [2. IPC por memoria compartida](#tema-6)
  - [2.1 Productor–consumidor](#tema-7)
  - [2.2 API POSIX de memoria compartida](#tema-8)
  - [2.3 Problema: condición de carrera](#tema-9)
- [3. IPC por paso de mensajes](#tema-10)
  - [3.1 Modelo general](#tema-11)
  - [3.2 Ejemplos de IPC en Unix](#tema-12)
- [4. Llamadas a procedimientos remotos (RPC)](#rpc)
- [5. IPC en ambientes locales y remotos](#ipc-local-remota)
- [Resumen](#tema-13)
- [Referencias](#tema-14)

---

<a id="tema-1"></a>

## 1. Introducción

**IPC** (InterProcess Communication) es el conjunto de mecanismos que permite a los procesos comunicarse entre sí, ya sea en el mismo equipo o entre equipos conectados en red.

<a id="tema-2"></a>

### 1.1 ¿Qué es IPC y para qué sirve?

- **Compartir información:** múltiples procesos acceden o intercambian datos, dado que varias aplicaciones pueden estar interesadas en la misma pieza de información debemos proporcionar un entorno que permita el acceso concurrente a dicha información.

- **Mejorar la velocidad de procesamiento:** dividir el trabajo en subprocesos que se ejecutan en paralelo. Esta aceleración solo puede lograrse si la computadora tiene múltiples **CPUs**.

- **Modularizar:** Es posible que queramos construir el sistema de manera modular, dividiendo las funciones del sistema en procesos o threads separados (como hace Chrome).

<a id="tema-3"></a>

### 1.2 Motivación con el ejemplo de Chrome

Antes, los browsers corrían como **un solo proceso**. Si un sitio web tenía un problema (bug, loop infinito, exploit), todo el browser se colgaba.

**Chrome resolvió esto con arquitectura multiproceso:**

| Tipo de proceso | Responsabilidad |
|-----------------|-----------------|
| **Browser** | Administra la interfaz de usuario, acceso a disco y red |
| **Renderer** | Muestra páginas web, ejecuta HTML y JavaScript. Uno nuevo por sitio. Corre en sandbox |
| **Plug-in** | Un proceso separado por cada tipo de plugin |

Cada pestaña es un proceso separado. Si una pestaña se cuelga, el resto del browser sigue funcionando.

<a id="tema-4"></a>

### 1.3 Los dos modelos de IPC

Los dos modelos que se estudian en esta teórica son la **memoria compartida** y el **paso de mensajes**.

```
   a. Memoria compartida              b. Paso de mensajes

   ┌──────────────┐                  ┌──────────────┐
   │  Proceso A   │                  │  Proceso A   │
   ├──────────────┤                  │  Proceso B   │
   │shared memory │                  ├──────────────┤
   ├──────────────┤                  │ message queue│
   │  Proceso B   │                  │m0│m1│m2│...  │
   ├──────────────┤                  ├──────────────┤
   │    kernel    │                  │    kernel    │
   └──────────────┘                  └──────────────┘
```

<a id="tema-5"></a>

### 1.4 Comparación

| Característica | Memoria compartida | Paso de mensajes |
|----------------|-------------------|-------------------|
| **Velocidad** | Muy rápida (acceso directo) | Más lento (interviene el kernel) |
| **Sincronización** | Los procesos coordinan el acceso a los datos | El canal puede bloquear la lectura o escritura |
| **Complejidad** | Mayor (evitar condiciones de carrera) | Menor |
| **Uso típico** | Gran volumen de datos, mismo equipo | Mensajes discretos, red |
---

<a id="tema-6"></a>

## 2. IPC por memoria compartida

La memoria compartida permite que dos o más procesos accedan a la **misma región de memoria** directamente. Cada proceso mapea esa región en su propio espacio de direcciones. Una vez mapeada, los procesos intercambian datos leyendo y escribiendo allí.

Los procesos necesitan permisos para mapear el mismo objeto de memoria compartida. También deben acordar el formato de los datos y sincronizar los accesos que puedan entrar en conflicto.

#### ¿Compartir un marco físico alcanza para comunicarse?

Supongamos que antes de `fork()` un contador vale 7. El hijo lo incrementa y termina. El padre espera su finalización con `wait()` y lee el contador.

* **Variable privada con CoW.** El padre lee **7**. Al escribir, el hijo obtiene su propia copia de la página.
* **Contador en un mapeo MAP_SHARED heredado.** El padre lee **8**. Ambos acceden al mismo objeto y la escritura es visible para el padre.

Si ambos incrementan el contador al mismo tiempo, hace falta sincronizar la actualización. Compartir memoria por sí solo no garantiza que el incremento sea atómico.

<a id="tema-7"></a>

### 2.1 Productor–consumidor

El problema del **productor–consumidor** es un ejemplo clásico de cooperación entre procesos mediante memoria compartida. Un proceso *productor* genera datos y los deposita en un búfer. Un proceso *consumidor* los retira y los procesa.

El búfer reside en la región de memoria compartida y puede ser acotado o no acotado. Si está vacío, el consumidor debe esperar a que haya datos. Si el búfer es acotado y está lleno, el productor debe esperar a que se libere espacio. En ambos casos, los procesos necesitan [sincronizar el acceso al búfer](teo4-sincronizacion-p1.md).

**Ejemplo con un búfer acotado**

El arreglo y los índices se comparten entre ambos procesos. `in` indica dónde se inserta el próximo elemento y `out` indica de dónde se retira.

```c
#define BUFFER_SIZE 10

typedef struct {
    /* Campos del elemento */
} item;

item buffer[BUFFER_SIZE];
int in = 0;
int out = 0;
```

**Productor**

```c
item next_produced;

while (true) {
    /* Producir un elemento en next_produced */

    while (((in + 1) % BUFFER_SIZE) == out)
        ; /* Esperar mientras el búfer esté lleno */

    buffer[in] = next_produced;
    in = (in + 1) % BUFFER_SIZE;
}
```

**Consumidor**

```c
item next_consumed;

while (true) {
    while (in == out)
        ; /* Esperar mientras el búfer esté vacío */

    next_consumed = buffer[out];
    out = (out + 1) % BUFFER_SIZE;

    /* Procesar el elemento en next_consumed */
}
```

El ejemplo es esquemático. En una implementación real, las lecturas y escrituras de los índices compartidos deben sincronizarse.

<a id="tema-8"></a>

### 2.2 API POSIX de memoria compartida

```c
// Crear/abrir región de memoria compartida
int fd = shm_open("/mi_shm", O_CREAT | O_RDWR, 0666);

// Establecer tamaño
ftruncate(fd, sizeof(int));

// Mapear en el espacio de direcciones del proceso
int *ptr = mmap(NULL, sizeof(int), PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);

// Usar la memoria
*ptr = 42;  // escribe
printf("%d\n", *ptr);  // lee

// Limpiar
munmap(ptr, sizeof(int));
close(fd);
shm_unlink("/mi_shm");  // eliminar la región
```

<a id="tema-9"></a>

### 2.3 Problema: condición de carrera

Cuando dos procesos modifican un mismo dato en memoria compartida, **el resultado puede depender del orden en que se intercalan sus operaciones**. Eso es una condición de carrera.

```
Proceso A:           Proceso B:
lee valor = 5        lee valor = 5
suma 1               suma 1
escribe 6            escribe 6

¡El resultado debería ser 7, pero es 6!
```

Incrementar el valor implica tres pasos. Cada proceso lee el dato, le suma uno y escribe el resultado. Si ambos leen `5` antes de que alguno escriba, los dos calculan `6` y guardan ese mismo valor. Así se pierde uno de los incrementos. Esto puede ocurrir incluso en un solo núcleo si el planificador intercala la ejecución de los procesos.

Para evitar que se pierda un incremento, los procesos deben coordinar el acceso al contador durante toda la actualización. Un mutex compartido es una forma de hacerlo y se estudia en la [teórica de sincronización entre procesos](teo4-sincronizacion-p1.md).

---

<a id="tema-10"></a>

## 3. IPC por paso de mensajes

El **paso de mensajes** permite que los procesos intercambien datos y coordinen sus acciones mediante un canal de comunicación. Cada proceso conserva su propio espacio de direcciones. El canal puede conectar procesos del mismo equipo o de equipos distintos, como ocurre en una aplicación de chat.

<a id="tema-11"></a>

### 3.1 Modelo general

Las operaciones básicas son `send()` para enviar y `receive()` para recibir. Según la interfaz, los mensajes pueden tener tamaño fijo o variable. El diseño del canal determina cómo se identifica al destinatario, cuándo espera cada proceso y cuántos mensajes pueden quedar pendientes.

#### 3.1.1 Comunicación directa e indirecta

- **Directa.** El emisor identifica al proceso destinatario, por ejemplo con `send(P, mensaje)`. Según la interfaz, el receptor puede elegir un remitente específico o aceptar mensajes de cualquiera, ejemplos de esto en UNIX puede ser la syscall `kill` la cual pide como parametro el **PID** del proceso.
- **Indirecta.** El emisor envía al buzón o cola `A` con `send(A, mensaje)`, y el receptor lee de ese mismo buzón con `receive(A, mensaje)`. Si varios procesos intentan recibir del mismo buzón, la política del canal determina cuál obtiene cada mensaje. Ejemplo de esto en UNIX pueden ser los pipes o cola de mensajes donde el `A` seria el **file descriptor (fd)**.

#### 3.1.2 Envío y recepción bloqueantes

| Operación | Bloqueante | No bloqueante |
| --- | --- | --- |
| `send()` | Puede esperar hasta que el canal acepte el mensaje o el receptor lo reciba, según la interfaz. | Devuelve el control de inmediato e indica si el envío pudo realizarse. |
| `receive()` | Espera hasta que haya un mensaje disponible. | Devuelve un mensaje si hay uno disponible o indica que no hay ninguno. |

#### 3.1.3 Capacidad del canal

- **Capacidad cero.** El canal no almacena mensajes pendientes. Para completar el envío, emisor y receptor tienen que encontrarse en la operación de intercambio. Esto se conoce como *rendezvous*.
- **Capacidad acotada.** El canal puede guardar hasta una cantidad finita de mensajes. Si se llena, un envío bloqueante espera a que se libere espacio.
- **Capacidad no acotada.** En este modelo ideal, un envío nunca espera por falta de espacio en la cola.

#### 3.1.4 Productor–consumidor con mensajes

El productor genera un elemento y lo entrega con `send()`. El consumidor lo obtiene con `receive()` y lo procesa. Con un canal acotado y operaciones bloqueantes, el productor espera cuando el canal está lleno y el consumidor espera cuando está vacío. El canal gestiona la espera y el almacenamiento, que en el ejemplo de memoria compartida se coordinaban sobre el búfer y sus índices.

Si ambos procesos están en el mismo equipo, un **pipe** sirve cuando el productor entrega datos en orden y el consumidor los procesa a medida que llegan. Si el pipe está lleno, una escritura bloqueante espera a que se libere espacio y una no bloqueante puede devolver `EAGAIN` cuando no puede transferir ningún byte. En un canal de mensajes de capacidad cero, un envío bloqueante espera a que el receptor esté listo para recibir. La **memoria compartida** sirve cuando ambos procesos necesitan consultar o modificar distintas posiciones de una misma estructura. En ese caso, los procesos deben coordinar esos accesos, como en el ejemplo del contador de la sección 2.3.

<a id="tema-12"></a>

### 3.2 Ejemplos de IPC en Unix

En Unix, los pipes y los sockets se manejan mediante descriptores de archivo. Los pipes y los sockets de flujo, como TCP, transportan una secuencia de bytes. Si la aplicación necesita distinguir mensajes dentro de ese flujo, debe definir sus límites.

#### 3.2.1 La interfaz de Unix

Una facilidad del mecanismo de pasos de mensajes es que proporciona al menos dos operaciones primitivas `send(message)` y `receive(message)` en el caso particular de sistemas Unix se aprovecha una de las ideas más elegantes la cual es que **todo se modela como un archivo**:

- El teclado → `/dev/stdin` (fd=0)
- La pantalla → `/dev/stdout` (fd=1)
- Un disco → `/dev/sda`
- Un pipe → fd en la tabla de descriptores
- Un socket → fd en la tabla de descriptores
- Una impresora → `/dev/lp0`

Esto permite que las mismas syscalls (`read()`, `write()`, `close()`) funcionen para todos los recursos, logrando una API uniforme y composable.

#### 3.2.2 Descriptores de archivo

- **Intuitivamente:** representan instancias de archivos abiertos
- **Concretamente:** son índices en una tabla que indica los archivos abiertos por el proceso

Cada proceso en UNIX tiene su **propia tabla de file descriptors** (almacenada en su PCB) al momento de ser creado.

```
File Descriptor Table:
┌───┬───────────────────┐
│ 0 │ ──────────────────────> teclado (stdin)
├───┤
│ 1 │ ──────────────────────> pantalla (stdout)
├───┤
│ 2 │ ──────────────────────> pantalla (stderr)
├───┤
│ 3 │ ──────────────────────> /path/to/file
├───┤
│ 4 │ ──────────────────────> /path/to/file2
└───┘
```

**Los tres file descriptors estándar**

La mayoría de los procesos esperan tener abiertos 3 file descriptors al inicio:

| FD | Nombre | Destino típico |
|----|--------|----------------|
| **0** | stdin (standard input) | Teclado |
| **1** | stdout (standard output) | Pantalla |
| **2** | stderr (standard error) | Pantalla |

> **Importante:** En Unix, **el teclado y la pantalla se modelan como archivos**. Todo es un archivo.

**Herencia de file descriptors**

Los file descriptors se **heredan** de padre a hijo al usar `fork()`, y se mantienen en la llamada a `execve()`. Esto es fundamental para el funcionamiento de los pipes.

**La Global File Table**

El kernel mantiene una **Global File Table** que registra:
- Modo de apertura (read-only, write-only, read-write)
- Offset actual de lectura/escritura
- Contador de referencias (`ref_count`)

Cuando dos file descriptors (de cualquier proceso) apuntan al mismo archivo, comparten el offset.

```
FD Table (proceso)    Global File Table    Inode Table
┌───┐                ┌──────────────────┐  ┌──────────────┐
│ 0 │ ──────────────>│read-only; off:0  │──>│  /dev/tty    │
│   │                │ref_count = 1     │  │              │
├───┤                ├──────────────────┤  ├──────────────┤
│ 1 │ ──────────────>│write-only; off:0 │──>│  /dev/tty    │
│ 2 │ ──────────────>│ref_count = 2     │  │              │
├───┤                ├──────────────────┤  ├──────────────┤
│ 3 │ ──────────────>│read-only; off:20 │──>│/path/to/file │
└───┘                │ref_count = 1     │  └──────────────┘
                     └──────────────────┘
```

#### 3.2.3 Lectura y escritura con `read()` y `write()`

```c
ssize_t read(int fd, void *buf, size_t count);
ssize_t write(int fd, const void *buf, size_t count);
```

| Parámetro | Descripción |
|-----------|-------------|
| `fd` | File descriptor |
| `buf` | Puntero al buffer de datos |
| `count` | Cantidad máxima de bytes a leer/escribir |
| **Retorno** | Bytes leídos/escritos, -1 en caso de error |

> El comportamiento de `read()` y `write()` **depende del tipo de file descriptor**. Para un archivo regular, es determinístico. Para un pipe o socket, puede bloquearse.

#### 3.2.4 Redirección de la salida con `dup2()`

**¿Cómo funciona `>`?**

Cuando escribimos en bash:
```bash
echo "Hola mundo" > archivo.txt
```

La consola:
1. Abre `archivo.txt` → obtiene fd = 3
2. Llama a `dup2(3, 1)` → hace que fd=1 (stdout) apunte al mismo archivo que fd=3
3. Ahora cuando `echo` escribe en stdout (fd=1), escribe en el archivo

**La función dup2**

```c
int dup2(int oldfd, int newfd);
```

**Efecto:** pisa en `newfd` el contenido que está en `oldfd`.

```
ANTES de dup2(3, 1):          DESPUÉS de dup2(3, 1):
┌───┐                         ┌───┐
│ 0 │──> teclado              │ 0 │──> teclado
│ 1 │──> pantalla     →→→     │ 1 │──> archivo.txt  ← cambió!
│ 2 │──> pantalla             │ 2 │──> pantalla
│ 3 │──> archivo.txt          │ 3 │──> archivo.txt
└───┘                         └───┘
```

#### 3.2.5 Comunicación local con pipes

**¿Qué es un pipe?**

Un pipe es un "pseudo archivo" que **esconde** una forma de IPC. Es:
- Un **archivo temporal y anónimo** que vive en memoria (no en disco)
- Actúa como un **buffer** para leer y escribir de manera secuencial
- Un **byte stream**: no hay separación por mensajes, es una secuencia continua de bytes

**Tipos de pipes**

**Ordinary pipes (anónimos):**
```bash
ls -l | grep ".so"   # el stdout de ls se conecta al stdin de grep
```

**Named pipes (FIFO):**
```bash
mkfifo -m 0640 /tmp/mi_tuberia   # crea un archivo especial en el filesystem
```

Los named pipes persisten en el sistema de archivos y pueden ser usados por procesos sin relación padre-hijo.

**Creación de un pipe**

```c
int pipe(int pipefd[2]);
```

Después de ejecutar `pipe()`:
- `pipefd[0]` → file descriptor para **leer** del pipe
- `pipefd[1]` → file descriptor para **escribir** al pipe

```
pipefd[1]          BUFFER EN MEMORIA          pipefd[0]
  write ──────────────────────────────────────> read
        → [byte][byte][byte]...[byte][byte] →
```

**Pipe + fork: comunicación entre padre e hijo**

El padre crea el pipe antes de llamar a `fork()` para que el hijo herede ambos descriptores. En este ejemplo, el padre conserva el extremo de escritura y el hijo conserva el de lectura.

```c
int pipefd[2];
pipe(pipefd);   // crear el pipe ANTES del fork

pid_t pid = fork();

if (pid == 0) {
    // HIJO: va a leer
    close(pipefd[1]);          // cerrar extremo de escritura (no lo usamos)
    char buf[100];
    ssize_t n = read(pipefd[0], buf, sizeof(buf));
    if (n > 0) {
        fwrite(buf, 1, n, stdout);
    }
    close(pipefd[0]);
} else {
    // PADRE: va a escribir
    close(pipefd[0]);               // cerrar extremo de lectura (no lo usamos)
    write(pipefd[1], "Hola!", 5);   // escribir en el pipe
    close(pipefd[1]);
    wait(NULL);
}
```

**Cierre de los extremos del pipe**

- El hijo cierra su copia del extremo de escritura. `read()` devuelve `0` (EOF) cuando se consumieron todos los bytes y se cerraron todos los descriptores de escritura. Si el hijo conserva su copia, puede quedar esperando más datos incluso después de que el padre cierre la suya.
- El padre cierra su copia del extremo de lectura. Así, si el hijo también cierra el suyo, el kernel puede detectar que el pipe se quedó sin lectores.

**Pipe en la tabla de file descriptors**

Cuando se crea un pipe y luego se hace fork:

```
PADRE:                           HIJO:
┌───┐                           ┌───┐
│ 0 │──> teclado                │ 0 │──> teclado
│ 1 │──> pantalla               │ 1 │──> pantalla
│ 2 │──> pantalla               │ 2 │──> pantalla
│ 3 │──> pipe[IN]  <── PIPE ──> │ 3 │──> pipe[IN]
│ 4 │──> pipe[OUT] <──     ──>  │ 4 │──> pipe[OUT]
└───┘                           └───┘
```

Los file descriptors del padre se **copian** al hijo y apuntan a los mismos extremos del pipe.

**Implementación de `ls -l | grep ".so"` en C**

```c
int pipefd[2];
pipe(pipefd);

if (fork() == 0) {
    // HIJO ejecuta "ls -l"
    close(pipefd[0]);           // no lee
    dup2(pipefd[1], 1);         // stdout → extremo de escritura del pipe
    close(pipefd[1]);
    execlp("ls", "ls", "-l", NULL);
} else {
    // PADRE ejecuta "grep .so"
    close(pipefd[1]);           // no escribe
    dup2(pipefd[0], 0);         // stdin → extremo de lectura del pipe
    close(pipefd[0]);
    execlp("grep", "grep", ".so", NULL);
}
```

**Diagrama del flujo:**
```
echo      OUT──> 4 ──> pipe buffer ──> 3 ──> IN   wc
process                                           process
```

#### 3.2.6 Comunicación local y en red con sockets

**¿Qué es un socket?**

Un socket es una interfaz de comunicación entre procesos que permite el intercambio de datos. Extiende el concepto de pipe a la comunicación en red.

**Tipos de sockets en Unix**

**Sockets Unix (AF_UNIX / AF_LOCAL):**
- Comunicación rápida y eficiente **dentro del mismo sistema**
- Usan archivos en el filesystem como puntos de conexión
- No requieren configuración de red
- Menor latencia

**Sockets de red (AF_INET, AF_INET6):**
- Usan **direcciones IP y puertos**
- Permiten comunicación entre **diferentes máquinas**
- Mayor latencia y overhead por protocolos de red (TCP/IP)

Se proveen syscalls homogéneas para manejarlos, independientemente del tipo.

**Creación de un socket**

```c
int socket(int domain, int type, int protocol);
```

| Parámetro | Valores comunes |
|-----------|----------------|
| `domain` | `AF_UNIX` (local), `AF_INET` (IPv4), `AF_INET6` (IPv6) |
| `type` | `SOCK_STREAM` (TCP, orientado a conexión), `SOCK_DGRAM` (UDP, sin conexión) |
| `protocol` | Generalmente 0 (automático) |

**Flujo de un servidor TCP**

```
SERVIDOR                          CLIENTE
   |                                 |
socket()                          socket()
   |                                 |
bind()                               |
   |                                 |
listen()                             |
   |                              connect() ─────────────────────>
accept() <─────────────────────────────────────────────────────── |
   |                                 |
read()/write() <──────────────────> read()/write()
   |                                 |
close()                           close()
```

**Ejemplo: servidor TCP simple en C**

```c
// Servidor
int server_fd = socket(AF_INET, SOCK_STREAM, 0);

struct sockaddr_in addr = {
    .sin_family = AF_INET,
    .sin_port = htons(8080),
    .sin_addr.s_addr = INADDR_ANY
};

bind(server_fd, (struct sockaddr*)&addr, sizeof(addr));
listen(server_fd, 5);

int client_fd = accept(server_fd, NULL, NULL);
char buf[256];
read(client_fd, buf, sizeof(buf));
write(client_fd, "Pong", 4);
close(client_fd);
close(server_fd);
```

```c
// Cliente
int sock_fd = socket(AF_INET, SOCK_STREAM, 0);

struct sockaddr_in server_addr = {
    .sin_family = AF_INET,
    .sin_port = htons(8080),
};
inet_pton(AF_INET, "127.0.0.1", &server_addr.sin_addr);

connect(sock_fd, (struct sockaddr*)&server_addr, sizeof(server_addr));
write(sock_fd, "Ping", 4);
char buf[256];
read(sock_fd, buf, sizeof(buf));
close(sock_fd);
```
---

<a id="rpc"></a>

## 4. Llamadas a procedimientos remotos (RPC)

Una **RPC** (*Remote Procedure Call*) permite que un proceso invoque un procedimiento de otro proceso, generalmente en otra máquina, con una sintaxis similar a la de una llamada local. Por debajo, ambos procesos se comunican mediante **paso de mensajes**.

### 4.1 ¿Cómo funciona una RPC sincrónica?

Supongamos que un cliente llama a `consultarStock(42)` y el inventario está en un servidor.

1. El cliente llama a una función local que representa al procedimiento remoto, el **stub del cliente**.
2. El stub empaqueta el identificador de la operación y el argumento `42` en un mensaje (*marshalling*). El sistema de RPC envía el pedido y el hilo que hizo la llamada espera la respuesta.
3. El **stub del servidor** desempaqueta los argumentos (*unmarshalling*) e invoca al procedimiento local que consulta el inventario.
4. El procedimiento devuelve la cantidad disponible. El stub del servidor empaqueta el resultado y el sistema de RPC envía la respuesta.
5. El stub del cliente desempaqueta el resultado y lo devuelve al programa que hizo la llamada.

### 4.2 ¿Qué diferencias hay con una llamada local?

- **Parámetros.** Un puntero del cliente identifica una dirección en su propio espacio virtual. Si el servidor necesita leer un arreglo, hay que transmitir sus elementos o acordar cómo acceder a ellos. Enviar solo la dirección no alcanza.
- **Latencia.** Al tiempo de ejecución se suman la conversión de los datos y el viaje de ida y vuelta de los mensajes.
- **Fallas parciales.** Si vence el tiempo de espera (*timeout*), el cliente puede desconocer si el servidor ejecutó el pedido. Por ejemplo, el servidor pudo haber descontado una unidad del stock y haberse perdido la respuesta. Reintentar el descuento podría duplicarlo. Una forma de evitarlo es identificar cada pedido y hacer que el servidor recuerde cuáles ya procesó.

---

<a id="ipc-local-remota"></a>

## 5. IPC en ambientes locales y remotos

En un **ambiente local**, los procesos se ejecutan en la misma máquina y pueden usar recursos de un mismo kernel. En un **ambiente remoto**, los procesos están en máquinas distintas y se comunican a través de una red.

| Mecanismo | Local | Remoto | ¿Qué ofrece? |
|---|---|---|---|
| Memoria compartida POSIX | Sí | No | Una región de memoria común. Los procesos deben coordinar los accesos concurrentes. |
| Pipe anónimo o FIFO | Sí | No | Un flujo unidireccional de bytes. Una FIFO permite que los procesos encuentren el canal por su nombre. |
| Socket Unix | Sí | No | Comunicación entre procesos del mismo sistema mediante flujos de bytes o datagramas. |
| Socket TCP/IP | Sí | Sí | Un flujo ordenado de bytes. La aplicación define dónde termina cada mensaje. |
| Socket UDP/IP | Sí | Sí | Datagramas que conservan los límites de cada mensaje, sin garantía de entrega ni de orden. |
| RPC | Sí | Sí | Invocación de operaciones mediante pedidos y respuestas. Puede implementarse sobre sockets. |

**¿Cómo elegir?** Para conectar la salida de un comando con la entrada de otro en una misma máquina, alcanza con un pipe. Si dos procesos locales intercambian grandes volúmenes de datos, la memoria compartida puede ahorrar copias. Si el servicio debe funcionar también en otra máquina, se pueden usar sockets IP o una biblioteca de RPC que gestione el intercambio de mensajes.

**Para el final.** El paso de mensajes sirve tanto para IPC local como remota. Por ejemplo, dos procesos pueden usar TCP en la misma máquina mediante la interfaz de *loopback* (`127.0.0.1` en IPv4). La diferencia entre sockets y RPC está en el nivel de abstracción. Con sockets, el programador maneja el envío y la recepción de datos. Con RPC, invoca un procedimiento.

---

<a id="tema-13"></a>

## Resumen

| Concepto | Descripción |
|----------|-------------|
| **IPC** | Mecanismos que permiten a los procesos intercambiar datos y coordinar su ejecución |
| **Memoria compartida** | Dos o más procesos mapean una misma región y sincronizan los accesos que puedan entrar en conflicto |
| **Productor–consumidor** | El productor entrega datos y el consumidor los retira. Si el búfer está vacío, el consumidor espera. Si es acotado y está lleno, espera el productor |
| **Condición de carrera** | El resultado depende del orden en que se intercalan las operaciones, como cuando se pierde un incremento compartido |
| **Memoria compartida POSIX** | `shm_open()` abre o crea el objeto y `mmap()` lo mapea en el espacio de direcciones de cada proceso |
| **Paso de mensajes** | Los procesos intercambian datos mediante un canal con operaciones de envío y recepción |
| **Comunicación directa e indirecta** | El emisor identifica al proceso destinatario o envía el mensaje a un buzón compartido |
| **Envío y recepción bloqueantes** | El emisor puede esperar a que se acepte el mensaje y el receptor espera si no hay datos. Las variantes no bloqueantes devuelven el control de inmediato |
| **Capacidad del canal** | Con capacidad cero, emisor y receptor deben coincidir para intercambiar el mensaje (*rendezvous*). Una cola acotada puede llenarse y una no acotada es un modelo ideal |
| **Descriptor de archivo** | Índice en la tabla del proceso que identifica un recurso abierto, como un archivo, un extremo de un pipe o un socket |
| **`read()` y `write()`** | Leen y escriben bytes a través de un descriptor |
| **`dup2(old, new)`** | Hace que `new` refiera a la misma descripción de archivo abierto que `old`. Se usa para redirigir la entrada o la salida estándar |
| **Pipe anónimo** | Canal local con un flujo unidireccional de bytes. Puede crearse antes de `fork()` para que el hijo herede los descriptores |
| **FIFO (pipe con nombre)** | Canal local con un flujo de bytes accesible por un nombre en el sistema de archivos |
| **Socket Unix** | Extremo de comunicación local que puede transportar un flujo de bytes o datagramas |
| **Socket TCP** | Extremo de comunicación local o en red que transporta un flujo bidireccional de bytes. La aplicación define los límites de sus mensajes |
| **RPC** | Invoca un procedimiento en otro proceso mediante mensajes de pedido y respuesta |
| **IPC local y remota** | Pipes, memoria compartida POSIX y sockets Unix son locales. Los sockets IP y las RPC también permiten comunicarse entre máquinas |

---

<a id="tema-14"></a>

## Referencias

- Abraham Silberschatz, Peter B. Galvin y Greg Gagne. *Operating System Concepts*, capítulo 3.
- Maarten van Steen y Andrew S. Tanenbaum. [*Distributed Systems*, 3.ª edición, sección 4.2, «Remote Procedure Call»](https://www.cs.nthu.edu.tw/~ychung/slides/CSC6032/Distributed_Systems_3rd-Edition.pdf#page=191).
