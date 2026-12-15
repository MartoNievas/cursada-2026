# Final de práctica N.º 1 — Sistemas Operativos

**Tiempo sugerido** 90 minutos · **Puntaje** 2 puntos por pregunta

Justificá todas las respuestas. Si necesitás hacer alguna suposición, explicitala.

## 1. Procesos y threads

Un servidor web recibe múltiples solicitudes simultáneamente. Cada solicitud requiere realizar cálculos y acceder a archivos almacenados en disco.

El servidor puede implementarse de tres maneras.

- Un único proceso con un único thread.
- Un proceso independiente por cada solicitud.
- Un único proceso con múltiples threads a nivel de kernel.

### a) ¿Qué implementación elegirías para una máquina con un único procesador? ¿Y para una con cuatro procesadores?

**Respuesta**

- **Un procesador.** Elegiría un proceso con múltiples threads a nivel de kernel. Tanto los threads como los procesos independientes permiten concurrencia. Cuando uno se bloquea por E/S, el SO puede ejecutar otro que esté listo. Con un único thread, en cambio, la llamada bloqueante detiene la atención de las demás solicitudes. Si el procesador ejecuta un solo hilo a la vez, ninguna opción permite paralelismo real. Prefiero los threads porque suelen costar menos de crear que los procesos independientes y pueden compartir los datos del servidor en el mismo espacio de direcciones.
- **Cuatro procesadores.** También elegiría múltiples threads a nivel de kernel por esas ventajas. Además, si hay suficientes solicitudes independientes, el SO puede ejecutar hasta cuatro threads en paralelo, suponiendo un hilo de ejecución por procesador. Los procesos independientes también permiten ese paralelismo.

### b) Si una solicitud realiza una llamada bloqueante de E/S, ¿qué ocurre con las demás solicitudes en cada implementación?

**Respuesta**

- **Un único thread.** Mientras el único thread espera que termine la E/S, el servidor no puede avanzar con las demás solicitudes.
- **Un proceso por solicitud.** El proceso que realiza la llamada pasa de `Running` a `Blocked`. Los demás procesos pueden seguir ejecutándose. Cuando termina la E/S, el proceso bloqueado pasa a `Ready` y espera que el planificador le asigne CPU.
- **Múltiples threads de kernel.** Solo se bloquea el thread que realiza la llamada. El SO puede ejecutar otros threads del mismo proceso para atender las demás solicitudes.

### c) Si uno de los threads provoca un acceso inválido a memoria que termina el proceso, ¿qué ventajas tendría la implementación con procesos independientes?

**Respuesta**

Cada proceso tiene su propio espacio de direcciones virtuales. Si un acceso inválido a memoria termina el proceso que atiende una solicitud, los demás procesos pueden seguir atendiendo las suyas. En cambio, si todas las solicitudes se atienden con threads de un mismo proceso, al terminar ese proceso también terminan todos sus threads.

## 2. Sincronización

Dos procesos necesitan utilizar una impresora y un escáner. Se dispone de dos semáforos binarios inicializados en 1.

```c
Proceso A {
    wait(impresora);
    wait(escaner);

    utilizar_recursos();

    signal(escaner);
    signal(impresora);
}
```

```c
Proceso B {
    wait(escaner);
    wait(impresora);

    utilizar_recursos();

    signal(impresora);
    signal(escaner);
}
```

### a) ¿Está garantizada la exclusión mutua sobre cada recurso?

**Respuesta**

Sí, se garantiza la exclusión mutua, ya que ambos recursos están protegidos por semáforos binarios inicializados en 1. Esto garantiza que, como máximo, un proceso tenga acceso a cada recurso en un momento dado. Sin embargo, esto no garantiza la ausencia de deadlock.

### b) ¿Puede producirse un deadlock? En caso afirmativo, indicá una secuencia de ejecución que lo produzca y explicá qué condiciones se cumplen.

**Respuesta**

Sí, puede producirse un deadlock debido al orden de adquisición de los semáforos. Supongamos que la ejecución sigue esta secuencia.

1. El proceso A ejecuta `wait(impresora)`. Como el semáforo está en 1, A adquiere la impresora.
2. El planificador le asigna la CPU al proceso B, que ejecuta `wait(escaner)`. El semáforo pasa a 0.
3. B ejecuta `wait(impresora)`. Como el semáforo está en 0, B se bloquea.
4. El planificador vuelve a asignarle la CPU a A. Cuando A ejecuta `wait(escaner)`, también se bloquea porque el semáforo está en 0.

En ese momento se produce el deadlock. Ninguno de los dos procesos puede avanzar hasta el `signal()` que necesita el otro. Se cumplen las cuatro condiciones de Coffman.

