!classDefinition: #Jugador category: #'ISW1-2022-2C-2doParcial'!
Object subclass: #Jugador
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2022-2C-2doParcial'!

!Jugador methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 6:02:00 pm (UTC)'!
esDefensor
	
	^ false.! !

!Jugador methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 6:01:45 pm (UTC)'!
esDelantero
	
	^ false.! !

!Jugador methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 6:01:52 pm (UTC)'!
esMedioCampista
	
	^ false.! !


!Jugador methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:29:14 pm (UTC)'!
pelearPorPelotaContra: unJugador en: unJuego

	self subclassResponsibility! !

!Jugador methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:29:14 pm (UTC)'!
pelearPorPelotaContraDefensor: unDefensor en: unJuego

	self subclassResponsibility! !

!Jugador methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:29:14 pm (UTC)'!
pelearPorPelotaContraDelantero: unDelantero en: unJuego

	self subclassResponsibility! !

!Jugador methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:29:14 pm (UTC)'!
pelearPorPelotaContraMedioCampistan: unMedioCampista en: unJuego

	self subclassResponsibility! !


!classDefinition: #Defensor category: #'ISW1-2022-2C-2doParcial'!
Jugador subclass: #Defensor
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2022-2C-2doParcial'!

!Defensor methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 3:50:48 pm (UTC)'!
esDefensor
	
	^ true.! !


!Defensor methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 7:41:45 pm (UTC)'!
pelearPorPelotaContra: unJugador en: unJuego

	unJugador pelearPorPelotaContraDefensor: self en: unJuego .
	! !

!Defensor methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:08:48 pm (UTC)'!
pelearPorPelotaContraDefensor: unDefensor en: unJuego 

	unJuego pelearPorPelotaContraDefensor: unDefensor  yDefensor: self.
	
	! !

!Defensor methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 6:23:42 pm (UTC)'!
pelearPorPelotaContraDelantero: unDelantero en: unJuego 
	
	unJuego pelearPorPelotaContraDelantero: unDelantero yDefensor: self.! !

!Defensor methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 7:51:36 pm (UTC)'!
pelearPorPelotaContraMedioCampistan: unMedioCampista en: unJuego 

	unJuego pelearPorPelotaContraMedioCampista: unMedioCampista  yDefensor: self.
	! !


!classDefinition: #Delantero category: #'ISW1-2022-2C-2doParcial'!
Jugador subclass: #Delantero
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2022-2C-2doParcial'!

!Delantero methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 3:28:32 pm (UTC)'!
esDelantero
	
	^ true.! !


!Delantero methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 6:22:29 pm (UTC)'!
pelearPorPelotaContra: unJugador en: unJuego 

	unJugador pelearPorPelotaContraDelantero: self en: unJuego ! !

!Delantero methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 7:42:48 pm (UTC)'!
pelearPorPelotaContraDefensor: unDefensor en: unJuego 

	unJuego pelearPorPelotaContraDelantero: self yDefensor: unDefensor .
	
	! !

!Delantero methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 6:26:34 pm (UTC)'!
pelearPorPelotaContraDelantero: unDelantero en: unJuego 

	unJuego pelearPorPelotaContraDelantero: unDelantero yDelantero: self. 
	! !

!Delantero methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:16:17 pm (UTC)'!
pelearPorPelotaContraMedioCampistan: unMedioCampista en: unJuego 
	
	unJuego pelearPorPelotaContraMedioCampista: unMedioCampista yDelantero: self .! !


!classDefinition: #MedioCampista category: #'ISW1-2022-2C-2doParcial'!
Jugador subclass: #MedioCampista
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2022-2C-2doParcial'!

!MedioCampista methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 4:02:49 pm (UTC)'!
esMedioCampista
	
	^ true.! !


!MedioCampista methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 7:51:04 pm (UTC)'!
pelearPorPelotaContra: unJugador en: unJuego

	unJugador pelearPorPelotaContraMedioCampistan: self en: unJuego .
	! !

!MedioCampista methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:27:10 pm (UTC)'!
pelearPorPelotaContraDefensor: unDefensor en: unJuego 

	unJuego pelearPorPelotaContraDefensor: unDefensor  yMedioCampista:  self
	
	! !

!MedioCampista methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 7:34:26 pm (UTC)'!
pelearPorPelotaContraDelantero: unDelantero en: unJuego 
	
	unJuego pelearPorPelotaContraDelantero:  unDelantero yMedioCampista: self! !

