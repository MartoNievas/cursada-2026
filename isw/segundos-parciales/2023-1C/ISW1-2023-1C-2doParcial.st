!classDefinition: #AsistenteDeManejo category: #'ISW1-2023-1C-2doParcial'!
Object subclass: #AsistenteDeManejo
	instanceVariableNames: 'sistemaDeSensores sistemaDeManejo modo velocidad'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!AsistenteDeManejo methodsFor: 'inicialización' stamp: 'HAW 2/Dec/2026, 2:57:10 pm (UTC)'!
inicializarLeyendoSensoresDe: unSistemaDeSensores enviandoAccionesA: unSistemaDeManejo enModo: unModoDeManejo 
	
	sistemaDeSensores := unSistemaDeSensores.
	sistemaDeManejo := unSistemaDeManejo.
	modo := unModoDeManejo instalarEn: self.
	
	velocidad := 0 * kilometer / hour! !


!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 1:24:39 pm (UTC)'!
estaApagadaLaAlertaDeProximidad
	
	^ sistemaDeManejo estaApagadaLaAlertaDeProximidad! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:39:24 pm (UTC)'!
estaConectadoElAcelerador
	
	^ sistemaDeManejo estaConectadoElAcelerador ! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 4:14:25 pm (UTC)'!
estaEnZonaDeAdvertencia: unaDistanciaAlObjetoDelantero 
	
	^ unaDistanciaAlObjetoDelantero > self distanciaMinimaDeFrenado and: [unaDistanciaAlObjetoDelantero <= (2 * self distanciaMinimaDeFrenado )]! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 4:14:41 pm (UTC)'!
estaEnZonaDePeligro: unaDistanciaAlObjetoDelantero 
	
	^ unaDistanciaAlObjetoDelantero <= self distanciaMinimaDeFrenado ! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 1:38:06 pm (UTC)'!
estaLaAlertaDeProximidadEnAdvertencia
	
	^ sistemaDeManejo estaLaAlertaDeProximidadEnAdvertencia! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 1:14:13 pm (UTC)'!
estaLaAlertaDeProximidadEnPeligro
	
	^ sistemaDeManejo estaLaAlertaDeProximidadEnPeligro! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:39:55 pm (UTC)'!
estanLosFrenosLiberados
	
	^ sistemaDeManejo estanLosFrenosLiberados ! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 1:43:02 pm (UTC)'!
noTieneObjetoEnFrente: unaDistanciaAlObjetoDelantero 
	
	
	^ unaDistanciaAlObjetoDelantero isNil ! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 12:55:21 pm (UTC)'!
velocidad
	
	^ velocidad! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:01:32 pm (UTC)'!
velocidadDeseada
	
	^ sistemaDeManejo velocidadDeseada ! !

!AsistenteDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:08:42 pm (UTC)'!
velocidadDeseadaSiNoHay: unBloqueSiNoHayVelocidadDeseada 
	
	^ sistemaDeManejo velocidadDeseadaSiNoHay: unBloqueSiNoHayVelocidadDeseada! !


!AsistenteDeManejo methodsFor: 'actualización' stamp: 'HAW 2/Dec/2026, 3:00:44 pm (UTC)'!
mantenerVelocidadEn: unaVelocidadDeseada

	sistemaDeManejo mantenerVelocidadEn: unaVelocidadDeseada 
	! !

!AsistenteDeManejo methodsFor: 'actualización' stamp: 'HAW 2/Dec/2026, 1:34:18 pm (UTC)'!
tick
	
	| distanciaAlObjetoDelantero |
	velocidad := sistemaDeSensores leerVelocidad.
	distanciaAlObjetoDelantero := sistemaDeSensores leerDistancia.
	
	self actuarAnteObjetoDelantero: distanciaAlObjetoDelantero ! !


!AsistenteDeManejo methodsFor: 'acciones' stamp: 'HAW 2/Dec/2026, 8:33:45 pm (UTC)'!
actuarAnteObjetoDelantero: unaDistanciaAlObjetoDelantero 
	
	
	(self noTieneObjetoEnFrente: unaDistanciaAlObjetoDelantero ) ifTrue: [^modo manejandoHaciaZonaSinObjeto: self].
	(self estaEnZonaDeAdvertencia: unaDistanciaAlObjetoDelantero ) ifTrue: [^modo manejandoHaciaZonaDeAdvertenciaCon: self].
	(self estaEnZonaDePeligro: unaDistanciaAlObjetoDelantero ) ifTrue: [^ modo manejandoHaciaZonaDePeligroCon: self ].
	modo manejandoHaciaZonaSeguraCon: self.! !

!AsistenteDeManejo methodsFor: 'acciones' stamp: 'HAW 2/Dec/2026, 1:50:07 pm (UTC)'!
distanciaMinimaDeFrenado

	^ velocidad ^2 / (180000*kilometer / (hour^2))! !


