# Sistema de Archivos

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

## Índice de temas

- [1. Proceso de Booteo](#tema-1)
  - [1.1 MBR (Master Boot Record)](#tema-2)
  - [1.2 GPT (GUID Partition Table)](#tema-3)
  - [1.3 GRUB (GRand Unified Bootloader)](#tema-4)
- [2. Sistema de Archivos](#tema-5)
  - [2.1 Responsabilidades del File System.](#tema-6)
  - [2.2 Nomenclatura de archivos.](#tema-7)
  - [2.3 Aspectos importantes a tener en cuenta.](#tema-8)
- [3. Archivos](#tema-9)
  - [3.1 ¿Qué es un archivo?](#tema-10)
  - [3.2 Estructura de archivos](#tema-11)
  - [3.3 Tipos de archivos](#tema-12)
  - [3.4 Acceso a archivos](#tema-13)
  - [3.5 Atributos de los archivos](#tema-14)
  - [3.6 Operaciones sobre archivos](#tema-15)
- [4. Directorios](#tema-16)
  - [4.1 Sistema de directorios de un solo nivel](#tema-17)
  - [4.2 Sistema de directorios jerárquico](#tema-18)
  - [4.3 Nombres de rutas](#tema-19)
  - [4.4 Operaciones sobre directorios](#tema-20)
  - [4.5 Archivos compartidos y enlaces](#tema-21)
- [5. Implementación de Archivos](#tema-22)
  - [5.1 Esquema 1: Bloques contiguos](#tema-23)
  - [5.2 Esquema 2: Lista enlazada de bloques](#tema-24)
  - [5.3 Esquema 3: Tabla de asignación de archivos (FAT)](#tema-25)
  - [5.4 Esquema 4: I-Nodes](#tema-26)
- [6. Implementación de Directorios](#tema-27)
  - [6.1 Mapeo de entradas](#tema-28)
  - [6.2 Estructura en bloques](#tema-29)
  - [6.3 Nombres de longitud variable](#tema-30)
  - [6.4 Directorio raíz y resolución de rutas](#tema-31)
  - [6.5 Entradas especiales de navegación](#tema-32)
  - [6.6 Búsqueda de entradas](#tema-33)
- [7. Gestión del Espacio en Disco](#tema-34)
  - [7.1 Tamaño de bloque](#tema-35)
  - [7.2 Fragmentación interna y aprovechamiento del espacio](#tema-36)
  - [7.3 Administración de bloques libres](#tema-37)
  - [7.4 Cuotas de disco](#tema-38)
- [8. Estructura Interna: Ext2](#tema-39)
- [9. Punto de Montaje](#tema-40)
- [10. NFS y el Virtual File System](#tema-41)
  - [10.1 Virtual File System (VFS)](#tema-42)
  - [10.2 Del nombre del archivo a la lectura](#tema-43)
  - [10.3 Network File System (NFS)](#tema-44)
- [11. Caché](#tema-45)
  - [11.1 Lectura y reemplazo de bloques](#tema-46)
  - [11.2 Políticas de escritura](#tema-47)
  - [11.3 Caché unificada](#tema-48)
- [12. Consistencia](#tema-49)
  - [12.1 Verificación con fsck](#tema-50)
  - [12.2 Consistencia de los bloques](#tema-51)
  - [12.3 Consistencia de los directorios y los i-nodos](#tema-52)
  - [12.4 Alternativas a la verificación completa](#tema-53)
- [13. Journaling](#tema-54)
  - [13.1 La naturaleza del problema: eliminación de un archivo](#tema-55)
  - [13.2 Cómo funciona el Journaling](#tema-56)
  - [13.3 Idempotencia](#tema-57)
- [14. Rendimiento del Sistema de Archivos](#tema-58)
  - [14.1 Lectura anticipada de bloques](#tema-59)
  - [14.2 Ubicación de los bloques en discos rígidos](#tema-60)
  - [14.3 Rendimiento y consistencia](#tema-61)
- [15. LVM (Logical Volume Management)](#tema-62)
  - [15.1 Cómo organizar los discos de un volumen redundante](#tema-63)
- [Resumen](#tema-64)
- [Referencias](#referencias)

---

<a id="tema-1"></a>

## 1. Proceso de Booteo

El **booteo** o arranque abarca desde el encendido del equipo hasta que el sistema está listo para usarse.

1. **BIOS o UEFI** inicializa el hardware básico.
2. **El cargador de arranque** (por ejemplo, GRUB) selecciona y carga el kernel.
3. **El kernel** inicializa el sistema operativo.
4. **El proceso init** (por ejemplo, systemd) inicia los servicios del sistema.
5. **Login** permite que el usuario inicie sesión.

<a id="tema-2"></a>

### 1.1 MBR (Master Boot Record)

Es un esquema de particionado tradicional asociado a **BIOS** (*Basic Input/Output System*). El primer sector del disco contiene el código de arranque y la tabla de particiones. Admite hasta cuatro particiones primarias. Una de ellas puede ser extendida y contener particiones lógicas. Con sectores lógicos de 512 bytes, se pueden direccionar aproximadamente 2 TB.

<a id="tema-3"></a>

### 1.2 GPT (GUID Partition Table)

Es un esquema de particionado asociado a **UEFI** (*Unified Extensible Firmware Interface*). Admite discos y particiones de mayor tamaño que MBR. Una configuración habitual permite hasta 128 particiones.

<a id="tema-4"></a>

### 1.3 GRUB (GRand Unified Bootloader)

**GRUB** permite elegir entre varios sistemas operativos. En Linux, carga el kernel comprimido (habitualmente en `/boot/vmlinuz*`) y le cede el control. En un equipo con arranque dual, también puede transferir el control al cargador de otro sistema operativo (*chainloading*).

---

<a id="tema-5"></a>

## 2. Sistema de Archivos

Para administrar los archivos, el kernel incluye un módulo encargado de organizar la información en disco: el **sistema de archivos** o *file system*.

Algunos sistemas operativos soportan solo uno (por ejemplo, DOS solo soporta FAT), mientras que otros admiten varios (Windows soporta FAT, FAT32, NTFS, entre otros). En los Unix modernos, el soporte suele venir incluido para varios sistemas de archivos y, mediante módulos dinámicos de kernel, puede extenderse a casi cualquiera.

<a id="tema-6"></a>

### 2.1 Responsabilidades del File System.

Una de las responsabilidades más elementales es definir cómo se organizan lógicamente los archivos:

- **Organización interna:** cómo se estructura la información *dentro* de un archivo. Tanto Windows como Unix usan secuencias de bytes, dejando la responsabilidad de la estructura al usuario o la aplicación.
- **Organización externa:** cómo se ordenan los archivos entre sí. Hoy en día todos los sistemas de archivos soportan el concepto de **directorios**, lo que da lugar a una organización jerárquica con forma de árbol.

La mayoría también soporta la noción de **link**: un alias o nombre alternativo que apunta al mismo archivo. En Linux, se crean con el comando `ln`.

<a id="tema-7"></a>

### 2.2 Nomenclatura de archivos.

El sistema de archivos también determina las reglas para nombrar archivos, incluyendo:

- Caracteres de separación de directorio (`/` en Unix, `\` en Windows).
- Si los archivos tienen o no extensión.
- Restricciones de longitud y caracteres permitidos.
- Distinción o no entre mayúsculas y minúsculas (*case sensitivity*).
- Si el nombre está o no prefijado por el equipo donde se encuentra.
- Punto de montaje.

<a id="tema-8"></a>

### 2.3 Aspectos importantes a tener en cuenta.

Más allá de las decisiones anteriores, hay preguntas fundamentales que todo FS debe responder:

- ¿Cómo se representan los archivos en disco?
- ¿Cómo se gestiona el espacio libre?
- ¿Qué se hace con los metadatos?

Las respuestas a estas preguntas determinan las características del **FS**, especialmente en cuanto a rendimiento y confiabilidad.

---

<a id="tema-9"></a>

## 3. Archivos

<a id="tema-10"></a>

### 3.1 ¿Qué es un archivo?

Un archivo es un mecanismo de abstracción con nombre de información relacionada que se registra en el almacenamiento secundario. Para nosotros —y para los sistemas operativos como Unix— los archivos no tienen estructura interna predefinida; para darles una, se puede incluir una extensión que indique su contenido:

- `archivo.txt` — archivo con contenido de texto.
- `archivo.tex` — archivo con código fuente de LaTeX.
- `archivo.c` — archivo con código fuente en C.

Además de almacenar información, los archivos son de propósito tan general que su uso se ha extendido más allá de sus límites originales. Por ejemplo, Unix, Linux y algunos otros sistemas operativos proporcionan un sistema de archivos **proc** que utiliza interfaces de sistema de archivos para brindar acceso a información del sistema en tiempo real.

<a id="tema-11"></a>

### 3.2 Estructura de archivos

Los archivos se pueden estructurar de varias maneras tenemos tres grandes posibilidades:

1. **Secuencia de bytes:** provee la máxima flexibilidad, lo programas  de usuario puede hacer cualquier cosa. Aquí el sistema operativo no ayuda, pero tampoco estorba.

2. **Secuencia de registros:** en este modelo, un archivo es una secuencia de registros de longitud fija, cada uno con alguna estructura interna, la idea central es que la operación de lectura devuelve un registro y la de escritura crea o sobreescribe un registro.

3. **Árbol de registros ordenados por claves:** la estructura consiste en un **árbol de registros** de longitud variable, cada uno contiene un campo **key** es una posición fija del registro, la operación clave aquí es obtener el registro con una cierta clave, al estar ordenado la búsqueda es eficiente.

<a id="tema-12"></a>

### 3.3 Tipos de archivos

Los sistemas operativos soportan distintos tipos de archivos. Por ejemplo en **UNIX** y **Windows** tenemos los siguientes:

* **Archivos regulares:** estos contienen información del usuario, se llaman regulares ya que son con los que lidia la mayoría del tiempo los usuarios, estos son por lo general *archivos ASCII* o *binarios*.
* **Directorios:** estos sirven para mantener la estructura del **file system**.

En el caso particular de **UNIX** tenemos archivos especiales como:

* **Character special files:** estos están relacionados con las E/S del sistema y se usan para modelar dispositivos de E/S seriales, tales como terminales, impresoras, redes, etc (más info en [entrada-salida](teo6-drivers-entrada-salida.md)).

* **Block special files:** su uso más común es para modelar discos.

<a id="tema-13"></a>

### 3.4 Acceso a archivos

Los primeros sistemas operativos tenían un solo tipo de acceso el cual era **acceso secuencial**, en estos sistemas, un proceso podía leer todos los bytes o registros de un archivo en orden, comenzando desde el principio, estos podían rebobinarse de manera que se podían leer muchas veces eran conveniente en almacenamiento de cinta magnética.

Luego surgieron los **archivos de acceso aleatorio** que resultaban convenientes para ciertos usos como por ejemplo bases de datos.

Se pueden usar dos métodos para especificar dónde comenzar a leer. En el primero, cada operación de lectura indica la posición desde donde empezar a leer, luego tenemos la operación especial `seek`, para establecer la posición actual.


<a id="tema-14"></a>

### 3.5 Atributos de los archivos

Cuando hablamos de metadata, en general se incluyen los i-nodos (o la estructura de datos que use el **FS**), pero además hay mucha más información, como:

- Permisos (default y ACLs).
- Tamaños.
- Propietario/s.
- Fecha de modificación, creación y acceso.
- Bit de archivado.
- Tipo de archivo (regular, dispositivo, virtual, pipe, etc.).
- Flags.
- Conteo de referencias.
- CRC o similar.

<a id="tema-15"></a>

### 3.6 Operaciones sobre archivos

Los archivos permiten almacenar información y recuperarla más adelante. Cada sistema operativo ofrece distintas llamadas al sistema (*system calls*) para trabajar con ellos. Algunas operaciones se realizan mediante opciones de una misma llamada.

En un archivo regular, la **posición actual** indica en qué byte comenzará la próxima lectura o escritura. Por lo general, cada operación avanza esa posición tantos bytes como haya leído o escrito.

1. **Create** permite crear un archivo vacío y establecer sus atributos iniciales, como los permisos.
2. **Open** abre el archivo y prepara las estructuras que el kernel necesita para acceder a sus datos. En UNIX, devuelve un **descriptor de archivo** que el proceso usa en las llamadas posteriores.
3. **Close** cierra el descriptor y permite liberar los recursos asociados. Muchos sistemas limitan la cantidad de descriptores abiertos por proceso. En UNIX, cerrar un archivo no garantiza que los datos pendientes ya se hayan escrito en disco. Para solicitar esa sincronización se usa `fsync` antes de cerrar.
4. **Read** lee desde la posición actual. El proceso indica cuántos bytes quiere leer como máximo y proporciona un *buffer* donde recibirlos.
5. **Write** escribe desde la posición actual. Sobrescribe los bytes existentes y, si la escritura se extiende más allá del final, aumenta el tamaño del archivo.
6. **Append** agrega datos al final del archivo. En UNIX, se puede abrir el archivo con la opción `O_APPEND` para que cada escritura comience al final.
7. **Seek** cambia la posición actual sin leer ni escribir datos. En archivos de acceso aleatorio, permite ir directamente al byte que interesa.
8. **Get attributes** consulta los metadatos del archivo. Por ejemplo, `make` compara las fechas de modificación de los archivos fuente y objeto para decidir qué debe recompilar.
9. **Set attributes** modifica atributos como los permisos y ciertos *flags*, siempre que el proceso tenga autorización.
10. **Rename** cambia el nombre del archivo. Dentro del mismo sistema de archivos, basta con actualizar las entradas de directorio correspondientes. Así, renombrar una película de 50 GB evita copiar los 50 GB y borrar el original.
11. **Delete** elimina una entrada de directorio. En UNIX, si se elimina el último enlace físico al archivo y todavía hay procesos que lo tienen abierto, el espacio se libera cuando se cierra la última referencia abierta.

Por ejemplo, si un archivo contiene `ABCDE` y usamos `seek` para ubicarnos en la posición 2 (contando desde 0), al escribir `XY` con `write` queda `ABXYE`. Si agregamos `XY` al archivo original con `append`, queda `ABCDEXY`.

---

<a id="tema-16"></a>

## 4. Directorios

Para llevar a cabo el registro de archivos, los file systems normalmente tienen directorios o carpetas, los cuales en si mismos son archivos.


<a id="tema-17"></a>

### 4.1 Sistema de directorios de un solo nivel

La forma más simple de sistema de directorios es tener un único directorio que contenga todos los archivos, a este se lo llama **root directory**, eran comunes en las primeras computadores debido a que había un único usuario.

Las ventajas de este esquema son su simplicidad y la capacidad de localizar archivos rápidamente, a veces se suele utilizar en dispositivos embebidos simples como cámaras digitales y algunos reproductores de música.

<a id="tema-18"></a>

### 4.2 Sistema de directorios jerárquico

Cuando un usuario tiene miles de archivos, resulta difícil encontrar lo que busca si todos están en un único directorio.

Un **sistema de directorios jerárquico** permite organizar los archivos en forma de **árbol**. El árbol comienza en el **directorio raíz** (*root directory*). Cada directorio puede contener archivos y otros directorios, llamados **subdirectorios**, que a su vez pueden contener más archivos y subdirectorios.

En un servidor compartido, cada usuario puede tener un **directorio personal** y organizarlo según sus necesidades.

Además de facilitar la organización, esta jerarquía permite que dos archivos tengan el mismo nombre si están en directorios distintos.

**MULTICS** fue uno de los primeros sistemas operativos en incorporar esta forma de organización en la década de 1960. Hoy es la más habitual en los sistemas de archivos de propósito general.

Con este enfoque podemos tener tantos directorios como queramos formando un árbol de directorios

<a id="tema-19"></a>

### 4.3 Nombres de rutas

Cuando tenemos un file system organizado como un árbol de directorios, se necesita alguna forma de especificar nombres de archivo. Comúnmente se usan dos métodos diferentes

1. **Nombre de ruta absoluto:** consiste en la ruta desde el **root directory** hasta el archivo como por ejemplo `/usr/martin/apuntes.txt`, esto significa que el root contiene un subdirectorio llamado `usr` y el mismo contiene un subdirectorio llamado `martin`

    * **Windows:** `\usr\martin\apuntes.txt`
    * **UNIX:** `/usr/martin/apuntes.txt`
    * **MULTICS:** `>usr>martin>apuntes.txt`

2. **Nombre de ruta relativo:** este se usa en conjunto con el concepto de **working directory**, un usuario puede designar un directorio como el current working, en cuyo caso todos los path names que no comiencen desde el root directory se toman relativos al working directory. Por ejemplo si el current directory es `usr/martin`, entonces `usr/martin/apuntes.txt` puede referirse simplemente como `apuntes.txt`

<a id="tema-20"></a>

### 4.4 Operaciones sobre directorios

Las operaciones para gestionar directorios varían más entre sistemas operativos que las operaciones sobre archivos. En **UNIX**, las llamadas al sistema y las funciones de biblioteca más comunes para trabajar con directorios son las siguientes.

1. **Create** (`mkdir`) crea un directorio vacío. Las entradas especiales `.` y `..` hacen referencia al propio directorio y a su directorio padre, respectivamente.
2. **Delete** (`rmdir`) elimina un directorio solo si está vacío. Las entradas `.` y `..` no cuentan al determinar si está vacío.
3. **Opendir** (`opendir`) abre un directorio para recorrer sus entradas y devuelve una referencia que se usa en las operaciones de lectura y cierre.
4. **Closedir** (`closedir`) cierra el directorio y libera los recursos asociados al recorrido.
5. **Readdir** (`readdir`) devuelve la siguiente entrada del directorio abierto en un formato estándar. Así, el programa puede leer los nombres sin conocer la estructura interna que usa cada sistema de archivos.
6. **Rename** (`rename`) cambia el nombre de un directorio o lo mueve a otro directorio dentro del mismo sistema de archivos.
7. **Link** (`link`) crea una nueva entrada de directorio que apunta al mismo **i-nodo** que un archivo existente. Este **enlace físico** (*hard link*) incrementa el contador de enlaces del i-nodo y permite acceder al mismo archivo desde distintas rutas.
8. **Unlink** (`unlink`) elimina la entrada indicada por la ruta y decrementa el contador de enlaces del i-nodo. Las demás rutas que apuntan al mismo i-nodo siguen siendo válidas. El espacio se libera cuando ya no quedan enlaces físicos ni procesos que mantengan el archivo abierto. En UNIX, esta es la operación que se usa para eliminar archivos.

<a id="tema-21"></a>

### 4.5 Archivos compartidos y enlaces

Los **enlaces** permiten acceder a un mismo archivo desde distintas rutas sin duplicar sus datos. La diferencia entre los dos tipos de enlace está en qué se guarda al crearlos.

1. **Enlace físico** (*hard link*, `ln`). La nueva entrada de directorio apunta al mismo i-nodo que la existente. Ninguno de los dos nombres tiene prioridad sobre el otro. Si se agregan bloques al archivo desde cualquiera de las rutas, el cambio se ve desde ambas porque comparten el mismo i-nodo. Crear el enlace incrementa el contador de enlaces físicos y conserva el propietario. Si se elimina uno de los nombres, el otro sigue dando acceso al archivo. Los enlaces físicos solo pueden crearse dentro del mismo sistema de archivos.
2. **Enlace simbólico** (*symbolic link*, `ln -s`). Se crea un archivo con su propio i-nodo que contiene la ruta del destino. Al seguir el enlace, el sistema debe resolver esa ruta, lo que puede requerir búsquedas adicionales. Puede apuntar a un directorio o cruzar límites entre sistemas de archivos. El contador de enlaces físicos del destino no cambia. Si la ruta deja de existir, el enlace queda **roto**, incluso si el archivo sigue accesible por otro nombre. Borrar el enlace simbólico deja intacto el destino.

Con enlaces físicos a archivos regulares, varios directorios pueden apuntar al mismo archivo. Si se omiten las entradas especiales `.` y `..`, la estructura resultante es un **grafo dirigido acíclico** (*DAG*). Al seguir enlaces simbólicos también pueden aparecer **ciclos** si una ruta vuelve a un directorio antecesor. Por eso, un programa que recorre directorios de forma recursiva y sigue estos enlaces debe detectar cuándo vuelve a visitar un directorio de la misma rama.

---

<a id="tema-22"></a>

## 5. Implementación de Archivos

Para el **FS**, un archivo es esencialmente una **lista de bloques de datos más sus metadatos**. La pregunta clave es: ¿cómo organizamos esos bloques en el disco? A lo largo del tiempo surgieron distintos esquemas, cada uno intentando mejorar las limitaciones del anterior.

<a id="tema-23"></a>

### 5.1 Esquema 1: Bloques contiguos

La idea más simple es almacenar todos los bloques de un archivo de forma contigua en el disco, uno al lado del otro.

**Ventaja:** 

- Tiene una implementación sumamente sencilla ya que llevar el registro de dónde están los bloques de un archivo se reduce a recordar la dirección en disco del primer y último bloque.

- las lecturas son extremadamente rápidas, ya que el cabezal del disco no necesita saltar entre posiciones.

**Problemas:**

- Si el archivo crece y no hay espacio contiguo disponible, no puede expandirse sin ser reubicado por completo.

- Con el tiempo, a medida que se crean y eliminan archivos, el disco se llena de huecos inutilizables: esto se conoce como **fragmentación externa**.

Por estas razones, este esquema no se usa en sistemas de archivos modernos.

<a id="tema-24"></a>

### 5.2 Esquema 2: Lista enlazada de bloques

Para resolver los problemas anteriores, se pueden organizar los bloques como una **lista enlazada**: cada bloque contiene los datos y un puntero al siguiente bloque del archivo.

**Ventajas:** el archivo puede crecer libremente usando cualquier bloque libre del disco, y la fragmentación deja de ser un problema a diferencia de la asignación contigua.

**Problemas:**

- Las **lecturas aleatorias son muy lentas**: para acceder al bloque N hay que recorrer todos los anteriores uno por uno, lo que implica una complejidad O(n).
- Se **desperdicia espacio** en cada bloque, ya que parte de él debe reservarse para almacenar el puntero al siguiente.

<a id="tema-25"></a>

### 5.3 Esquema 3: Tabla de asignación de archivos (FAT)

Una mejora natural al esquema anterior es sacar los punteros de los bloques y concentrarlos en una **tabla separada**: la *File Allocation Table* o FAT. Esta tabla tiene una entrada por cada bloque del disco, y cada entrada indica cuál es el bloque siguiente en la cadena.

Usando este esquema no desperdiciamos parte del bloque con el puntero al siguiente, con lo cual tenemos todo el bloque disponibles para datos

Veamos un ejemplo concreto. Supongamos que el archivo A ocupa los bloques 1, 2, 5, 7 y 9, y el archivo B ocupa los bloques 4, 3 y 8:

| Bloque | Siguiente |
| ------ | --------- |
| 0      | — (vacío) |
| 1      | 2         |
| 2      | 5         |
| 3      | 8         |
| 4      | 3         |
| 5      | 7         |
| 6      | — (vacío) |
| 7      | 9         |
| 8      | -1 (fin)  |
| 9      | -1 (fin)  |

Para leer el archivo A, el FS consulta la tabla: empieza en el bloque 1, que apunta al 2, luego al 5, luego al 7 y finalmente al 9 (donde encuentra -1, indicando el fin del archivo). Todo el recorrido se hace sobre la tabla, que reside en memoria RAM, sin necesidad de leer bloques del disco hasta buscar el dato real.

**Ventaja principal:** como la tabla está en memoria, las búsquedas son mucho más rápidas que con la lista enlazada pura; ya no es necesario acceder al disco para encontrar el bloque siguiente.

**Limitación:** la tabla debe cargarse completa en memoria. En discos grandes, esto puede consumir una cantidad significativa de RAM, lo cual es un problema en sistemas con recursos limitados.

Por ejemplo con un 1 TB de disco y un tamaño de bloque de 1 KB, la tabla ocupa 4 GB en memoria **RAM**

<a id="tema-26"></a>

### 5.4 Esquema 4: I-Nodes

Este es el método que emplea Unix. La idea central es asociar a cada archivo una estructura llamada **i-node** (*index node*), que cumple dos funciones: almacena los **atributos** del archivo (permisos, propietario, tamaño, fechas, etc.) y guarda las **direcciones de disco** de sus bloques de datos.

La estructura de un i-node es la siguiente:

- **Bloques directos:** las primeras entradas apuntan directamente a bloques de datos. Esto permite acceder a archivos pequeños de forma muy rápida, sin ningún nivel de indirección.
- **Single indirect block:** la siguiente entrada no apunta a un bloque de datos, sino a un bloque intermedio que contiene punteros a bloques de datos. Agrega un nivel de indirección y permite cubrir archivos de hasta ~16 MB.
- **Double indirect block:** apunta a un bloque de punteros a *single indirect blocks*. Con dos niveles de indirección se pueden cubrir archivos de hasta ~32 GB.
- **Triple indirect block:** agrega un tercer nivel, apuntando a un bloque de *double indirect blocks*. Permite cubrir archivos de hasta ~70 TB.

Cada nivel de indirección amplía el tamaño máximo soportado a costa de un acceso adicional a disco, pero en la práctica la mayoría de los archivos son pequeños y se resuelven con los bloques directos.

La gran ventaja de los i-nodes sobre la tabla FAT es el **uso de memoria**. Recordemos que la FAT debe cargarse completa en RAM para poder funcionar. En cambio, un i-node solo necesita estar en memoria mientras el archivo correspondiente está **abierto**.

Si cada i-node ocupa `n` bytes y puede haber simultáneamente `k` archivos abiertos, en el peor caso se consumen `k * n` bytes de RAM. Este valor suele ser órdenes de magnitud menor que el espacio que ocupa una FAT completa para un disco grande.

Dado que cada i-node tiene espacio para un número fijo de entradas, surge una pregunta: ¿qué pasa cuando un archivo crece más allá del límite que cubren esas entradas?

La solución es precisamente el esquema de indirección descrito arriba: en lugar de guardar en la última entrada la dirección de un bloque de datos, se guarda la dirección de un bloque que contiene **más punteros a bloques**. Esto puede repetirse en múltiples niveles (single, double, triple), permitiendo que los archivos crezcan sin modificar la estructura del i-node en sí.

---

<a id="tema-27"></a>

## 6. Implementación de Directorios

Al abrir un archivo, el sistema operativo recorre la ruta que recibió hasta localizar sus datos. La función de un directorio es **asociar cada nombre con la información necesaria para localizar el archivo o subdirectorio correspondiente**.

<a id="tema-28"></a>

### 6.1 Mapeo de entradas

La información que acompaña al nombre depende del esquema de asignación. Con asignación contigua se guarda la ubicación inicial y la longitud del archivo. Con una lista enlazada o FAT se guarda el número del primer bloque. En el esquema de **i-nodos** que usa la teórica, cada entrada asocia un nombre con un **número de i-nodo**.

El nombre se guarda en el directorio. El i-nodo contiene los atributos del archivo y las referencias a sus bloques de datos. Por eso, dos entradas con nombres distintos pueden apuntar al mismo i-nodo y compartir los mismos datos y atributos. Así se implementan los **enlaces físicos** (*hard links*).

<a id="tema-29"></a>

### 6.2 Estructura en bloques

Un directorio tiene su propio i-nodo. Sus bloques de datos contienen una lista de entradas, una por cada nombre que figura en ese directorio. Cada entrada guarda el **número** del i-nodo correspondiente. En Ext2, el sistema usa ese número para localizar el i-nodo en la tabla de su grupo de bloques.

<a id="tema-30"></a>

### 6.3 Nombres de longitud variable

Reservar en cada entrada el espacio máximo permitido para un nombre desperdicia espacio cuando los nombres son cortos. Una solución es usar entradas de longitud variable. En Ext2, la **longitud del nombre** indica cuántos bytes ocupa el nombre y la **longitud de la entrada** indica cuánto hay que avanzar para llegar a la siguiente.

<a id="tema-31"></a>

### 6.4 Directorio raíz y resolución de rutas

El sistema de archivos reserva un i-nodo para el **directorio raíz**. En Ext2 es el i-nodo 2. Para resolver una ruta absoluta en un mismo sistema de archivos, el kernel sigue estos pasos.

1. Parte del i-nodo de la raíz y accede a sus bloques de directorio.
2. Busca el primer nombre de la ruta y obtiene el número de i-nodo asociado.
3. Si quedan componentes de la ruta, accede al directorio encontrado y repite la búsqueda con el siguiente nombre.
4. Al llegar al archivo, usa su i-nodo para consultar los atributos y localizar los bloques de datos.

Para una ruta relativa, el recorrido normalmente empieza en el directorio de trabajo del proceso.

<a id="tema-32"></a>

### 6.5 Entradas especiales de navegación

- `.` hace referencia al propio directorio.
- `..` hace referencia al directorio padre. En la raíz del árbol, `..` apunta a la propia raíz.

<a id="tema-33"></a>

### 6.6 Búsqueda de entradas

En una **lista lineal**, el sistema compara el nombre buscado con cada entrada hasta encontrarlo o llegar al final. En el peor caso recorre las `n` entradas del directorio, con un costo de O(n).

En directorios grandes se puede acelerar la búsqueda con una **tabla hash**. Una función aplicada al nombre selecciona una posición de la tabla. Si varios nombres producen el mismo valor (*colisión*), el sistema compara los nombres de las entradas asociadas a esa posición. Con una buena distribución y una carga acotada, la búsqueda cuesta O(1) en promedio, a cambio de mantener la tabla actualizada.

---

<a id="tema-34"></a>

## 7. Gestión del Espacio en Disco

Un archivo puede almacenarse en un espacio contiguo o dividirse en **bloques de tamaño fijo** que no necesitan ser adyacentes. Si un archivo contiguo crece y no hay espacio libre a continuación, puede ser necesario moverlo entero. Para evitar ese costo, la mayoría de los sistemas de archivos usa bloques. La elección es similar a la que se plantea en la gestión de memoria entre **segmentación** y **paginación**.

<a id="tema-35"></a>

### 7.1 Tamaño de bloque

El **bloque** es la unidad de asignación de espacio que usa el sistema de archivos. Puede abarcar uno o varios sectores del dispositivo. Su tamaño influye tanto en el rendimiento de la E/S como en el aprovechamiento del espacio.

- Con **bloques grandes**, se necesitan menos bloques para almacenar un archivo del mismo tamaño. Esto reduce la cantidad de referencias que hay que administrar y puede favorecer las transferencias secuenciales.
- Con **bloques pequeños**, se aprovecha mejor el espacio cuando predominan los archivos chicos, a costa de administrar más bloques para los archivos grandes.

<a id="tema-36"></a>

### 7.2 Fragmentación interna y aprovechamiento del espacio

Cuando el sistema asigna bloques completos, el último bloque de un archivo puede quedar parcialmente vacío. Ese espacio está asignado al archivo y no se puede usar para otro. A este desperdicio se lo llama **fragmentación interna**.

Si el tamaño de bloque es de 4 KiB, un archivo de 10 KiB necesita 3 bloques. Ocupa 12 KiB en disco y deja 2 KiB sin utilizar en el último bloque. Si el tamaño del archivo es múltiplo del tamaño de bloque, no hay desperdicio en ese bloque.

<a id="tema-37"></a>

### 7.3 Administración de bloques libres

Para asignar espacio a los archivos y recuperarlo cuando se liberan bloques, el sistema de archivos necesita registrar qué bloques están disponibles. Hay dos formas habituales de hacerlo.

**Mapas de bits**

Un **mapa de bits** (*bitmap*) usa un bit por bloque. Con la convención de la teórica, un 1 indica que el bloque está libre y un 0 que está ocupado. Al buscar espacio, se puede descartar una palabra completa con una sola comparación si todos sus bits están en 0.

El mapa también facilita la búsqueda de bloques libres consecutivos. Su tamaño depende de la cantidad total de bloques del sistema de archivos, incluso cuando quedan pocos libres. Mantenerlo completo en memoria puede resultar costoso en discos grandes.

**Listas enlazadas de bloques libres**

Los propios bloques libres pueden usarse para guardar la lista. Para reducir la cantidad de accesos a disco, se agrupan varias referencias por nodo. Si en un bloque caben `n` punteros, los primeros `n - 1` identifican bloques libres y el último apunta al siguiente nodo de la lista.

Cuando hay muchos bloques libres consecutivos, se puede registrar cada tramo mediante el número del primer bloque y la cantidad de bloques que lo forman. Así se evita guardar un puntero por bloque.

<a id="tema-38"></a>

### 7.4 Cuotas de disco

Las **cuotas de disco** permiten limitar el espacio que puede ocupar cada usuario. Al asignar nuevos bloques, el sistema de archivos comprueba si el usuario tiene espacio disponible dentro de su cuota y actualiza el consumo. Al liberar bloques, descuenta el espacio correspondiente.

La comprobación y la reserva deben estar sincronizadas. Si dos procesos del mismo usuario escriben al mismo tiempo, ambos podrían consultar el mismo saldo disponible y, en conjunto, superar el límite.

---

<a id="tema-39"></a>

## 8. Estructura Interna: Ext2

Ext2 reserva al comienzo de la partición un espacio para el arranque (*boot block*) y organiza el resto en **grupos de bloques**.

El **superbloque** contiene metadatos generales del sistema de archivos, como el tamaño de los bloques, la cantidad total de bloques y el espacio libre. Ext2 guarda copias de respaldo en distintos grupos para poder recuperar esta información si se daña la copia principal.

Dentro de cada grupo se distinguen las siguientes estructuras.

- **Mapa de bits de bloques** y **mapa de bits de i-nodos**, que indican cuáles están ocupados y cuáles están libres.
- **Tabla de i-nodos**, que almacena los metadatos de los archivos y las referencias a sus bloques de datos.
- **Bloques de datos**, que contienen los datos de los archivos y las entradas de los directorios.

Los **descriptores de grupo** indican dónde se encuentran los dos mapas de bits y la tabla de i-nodos de cada grupo.

El mapa de bits de bloques ocupa un bloque y usa un bit por bloque del grupo. Con bloques de 4 KiB, el mapa contiene 32 768 bits y puede representar hasta 128 MiB por grupo. Una partición de 8 GiB se puede cubrir con 64 grupos de ese tamaño.

---

<a id="tema-40"></a>

## 9. Punto de Montaje

Un punto de montaje es un directorio específico dentro del sistema de archivos actual sobre el cual se "conecta" o integra un sistema de archivos externo (como un disco duro, una memoria USB o una partición NVMe). Es el mecanismo que permite que distintos dispositivos de almacenamiento aparezcan como parte de un único árbol de directorios.

---

<a id="tema-41"></a>

## 10. NFS y el Virtual File System

<a id="tema-42"></a>

### 10.1 Virtual File System (VFS)

En UNIX, un mismo árbol de directorios puede integrar varios sistemas de archivos, tanto locales como remotos. El **VFS** es la capa del kernel que recibe las operaciones sobre archivos y las deriva a la implementación que corresponde. Así, un proceso puede usar las mismas llamadas para leer un archivo de una partición Ext2 o de un servidor remoto.

El VFS conecta dos interfaces.

- **Hacia los procesos**, ofrece las operaciones habituales de la interfaz POSIX, como `open`, `read`, `write` y `lseek`.
- **Hacia los sistemas de archivos**, define las operaciones que cada implementación debe proporcionar. El kernel usa **tablas de punteros a funciones** para invocar la implementación correspondiente a cada archivo.

<a id="tema-43"></a>

### 10.2 Del nombre del archivo a la lectura

En el modelo de la teórica, el **v-node** representa en memoria un archivo y permite identificar qué operaciones se pueden realizar sobre él. Para un archivo local puede estar asociado a un i-nodo. Para uno remoto contiene información que permite al cliente identificar el archivo en el servidor.

1. **Resolución de la ruta.** Cuando el proceso llama a `open`, el VFS recorre la ruta. Si encuentra un punto de montaje, continúa la búsqueda desde la raíz del sistema de archivos montado allí.
2. **Apertura.** Una vez localizado el archivo, el kernel obtiene su *v-node* y crea una descripción de archivo abierto que guarda la posición actual y una referencia al *v-node*. El proceso recibe un **descriptor de archivo**, un número que identifica una entrada en su tabla de descriptores.
3. **Lectura.** Al ejecutar `read`, el kernel usa el descriptor para recuperar la descripción de archivo abierto. A través del *v-node*, el VFS identifica la función de lectura correspondiente y la invoca. Así evita recorrer la ruta en cada lectura.

Dos aperturas independientes del mismo archivo pueden compartir el *v-node* y mantener posiciones de lectura distintas.

<a id="tema-44"></a>

### 10.3 Network File System (NFS)

**NFS** es un protocolo que permite montar un sistema de archivos remoto en el árbol local. Cuando el VFS deriva una operación al **cliente NFS** y este necesita consultar al servidor, el cliente usa llamadas a procedimientos remotos (*RPC*) para enviar el pedido y recibir la respuesta. La aplicación sigue usando la misma interfaz de archivos.

En el modelo presentado en la teórica, el cliente se integra con el kernel mediante un módulo y el servidor puede implementarse como un programa de usuario. En este esquema básico de NFS, los datos de un mismo directorio residen en un único servidor. La teórica también menciona **AFS** y **Coda** como otros sistemas de archivos distribuidos.

---

<a id="tema-45"></a>

## 11. Caché

Acceder a la memoria principal es mucho más rápido que leer del disco. Por eso, el sistema operativo mantiene en RAM una **caché** con datos que espera volver a utilizar.

<a id="tema-46"></a>

### 11.1 Lectura y reemplazo de bloques

Ante una solicitud de lectura, el sistema consulta primero la caché. Si encuentra el bloque (*hit*), devuelve los datos desde memoria. Si el bloque falta (*miss*), lo lee del dispositivo, lo incorpora a la caché y atiende la solicitud.

Una implementación clásica del *buffer cache* combina dos estructuras que cumplen funciones distintas.

- Una **tabla hash** permite localizar un bloque a partir del dispositivo y el número de bloque. Las entradas que producen el mismo valor de hash se encadenan en una lista.
- Una **lista doblemente enlazada** permite mantener el orden de uso. Con LRU, cada acceso mueve el bloque al final de la lista. Cuando hace falta espacio, se elige el bloque del frente, que es el usado menos recientemente.

Al igual que en la paginación, también se pueden aplicar FIFO o segunda oportunidad. Si el bloque elegido está **limpio**, se puede descartar. Si está **sucio** (*dirty*), su copia en memoria tiene cambios pendientes que deben escribirse antes de reutilizar ese espacio.

<a id="tema-47"></a>

### 11.2 Políticas de escritura

La política de reemplazo decide **qué bloque desalojar**. La política de escritura decide **cuándo guardar los cambios en disco**. Un bloque puede escribirse y seguir en caché.

- **Escritura inmediata** (*write-through*). Cada modificación se envía al dispositivo al actualizar la caché. Esto reduce el tiempo durante el cual hay cambios pendientes, pero aumenta la cantidad de operaciones de E/S.
- **Escritura diferida** (*write-back*). El sistema marca el bloque como sucio y posterga la escritura. Así puede combinar varias modificaciones al mismo bloque y ordenar las escrituras para que el administrador de E/S las planifique con mayor eficiencia.

Esperar al desalojo por LRU puede dejar un bloque modificado en memoria durante mucho tiempo. Si contiene metadatos críticos, como i-nodos o entradas de directorio, un fallo puede comprometer la consistencia del sistema de archivos. Por eso, al decidir cuándo escribir también importan las dependencias entre los cambios de metadatos.

El sistema puede escribir periódicamente los bloques sucios en segundo plano. En UNIX, `sync()` solicita la escritura de los cambios pendientes del sistema de archivos en general. Si una aplicación necesita esperar a que se guarden los cambios de un archivo en particular, puede usar `fsync()` sobre su descriptor.

<a id="tema-48"></a>

### 11.3 Caché unificada

El **buffer cache** organiza los datos por bloques del dispositivo. El **page cache** los organiza por páginas de archivo y permite integrarlos con la gestión de memoria virtual.

Si ambas cachés son independientes, leer un archivo con `read()` y mapearlo en memoria con `mmap()` puede generar dos copias de los mismos datos en RAM. Una **caché unificada** permite que ambos mecanismos compartan las mismas páginas y evita tener que mantener las copias sincronizadas.

---

<a id="tema-49"></a>

## 12. Consistencia

El sistema de archivos puede modificar varios bloques en caché y escribirlos en disco más tarde. Si ocurre un *crash* cuando solo se guardó una parte de los cambios, los **i-nodos**, las **entradas de directorio** y el **registro de bloques libres** pueden quedar en desacuerdo. Por ejemplo, un i-nodo podría apuntar a un bloque que todavía figura como libre.

Un proceso puede usar `fsync()` para pedir que se escriban en disco los datos pendientes de un archivo y sus metadatos asociados. Aun así, un fallo puede interrumpir una operación que requiere actualizar varias estructuras.

<a id="tema-50"></a>

### 12.1 Verificación con fsck

En UNIX, la herramienta `fsck` (*file system check*) verifica cada sistema de archivos por separado. En el esquema tradicional, un bit indica si el sistema de archivos se desmontó correctamente. Si al arrancar se detecta un cierre incorrecto, se puede ejecutar una verificación completa.

El verificador compara información que el sistema de archivos mantiene en distintas estructuras. Comprueba tanto la asignación de los bloques como las referencias de los directorios a los i-nodos.

<a id="tema-51"></a>

### 12.2 Consistencia de los bloques

En el modelo de la teórica, `fsck` construye dos tablas de contadores inicializados en cero. Para cada bloque de datos registra dos valores.

- **En uso** cuenta cuántas referencias al bloque encuentra al recorrer los i-nodos y sus punteros.
- **Libre** cuenta cuántas veces aparece el bloque en la lista de bloques libres. Si se usa un mapa de bits, este valor solo puede ser 0 o 1.

Cada bloque de datos debería estar **asignado una sola vez o libre una sola vez**. Al comparar los contadores se pueden detectar los siguientes casos.

| En uso | Libre | Estado | Acción correctiva |
|---|---|---|---|
| 1 | 0 | Bloque asignado correctamente | Ninguna. |
| 0 | 1 | Bloque libre correctamente registrado | Ninguna. |
| 0 | 0 | Bloque perdido (*missing block*) | Devolverlo al conjunto de bloques libres para recuperar el espacio. |
| 0 | 2 o más | Bloque repetido en la lista libre | Reconstruir la lista libre sin duplicados. |
| 1 | 1 | Bloque en uso marcado como libre | Quitarlo del registro de bloques libres para evitar que se vuelva a asignar. |
| 2 o más | 0 | Bloque asignado a varios archivos por error | Copiar el bloque en otro libre por cada referencia adicional y actualizar los punteros correspondientes. |

El último caso es especialmente grave. Si se elimina uno de los archivos, el sistema podría liberar un bloque que el otro todavía usa. Separar las copias **restablece la consistencia de la estructura**, pero no recupera los datos que ya se hayan sobrescrito. Por eso se debe informar el error.

Los *hard links* no generan este problema. Varias entradas de directorio apuntan al mismo i-nodo y el verificador recorre sus bloques una sola vez.

<a id="tema-52"></a>

### 12.3 Consistencia de los directorios y los i-nodos

El verificador recorre el árbol desde el directorio raíz y cuenta cuántas **entradas de directorio** apuntan a cada i-nodo. Dos nombres del mismo archivo cuentan como dos referencias, incluso si están en el mismo directorio. Un enlace simbólico tiene su propio i-nodo y no incrementa el contador del destino.

Para cada archivo regular, `fsck` compara el resultado con el **contador de enlaces** (*link count*) almacenado en el i-nodo.

- Si el contador es **mayor que el real**, al borrar el último nombre podría quedar un contador positivo. El i-nodo y sus bloques seguirían ocupando espacio aunque el archivo ya no tuviera nombre.
- Si el contador es **menor que el real**, podría llegar a cero al borrar un nombre mientras todavía existen otros. El sistema podría liberar el i-nodo y sus bloques, dejando entradas que apuntan a un i-nodo libre o reutilizado.

En ambos casos, una vez verificadas las entradas, se corrige el contador del i-nodo para que coincida con la cantidad de referencias válidas.

<a id="tema-53"></a>

### 12.4 Alternativas a la verificación completa

Recorrer todos los i-nodos y bloques puede demorar el arranque e impedir el uso normal del sistema de archivos hasta que termine la verificación. Dos técnicas permiten reducir ese costo.

- **Soft updates** mantiene un registro de las dependencias entre cambios de metadatos y ordena las escrituras para evitar referencias inválidas. Puede quedar espacio por recuperar, pero esa comprobación se puede realizar en segundo plano.
- **Journaling** registra los cambios en un *log*. Tras un fallo, el sistema puede recuperar las operaciones pendientes a partir de ese registro y, en muchos casos, evitar una verificación completa.

---

<a id="tema-54"></a>

## 13. Journaling

Aunque los sistemas de archivos estructurados por log son una idea interesante, no se utilizan ampliamente, en parte por ser altamente incompatibles con los sistemas existentes. No obstante, su robustez ante fallos puede aplicarse fácilmente a sistemas de archivos convencionales. La idea básica es mantener un **log** de lo que el sistema de archivos va a hacer *antes* de hacerlo. De este modo, si el sistema crashea antes de completar el trabajo planeado, al reiniciar puede consultar el log para completar la tarea pendiente.

Tales sistemas se llaman **sistemas de archivos con journaling** y son muy utilizados en la actualidad. El sistema **NTFS** de Microsoft y los sistemas **ext3** y **ReiserFS** de Linux utilizan este enfoque.

<a id="tema-55"></a>

### 13.1 La naturaleza del problema: eliminación de un archivo

Consideremos una operación común: eliminar un archivo. En Unix, esto requiere tres pasos:

1. Eliminar el archivo de su directorio.
2. Liberar el i-nodo y ponerlo en la lista de i-nodos libres.
3. Devolver todos los bloques de disco a la lista de bloques libres.

Si ocurre un crash en medio de la operación, podría quedar el archivo eliminado del directorio pero sin haberse liberado el i-nodo ni los bloques que ocupaba, dejando el sistema de archivos en un estado inconsistente.

<a id="tema-56"></a>

### 13.2 Cómo funciona el Journaling

Ante estos posibles fallos, el sistema escribe primero una entrada en el log listando las tres acciones a completar. Esta entrada se escribe directamente en el disco. Una vez confirmada la escritura, comienza la operación real. Solo cuando la tarea se completa por entero se elimina la entrada del log.

En caso de que el sistema falle, al recuperarse el sistema de archivos verifica el log para detectar operaciones pendientes y, de haberlas, las ejecuta nuevamente.

<a id="tema-57"></a>

### 13.3 Idempotencia

Para que el journaling funcione correctamente, las operaciones deben ser **idempotentes**: esto significa que pueden repetirse tantas veces como sea necesario sin causar daño ni dejar el sistema en un estado diferente al esperado.

---

<a id="tema-58"></a>

## 14. Rendimiento del Sistema de Archivos

El rendimiento depende de la tecnología del dispositivo, el tamaño de bloque, la planificación de E/S, las cachés del sistema operativo y de la controladora, y la competencia por los bloqueos del kernel. Además de reutilizar datos mediante la caché (sección 11), el sistema puede anticipar lecturas y elegir dónde ubicar los bloques.

<a id="tema-59"></a>

### 14.1 Lectura anticipada de bloques

La **lectura anticipada** (*read-ahead*) aprovecha los accesos secuenciales. Cuando un proceso pide el bloque `k` de un archivo, el sistema puede iniciar la lectura de `k + 1` si todavía no está en caché. Mientras el proceso trabaja con el bloque actual, el dispositivo puede traer el siguiente.

Si los accesos son aleatorios, anticipar lecturas puede consumir ancho de banda y desplazar bloques útiles de la caché. Por eso, el sistema puede observar el patrón de acceso de cada archivo abierto y ajustar la cantidad de bloques que lee por adelantado.

<a id="tema-60"></a>

### 14.2 Ubicación de los bloques en discos rígidos

En un disco rígido (HDD), antes de transferir los datos hay que posicionar el cabezal sobre la pista (*seek*) y esperar a que pase el sector buscado (latencia rotacional). Para reducir los desplazamientos del cabezal conviene ubicar cerca los bloques que suelen leerse juntos.

- **Bloques consecutivos.** Un mapa de bits facilita buscar espacio libre cerca del último bloque asignado. También se pueden reservar varios bloques consecutivos juntos (*clustering*) sin cambiar el tamaño de cada bloque.
- **I-nodos y datos.** Si el i-nodo y los datos de un archivo están lejos y ninguno está en caché, incluso leer un archivo pequeño puede requerir un desplazamiento largo. Organizar el espacio en grupos con sus propios i-nodos y bloques de datos, como en Ext2, permite intentar asignarlos dentro del mismo grupo.

Los SSD carecen de partes móviles, por lo que no tienen tiempos de posicionamiento del cabezal ni latencia rotacional. Aun así, el rendimiento puede variar entre accesos secuenciales y aleatorios.

<a id="tema-61"></a>

### 14.3 Rendimiento y consistencia

La escritura diferida mejora el rendimiento, pero deja cambios pendientes ante un fallo. Las *soft updates* ordenan las escrituras de metadatos según sus dependencias. El *journaling* agrega escrituras al registro, aunque puede hacerlas de forma secuencial y reducir el tiempo de recuperación. Al comparar estas técnicas importan tanto el costo durante el funcionamiento normal como el tiempo necesario para volver a operar después de un fallo.

---

<a id="tema-62"></a>

## 15. LVM (Logical Volume Management)

LVM es un sistema de administración de volúmenes lógicos que agrega una capa de abstracción entre el hardware de almacenamiento y el sistema de archivos, ofreciendo mayor flexibilidad que las particiones tradicionales.

Sus tres componentes principales son:

- **Physical Volume (PV):** un disco o partición física.
- **Volume Group (VG):** una agrupación de uno o más PVs que forma un pool de almacenamiento.
- **Logical Volume (LV):** una partición lógica extraída del VG, sobre la cual se crea el FS.

Las principales ventajas son poder redimensionar volúmenes, crear snapshots, hacer mejor uso del espacio disponible y realizar todas estas operaciones en caliente, sin necesidad de detener el sistema.

Un ejemplo de uso básico:

```bash
# Crear un volumen físico
sudo pvcreate /dev/sdb1

# Crear un grupo de volúmenes
sudo vgcreate mi_vg /dev/sdb1

# Crear un volumen lógico de 10 GB
sudo lvcreate -L 10G -n mi_lv mi_vg

# Crear el filesystem y montarlo
sudo mkfs.ext4 /dev/mi_vg/mi_lv
sudo mount /dev/mi_vg/mi_lv /mnt

# Consultar el estado
pvdisplay
vgdisplay
lvdisplay
```

<a id="tema-63"></a>

### 15.1 Cómo organizar los discos de un volumen redundante

Un volumen lógico puede ocupar varios discos. Para saber qué pasa ante una falla hay que identificar **en qué discos físicos están los datos y la redundancia**. Dos particiones del mismo disco se pierden juntas si falla ese disco.

Con cuatro discos físicos de 1 TB, podemos construir cualquiera de estos arreglos y presentar el resultado como un único dispositivo a LVM.

| Configuración | Distribución | Capacidad útil antes de formatear |
|---|---|---|
| RAID 0+1 | Crear un RAID 0 con D1 y D2, otro con D3 y D4 y espejar ambos con RAID 1. Mínimo 4 discos. | 2 TB |
| RAID 5 | Crear un arreglo con paridad distribuida que rota entre los discos. Mínimo 3 discos. | 3 TB |

**Si falla D1**, en RAID 0+1 se pierde el primer grupo y queda operativo el grupo D3–D4. Una segunda falla en D2 deja intacto el espejo, mientras que una falla en D3 lo rompe. En RAID 5 se reconstruye el bloque faltante de cada franja con XOR. Si falla cualquier segundo disco antes de reconstruir el arreglo, la paridad ya no alcanza.

Para dibujar los bloques y comparar RAID 0+1 con RAID 10, ver la [sección 5.2 de E/S](./teo6-drivers-entrada-salida.md#52-redundancia-de-almacenamiento-raid).

---

<a id="tema-64"></a>

## Resumen

| Concepto | Descripción |
|----------|-------------|
| **Archivo** | Colección con nombre de información relacionada, sin estructura interna predefinida en Unix. |
| **File System** | Módulo del kernel que organiza archivos y directorios en el almacenamiento. |
| **FAT** | Tabla con una entrada por bloque que indica el siguiente bloque de la cadena. |
| **I-node** | Estructura que guarda atributos y direcciones de disco de un archivo (esquema usado por Unix). |
| **Directorio** | Archivo especial que mapea nombres a números de i-nodo. |
| **Ext2** | Organiza el disco en grupos de bloques, con mapas de bits y una tabla de i-nodos por grupo. |
| **Punto de montaje** | Directorio donde se integra un sistema de archivos externo al árbol local. |
| **NFS / VFS** | Protocolo de FS remoto y capa de abstracción que unifica el acceso a FS locales y remotos. |
| **Caché unificado** | Copia en memoria de páginas y bloques de disco, compartida para evitar duplicados. |
| **fsck** | Verificación exhaustiva de consistencia del FS al arrancar tras un apagado anormal. |
| **Journaling** | Registrar operaciones en un log antes de ejecutarlas, para poder recuperarse ante un crash. |
| **LVM** | Capa de abstracción (PV, VG, LV) para administrar volúmenes lógicos con flexibilidad. |

---

<a id="referencias"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 7 sobre sistemas de archivos.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulos 4, «File Systems» y 10, «Case Study 1: Unix, Linux, and Android».