!MedioCampista methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:20:05 pm (UTC)'!
pelearPorPelotaContraMedioCampistan: unMedioCampista en: unJuego 

	unJuego pelearPorPelotaContraMedioCampista: unMedioCampista yMedioCampista: self 
	
	! !


!classDefinition: #QatarOnline category: #'ISW1-2022-2C-2doParcial'!
Object subclass: #QatarOnline
	instanceVariableNames: 'dado equipo1 equipo2 equipos posicionPelota poseedorDePelota'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2022-2C-2doParcial'!

!QatarOnline methodsFor: 'initialization' stamp: 'HAW 3/Dec/2026, 3:27:29 pm (UTC)'!
crearEquipo1
	
	^ Dictionary new
	at: Defensor new put: 2@10;
	at: MedioCampista new put: 5@10;
	at:  Delantero new put: 10@10; yourself .! !

!QatarOnline methodsFor: 'initialization' stamp: 'HAW 3/Dec/2026, 3:27:35 pm (UTC)'!
crearEquipo2
	
	^ Dictionary new
	at: Defensor new put: 19@10;
	at: MedioCampista new put: 15@10;
	at: Delantero new put: 11@10; yourself .
	! !

!QatarOnline methodsFor: 'initialization' stamp: 'HAW 3/Dec/2026, 3:35:14 pm (UTC)'!
initializeEquipos

	equipo1 := self crearEquipo1.
	equipo2 := self crearEquipo2.
	equipos := CircularReadStream on: {equipo1 . equipo2 } moving: NullUnit new! !

!QatarOnline methodsFor: 'initialization' stamp: 'HAW 3/Dec/2026, 5:54:34 pm (UTC)'!
initializeTirandoCon: unDado 
	
	dado := unDado.
	self initializeEquipos.
	
	posicionPelota := self posicionInicialDePelota.
	poseedorDePelota := self delanteroDe: equipo1 ! !

!QatarOnline methodsFor: 'initialization' stamp: 'HAW 3/Dec/2026, 5:50:42 pm (UTC)'!
posicionInicialDePelota
	
	^ 10@10! !


!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 3:50:27 pm (UTC)'!
defensorDe: unEquipo

	^ unEquipo keys detect: [:unJugador | unJugador esDefensor.]
	! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 3:49:51 pm (UTC)'!
defensorEquipo1
	
	^ self defensorDe: equipo1 .! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 6:13:48 pm (UTC)'!
defensorEquipo2
	
	^ self defensorDe: equipo2 .! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 3:37:37 pm (UTC)'!
delanteroDe: unEquipo 
	
	^ unEquipo keys detect: [:unJugador | unJugador esDelantero]! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 3:26:45 pm (UTC)'!
delanteroEquipo1
	
	^ self delanteroDe: equipo1 ! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 3:33:15 pm (UTC)'!
delanteroEquipo2
	
	^ self delanteroDe: equipo2 ! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 4:02:40 pm (UTC)'!
medioCampistaDe: unEquipo

	^ unEquipo keys detect: [:unJugador | unJugador esMedioCampista]
	! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 7:50:28 pm (UTC)'!
medioCampistaEquipo1
	
	^ self medioCampistaDe: equipo1 .! !

!QatarOnline methodsFor: 'accesing' stamp: 'HAW 3/Dec/2026, 4:05:50 pm (UTC)'!
medioCampistaEquipo2
	
	^ self medioCampistaDe: equipo2 .! !


!QatarOnline methodsFor: 'assertion' stamp: 'HAW 3/Dec/2026, 9:18:35 pm (UTC)'!
assertEsTurnoDelEquipo: unJugador

	(self equipoActual includesKey: unJugador ) ifFalse: [self error: self class turnoInvalidoErrorDescription ]! !

!QatarOnline methodsFor: 'assertion' stamp: 'HAW 3/Dec/2026, 9:00:07 pm (UTC)'!
assertPosicionDentroDelCampo: unaPosicion

	^ (unaPosicion between: 1@1 and: 20@20 ) ifFalse: [self error: self class posicionInvalidaErrorDescription ]! !

!QatarOnline methodsFor: 'assertion' stamp: 'HAW 3/Dec/2026, 9:00:07 pm (UTC)'!
assertPosicionEsEntera: unaPosicion

	^ unaPosicion isIntegerPoint ifFalse: [self error: self class posicionInvalidaErrorDescription ]! !