!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:45:51 pm (UTC)'!
manejandoHaciaZonaDeAdvertenciaEnModoAutomatico
	
	sistemaDeManejo liberarFrenos ; desconectarAcelerador ; mantenerVelocidadEn: velocidad - (5*kilometer /hour)! !

!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:46:58 pm (UTC)'!
manejandoHaciaZonaDeAdvertenciaEnModoManual
	
	sistemaDeManejo activarAlertaDeProximidadEnAdvertencia ! !

!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:39:04 pm (UTC)'!
manejandoHaciaZonaDePeligroEnModoAutomatico
	
	sistemaDeManejo presionarFrenos; desconectarAcelerador; mantenerVelocidadEn: velocidad - (10 * kilometer / hour)! !

!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:41:45 pm (UTC)'!
manejandoHaciaZonaDePeligroEnModoManual
	
	sistemaDeManejo activarAlertaDeProximidadEnPeligro ! !

!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:52:30 pm (UTC)'!
manejandoHaciaZonaSeguraEnModoAutomatico: unaVelocidadObjetivo 
	
	
	sistemaDeManejo liberarFrenos ; conectarAcelerador ; mantenerVelocidadEn: unaVelocidadObjetivo ! !

!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:51:42 pm (UTC)'!
manejandoHaciaZonaSeguraEnModoManual
	
	sistemaDeManejo apagarAlertaDeProximidad .! !

!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 4:00:40 pm (UTC)'!
manejandoHaciaZonaSinObjetoEnModoAutomatico: unaVelocidadObjetivo
	
	sistemaDeManejo conectarAcelerador ; liberarFrenos; mantenerVelocidadEn: unaVelocidadObjetivo .! !

!AsistenteDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 4:01:19 pm (UTC)'!
manejandoHaciaZonaSinObjetoEnModoManual
	
	sistemaDeManejo apagarAlertaDeProximidad ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'AsistenteDeManejo class' category: #'ISW1-2023-1C-2doParcial'!
AsistenteDeManejo class
	instanceVariableNames: ''!

!AsistenteDeManejo class methodsFor: 'creación de instancias' stamp: 'HAW 2/Dec/2026, 12:26:53 pm (UTC)'!
leyendoSensoresDe: unSistemaDeSensores enviandoAccionesA: unSistemaDeManejo enModo: unModoDeManejo 

	^self new inicializarLeyendoSensoresDe: unSistemaDeSensores enviandoAccionesA: unSistemaDeManejo enModo: unModoDeManejo ! !


!classDefinition: #ModoDeManejo category: #'ISW1-2023-1C-2doParcial'!
Object subclass: #ModoDeManejo
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!ModoDeManejo methodsFor: 'initialization' stamp: 'HAW 2/Dec/2026, 3:42:57 pm (UTC)'!
instalarEn: unAsistenteDeManejo

	self subclassResponsibility! !


!ModoDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 5:02:35 pm (UTC)'!
manejandoHaciaZonaDeAdvertenciaCon: unAsistenteDeManejo

	self subclassResponsibility! !

!ModoDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 5:02:35 pm (UTC)'!
manejandoHaciaZonaDePeligroCon: unAsistenteDeManejo

	self subclassResponsibility! !

!ModoDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:49:18 pm (UTC)'!
manejandoHaciaZonaSeguraCon: unAsistenteDeManejo

	self subclassResponsibility! !

!ModoDeManejo methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:49:26 pm (UTC)'!
manejandoHaciaZonaSinObjeto: unAsistenteDeManejo

	self subclassResponsibility! !


!classDefinition: #ModoAutomatico category: #'ISW1-2023-1C-2doParcial'!
ModoDeManejo subclass: #ModoAutomatico
	instanceVariableNames: 'velocidadObjetivo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!ModoAutomatico methodsFor: 'initialization' stamp: 'HAW 2/Dec/2026, 2:20:11 pm (UTC)'!
initializeCon: unaVelocidadObjetivo 
	
	velocidadObjetivo := unaVelocidadObjetivo.! !

!ModoAutomatico methodsFor: 'initialization' stamp: 'HAW 2/Dec/2026, 3:00:17 pm (UTC)'!
instalarEn: unAsistenteDeManejo 

	unAsistenteDeManejo mantenerVelocidadEn: velocidadObjetivo 
	! !


!ModoAutomatico methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:44:38 pm (UTC)'!
manejandoHaciaZonaDeAdvertenciaCon: unAsistenteDeManejo 

	unAsistenteDeManejo manejandoHaciaZonaDeAdvertenciaEnModoAutomatico
	! !

!ModoAutomatico methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:37:04 pm (UTC)'!
manejandoHaciaZonaDePeligroCon: unAsistenteDeManejo

	unAsistenteDeManejo manejandoHaciaZonaDePeligroEnModoAutomatico
	! !

!ModoAutomatico methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:51:09 pm (UTC)'!
manejandoHaciaZonaSeguraCon: unAsistenteDeManejo 

	unAsistenteDeManejo manejandoHaciaZonaSeguraEnModoAutomatico: velocidadObjetivo 
	! !

