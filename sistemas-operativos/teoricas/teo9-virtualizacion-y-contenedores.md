# Virtualización y Contenedores

**Sistemas Operativos — FCEyN, Universidad de Buenos Aires**

---

## Índice de temas

- [1. Virtualización](#tema-1)
  - [1.1 Definición de virtualización](#tema-2)
  - [1.2 Propiedades de un VMM](#tema-3)
  - [1.3 Simulación y emulación de hardware](#tema-4)
  - [1.4 Virtualización asistida por hardware](#tema-5)
  - [1.5 Virtualización de memoria (EPT y NPT)](#tema-6)
  - [1.6 Desafíos de la virtualización](#tema-7)
  - [1.7 Escenarios de uso](#tema-8)
- [2. Contenedores](#tema-9)
  - [2.1 Arquitectura de ejecución de contenedores](#tema-10)
  - [2.3 Namespaces: Aislamiento](#tema-11)
  - [2.4 Cgroups: Control de recursos](#tema-12)
  - [2.5 Sistema de archivos](#tema-13)
  - [2.6 Aislamiento y seguridad](#tema-14)
  - [2.7 Ejercicio de final sobre aislamiento y privilegios](#tema-15)
- [3. Cloud](#tema-16)
  - [3.1 ¿Qué es Cloud Computing?](#tema-17)
  - [3.2 Modelos de servicio](#tema-18)
  - [3.3 Modelos de despliegue](#tema-19)
  - [3.4 Seguridad y confianza](#tema-20)
  - [3.5 Mecanismos de hardware de los TEE](#tema-21)
  - [3.6 Ejercicio de final sobre una clave privada en un TEE](#tema-22)
  - [3.7 Atestación remota (Remote Attestation)](#tema-23)
- [Referencias](#referencias)

---

<a id="tema-1"></a>

## 1. Virtualización

<a id="tema-2"></a>

### 1.1 Definición de virtualización

La **virtualización** permite presentar un conjunto de recursos físicos como varias copias lógicas. Así, una computadora física puede realizar el trabajo de varias máquinas independientes.

Entre sus objetivos se encuentran la portabilidad (como en la máquina virtual de Java), la simulación y las pruebas, el aislamiento, el particionamiento del hardware y la **consolidación** (*consolidation*) de varios servicios en un mismo equipo. La migración de máquinas virtuales entre equipos permite mantener el servicio durante tareas de mantenimiento y reducir el impacto de fallas de hardware.

<a id="tema-3"></a>

### 1.2 Propiedades de un VMM

Un **monitor de máquinas virtuales** (*Virtual Machine Monitor*, VMM) o **hipervisor** controla la ejecución de una o más máquinas virtuales (VM). Popek y Goldberg definieron tres propiedades clásicas de un VMM.

* **Control de recursos (*resource control*):** el VMM conserva el control de los recursos físicos y decide cómo se asignan a cada VM.
* **Fidelidad (*equivalence*):** un programa debe comportarse esencialmente igual que en el hardware real, aunque puedan variar los tiempos de ejecución.
* **Eficiencia (*efficiency*):** la mayor parte de las instrucciones debe ejecutarse directamente en el procesador, sin intervención del hipervisor.

La eficiencia permite distinguir la virtualización clásica de la emulación puramente interpretada.

<a id="tema-4"></a>

### 1.3 Simulación y emulación de hardware

El **anfitrión** (*host*) proporciona los recursos físicos sobre los que se ejecuta el sistema **huésped** (*guest*). Una diferencia entre los dos enfoques de la teórica es cómo se ejecutan las instrucciones del huésped.

**Simulación por interpretación**

El anfitrión mantiene una representación del estado del huésped, que incluye sus registros, memoria y contador de programa. El simulador lee cada instrucción, interpreta su efecto y actualiza ese estado como si el procesador huésped la hubiera ejecutado.

Interpretar cada instrucción puede ser muy lento. También es posible simular interrupciones, acceso directo a memoria (DMA) y concurrencia, pero hacerlo exige modelar cómo se intercalan esos eventos con la ejecución de las instrucciones.

**Emulación de hardware con traducción binaria**

* **CPU:** el traductor convierte bloques de instrucciones del huésped en código que ejecuta la CPU del anfitrión. Los bloques traducidos pueden reutilizarse para evitar interpretar cada instrucción en cada ejecución.
* **Entrada y salida:** el VMM actúa como intermediario (*proxy*). Recibe las operaciones dirigidas a un dispositivo virtual y las deriva a un dispositivo físico o a una implementación emulada.

Este enfoque puede mejorar el rendimiento de la CPU, aunque la intermediación agrega un costo a la E/S. En el esquema presentado en la teórica, tanto el kernel huésped como sus aplicaciones se ejecutan en modo usuario del anfitrión. El VMM debe mantener la separación de privilegios entre ambos y entregar las interrupciones al huésped.

<a id="tema-5"></a>

### 1.4 Virtualización asistida por hardware

La virtualización por software enfrenta varias dificultades cuando el kernel huésped espera controlar el procesador y los dispositivos como si se ejecutara directamente sobre la máquina física.

| Problema | Dificultad |
|---|---|
| *Ring aliasing* | El kernel huésped puede detectar que se ejecuta en un nivel de privilegio distinto del que espera. |
| *Address-space compression* | Si el emulador y el huésped comparten un espacio de direcciones, hay que reservar y proteger la memoria del emulador. |
| *Non-faulting access to privileged state* | Algunas instrucciones sensibles no generan una excepción (*trap*) al ejecutarse con menos privilegios. El VMM no puede depender únicamente de esas excepciones para interceptarlas. |
| *Interrupt virtualization* | El VMM debe entregar las interrupciones al huésped adecuado cuando su estado permita recibirlas. |
| *Access to hidden state* | Parte del estado interno del procesador es inaccesible para el software, lo que dificulta reproducirlo. |
| *Ring compression* | Si el kernel huésped y sus aplicaciones comparten el mismo nivel de privilegio, se pierde la protección que brindaba la separación entre niveles. |
| *Frequent access to privileged resources* | Si cada acceso a un recurso frecuente genera una excepción, las intervenciones del VMM pueden convertirse en un cuello de botella. |

**Intel VT-x**

Las extensiones VT-x agregan dos modos de ejecución independientes de los niveles de privilegio (*rings*) del procesador.

* **VMX root:** en este modo se ejecuta el hipervisor, que configura y controla las VM.
* **VMX non-root:** en este modo se ejecuta el huésped bajo los controles establecidos por el hipervisor. El kernel huésped puede usar el *ring* 0 y sus aplicaciones el *ring* 3, conservando la separación de privilegios dentro de la VM.

**VMCS y transferencia de control**

La **Virtual Machine Control Structure (VMCS)** es una estructura en memoria que contiene campos de estado del huésped y del anfitrión, además de controles que determinan qué eventos requieren la intervención del hipervisor.

1. En una **VM entry**, el procesador carga el estado del huésped y comienza o reanuda su ejecución en modo VMX non-root.
2. Si ocurre un evento configurado para ser interceptado, como un acceso a determinado puerto de E/S, el procesador realiza una **VM exit**. Guarda el estado correspondiente del huésped, carga el del anfitrión y transfiere el control al VMM.
3. El VMM consulta el motivo de la salida y decide cómo tratar el evento. Por ejemplo, puede emular la operación de E/S y reanudar la VM.

<a id="tema-6"></a>

### 1.5 Virtualización de memoria (EPT y NPT)

El SO huésped administra sus propias tablas de páginas. Las direcciones que considera físicas pertenecen a la VM, por lo que el procesador debe traducirlas una segunda vez para acceder a la memoria real.

1. **Dirección virtual del proceso → dirección física del huésped.** Se usan las tablas de páginas administradas por el SO huésped.
2. **Dirección física del huésped → dirección física real.** Se usan las tablas administradas por el hipervisor.

Intel **EPT** (*Extended Page Tables*) y AMD **NPT** (*Nested Page Tables*) implementan la segunda etapa con asistencia de hardware. El procesador combina ambas traducciones y la **TLB** permite reutilizar traducciones recientes para reducir el costo de los accesos.

<a id="tema-7"></a>

### 1.6 Desafíos de la virtualización

* **E/S de disco:** el kernel y el sistema de archivos del huésped optimizan los accesos según el disco virtual que observan. El orden de las operaciones puede cambiar al combinarse con las solicitudes de otras VM en el dispositivo físico.
* **Picos de carga:** si varias VM demandan CPU al mismo tiempo, compiten por los procesadores físicos y pueden sufrir demoras.
* **Punto único de falla:** una falla del equipo físico puede afectar a todas las VM alojadas en él. En cambio, el aislamiento permite que una falla del SO de una VM quede contenida en ella.

<a id="tema-8"></a>

### 1.7 Escenarios de uso

* Ejecutar sistemas operativos antiguos en equipos actuales.
* Consolidar servicios para aprovechar mejor el hardware disponible.
* Crear entornos aislados para desarrollo, pruebas y depuración.

La consolidación puede reducir costos si el ahorro en equipos y mantenimiento compensa los recursos necesarios para virtualizar y mantener la disponibilidad del servicio.

---

<a id="tema-9"></a>

## 2. Contenedores


La virtualización tradicional permite ejecutar múltiples sistemas operativos sobre un mismo hardware físico. Sin embargo, cada máquina virtual requiere su propio kernel y sistema operativo huésped, lo que implica un consumo adicional de recursos y mayores tiempos de inicialización.

Una alternativa es la virtualización a nivel de sistema operativo, implementada mediante contenedores.

Un contenedor es un entorno de ejecución aislado que permite ejecutar uno o más procesos junto con sus dependencias, compartiendo el kernel del sistema operativo anfitrión.

Entre sus principales ventajas se encuentran:

- Menor consumo de recursos: los contenedores comparten el kernel del anfitrión.
- Inicialización rápida: se evita el arranque de un sistema operativo completo.
- Portabilidad: permiten empaquetar una aplicación junto con sus dependencias.
- Aislamiento: cada contenedor puede disponer de su propia vista de los recursos del sistema.

En Linux, los contenedores se apoyan fundamentalmente en tres mecanismos:

- Namespaces: aislamiento de los recursos visibles.
- Cgroups: control y limitación del consumo de recursos.
- Layered File System: almacenamiento eficiente mediante capas reutilizables.

<a id="tema-10"></a>

### 2.1 Arquitectura de ejecución de contenedores

La ejecución de un contenedor en Docker involucra una serie de componentes que delegan responsabilidades entre sí.

Docker CLI → dockerd → containerd → runc

- Docker CLI: interfaz mediante la cual el usuario envía solicitudes.
- dockerd: demonio central que recibe las solicitudes y administra los recursos de Docker.
- containerd: gestiona el ciclo de vida de los contenedores.
- runc: runtime de bajo nivel compatible con el estándar OCI, encargado de crear y configurar el contenedor mediante los mecanismos del kernel de Linux.

Existen otras herramientas de gestión, como Podman, que permiten ejecutar contenedores sin depender de un demonio central. Distintas herramientas pueden compartir estándares y runtimes compatibles con OCI.


<a id="tema-11"></a>

### 2.3 Namespaces: Aislamiento

Los **namespaces** son un mecanismo de **Linux** que permite aislar la vista que tienen los procesos sobre determinados recursos del sistema.

Cada proceso pertenece a un **namespace**, procesos que comparten el mismo namespace tiene la misma vista de los recursos a los que tienen acceso, mientras que aquellos que pertenecen a diferentes pueden tener vistas independientes.

Linux provee los siguientes namespaces:

* **PID:** espacio de procesos
* **NET:** red (interfaces, rutas, iptables)
* **MNT:** aísla la vista de los puntos de montaje del sistema de archivos.
* **UTS:** nombre del sistema
* **IPC:** distintos mecanismos de [IPC](teo2-ipc.md).
* **USER:** privilegios y UID/GID
* **TIME:** permite aplicar desfases a los relojes `CLOCK_MONOTONIC` y `CLOCK_BOOTTIME` sin modificar la hora del sistema (`CLOCK_REALTIME`).

<a id="tema-12"></a>

### 2.4 Cgroups: Control de recursos

Un **cgroup (Control Group)** es un mecanismo del kernel de Linux que permite agrupar procesos para controlar, limitar y contabilizar el consumo de recursos del sistema de manera colectiva.

Los cgroups permiten administrar lo siguientes recursos:

* **CPU:** limitar el tiempo de procesamiento y establecer prioridades relativas.
* **Memoria:** establecer límites de consumo de **RAM**.
* **E/S de disco:** limitar la velocidad de lectura y escritura
* **Red:** controlar parcialmente el consumo de recursos de red mediante mecanismos complementarios.

Los cgroups se organizan de manera jerárquica, de modo que las restricciones de un grupo también se aplican a sus subgrupos.

Por ejemplo, si un contenedor tiene asignado un cgroup con un límite de 2 GB de RAM, todos los procesos que pertenecen a dicho grupo comparten ese límite en conjunto.

Su objetivo es evitar que un contenedor monopolice los recursos físicos del anfitrión y perjudique al resto de los contenedores.

<a id="tema-13"></a>

### 2.5 Sistema de archivos

En los contenedores se utiliza lo que se conoce como **Layered FS** son sistemas de archivos por capas, en este modelo se apilan capas de solo lectura y una capa superior de escritura, cada capa representa cambios respecto a la anterior

Las ventajas que tiene son:

* Mayor eficiencia
* Reutilización
* Mejorar el almacenamiento

Es la base las tecnologías **OverlayFS**, **UnionFS**, **AUFS**.

Es el file system que utiliza **Docker** en su arquitectura de almacenamiento, cada imagen del mismo se construye en capas: base, dependencias, app, configuraciones.

Los contenedores escriben en una capa superior temporal, esto permite:

* Ahorrar de espacio
* Rápida creación de contenedores
* Compartir capas comunes entre contenedores

**¿Qué es una imagen de Docker?**

Una imagen de **Docker** es una plantilla inmutable usada para crear contenedores. Contiene todo lo necesario para ejecutar una aplicación: código, dependencias, herramientas, bibliotecas y configuración.

**¿Qué es el estándar OCI?**

Es un estándar abierto para contenedores. Sus siglas vienen de **Open Container Initiative**. La **Linux Foundation** lo promueve. Hay dos especificaciones principales.

* **OCI Image Spec:** Es el formato estándar de las imágenes de contenedores.

* **OCI Runtime Spec:** Define el formato del comportamiento estándar del runtime.

<a id="tema-14"></a>

### 2.6 Aislamiento y seguridad

Como dijimos antes, los contenedores **comparten el kernel del anfitrión**; no ejecutan un kernel propio, por eso utilizan los namespaces para aislar la visión de recursos y los cgroups permiten contabilizar y limitar el consumo.

Utilizando las **Capabilities**, **seccomp** y **SELinux/AppArmor** reducimos los privilegios y accesos disponibles. El aislamiento depende del kernel y de la configuración. Hay que tener en cuenta que un contenedor privilegiado amplía la superficie de ataque. Una vulnerabilidad del kernel puede permitir un **container escape** y afectar al anfitrión.

<a id="tema-15"></a>

### 2.7 Ejercicio de final sobre aislamiento y privilegios

Un atacante controla un proceso tras un desbordamiento de búfer. Para estimar el riesgo, identificá **qué querés proteger**, qué permisos obtuvo y qué recursos comparte el proceso con el anfitrión.

| Escenario | Alcance del control obtenido |
|---|---|
| Root en un contenedor | El kernel es compartido. El alcance depende de las capacidades, los namespaces, los dispositivos y los directorios del anfitrión que se hayan expuesto. Ser root dentro del contenedor no implica automáticamente ser root en el anfitrión. |
| Root en una VM | Puede controlar el sistema invitado. El hipervisor separa al invitado del anfitrión, aunque siguen importando los recursos que se compartan entre ambos. |
| Proceso con privilegios mínimos en el anfitrión | El SO limita el acceso según sus permisos. Los datos y servicios a los que el proceso ya tenía acceso quedan expuestos. |

**¿Cuál elegir en el final?** Si se busca aislar del anfitrión una carga que requiere privilegios máximos, elegiría una VM sin recursos sensibles compartidos por la separación de kernels. Para comparar esa VM con un proceso de permisos mínimos hay que conocer los recursos de cada uno. Por ejemplo, si el documento a proteger está dentro de la VM y el proceso del anfitrión no puede leerlo, controlar la VM representa un riesgo mayor para ese documento.

---

<a id="tema-16"></a>

## 3. Cloud

<a id="tema-17"></a>

### 3.1 ¿Qué es Cloud Computing?

**Cloud Computing** permite acceder por red a recursos informáticos bajo demanda, como servidores, almacenamiento, bases de datos y aplicaciones.

La **virtualización** permite repartir los recursos de un servidor físico entre máquinas virtuales de distintos clientes. Los **contenedores** facilitan el despliegue y aislamiento de aplicaciones.

* **Escalabilidad:** El sistema puede atender una demanda mayor si le agregamos recursos, por ejemplo, más memoria o más servidores.
* **Elasticidad:** Los recursos se ajustan a la demanda. Por ejemplo, una tienda puede sumar servidores durante una oferta y liberarlos cuando baja el tráfico.
* **Pago por uso:** El costo puede depender del tiempo de ejecución, el almacenamiento utilizado o la cantidad de solicitudes.
* **Recursos compartidos:** Varios clientes pueden usar el mismo hardware. El proveedor debe mantener aislados sus entornos.
* **Disponibilidad:** La redundancia ayuda a mantener el servicio ante fallas. El acuerdo de nivel de servicio (**SLA**) puede especificar qué disponibilidad se compromete a ofrecer el proveedor.

<a id="tema-18"></a>

### 3.2 Modelos de servicio

Los modelos se distinguen por **qué administra el proveedor y qué queda a cargo del usuario**.

| Modelo | ¿Qué ofrece el proveedor? | ¿Qué administra el usuario? | Ejemplo |
|---|---|---|---|
| **IaaS** (Infrastructure as a Service) | Infraestructura virtualizada | SO, entorno de ejecución, aplicaciones y datos | Amazon EC2 |
| **PaaS** (Platform as a Service) | Infraestructura, SO y entorno de ejecución | Aplicaciones y datos | Heroku |
| **SaaS** (Software as a Service) | Aplicación completa | Configuración y datos propios | Gmail |

Al pasar de **IaaS a PaaS y de PaaS a SaaS**, el usuario delega más tareas de administración y tiene menos control sobre la infraestructura.

<a id="tema-19"></a>

### 3.3 Modelos de despliegue

Los modelos de despliegue indican **quién puede usar la infraestructura y cómo se combinan las nubes**.

* **Pública:** Un proveedor ofrece servicios al público y puede compartir la infraestructura entre varios clientes.
* **Privada:** La infraestructura es de uso exclusivo de una organización.
* **Comunitaria:** Varias organizaciones con necesidades comunes comparten la infraestructura.
* **Híbrida:** Integra dos o más nubes distintas, por ejemplo, una privada y una pública.

<a id="tema-20"></a>

### 3.4 Seguridad y confianza

Cuando ejecutamos una aplicación en infraestructura de terceros, ¿cómo protegemos nuestros datos mientras se procesan si tampoco confiamos plenamente en el proveedor?

Los **Trusted Execution Environments (TEE)** usan mecanismos generalmente respaldados por hardware para proteger la confidencialidad y/o la integridad del código y los datos durante la ejecución. El grado de protección frente al SO o al hipervisor depende de la implementación.

<a id="tema-21"></a>

### 3.5 Mecanismos de hardware de los TEE

La diferencia principal entre las implementaciones es **qué parte del sistema aíslan y cómo la protegen**.

* **Intel SGX (Software Guard Extensions):** Permite crear un **enclave** dentro de una aplicación. La CPU restringe el acceso a esa región de memoria para que solo el código del enclave pueda leer o modificar su contenido, incluso si el SO tiene privilegios de administrador.
* **AMD SEV (Secure Encrypted Virtualization):** El hardware cifra la **memoria privada de cada máquina virtual** con una clave propia. Así, el hipervisor puede administrar la VM sin poder leer directamente el contenido en claro de esa memoria.
* **ARM TrustZone:** Divide el sistema en un **mundo normal** y un **mundo seguro**. El hardware controla el acceso a la memoria y a los periféricos según el mundo desde el que se accede. Por ejemplo, Android puede pedirle al mundo seguro que use una clave sin tener acceso directo a ella.

En dispositivos móviles también encontramos **Apple Secure Enclave**, un coprocesador dedicado que protege claves privadas y datos biométricos utilizados por Face ID y Touch ID.

<a id="tema-22"></a>

### 3.6 Ejercicio de final sobre una clave privada en un TEE

Supongamos que el TEE funciona correctamente, la clave es **no exportable** y el proceso comprometido solo puede solicitar firmas sin una segunda autorización.

```text
Proceso  ── solicitud de firma ──►  TEE (clave privada)
Proceso  ◄── firma resultante ───  TEE
```

* **¿Puede extraer la clave?** No. La operación devuelve la firma y la clave permanece dentro del TEE.
* **¿Puede firmar documentos?** Sí, dentro de lo que permita la interfaz. Si cada firma exige una confirmación independiente del usuario, controlar el proceso por sí solo puede resultar insuficiente.
* **¿Puede reemplazar la clave?** No con el permiso de firma. Habría que comprobar si también tiene autorización para administrar claves.

<a id="tema-23"></a>

### 3.7 Atestación remota (Remote Attestation)

¿Cómo decide un cliente si puede entregar un secreto a una aplicación que corre en la nube?

1. El entorno genera evidencia criptográfica de su identidad, configuración o mediciones del código, respaldada por una raíz de confianza.
2. El verificador comprueba la autenticidad de la evidencia y compara las mediciones con los valores que acepta su política.
3. Si la verificación es satisfactoria, el cliente puede entregar el secreto al entorno verificado.

**Límite de la atestación.** Puede confirmar que se ejecuta la versión esperada de una aplicación. Esa versión todavía podría tener errores o aceptar solicitudes de firma indebidas. La atestación y la autorización de cada operación resuelven problemas distintos.

---

<a id="referencias"></a>

## Referencias

- Sistemas Operativos, FCEyN, Universidad de Buenos Aires. Diapositivas de la teórica 9 sobre virtualización y contenedores.
- Andrew S. Tanenbaum y Herbert Bos. *Modern Operating Systems*, 5.ª edición, capítulo 7, «Virtualization and the Cloud».