!QatarOnline methodsFor: 'juego' stamp: 'HAW 3/Dec/2026, 8:49:34 pm (UTC)'!
mover: unJugador a: unaPosicion 

	| posicionRealDelJugador |
	self assertPosicionDentroDelCampo: unaPosicion.
	self assertPosicionEsEntera: unaPosicion.
	self assertEsTurnoDelEquipo: unJugador.
	
	posicionRealDelJugador := self afectarPosicion: (self equipoActual at: unJugador) llendoA: unaPosicion .
	
	self equipoActual at: unJugador put: posicionRealDelJugador .
	(self poseeLaPelota: unJugador ) ifTrue: [posicionPelota := posicionRealDelJugador ].
	(self estaEnPosicionDeLaPelota: posicionRealDelJugador ) ifTrue: [ self resolverEnfrentamientoPorLaPelota].
	self proximoEquipoEnJugar.
	! !

!QatarOnline methodsFor: 'juego' stamp: 'HAW 3/Dec/2026, 9:38:17 pm (UTC)'!
pateandoCon: unJugador a: unaPosicionDePelota

	| posicionRealDeLaPleota |
	(self poseeLaPelota: unJugador ) ifFalse: [self error: self class pateoInvalidoErrorDescription].
	self assertPosicionEsEntera: unaPosicionDePelota .
	self assertPosicionDentroDelCampo: unaPosicionDePelota .
	self assertEsTurnoDelEquipo: unJugador .
	
	posicionRealDeLaPleota :=  self afectarPosicion: posicionPelota llendoA: unaPosicionDePelota .
	
	posicionPelota := posicionRealDeLaPleota .
	poseedorDePelota := self jugadorEn: posicionRealDeLaPleota .
	
	self proximoEquipoEnJugar 
! !

!QatarOnline methodsFor: 'juego' stamp: 'HAW 3/Dec/2026, 8:49:09 pm (UTC)'!
resolverEnfrentamientoPorLaPelota

	| jugadoresConPelota |
			jugadoresConPelota := self jugadoresConPelota.
			jugadoresConPelota size = 2 ifTrue: [jugadoresConPelota first pelearPorPelotaContra: jugadoresConPelota second en: self]! !


!QatarOnline methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 6:12:33 pm (UTC)'!
estaEnPosicionDeLaPelota: unaPosicionDeJugador 

	^ unaPosicionDeJugador = posicionPelota .
	! !

!QatarOnline methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 5:57:35 pm (UTC)'!
poseeLaPelota: unJugador 
	
	^ unJugador == poseedorDePelota ! !

!QatarOnline methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 5:54:04 pm (UTC)'!
poseedorDeLaPelotaEs: unJugador

	^ poseedorDePelota = unJugador .
	
	! !

!QatarOnline methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 3:45:20 pm (UTC)'!
posicionDeJugador: unJugador

	^ equipo1 at: unJugador ifAbsent: [equipo2 at: unJugador ifAbsent: [self error: self class jugadorInvalidoErrorDescription ] ] 	! !

!QatarOnline methodsFor: 'testing' stamp: 'HAW 3/Dec/2026, 5:50:08 pm (UTC)'!
posicionDePelota

	^ posicionPelota 
	! !


!QatarOnline methodsFor: 'turnos' stamp: 'HAW 3/Dec/2026, 3:36:56 pm (UTC)'!
equipoActual
	
	^ equipos current .! !

!QatarOnline methodsFor: 'turnos' stamp: 'HAW 3/Dec/2026, 8:43:16 pm (UTC)'!
proximoEquipoEnJugar
	
	equipos next.! !


!QatarOnline methodsFor: 'posicion' stamp: 'HAW 3/Dec/2026, 6:00:27 pm (UTC)'!
afectar: unEjeDeOrigen llendoA: unEjeDeDestino

	^ unEjeDeOrigen  + ((unEjeDeDestino  - unEjeDeOrigen ) * (dado tirar / 10)) asInteger ! !

!QatarOnline methodsFor: 'posicion' stamp: 'HAW 3/Dec/2026, 6:00:27 pm (UTC)'!
afectarPosicion: unaPosicionDeOrigen llendoA: unaPosicionDeDestino 

	| nuevoX nuevoY |
	nuevoX := self afectar: unaPosicionDeOrigen x llendoA: unaPosicionDeDestino x. 
	nuevoY := self afectar: unaPosicionDeOrigen y llendoA: unaPosicionDeDestino y.
	^ nuevoX @ nuevoY 
	! !