- **Exclusión mutua.** Cada semáforo binario permite que un solo proceso a la vez use el recurso que protege.
- **Retención y espera.** A conserva la impresora mientras espera el escáner. B conserva el escáner mientras espera la impresora.
- **Ausencia de expropiación.** En este programa, ningún mecanismo puede quitarle por la fuerza un recurso a un proceso.
- **Espera circular.** A espera que B libere el escáner y B espera que A libere la impresora. Se forma el ciclo A → B → A.

### c) Proponé una modificación que evite el problema sin agregar nuevas primitivas de sincronización.

**Respuesta**

Propongo que ambos procesos adquieran los semáforos en el mismo orden. De esta manera, el proceso que llegue segundo al primer `wait()` quedará bloqueado sin haber adquirido ningún recurso.

### d) ¿Se solucionaría el problema reemplazando los semáforos binarios por mutex?

**Respuesta**

No, reemplazar los semáforos binarios por mutex no solucionaría el problema, ya que ambos permiten garantizar la exclusión mutua, pero ninguno evita por sí mismo la espera circular. Como los procesos siguen adquiriendo los recursos en distinto orden, se mantienen las cuatro condiciones necesarias para que pueda producirse un deadlock.

La diferencia de propiedad entre ambas primitivas no modifica el resultado de este ejercicio.

## 3. Memoria

Un sistema utiliza paginación bajo demanda y dispone de tres marcos de memoria física, inicialmente vacíos.

Un proceso realiza la siguiente secuencia de referencias a páginas.

```text
1, 2, 3, 4, 1, 2, 5, 1, 2, 3, 4, 5
```

### a) Indicá la cantidad de page faults utilizando FIFO y LRU. Mostrá el estado de los marcos después de cada referencia.

**FIFO**

| Referencia | 1 | 2 | 3 | 4 | 1 | 2 | 5 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Marco 1 | 1| 1 | 1| 4|4| 4| 5| 5| 5| 5| 5| 5|
| Marco 2 | -| 2| 2| 2| 1| 1| 1| 1| 1| 3| 3| 3|
| Marco 3 | -| -| 3| 3| 3| 2| 2| 2| 2| 2| 4| 4|
| ¿Page fault? |x |x |x |x |x |x |x |- |- |x |x |- |

**Total de page faults en FIFO** 9

**LRU**

| Referencia | 1 | 2 | 3 | 4 | 1 | 2 | 5 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Marco 1 | 1| 1| 1| 4| 4| 4| 5| 5| 5| 3| 3| 3|
| Marco 2 | -| 2| 2| 2| 1| 1| 1| 1| 1| 1| 4| 4|
| Marco 3 | -| -| 3| 3| 3| 2| 2| 2| 2| 2| 2| 5|
| ¿Page fault? |x |x |x |x |x |x |x |- |- |x |x |x |

**Total de page faults en LRU** 10

### b) Si se agrega un cuarto marco de memoria, ¿se puede garantizar que disminuirá o se mantendrá la cantidad de page faults para ambos algoritmos? Justificá.

**Respuesta**

- **FIFO** — No se puede garantizar que la cantidad de page faults disminuya o se mantenga, ya que este algoritmo puede presentar la anomalía de Bélády. Para una misma secuencia de referencias, aumentar el número de marcos de página puede aumentar también la cantidad de page faults.
- **LRU** — Sí, la cantidad de page faults solo puede disminuir o mantenerse. LRU cumple la **propiedad de inclusión**. En cada paso de la misma secuencia, las páginas que estarían en memoria con tres marcos forman un subconjunto de las que estarían con cuatro. Esto se debe a que LRU conserva las páginas distintas usadas más recientemente. Por lo tanto, todo acierto con tres marcos también es un acierto con cuatro.

### c) El administrador observa que el sistema pasa gran parte del tiempo atendiendo page faults y que la utilización de CPU es baja. Decide aumentar el grado de multiprogramación. ¿Es correcta su decisión? ¿Qué fenómeno podría estar ocurriendo?

**Respuesta**

No aumentaría el grado de multiprogramación. El sistema ya podría estar sufriendo *thrashing*. Si los marcos disponibles no alcanzan para mantener en memoria los conjuntos de trabajo de los procesos activos, se desalojan páginas que vuelven a necesitarse enseguida. Esto provoca muchos page faults y los procesos pasan gran parte del tiempo bloqueados esperando E/S. Si quedan pocos procesos listos, baja la utilización de la CPU.

Agregar más procesos activos aumentaría la competencia por los marcos y podría agravar el problema. Reduciría temporalmente el grado de multiprogramación suspendiendo algunos procesos para que los demás puedan mantener sus conjuntos de trabajo en memoria.

## 4. Sistema de archivos

En un sistema de archivos basado en inodos, un usuario ejecuta las siguientes instrucciones.