!ModoAutomatico methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:35:45 pm (UTC)'!
manejandoHaciaZonaSinObjeto: unAsistenteDeManejo 
	
	unAsistenteDeManejo manejandoHaciaZonaSinObjetoEnModoAutomatico: velocidadObjetivo ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'ModoAutomatico class' category: #'ISW1-2023-1C-2doParcial'!
ModoAutomatico class
	instanceVariableNames: ''!

!ModoAutomatico class methodsFor: 'instance creation' stamp: 'HAW 2/Dec/2026, 5:04:31 pm (UTC)'!
conObjetivo: unaVelocidadObjetivo 

	^self new initializeCon: unaVelocidadObjetivo ! !


!classDefinition: #ModoManual category: #'ISW1-2023-1C-2doParcial'!
ModoDeManejo subclass: #ModoManual
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!ModoManual methodsFor: 'initialization' stamp: 'HAW 2/Dec/2026, 3:02:21 pm (UTC)'!
instalarEn: unAsistenteDeManejo 
	"No hace nada"! !


!ModoManual methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:46:26 pm (UTC)'!
manejandoHaciaZonaDeAdvertenciaCon: unAsistenteDeManejo 
	
	unAsistenteDeManejo manejandoHaciaZonaDeAdvertenciaEnModoManual! !

!ModoManual methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 3:41:28 pm (UTC)'!
manejandoHaciaZonaDePeligroCon: unAsistenteDeManejo 

	unAsistenteDeManejo manejandoHaciaZonaDePeligroEnModoManual
	! !

!ModoManual methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:51:16 pm (UTC)'!
manejandoHaciaZonaSeguraCon: unAsistenteDeManejo 

	unAsistenteDeManejo manejandoHaciaZonaSeguraEnModoManual
	! !

!ModoManual methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:35:18 pm (UTC)'!
manejandoHaciaZonaSinObjeto: unAsistenteDeManejo 
	
	unAsistenteDeManejo manejandoHaciaZonaSinObjetoEnModoManual ! !


!classDefinition: #ModoManualAsistido category: #'ISW1-2023-1C-2doParcial'!
ModoDeManejo subclass: #ModoManualAsistido
	instanceVariableNames: 'manual automatico'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!ModoManualAsistido methodsFor: 'initialization' stamp: 'HAW 2/Dec/2026, 5:05:26 pm (UTC)'!
initializeConObjetivo: unaVelocidad 
	
	manual := ModoManual new.
	automatico := ModoAutomatico conObjetivo: unaVelocidad ! !

!ModoManualAsistido methodsFor: 'initialization' stamp: 'HAW 2/Dec/2026, 5:05:52 pm (UTC)'!
instalarEn: unAsistenteDeManejo 

	manual instalarEn: unAsistenteDeManejo .
	automatico instalarEn: unAsistenteDeManejo .
	
	! !


!ModoManualAsistido methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:40:17 pm (UTC)'!
manejandoHaciaZonaDeAdvertenciaCon: unAsistenteDeManejo 

	manual manejandoHaciaZonaDeAdvertenciaCon: unAsistenteDeManejo .
	automatico manejandoHaciaZonaDeAdvertenciaCon: unAsistenteDeManejo .
	! !

!ModoManualAsistido methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:38:12 pm (UTC)'!
manejandoHaciaZonaDePeligroCon: unAsistenteDeManejo 

	manual manejandoHaciaZonaDePeligroCon: unAsistenteDeManejo .
	automatico manejandoHaciaZonaDePeligroCon: unAsistenteDeManejo .
	! !

!ModoManualAsistido methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:36:36 pm (UTC)'!
manejandoHaciaZonaSeguraCon: unAsistenteDeManejo 
	
	manual manejandoHaciaZonaSeguraCon: unAsistenteDeManejo .
	automatico manejandoHaciaZonaSeguraCon: unAsistenteDeManejo .! !

!ModoManualAsistido methodsFor: 'manejo' stamp: 'HAW 2/Dec/2026, 8:34:57 pm (UTC)'!
manejandoHaciaZonaSinObjeto: unAsistenteDeManejo 

	manual manejandoHaciaZonaSinObjeto: unAsistenteDeManejo .
	automatico manejandoHaciaZonaSinObjeto: unAsistenteDeManejo .
	
	! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'ModoManualAsistido class' category: #'ISW1-2023-1C-2doParcial'!
ModoManualAsistido class
	instanceVariableNames: ''!

!ModoManualAsistido class methodsFor: 'instance creation' stamp: 'HAW 2/Dec/2026, 5:04:44 pm (UTC)'!
conObjetivo: unaVelocidad 
	
	^self new initializeConObjetivo: unaVelocidad ! !