!QatarOnline methodsFor: 'posicion' stamp: 'HAW 3/Dec/2026, 9:15:45 pm (UTC)'!
jugadorEn: unaPosicion

	equipo1 keysAndValuesDo: [:unJugador :suPosicion |
		suPosicion = unaPosicion ifTrue: [^ unJugador]].
	equipo2 keysAndValuesDo: [:unJugador :suPosicion |
		suPosicion = unaPosicion ifTrue: [^ unJugador]].
	^ nil! !

!QatarOnline methodsFor: 'posicion' stamp: 'HAW 3/Dec/2026, 6:19:04 pm (UTC)'!
jugadoresConPelota
	
	|jugadoresConPelota|
	jugadoresConPelota := OrderedCollection withAll: (self jugadoresConPelotaDe: equipo1 ).
	jugadoresConPelota addAll: (self jugadoresConPelotaDe: equipo2 ).
	
	^ jugadoresConPelota .! !

!QatarOnline methodsFor: 'posicion' stamp: 'HAW 3/Dec/2026, 6:20:55 pm (UTC)'!
jugadoresConPelotaDe: unEquipo 

	^ (unEquipo select: [:unaPosicion | unaPosicion = posicionPelota ]) keys
	! !


!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:09:08 pm (UTC)'!
pelearPorPelotaContraDefensor: unDefensor yDefensor: otroDefensor 
	
	^ self! !

!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:28:23 pm (UTC)'!
pelearPorPelotaContraDefensor: unDefensor yMedioCampista: unMedioCampista 
	
	dado tirar <= 7 ifTrue: [^poseedorDePelota := unDefensor].
	poseedorDePelota := unMedioCampista .! !

!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 6:24:18 pm (UTC)'!
pelearPorPelotaContraDelantero: unDelantero yDefensor: unDefensor 
	
	poseedorDePelota := unDefensor ! !

!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 6:29:12 pm (UTC)'!
pelearPorPelotaContraDelantero: unDelantero yDelantero: otroDelantero 

	^ self
	! !

!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 7:39:24 pm (UTC)'!
pelearPorPelotaContraDelantero: unDelantero yMedioCampista: unMedioCampista 
	
	dado tirar <= 5 ifTrue: [^poseedorDePelota := unDelantero ].
	poseedorDePelota := unMedioCampista 	! !

!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 7:54:04 pm (UTC)'!
pelearPorPelotaContraMedioCampista: unMedioCampista yDefensor: unDefensor

	dado tirar <= 7 ifTrue: [^ poseedorDePelota := unDefensor ].
	poseedorDePelota := unMedioCampista .
	! !

!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:18:07 pm (UTC)'!
pelearPorPelotaContraMedioCampista: unMedioCampista yDelantero: unDelantero 

	dado tirar <= 5 ifTrue: [^ poseedorDePelota := unDelantero ].
	poseedorDePelota := unMedioCampista .

	! !

!QatarOnline methodsFor: 'enfrentamiento' stamp: 'HAW 3/Dec/2026, 8:20:05 pm (UTC)'!
pelearPorPelotaContraMedioCampista: unMedioCampista yMedioCampista: otroMedioCampista

	dado tirar <= 6 ifTrue: [^ self].
	poseedorDePelota := (self poseeLaPelota: unMedioCampista)
		ifTrue: [otroMedioCampista]
		ifFalse: [unMedioCampista]! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'QatarOnline class' category: #'ISW1-2022-2C-2doParcial'!
QatarOnline class
	instanceVariableNames: ''!

!QatarOnline class methodsFor: 'instance creation' stamp: 'HAW 3/Dec/2026, 3:17:47 pm (UTC)'!
tirandoCon: unDado 

	^self new initializeTirandoCon: unDado ! !


!QatarOnline class methodsFor: 'error description' stamp: 'HAW 3/Dec/2026, 3:44:52 pm (UTC)'!
jugadorInvalidoErrorDescription
	
	^ 'Jugador invalido'! !

!QatarOnline class methodsFor: 'error description' stamp: 'HAW 3/Dec/2026, 8:57:26 pm (UTC)'!
pateoInvalidoErrorDescription
	
	^ 'El pateo de la pelota es invalido'! !