```bash
echo "Hola" > archivoA
ln archivoA archivoB
ln -s archivoA archivoC
```

Luego, un proceso abre `archivoA` para lectura y mantiene su descriptor abierto. El usuario ejecuta el siguiente comando.

```bash
rm archivoA
```

### a) Explicá qué sucede al intentar acceder a archivoB y archivoC después de eliminar archivoA.

**Respuesta**

- **`archivoB`** — Se puede seguir accediendo normalmente, ya que es un hard link que apunta al mismo inodo que `archivoA`. Al eliminar `archivoA`, el contador de enlaces físicos disminuye de 2 a 1, por lo que el inodo y sus bloques de datos se conservan. Al leerlo, se obtiene «Hola».
- **`archivoC`** — El usuario creó un enlace simbólico que guarda la ruta a `archivoA`. Al eliminar `archivoA`, el enlace simbólico queda roto y ya no es posible leer el archivo a través de él.

### b) ¿Puede el proceso continuar leyendo el archivo mediante el descriptor que tenía abierto?

**Respuesta**

Sí. El descriptor abierto mantiene una referencia al archivo. Para leerlo, el proceso ya no necesita buscar `archivoA` en el directorio. Al ejecutar `rm archivoA`, se elimina esa entrada y el contador de enlaces físicos baja de 2 a 1 porque todavía existe `archivoB`. El descriptor sigue siendo válido incluso si después se elimina ese último enlace.

### c) Si posteriormente se elimina archivoB, ¿en qué momento se liberan los bloques de datos y el inodo?

**Respuesta**

Al eliminar `archivoB`, el contador de enlaces físicos del inodo original llega a cero. El enlace simbólico `archivoC` no cuenta como enlace físico. Como el proceso todavía tiene el archivo abierto, el sistema conserva el inodo y los bloques de datos.

Si ese descriptor es la última referencia abierta, los recursos se liberan cuando el proceso lo cierra con `close()` o cuando termina y el sistema lo cierra automáticamente. No hace falta que el proceso termine si ya cerró el archivo.

### d) ¿Sería posible crear ambos tipos de enlaces si el archivo al que apuntan estuviera en otro sistema de archivos?

**Respuesta**

Solo se puede crear el enlace simbólico entre distintos sistemas de archivos porque almacena una ruta que puede apuntar a otro sistema de archivos.

El enlace físico (*hard link*) debe estar en el mismo sistema de archivos que su destino. La entrada del directorio guarda un número de inodo que se interpreta dentro de ese sistema de archivos. Por eso, el mismo número de inodo puede identificar archivos distintos en dos sistemas de archivos diferentes.

## 5. Seguridad y virtualización

Una empresa ofrece un servicio en la nube que permite ejecutar código proporcionado por distintos clientes. Para reducir costos, se propone utilizar contenedores en lugar de máquinas virtuales.

Determiná si las siguientes afirmaciones son verdaderas o falsas y justificá en cada caso.

### a) Dos contenedores que poseen diferentes PID namespaces pueden tener procesos con el mismo PID sin generar conflictos.

- [x] Verdadero
- [ ] Falso

**Justificación**

Cada PID namespace separa el espacio de identificadores de procesos. Por lo tanto, dos procesos en espacios distintos pueden tener el mismo PID sin generar conflictos.

### b) Si un contenedor tiene su propio sistema de archivos, también tiene su propio kernel.

- [ ] Verdadero
- [x] Falso

**Justificación**

Los contenedores utilizan el kernel del sistema anfitrión para funcionar. Para aislarlos y limitar el consumo de recursos, se usan los namespaces y los cgroups.

### c) Los cgroups permiten impedir que un contenedor consuma toda la memoria RAM disponible del anfitrión.

- [x] Verdadero
- [ ] Falso

**Justificación**

Los cgroups permiten controlar y limitar el consumo de recursos de un contenedor. Entre esos recursos se encuentra la memoria.

### d) Ejecutar una aplicación dentro de una máquina virtual garantiza que un administrador malicioso del hipervisor no pueda acceder a los datos de la aplicación.

- [ ] Verdadero
- [x] Falso

**Justificación**

El hipervisor tiene un nivel de privilegio superior al del sistema huésped y administra los recursos de las máquinas virtuales, incluida su memoria. Por eso, en una VM tradicional, un administrador malicioso del hipervisor podría acceder a la memoria de la VM y a los datos de la aplicación que se ejecuta en ella.

### e) Si la aplicación utiliza un TEE y supera correctamente una atestación remota, se puede garantizar que su código no contiene vulnerabilidades.

- [ ] Verdadero
- [x] Falso

**Justificación**

La atestación remota puede confirmar si se ejecuta la versión esperada de la aplicación, pero esa versión podría contener errores o aceptar solicitudes de firma indebidas.