!classDefinition: #SistemaDeManejo category: #'ISW1-2023-1C-2doParcial'!
Object subclass: #SistemaDeManejo
	instanceVariableNames: 'velocidadDeseada alertaDeProximidad frenos acelerador'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!SistemaDeManejo methodsFor: 'acciones alerta sonora' stamp: 'HAW 2/Dec/2026, 1:37:50 pm (UTC)'!
activarAlertaDeProximidadEnAdvertencia
	
	alertaDeProximidad := #Advertencia! !

!SistemaDeManejo methodsFor: 'acciones alerta sonora' stamp: 'HAW 2/Dec/2026, 1:24:13 pm (UTC)'!
activarAlertaDeProximidadEnPeligro
	
	alertaDeProximidad := #Peligro! !

!SistemaDeManejo methodsFor: 'acciones alerta sonora' stamp: 'HAW 2/Dec/2026, 1:53:51 pm (UTC)'!
apagarAlertaDeProximidad
	
	alertaDeProximidad := #Apagada! !


!SistemaDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 1:24:50 pm (UTC)'!
estaApagadaLaAlertaDeProximidad
	
	^ alertaDeProximidad = #Apagada! !

!SistemaDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:39:40 pm (UTC)'!
estaConectadoElAcelerador
	
	^ acelerador = #Conectado! !

!SistemaDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 1:38:20 pm (UTC)'!
estaLaAlertaDeProximidadEnAdvertencia
	
	^ alertaDeProximidad = #Advertencia! !

!SistemaDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 1:14:28 pm (UTC)'!
estaLaAlertaDeProximidadEnPeligro
	
	^ alertaDeProximidad = #Peligro! !

!SistemaDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:40:10 pm (UTC)'!
estanLosFrenosLiberados
	
	^ frenos = #Liberados! !

!SistemaDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:01:42 pm (UTC)'!
velocidadDeseada
	
	^velocidadDeseada! !

!SistemaDeManejo methodsFor: 'testing' stamp: 'HAW 2/Dec/2026, 3:09:33 pm (UTC)'!
velocidadDeseadaSiNoHay: unBloqueSiNoHayVelocidadDeseada 
	
	^ velocidadDeseada ifNil: [unBloqueSiNoHayVelocidadDeseada value]! !


!SistemaDeManejo methodsFor: 'acciones acelerador' stamp: 'HAW 2/Dec/2026, 3:42:15 pm (UTC)'!
conectarAcelerador

	^ acelerador := #Conectado! !

!SistemaDeManejo methodsFor: 'acciones acelerador' stamp: 'HAW 2/Dec/2026, 3:38:54 pm (UTC)'!
desconectarAcelerador
	
	acelerador := #Desconectado! !

!SistemaDeManejo methodsFor: 'acciones acelerador' stamp: 'HAW 2/Dec/2026, 3:01:02 pm (UTC)'!
mantenerVelocidadEn: unaVelocidadDeseada 
	
	velocidadDeseada := unaVelocidadDeseada ! !


!SistemaDeManejo methodsFor: 'inicialización' stamp: 'HAW 2/Dec/2026, 3:42:31 pm (UTC)'!
initialize

	super initialize .
	self apagarAlertaDeProximidad; conectarAcelerador; liberarFrenos
	! !


!SistemaDeManejo methodsFor: 'acciones frenos' stamp: 'HAW 2/Dec/2026, 3:42:21 pm (UTC)'!
liberarFrenos

	^ frenos := #Liberados! !

!SistemaDeManejo methodsFor: 'acciones frenos' stamp: 'HAW 2/Dec/2026, 3:38:38 pm (UTC)'!
presionarFrenos
	
	frenos := #Presionados! !


!classDefinition: #SistemaDeSensores category: #'ISW1-2023-1C-2doParcial'!
Object subclass: #SistemaDeSensores
	instanceVariableNames: 'sensorDeVelocidad sensorDeDistancia'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!SistemaDeSensores methodsFor: 'initialization' stamp: 'HAW 2/Dec/2026, 12:26:23 pm (UTC)'!
inicializarLeyendoVelocidadDe: unSensorDeVelocidad distanciaDe: unSensorDeDistancia 
	
	sensorDeVelocidad := unSensorDeVelocidad.
	sensorDeDistancia := unSensorDeDistancia.! !


!SistemaDeSensores methodsFor: 'lecturas de datos' stamp: 'HAW 2/Dec/2026, 1:34:18 pm (UTC)'!
leerDistancia
	
	^ sensorDeDistancia next! !

!SistemaDeSensores methodsFor: 'lecturas de datos' stamp: 'HAW 2/Dec/2026, 1:34:11 pm (UTC)'!
leerVelocidad
	
	^ sensorDeVelocidad next ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'SistemaDeSensores class' category: #'ISW1-2023-1C-2doParcial'!
SistemaDeSensores class
	instanceVariableNames: ''!