!QatarOnline class methodsFor: 'error description' stamp: 'HAW 3/Dec/2026, 9:00:07 pm (UTC)'!
posicionInvalidaErrorDescription
	
	^ 'El movimiento que intenta realizar es invalido'! !

!QatarOnline class methodsFor: 'error description' stamp: 'HAW 3/Dec/2026, 4:11:28 pm (UTC)'!
turnoInvalidoErrorDescription
	
	^ 'No es turno del equipo'! !


!classDefinition: #QatarOnlineTest category: #'ISW1-2022-2C-2doParcial'!
TestCase subclass: #QatarOnlineTest
	instanceVariableNames: 'tiros'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2022-2C-2doParcial'!

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 3:31:29 pm (UTC)'!
test01JugadorDelEquipo1PuedeMoverseEnElCampo

	| juego |
	juego := self crearJuegoCon: #(10 10).
	
	juego mover: juego delanteroEquipo1 a: 12@12.
	
	
	self assert: (juego posicionDeJugador: juego delanteroEquipo1) equals: 12@12.! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 4:14:03 pm (UTC)'!
test02JugadorDelEquipo2PuedeMoverseEnElCampo

	| juego |
	juego := self crearJuegoCon: #(10 10 10 10).
	
	juego mover: juego delanteroEquipo1 a: 12@12.
	juego mover: juego delanteroEquipo2 a: 1@1.
	
	self assert: (juego posicionDeJugador: juego delanteroEquipo1) equals: 12@12.
	self assert: (juego posicionDeJugador: juego delanteroEquipo2) equals: 1@1.! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 3:45:44 pm (UTC)'!
test03NoSePuedeConsultarPorPosicionDeAlgoQueNoEsJugador

	| juego |
	juego := self crearJuegoCon: #(10 10).
	
	juego mover: juego delanteroEquipo1 a: 12@12.
	
	self should: [juego posicionDeJugador: 'x' ]  
	raise:  Error - MessageNotUnderstood 
	withMessageText: QatarOnline jugadorInvalidoErrorDescription.! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 3:55:38 pm (UTC)'!
test04JugadoresNoPuedenMoverseFueraDelTablero

	| juego |
	juego := self crearJuegoCon: #().
	
	self assertMueveA: 0@1 invalidaEn: juego.
	self assertMueveA: 1@0 invalidaEn: juego.
	self assertMueveA: 21@1 invalidaEn: juego .
	self assertMueveA: 1@21 invalidaEn: juego .
! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 3:59:30 pm (UTC)'!
test05LaPosicionDeMovimientoDebeSerEntera

	| juego |
	juego := self crearJuegoCon: #().
	
	self assertMueveA: 2@1.5 invalidaEn: juego.
	self assertMueveA: 1.5@2 invalidaEn: juego.
	! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 4:12:20 pm (UTC)'!
test06EmpiezaJugandoEquipo1

	| juego |
	juego := self crearJuegoCon: #().
	
	self should: [juego mover: juego medioCampistaEquipo2 a: 11@2 ]  
	raise: Error - MessageNotUnderstood 
	withExceptionDo: [:anError |
			self assert: anError messageText equals: QatarOnline turnoInvalidoErrorDescription.
			self assert: (juego posicionDeJugador: juego medioCampistaEquipo2) equals: 15@10.
		]
		! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 5:40:35 pm (UTC)'!
test07MovimientoEnElEjeXSeVeAfectadoPorElDado

	| juego |
	juego := self crearJuegoCon: #(5 10).
	
	juego mover: juego delanteroEquipo1 a: 20@20.
	
	self assert: (juego posicionDeJugador: juego delanteroEquipo1) equals: 15@20
	
	
		! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 5:44:04 pm (UTC)'!
test08MovimientoEnElEjeYSeVeAfectadoPorElDado

	| juego |
	juego := self crearJuegoCon: #(10 5).
	
	juego mover: juego delanteroEquipo1 a: 20@20.
	
	self assert: (juego posicionDeJugador: juego delanteroEquipo1) equals: 20@15
	
	
		! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 5:49:07 pm (UTC)'!
test09LaPosicionDeDestinoDebeSerEntera

	| juego |
	juego := self crearJuegoCon: #(1 1).
	
	juego mover: juego delanteroEquipo1 a: 15@15.
	
	self assert: (juego posicionDeJugador: juego delanteroEquipo1) equals: 10@10
	
	
		! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 6:38:11 pm (UTC)'!