!SistemaDeSensores class methodsFor: 'creación de instancias' stamp: 'HAW 2/Dec/2026, 12:26:14 pm (UTC)'!
leyendoVelocidadDe: unSensorDeVelocidad distanciaDe: unSensorDeDistancia 

	^self new inicializarLeyendoVelocidadDe: unSensorDeVelocidad distanciaDe: unSensorDeDistancia ! !


!classDefinition: #AsistenteDeManejoTest category: #'ISW1-2023-1C-2doParcial'!
TestCase subclass: #AsistenteDeManejoTest
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-1C-2doParcial'!

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 5:08:56 pm (UTC)'!
assertNoEstaAcelerandoEn: unAsistente

	self deny: unAsistente estaConectadoElAcelerador.
	self assert: unAsistente estanLosFrenosLiberados! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test01AlEncenderEnModoManualElEstadoEsCorrecto

	| sensorDeDistancia sensorDeVelocidad asistente sistemaDeManejo sistemaDeSensores |
	sensorDeVelocidad := ReadStream on: {}.
	sensorDeDistancia := ReadStream on: {}.
	sistemaDeSensores := SistemaDeSensores leyendoVelocidadDe: sensorDeVelocidad distanciaDe: sensorDeDistancia .
	sistemaDeManejo := SistemaDeManejo new.
	asistente := AsistenteDeManejo leyendoSensoresDe: sistemaDeSensores enviandoAccionesA: sistemaDeManejo enModo: self modoManual.
	
	self assert: asistente velocidad equals: 0*kilometer /hour.
	self assertAlertaDeProximidadApagadaEn: asistente.
	self assertEstaAceleradorandoEn: asistente .
	self assertSinVelocidadDeseadaEn: asistente .
		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test02LaAlertaDeProximidadEstaApagadaCuandoNoHayObjetosDelante

	self cuandoUnObjetoEnFrenteEstaEn: self sinObjetoDelante con: self modoManual  verificar: [ :unAsistente |
		self assert: unAsistente velocidad equals: 100*kilometer /hour.
		self assertAlertaDeProximidadApagadaEn: unAsistente.
		self assertEstaAceleradorandoEn: unAsistente .
		self assertSinVelocidadDeseadaEn: unAsistente .
		] ! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test03LaAlertaDeProximidadIndicaPeligroCuandoHayUnObjetoEnLaZonaDePeligro
	
	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnZonaDePeligro con: self modoManual  verificar: [:unAsistente |
				self assert: unAsistente velocidad equals: 100*kilometer /hour.
				self assertAlertaDeProximidadEnPeligroEn: unAsistente .
				self assertEstaAceleradorandoEn: unAsistente .
				self assertSinVelocidadDeseadaEn: unAsistente .
		] 

		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test04LaAlertaDeProximidadIndicaPeligroEnElLimiteDeLaZonaDePeligro
	
	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnLimiteDeZonaDePeligro con: self modoManual  verificar: [:unAsistente |
				self assert: unAsistente velocidad equals: 100*kilometer /hour.
				self assertAlertaDeProximidadEnPeligroEn: unAsistente .
				self assertEstaAceleradorandoEn: unAsistente .
				self assertSinVelocidadDeseadaEn: unAsistente .
		] 

		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: ''!
test05EnModoManualLaAlertaIndicaPeligroCuandoElObjetoEstaACeroMetros

	self
		cuandoUnObjetoEnFrenteEstaEn: 0 * meter
		con: self modoManual
		verificar: [:unAsistente |
			self assertAlertaDeProximidadEnPeligroEn: unAsistente]! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test06LaAlertaDeProximidadSePoneEnAdvertenciaCuandoHayObjetoEnZonaDeAdvertencia

	
	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnZonaDeAdvertencia con: self modoManual  verificar: [:unAsistente | 
				self assert: unAsistente velocidad equals: 100*kilometer /hour.
				self assertAlertaDeProximidadEnAdvertenciaEn: unAsistente .
				self assertEstaAceleradorandoEn: unAsistente .
				self assertSinVelocidadDeseadaEn: unAsistente .
			
		] 
	! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test07LaAlertaDeProximidadIndicaAdvertenciaEnElLimiteDeLaZonaDeAdvertencia

	
	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnLimiteDeZonaDeAdvertencia con: self modoManual  verificar: [:unAsistente | 
				self assert: unAsistente velocidad equals: 100*kilometer /hour.
				self assertAlertaDeProximidadEnAdvertenciaEn: unAsistente .
				self assertEstaAceleradorandoEn: unAsistente .
				self assertSinVelocidadDeseadaEn: unAsistente .
			
		] 
	! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test08LaAlertaDeProximidadQuedaApagadaCuandoObjetoEstaEnZonaSegura

	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnZonaSegura con: self modoManual  verificar: [:unAsistente |
			self assert: unAsistente velocidad equals: self velocidadDelSensor .
			self assertAlertaDeProximidadApagadaEn: unAsistente .
			self assertEstaAceleradorandoEn: unAsistente .
			self assertSinVelocidadDeseadaEn: unAsistente .
		
		] 
	
		
		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 5:15:02 pm (UTC)'!
test09AlEncenderEnModoAutomaticoElEstadoEsCorrecto

	self assertEstadoInicialCorrectoAlEncenderEn: self modoAutomatico ! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 5:10:54 pm (UTC)'!
test10FrenaCuandoHayUnObjetoEnZonaDePeligroEnModoAutomatico

    self
        cuandoUnObjetoEnFrenteEstaEn: self objetoEnZonaDePeligro
        con: self modoAutomatico
        verificar: [:unAsistente |
		self assert: unAsistente velocidad equals: self velocidadDelSensor.
		self assertVelocidadDeseadaSeRedujoPorZonaDePeligroEn: unAsistente.
		self deny: unAsistente estaConectadoElAcelerador.
		self deny: unAsistente estanLosFrenosLiberados]! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 5:15:16 pm (UTC)'!
test11EnModoAutomaticoReduceLaVelocidadDeseadaSinFrenarEnZonaDeAdvertencia

    self
        cuandoUnObjetoEnFrenteEstaEn: self objetoEnZonaDeAdvertencia 
        con: self modoAutomatico
        verificar: [:unAsistente |
		self assert: unAsistente velocidad equals: self velocidadDelSensor.
		self assertVelocidadDeseadaSeRedujoPorZonaDeAdvertenciaEn: unAsistente .
		self assertNoEstaAcelerandoEn: unAsistente]! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test12EnModoAutomaticoRecuperaElControlCuandoDesapareceElObjeto

	| sensorDeDistancia sensorDeVelocidad asistente sistemaDeManejo sistemaDeSensores |
	sensorDeVelocidad := ReadStream on: {self velocidadDelSensor . self velocidadDelSensor }.
	sensorDeDistancia := ReadStream on: {self objetoEnZonaDePeligro . self sinObjetoDelante }.
	sistemaDeSensores := SistemaDeSensores leyendoVelocidadDe: sensorDeVelocidad distanciaDe: sensorDeDistancia .
	sistemaDeManejo := SistemaDeManejo new.
	asistente := AsistenteDeManejo leyendoSensoresDe: sistemaDeSensores enviandoAccionesA: sistemaDeManejo enModo: self modoAutomatico .
	
	asistente tick.
	asistente tick.
	
	self assert: asistente velocidadDeseada equals: 120*kilometer /hour.
	self assert: asistente velocidad  equals: self velocidadDelSensor .
	self assertEstaAceleradorandoEn: asistente 	! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
test13EnModoAutomaticoRecuperaElControlCuandoElObjetoEntraEnZonaSegura

	| sensorDeDistancia sensorDeVelocidad asistente sistemaDeManejo sistemaDeSensores |
	sensorDeVelocidad := ReadStream on: {self velocidadDelSensor . self velocidadDelSensor }.
	sensorDeDistancia := ReadStream on: {self objetoEnZonaDePeligro . self objetoEnZonaSegura }.
	sistemaDeSensores := SistemaDeSensores leyendoVelocidadDe: sensorDeVelocidad distanciaDe: sensorDeDistancia .
	sistemaDeManejo := SistemaDeManejo new.
	asistente := AsistenteDeManejo leyendoSensoresDe: sistemaDeSensores enviandoAccionesA: sistemaDeManejo enModo: self modoAutomatico .
	
	asistente tick.
	asistente tick.
	
	self assert: asistente velocidadDeseada equals: 120*kilometer /hour.
	self assert: asistente velocidad  equals: self velocidadDelSensor .
	self assertEstaAceleradorandoEn: asistente .	! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 5:14:28 pm (UTC)'!
test14AlEncenderEnModoManualAsistidoElEstadoEsCorrecto

	self assertEstadoInicialCorrectoAlEncenderEn: self modoManualAsistido .
	
		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:33:22 pm (UTC)'!
test15EnModoManualAsistidoMantieneLaVelocidadObjetivoSinObjetoDelante

	self cuandoUnObjetoEnFrenteEstaEn: self sinObjetoDelante 
	con: self modoManualAsistido 
	verificar: [:unAsistente |
			self assertEstaAceleradorandoEn: unAsistente.
			self assertAlertaDeProximidadApagadaEn: unAsistente .
			self assertVelocidadDeseadaIgualALaObjetivoEn: unAsistente .
			self assert: unAsistente velocidad equals: self velocidadDelSensor .
		]  
	
		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:36:03 pm (UTC)'!
test16EnModoManualAsistidoMantieneLaVelocidadObjetivoEnZonaSegura

	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnZonaSegura 
	con: self modoManualAsistido 
	verificar: [:unAsistente |
			self assertEstaAceleradorandoEn: unAsistente.
			self assertAlertaDeProximidadApagadaEn: unAsistente .
			self assertVelocidadDeseadaIgualALaObjetivoEn: unAsistente .
			self assert: unAsistente velocidad equals: self velocidadDelSensor .
		]  
	
		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:39:16 pm (UTC)'!