test10LaPelotaSiempreComienzaEn10_10YPoseidaPorDelanteroEquipo1

	| juego |
	juego := self crearJuegoCon: #().

	
	self assert: juego posicionDePelota equals: 10@10.
	self deny: juego posicionDePelota = (0@0).
	
	self assert: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1 ).
	self deny: (juego poseedorDeLaPelotaEs: juego delanteroEquipo2 ).
		! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 5:57:48 pm (UTC)'!
test11LaPelotaSeMueveConElJugadorQueLaPosee

	| juego |
	juego := self crearJuegoCon: #(10 10).
	
	juego mover: juego delanteroEquipo1 a: 2@2.
	
	
	self assert: juego posicionDePelota equals: 2@2.
	self deny: juego posicionDePelota = juego posicionInicialDePelota.
	
	self assert: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1 ).
	self deny: (juego poseedorDeLaPelotaEs: juego delanteroEquipo2 ).
		! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 6:45:18 pm (UTC)'!
test12DelanteroContraDelanteroConservaElPoseedor

	| juego |
	juego := self crearJuegoCon: #(10 10).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego delanteroEquipo2).

	self assert: juego posicionDePelota equals: 11@10.
	self assert: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 6:44:46 pm (UTC)'!
test13DelanteroContraDefensorGanaElDefensor

	| juego |
	juego := self crearJuegoCon: #(10 10).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego defensorEquipo2).

	self assert: juego posicionDePelota equals: 19@10.
	self assert: (juego poseedorDeLaPelotaEs: juego defensorEquipo2).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 7:57:16 pm (UTC)'!
test14DelanteroContraMediocampistaConCincoGanaElDelantero

	| juego |
	juego := self crearJuegoCon: #(10 10 5).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego medioCampistaEquipo2).

	self assert: juego posicionDePelota equals: 15@10.
	self assert: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 7:57:23 pm (UTC)'!
test15DelanteroContraMediocampistaConSeisGanaElMediocampista

	| juego |
	juego := self crearJuegoCon: #(10 10 6).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego medioCampistaEquipo2).

	self assert: juego posicionDePelota equals: 15@10.
	self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo2).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:09:17 pm (UTC)'!
test16DefensorContraDefensorConservaElPoseedor

	| juego |
	juego := self crearJuegoCon: #(10 10 10 10).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego defensorEquipo2).
	juego mover: juego defensorEquipo2 a: (juego posicionDeJugador: juego defensorEquipo1).

	self assert: juego posicionDePelota equals: 2@10.
	self assert: (juego poseedorDeLaPelotaEs: juego defensorEquipo2).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 7:52:57 pm (UTC)'!
test17DefensorContraMediocampistaConSieteGanaElDefensor

	| juego |
	juego := self crearJuegoCon: #(10 10 10 10 7).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego defensorEquipo2).
	juego mover: juego defensorEquipo2 a: (juego posicionDeJugador: juego medioCampistaEquipo1).

	self assert: juego posicionDePelota equals: 5@10.
	self assert: (juego poseedorDeLaPelotaEs: juego defensorEquipo2).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 7:54:37 pm (UTC)'!
test18DefensorContraMediocampistaConOchoGanaElMediocampista

	| juego |
	juego := self crearJuegoCon: #(10 10 10 10 8).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego defensorEquipo2).
	juego mover: juego defensorEquipo2 a: (juego posicionDeJugador: juego medioCampistaEquipo1).

	self assert: juego posicionDePelota equals: 5@10.
	self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo1).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:02:55 pm (UTC)'!
test19MediocampistaContraMediocampistaConSeisConservaElPoseedor

	| juego |
	juego := self crearJuegoCon: #(10 10 7 10 10 6).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego medioCampistaEquipo2).
	juego mover: juego medioCampistaEquipo2 a: (juego posicionDeJugador: juego medioCampistaEquipo1).

	self assert: juego posicionDePelota equals: 5@10.
	self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo2).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:03:27 pm (UTC)'!
test20MediocampistaContraMediocampistaConSieteCambiaElPoseedor

	| juego |
	juego := self crearJuegoCon: #(10 10 7 10 10 7).

	juego mover: juego delanteroEquipo1 a: (juego posicionDeJugador: juego medioCampistaEquipo2).
	juego mover: juego medioCampistaEquipo2 a: (juego posicionDeJugador: juego medioCampistaEquipo1).

	self assert: juego posicionDePelota equals: 5@10.
	self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo1).! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:14:51 pm (UTC)'!
test21MediocampistaContraDelanteroConCincoGanaElDelantero

	| juego |
	juego := self crearJuegoCon: #(10 10 6 10 10 7 10 10 5).

	juego mover: juego delanteroEquipo1
		a: (juego posicionDeJugador: juego medioCampistaEquipo2).
	juego mover: juego medioCampistaEquipo2
		a: (juego posicionDeJugador: juego medioCampistaEquipo1).
	juego mover: juego medioCampistaEquipo1
		a: (juego posicionDeJugador: juego delanteroEquipo2).

	self assert: juego posicionDePelota equals: 11@10.
	self assert: (juego poseedorDeLaPelotaEs: juego delanteroEquipo2)! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:17:30 pm (UTC)'!
test22MediocampistaContraDelanteroConMasDeCincoGanaElMedioCampista

	| juego |
	juego := self crearJuegoCon: #(10 10 6 10 10 7 10 10 6).

	juego mover: juego delanteroEquipo1
		a: (juego posicionDeJugador: juego medioCampistaEquipo2).
	juego mover: juego medioCampistaEquipo2
		a: (juego posicionDeJugador: juego medioCampistaEquipo1).
	juego mover: juego medioCampistaEquipo1
		a: (juego posicionDeJugador: juego delanteroEquipo2).

	self assert: juego posicionDePelota equals: 11@10.
	self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo1 )! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:30:03 pm (UTC)'!
test23DefensorDelEquipo1ContraMediocampistaDelEquipo2ConSieteGanaElDefensor

	| juego |
	juego := self crearJuegoCon: #(10 10 10 10 10 10 7).

	juego mover: juego delanteroEquipo1
		a: (juego posicionDeJugador: juego defensorEquipo1 ).
	juego mover: juego medioCampistaEquipo2 
		a: 1@1.
	juego mover: juego defensorEquipo1 
		a: (juego posicionDeJugador: juego medioCampistaEquipo2 ).

	self assert: juego posicionDePelota equals: 1@1.
	self assert: (juego poseedorDeLaPelotaEs: juego defensorEquipo1 ).
	self deny: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo2 )! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:30:10 pm (UTC)'!
test24DefensorDelEquipo1ContraMediocampistaDelEquipo2ConOchoGanaElMediocampista

	| juego |
	juego := self crearJuegoCon: #(10 10 10 10 10 10 8).

	juego mover: juego delanteroEquipo1
		a: (juego posicionDeJugador: juego defensorEquipo1 ).
	juego mover: juego medioCampistaEquipo2 
		a: 1@1.
	juego mover: juego defensorEquipo1 
		a: (juego posicionDeJugador: juego medioCampistaEquipo2 ).

	self assert: juego posicionDePelota equals: 1@1.
	self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo2 ).
	self deny: (juego poseedorDeLaPelotaEs: juego defensorEquipo1 )! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 8:57:41 pm (UTC)'!
test25NoPuedePatearUnJugadorQueNoPoseeLaPelota

	| juego |
	juego := self crearJuegoCon: #().
	
	self should: [juego pateandoCon: juego delanteroEquipo2 a: 1@1 ]  
	raise: Error - MessageNotUnderstood 
	withExceptionDo: [:anError |
			self assert: anError messageText equals: QatarOnline pateoInvalidoErrorDescription.
			self assert: juego posicionDePelota equals: 10@10.
		]! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:06:50 pm (UTC)'!
test26JugadorQuePoseePelotaPuedePatearYPierdePosesion

	| juego |
	juego := self crearJuegoCon: #(10 10).
	juego pateandoCon: juego delanteroEquipo1  a: 1@1.
	
	self assert: juego posicionDePelota equals: 1@1.
	self deny: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1 )! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:16:17 pm (UTC)'!
test27CuandoJugadorPateaAOtroEsteTomaPosesionDeLaPelota

	| juego |
	juego := self crearJuegoCon: #(10 10).
	juego pateandoCon: juego delanteroEquipo1  a: (juego posicionDeJugador: juego medioCampistaEquipo1) .
	
	self assert: juego posicionDePelota equals: (juego posicionDeJugador: juego medioCampistaEquipo1 ).
	self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo1).
	self deny: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1 )! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:19:54 pm (UTC)'!