test17EnModoManualAsistidoFrenaYActivaLaAlertaEnElLimiteDePeligro

	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnLimiteDeZonaDePeligro 
	con: self modoManualAsistido 
	verificar: [:unAsistente |
			self deny: unAsistente estanLosFrenosLiberados .
			self deny: unAsistente estaConectadoElAcelerador .
			self assertAlertaDeProximidadEnPeligroEn: unAsistente .
			self assert: unAsistente velocidad equals: self velocidadDelSensor .
			self assertVelocidadDeseadaSeRedujoPorZonaDePeligroEn: unAsistente .
		]  
	
		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: 'HAW 2/Dec/2026, 8:40:35 pm (UTC)'!
test18EnModoManualAsistidoReduceLaVelocidadDeseadaYActivaLaAlertaSinFrenarEnAdvertencia

	self cuandoUnObjetoEnFrenteEstaEn: self objetoEnZonaDeAdvertencia 
	con: self modoManualAsistido 
	verificar: [:unAsistente |
			self assert: unAsistente estanLosFrenosLiberados .
			self deny: unAsistente estaConectadoElAcelerador .
			self assertAlertaDeProximidadEnAdvertenciaEn: unAsistente .
			self assert: unAsistente velocidad equals: self velocidadDelSensor .
			self assertVelocidadDeseadaSeRedujoPorZonaDeAdvertenciaEn: unAsistente .
		]  
	
		! !

!AsistenteDeManejoTest methodsFor: 'tests' stamp: ''!
test19EnModoManualAsistidoRecuperaLaVelocidadObjetivoYApagaLaAlertaAlEntrarEnZonaSegura

	| sensorDeDistancia sensorDeVelocidad sistemaDeSensores sistemaDeManejo asistente |
	sensorDeVelocidad := ReadStream on: {self velocidadDelSensor. self velocidadDelSensor}.
	sensorDeDistancia := ReadStream on: {self objetoEnZonaDePeligro. self objetoEnZonaSegura}.
	sistemaDeSensores := SistemaDeSensores
		leyendoVelocidadDe: sensorDeVelocidad
		distanciaDe: sensorDeDistancia.
	sistemaDeManejo := SistemaDeManejo new.
	asistente := AsistenteDeManejo
		leyendoSensoresDe: sistemaDeSensores
		enviandoAccionesA: sistemaDeManejo
		enModo: self modoManualAsistido.

	asistente tick.
	asistente tick.

	self assertAlertaDeProximidadApagadaEn: asistente.
	self assertEstaAceleradorandoEn: asistente.
	self assertVelocidadDeseadaIgualALaObjetivoEn: asistente! !


!AsistenteDeManejoTest methodsFor: 'creacion de modos' stamp: 'HAW 2/Dec/2026, 5:04:31 pm (UTC)'!
modoAutomatico
	
	^ ModoAutomatico conObjetivo: self velocidadObjetivo .! !

!AsistenteDeManejoTest methodsFor: 'creacion de modos' stamp: 'HAW 2/Dec/2026, 2:01:03 pm (UTC)'!
modoManual

	^ ModoManual new! !

!AsistenteDeManejoTest methodsFor: 'creacion de modos' stamp: 'HAW 2/Dec/2026, 5:04:31 pm (UTC)'!
modoManualAsistido
	
	^ ModoManualAsistido conObjetivo: self velocidadObjetivo ! !


!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 12:35:53 pm (UTC)'!
assertAlertaDeProximidadApagadaEn: unAsistente

	self assert: unAsistente estaApagadaLaAlertaDeProximidad.
	self deny: unAsistente estaLaAlertaDeProximidadEnPeligro.
	self deny: unAsistente estaLaAlertaDeProximidadEnAdvertencia! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 1:33:40 pm (UTC)'!
assertAlertaDeProximidadEnAdvertenciaEn: unAsistente 

	self assert: unAsistente estaLaAlertaDeProximidadEnAdvertencia.
	self deny: unAsistente estaLaAlertaDeProximidadEnPeligro.
	self deny: unAsistente estaApagadaLaAlertaDeProximidad.! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 1:13:05 pm (UTC)'!
assertAlertaDeProximidadEnPeligroEn: unAsistente 
	
	self assert: unAsistente estaLaAlertaDeProximidadEnPeligro.
	self deny: unAsistente estaLaAlertaDeProximidadEnAdvertencia.
	self deny: unAsistente estaApagadaLaAlertaDeProximidad.! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
assertEstaAceleradorandoEn: unAsistente 
	
	self assert: unAsistente estaConectadoElAcelerador.
	self assert: unAsistente estanLosFrenosLiberados.! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 8:32:36 pm (UTC)'!
assertEstadoInicialCorrectoAlEncenderEn: unModo 
	
	| asistente sensorDeDistancia sensorDeVelocidad sistemaDeManejo sistemaDeSensores |
	sensorDeVelocidad := ReadStream on: {}.
	sensorDeDistancia := ReadStream on: {}.
	sistemaDeSensores := SistemaDeSensores leyendoVelocidadDe: sensorDeVelocidad distanciaDe: sensorDeDistancia .
	sistemaDeManejo := SistemaDeManejo new.
	asistente := AsistenteDeManejo leyendoSensoresDe: sistemaDeSensores enviandoAccionesA: sistemaDeManejo enModo: unModo.
	
	self assert: asistente velocidad equals: 0*kilometer /hour.
	self assertAlertaDeProximidadApagadaEn: asistente.
	self assertEstaAceleradorandoEn: asistente .
	self assertVelocidadDeseadaIgualALaObjetivoEn: asistente .! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 3:04:50 pm (UTC)'!
assertSinVelocidadDeseadaEn: unAsistente 
	
	self assert: (unAsistente velocidadDeseadaSiNoHay: ['No hay velocidad deseada']) equals: 'No hay velocidad deseada' .! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 3:07:46 pm (UTC)'!
assertVelocidadDeseadaIgualALaObjetivoEn: unAsistente 
	
	self assert: unAsistente velocidadDeseada equals: self velocidadObjetivo! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 5:10:04 pm (UTC)'!
assertVelocidadDeseadaSeRedujoPorZonaDeAdvertenciaEn: unAsistente 
	
	self assert: unAsistente velocidadDeseada
                equals: self velocidadDelSensor - (5 * kilometer / hour).! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 5:11:08 pm (UTC)'!
assertVelocidadDeseadaSeRedujoPorZonaDePeligroEn: unAsistente 
	
	self assert: unAsistente velocidadDeseada
                equals: self velocidadDelSensor - (10 * kilometer / hour).
! !

!AsistenteDeManejoTest methodsFor: 'asserting' stamp: 'HAW 2/Dec/2026, 2:12:26 pm (UTC)'!
cuandoUnObjetoEnFrenteEstaEn: unaDistanciaAUnObjeto con: unModoDeManejo verificar: unasVerificaciones

	| sensorDeDistancia sensorDeVelocidad asistente sistemaDeManejo sistemaDeSensores |
	sensorDeVelocidad := ReadStream on: {self velocidadDelSensor }.
	sensorDeDistancia := ReadStream on: {unaDistanciaAUnObjeto }.
	sistemaDeSensores := SistemaDeSensores leyendoVelocidadDe: sensorDeVelocidad distanciaDe: sensorDeDistancia .
	sistemaDeManejo := SistemaDeManejo new.
	asistente := AsistenteDeManejo leyendoSensoresDe: sistemaDeSensores enviandoAccionesA: sistemaDeManejo enModo: unModoDeManejo.
	
	asistente tick.
	
	unasVerificaciones value: asistente .

		! !


!AsistenteDeManejoTest methodsFor: 'creación de velocidades' stamp: 'HAW 2/Dec/2026, 12:55:08 pm (UTC)'!
velocidadDelSensor
	
	^ 100*kilometer / hour! !

!AsistenteDeManejoTest methodsFor: 'creación de velocidades' stamp: 'HAW 2/Dec/2026, 3:52:53 pm (UTC)'!
velocidadObjetivo 

	^ 120*kilometer /hour.! !


!AsistenteDeManejoTest methodsFor: 'creación de objetos' stamp: 'HAW 2/Dec/2026, 4:16:52 pm (UTC)'!
objetoEnLimiteDeZonaDeAdvertencia
	
	^ self objetoEnLimiteDeZonaDePeligro * 2.! !

!AsistenteDeManejoTest methodsFor: 'creación de objetos' stamp: 'HAW 2/Dec/2026, 4:12:03 pm (UTC)'!
objetoEnLimiteDeZonaDePeligro

	| dmf |
	dmf := (self velocidadDelSensor^ 2) /  (180000*kilometer / (hour^2)).
	^ dmf! !

!AsistenteDeManejoTest methodsFor: 'creación de objetos' stamp: 'HAW 2/Dec/2026, 1:56:24 pm (UTC)'!
objetoEnZonaDeAdvertencia
	
	^ self objetoEnZonaDePeligro  + (1*meter) .! !

!AsistenteDeManejoTest methodsFor: 'creación de objetos' stamp: 'HAW 2/Dec/2026, 4:12:17 pm (UTC)'!
objetoEnZonaDePeligro

	^ self objetoEnLimiteDeZonaDePeligro  - (1*millimeter ).! !

!AsistenteDeManejoTest methodsFor: 'creación de objetos' stamp: 'HAW 2/Dec/2026, 1:56:31 pm (UTC)'!
objetoEnZonaSegura
	
	^ self objetoEnZonaDePeligro * 2 + (1 * meter )! !

!AsistenteDeManejoTest methodsFor: 'creación de objetos' stamp: 'HAW 2/Dec/2026, 12:46:52 pm (UTC)'!
sinObjetoDelante
	
	^ nil! !