test28EquipoNoPuedePatearCuandoNoEsSuTurno

	| juego |
	juego := self crearJuegoCon: #(10 10).
	juego pateandoCon: juego delanteroEquipo1  a: (juego posicionDeJugador: juego medioCampistaEquipo1) .
	
	self should: [juego pateandoCon: juego medioCampistaEquipo1 a: 1@1 ]  
	raise: Error - MessageNotUnderstood  
	withExceptionDo: [:anError |
			self assert: anError messageText equals: QatarOnline turnoInvalidoErrorDescription .
			self assert: juego posicionDePelota equals: (juego posicionDeJugador: juego medioCampistaEquipo1 ).
			self assert: (juego poseedorDeLaPelotaEs: juego medioCampistaEquipo1).
			self deny: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1 )			
		].
	
! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:33:29 pm (UTC)'!
test29DadoAfectaEjeXDeLaPosicionDeLaPelota

	| juego |
	juego := self crearJuegoCon: #(5 10).
	
	juego pateandoCon: juego delanteroEquipo1  a: 20@20 .
	
	self assert: juego posicionDePelota equals: 15@20.

! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:33:51 pm (UTC)'!
test30DadoAfectaEjeYDeLaPosicionDeLaPelota

	| juego |
	juego := self crearJuegoCon: #(10 5).
	
	juego pateandoCon: juego delanteroEquipo1  a: 20@20 .
	
	self assert: juego posicionDePelota equals: 20@15.

! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:35:22 pm (UTC)'!
test31LaPosicionDeCaidaSiempreEsEntera

	| juego |
	juego := self crearJuegoCon: #(10 3).
	
	juego pateandoCon: juego delanteroEquipo1  a: 20@20 .
	
	self assert: juego posicionDePelota equals: 20@13.

! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:40:39 pm (UTC)'!
test32LaPosicionDeDestinoDeLaPelotaDebeSerEntera

	| juego |
	juego := self crearJuegoCon: #(10 3).
	
	self assertPateaA: 1@1.2 invalidaEn: juego.
! !

!QatarOnlineTest methodsFor: 'tests' stamp: 'HAW 3/Dec/2026, 9:47:20 pm (UTC)'!
test33NoSePuedePatearFueraDelCampo

	| juego |
	juego := self crearJuegoCon: #(10 3).
	
	self assertPateaA: 0@1 invalidaEn: juego.
	self assertPateaA: 1@0 invalidaEn: juego.
	self assertPateaA: 1@21 invalidaEn: juego.
	self assertPateaA: 21@1 invalidaEn: juego. 

! !


!QatarOnlineTest methodsFor: 'creacion - juego' stamp: 'HAW 3/Dec/2026, 3:17:30 pm (UTC)'!
crearJuegoCon: unosTirosDeDados

	tiros := ReadStream on: unosTirosDeDados .

	 ^ QatarOnline tirandoCon: self.
	! !


!QatarOnlineTest methodsFor: 'assertion' stamp: 'HAW 3/Dec/2026, 9:00:07 pm (UTC)'!
assertMueveA: unaPosicion invalidaEn: juego 

	self should:  [juego mover: juego defensorEquipo1 a: unaPosicion ]
	raise:  Error - MessageNotUnderstood 
	withExceptionDo: [:anError |
			self assert: anError messageText equals: QatarOnline posicionInvalidaErrorDescription.
			self assert: (juego posicionDeJugador: juego defensorEquipo1) equals: 2@10.
		]
	! !

!QatarOnlineTest methodsFor: 'assertion' stamp: 'HAW 3/Dec/2026, 9:42:04 pm (UTC)'!
assertPateaA: unaPosicion invalidaEn: juego 

	self should:  [juego pateandoCon:  juego delanteroEquipo1 a: unaPosicion ]
	raise:  Error - MessageNotUnderstood 
	withExceptionDo: [:anError |
			self assert: anError messageText equals: QatarOnline posicionInvalidaErrorDescription .
			self assert: juego posicionDePelota equals: 10@10.
			self assert: (juego poseedorDeLaPelotaEs: juego delanteroEquipo1 ).
		].
	! !


!QatarOnlineTest methodsFor: 'dado' stamp: 'HAW 3/Dec/2026, 5:37:38 pm (UTC)'!
tirar
	
	^ tiros next! !
