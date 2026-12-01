!classDefinition: #Armadura category: #'ISW1-2023-2C-2doParcial'!
Object subclass: #Armadura
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!


!classDefinition: #ArmaduraConsumible category: #'ISW1-2023-2C-2doParcial'!
Armadura subclass: #ArmaduraConsumible
	instanceVariableNames: 'usosRestantes'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!ArmaduraConsumible methodsFor: 'efectos' stamp: ''!
consumirUsoEn: unCampoDeMinas

	usosRestantes := usosRestantes - 1.
	usosRestantes = 0 ifTrue: [
		unCampoDeMinas equiparCon: SinArmadura new]! !

!ArmaduraConsumible methodsFor: 'efectos' stamp: ''!
protegerDeMinaDeBajaPotenciaEn: unCampoDeMinas

	self consumirUsoEn: unCampoDeMinas! !


!classDefinition: #ArmaduraLiviana category: #'ISW1-2023-2C-2doParcial'!
ArmaduraConsumible subclass: #ArmaduraLiviana
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!ArmaduraLiviana methodsFor: 'initialization' stamp: ''!
initialize

	super initialize.
	usosRestantes := 1! !


!ArmaduraLiviana methodsFor: 'efectos' stamp: ''!
protegerDeAltaPotenciaEn: unCampoDeMinas

	| desplazamiento |
	self consumirUsoEn: unCampoDeMinas.
	desplazamiento := unCampoDeMinas desplazamientoAleatorio.
	unCampoDeMinas hacerVolarAJugadorCon:
		((desplazamiento x // 2) @ (desplazamiento y // 2))! !


!classDefinition: #ArmaduraPesada category: #'ISW1-2023-2C-2doParcial'!
ArmaduraConsumible subclass: #ArmaduraPesada
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!ArmaduraPesada methodsFor: 'efectos' stamp: 'HAW 1/Dec/2026, 12:29:49 am (UTC)'!
protegerDeAltaPotenciaEn: unCampoDeMinas 

	2 timesRepeat: [self consumirUsoEn: unCampoDeMinas ].
	! !


!ArmaduraPesada methodsFor: 'initialization' stamp: ''!
initialize

	super initialize.
	usosRestantes := 2! !


!classDefinition: #SinArmadura category: #'ISW1-2023-2C-2doParcial'!
Armadura subclass: #SinArmadura
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!SinArmadura methodsFor: 'efectos' stamp: 'HAW 1/Dec/2026, 12:06:15 am (UTC)'!
protegerDeAltaPotenciaEn: unCampoDeMinas 

	| desplazamiento |
	desplazamiento := unCampoDeMinas desplazamientoAleatorio .

	unCampoDeMinas descontarVidas: 2.
	unCampoDeMinas hacerVolarAJugadorCon: desplazamiento ! !

!SinArmadura methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 11:52:12 pm (UTC)'!
protegerDeMinaDeBajaPotenciaEn: unCampoDeMinas 

	unCampoDeMinas descontarVidas: 1! !


!classDefinition: #MineField category: #'ISW1-2023-2C-2doParcial'!
Object subclass: #MineField
	instanceVariableNames: 'extension posicionJugador vidas elementos random armadura'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!MineField methodsFor: 'initialization' stamp: 'HAW 30/Nov/2026, 10:55:23 pm (UTC)'!
initializeConExtension: unaExtension empezandoEn: unaPosicionDeIncio vidas: unaCantidadVidas elementos: unosElementos randomizandoCon: unRandom     
	
	extension := unaExtension.
	posicionJugador := unaPosicionDeIncio.
	vidas := unaCantidadVidas.
	elementos := unosElementos asOrderedCollection.
	random := unRandom .
	armadura := SinArmadura new.! !


!MineField methodsFor: 'movimiento' stamp: 'HAW 1/Dec/2026, 12:02:31 am (UTC)'!
hacerVolarAJugadorCon: unDesplazamiento 

	| posicionDeAterrizaje |
	posicionDeAterrizaje := posicionJugador + unDesplazamiento.
	(self estaDentroDelCampo: posicionDeAterrizaje) ifFalse: [^self].
	self moverJugadorA: posicionDeAterrizaje! !

!MineField methodsFor: 'movimiento' stamp: 'HAW 30/Nov/2026, 11:44:55 pm (UTC)'!
intentarMoverJugadorHacia: unaDireccion

	| nuevaPosicion |
	
	(self jugadorPerdio or: [self jugadorGano ]) ifTrue: [self error: self class partidaFinalizadaErrorDescription].
	
	nuevaPosicion := posicionJugador + unaDireccion. 
	(self estaDentroDelCampo: nuevaPosicion )ifFalse: [^self].
	
	self moverJugadorA: nuevaPosicion.! !

!MineField methodsFor: 'movimiento' stamp: 'HAW 30/Nov/2026, 5:49:35 pm (UTC)'!
jugadorMoverseHaciaAbajo
	
	self intentarMoverJugadorHacia: 0@-1.! !

!MineField methodsFor: 'movimiento' stamp: 'HAW 30/Nov/2026, 5:49:35 pm (UTC)'!
jugadorMoverseHaciaArriba

	self intentarMoverJugadorHacia: 0@1.! !

!MineField methodsFor: 'movimiento' stamp: 'HAW 30/Nov/2026, 5:49:35 pm (UTC)'!
jugadorMoverseHaciaDerecha
	
	self intentarMoverJugadorHacia: 1@0! !

!MineField methodsFor: 'movimiento' stamp: 'HAW 30/Nov/2026, 5:49:35 pm (UTC)'!
jugadorMoverseHaciaIzquierda
	
	self intentarMoverJugadorHacia: -1@0! !

!MineField methodsFor: 'movimiento' stamp: 'HAW 30/Nov/2026, 10:28:58 pm (UTC)'!
moverJugadorA: unaPosicion

	| elementoEncontrado |
	posicionJugador := unaPosicion .
	elementoEncontrado := elementos detect: [:unElemento | unElemento estaEn: unaPosicion ] ifNone: [PosicionVacia new].
	self aplicarEfectosDe: elementoEncontrado  
	! !

!MineField methodsFor: 'movimiento' stamp: 'HAW 1/Dec/2026, 11:20:18 pm (UTC)'!
teletransportarJugadorA: unDestino

	posicionJugador := unDestino 
	! !


!MineField methodsFor: 'testing' stamp: 'HAW 30/Nov/2026, 5:35:29 pm (UTC)'!
estaDentroDelCampo: unaPosicion 
	
	^ (unaPosicion between: 1@1 and: extension )! !

!MineField methodsFor: 'testing' stamp: 'HAW 30/Nov/2026, 4:16:12 pm (UTC)'!
jugadorEstaEn: unaPosicion 

	^ posicionJugador = unaPosicion 
	! !

!MineField methodsFor: 'testing' stamp: 'HAW 30/Nov/2026, 5:12:30 pm (UTC)'!
jugadorGano
	
	^ posicionJugador  y = extension y! !

!MineField methodsFor: 'testing' stamp: 'HAW 30/Nov/2026, 11:44:55 pm (UTC)'!
jugadorPerdio
	
	^ vidas = 0! !

!MineField methodsFor: 'testing' stamp: 'HAW 30/Nov/2026, 4:58:30 pm (UTC)'!
vidasRestantes: unaCantidadDeVidas 
	
	^ vidas = unaCantidadDeVidas ! !


!MineField methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:33:16 pm (UTC)'!
aplicarEfectosDe: unElemento 
	
	unElemento aplicarEfectoEn: self! !

!MineField methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 11:47:59 pm (UTC)'!
descontarVidas: unaCantidadDeVidas 
	
	
	vidas := vidas -  unaCantidadDeVidas ! !

!MineField methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:54:57 pm (UTC)'!
equiparCon: unaArmadura 

	armadura := unaArmadura 
	! !

!MineField methodsFor: 'efectos' stamp: 'HAW 1/Dec/2026, 12:00:15 am (UTC)'!
hacerVolarAlJugador
	
	| posicionDeAterrizaje |
	posicionDeAterrizaje := posicionJugador + self desplazamientoAleatorio.
	
	(self estaDentroDelCampo: posicionDeAterrizaje ) ifFalse: [^self].
	
	self moverJugadorA: posicionDeAterrizaje ! !

!MineField methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 11:57:02 pm (UTC)'!
recibirExplosionDeAltaPotencia
	
	armadura protegerDeAltaPotenciaEn: self! !

!MineField methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 11:50:01 pm (UTC)'!
recibirExplosionDeBajaPotencia
	
	armadura protegerDeMinaDeBajaPotenciaEn: self! !


!MineField methodsFor: 'random' stamp: 'HAW 1/Dec/2026, 12:00:15 am (UTC)'!
desplazamientoAleatorio
	
	^ ((random nextInteger: 7) - 4) @ ((random nextInteger: 7) - 4).! !


!MineField methodsFor: 'elementos' stamp: 'HAW 30/Nov/2026, 10:34:36 pm (UTC)'!
retirar: unElemento 
	
	elementos remove: unElemento ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'MineField class' category: #'ISW1-2023-2C-2doParcial'!
MineField class
	instanceVariableNames: ''!

!MineField class methodsFor: 'error description' stamp: 'HAW 30/Nov/2026, 12:57:45 pm (UTC)'!
cantidadDeVidasInvalidadErrorDescription
	
	^ 'La cantidad de vidas seleccionada es invalida'! !

!MineField class methodsFor: 'error description' stamp: 'HAW 30/Nov/2026, 1:20:00 pm (UTC)'!
elementosDelCampoInvalidosErrorDescription
	
	^ 'Los elementos del campo son invalidos'! !

!MineField class methodsFor: 'error description' stamp: 'HAW 30/Nov/2026, 12:47:17 pm (UTC)'!
extensionDelCampoInvalidaErrorDescription
	
	^'La extension del campo es invalida'! !

!MineField class methodsFor: 'error description' stamp: 'HAW 30/Nov/2026, 5:08:34 pm (UTC)'!
partidaFinalizadaErrorDescription
	
	^'Partida finalizada, no se puede continuar jugando'! !

!MineField class methodsFor: 'error description' stamp: 'HAW 30/Nov/2026, 12:52:14 pm (UTC)'!
posicionDeInicioInvalidaErrorDescription
	
	^ 'Posicion de inicio del jugador invalida'! !


!MineField class methodsFor: 'validacion' stamp: 'HAW 30/Nov/2026, 1:08:52 pm (UTC)'!
assert: unaPosicionDeInicio dentroDe: unaExtension

	^ (unaPosicionDeInicio between: 1@1 and: unaExtension ) ifFalse: [self error: self posicionDeInicioInvalidaErrorDescription ]! !

!MineField class methodsFor: 'validacion' stamp: 'HAW 30/Nov/2026, 1:23:21 pm (UTC)'!
assert: unosElementos noTieneElementosEn: unaPosicionDeInicio

	^ (unosElementos anySatisfy: [:unElemento | unElemento estaEn: unaPosicionDeInicio ]) ifTrue: [self error: self posicionDeInicioInvalidaErrorDescription ]! !

!MineField class methodsFor: 'validacion' stamp: 'HAW 30/Nov/2026, 12:59:45 pm (UTC)'!
assertCantidadDeVidasEsValida: unaCantidadVidas

	unaCantidadVidas strictlyPositive ifFalse: [self error: self cantidadDeVidasInvalidadErrorDescription].
	unaCantidadVidas isInteger ifFalse: [self error: self cantidadDeVidasInvalidadErrorDescription ]! !

!MineField class methodsFor: 'validacion' stamp: ''!
assertElementos: unosElementos dentroDe: unaExtension

	(unosElementos allSatisfy: [:elemento | elemento estaDentroDe: unaExtension])
		ifFalse: [self error: self elementosDelCampoInvalidosErrorDescription]! !

!MineField class methodsFor: 'validacion' stamp: 'HAW 30/Nov/2026, 1:00:11 pm (UTC)'!
assertExtensionDelCampoEsValida: unaExtension

	^ unaExtension >= (2@2) ifFalse: [self error: self extensionDelCampoInvalidaErrorDescription ]! !

!MineField class methodsFor: 'validacion' stamp: 'HAW 30/Nov/2026, 4:30:40 pm (UTC)'!
assertInicioDelJugadorEsValido: unaPosicionDeInicio

	^ unaPosicionDeInicio y =  1 ifFalse: [self error: self posicionDeInicioInvalidaErrorDescription ]! !

!MineField class methodsFor: 'validacion' stamp: 'HAW 30/Nov/2026, 1:25:36 pm (UTC)'!
assertNoHayElementosSuperpuestos: unosElementos 
	
	(unosElementos anySatisfy: [:unElemento | 
			(unosElementos count: [:otroElemento | 
					unElemento estaEnLaMismaPosicionQue: otroElemento ]) > 1 
		]) ifTrue: [self error: self elementosDelCampoInvalidosErrorDescription ]! !


!MineField class methodsFor: 'instance creation' stamp: 'HAW 30/Nov/2026, 5:02:41 pm (UTC)'!
conExtension: unaExtension empezandoEn: unaPosicionDeInicio vidas: unaCantidadVidas elementos: unosElementos randomizandoCon: unRandom     
	
	self assertExtensionDelCampoEsValida: unaExtension.
	self assertInicioDelJugadorEsValido: unaPosicionDeInicio.
	self assert: unaPosicionDeInicio dentroDe: unaExtension.
	self assertCantidadDeVidasEsValida: unaCantidadVidas.
	self assert: unosElementos noTieneElementosEn: unaPosicionDeInicio.
	self assertElementos: unosElementos dentroDe: unaExtension.
	self assertNoHayElementosSuperpuestos: unosElementos .
	
	^self new initializeConExtension: unaExtension empezandoEn: unaPosicionDeInicio vidas: unaCantidadVidas elementos: unosElementos randomizandoCon: unRandom ! !


!classDefinition: #MineFieldElemento category: #'ISW1-2023-2C-2doParcial'!
Object subclass: #MineFieldElemento
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!MineFieldElemento methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:28:28 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas

	self subclassResponsibility! !


!classDefinition: #PosicionNoVaciaEnField category: #'ISW1-2023-2C-2doParcial'!
MineFieldElemento subclass: #PosicionNoVaciaEnField
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!PosicionNoVaciaEnField methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:28:07 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas

	self subclassResponsibility! !


!classDefinition: #ElementoDeUnaPosicion category: #'ISW1-2023-2C-2doParcial'!
PosicionNoVaciaEnField subclass: #ElementoDeUnaPosicion
	instanceVariableNames: 'posicion'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!ElementoDeUnaPosicion methodsFor: 'testing' stamp: ''!
estaDentroDe: unaExtension

	^ posicion between: 1@1 and: unaExtension! !

!ElementoDeUnaPosicion methodsFor: 'testing' stamp: 'HAW 1/Dec/2026, 12:26:25 am (UTC)'!
estaEn: unaPosicionDeInicio 
	
	^ posicion = unaPosicionDeInicio ! !

!ElementoDeUnaPosicion methodsFor: 'testing' stamp: 'HAW 1/Dec/2026, 12:26:15 am (UTC)'!
estaEnLaMismaPosicionQue: otroElemento 
	
	^ otroElemento estaEn: posicion ! !


!ElementoDeUnaPosicion methodsFor: 'initialization' stamp: 'HAW 1/Dec/2026, 12:23:23 am (UTC)'!
initializeEn: unaPosicion 
	
	posicion := unaPosicion.! !


!classDefinition: #Mina category: #'ISW1-2023-2C-2doParcial'!
ElementoDeUnaPosicion subclass: #Mina
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!Mina methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:35:26 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas

	self subclassResponsibility! !

!Mina methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:35:54 pm (UTC)'!
explotarEn: unCampoDeMinas

	self subclassResponsibility! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Mina class' category: #'ISW1-2023-2C-2doParcial'!
Mina class
	instanceVariableNames: ''!

!Mina class methodsFor: 'instance creation' stamp: 'HAW 30/Nov/2026, 10:20:03 pm (UTC)'!
en: unaPosicion 

	^self new initializeEn: unaPosicion ! !


!classDefinition: #MinaAltaPotencia category: #'ISW1-2023-2C-2doParcial'!
Mina subclass: #MinaAltaPotencia
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!MinaAltaPotencia methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:35:22 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas 
	
	unCampoDeMinas retirar: self.
	self explotarEn: unCampoDeMinas.
	! !

!MinaAltaPotencia methodsFor: 'efectos' stamp: 'HAW 1/Dec/2026, 12:03:55 am (UTC)'!
explotarEn: unCampoDeMinas

	unCampoDeMinas recibirExplosionDeAltaPotencia .
! !


!classDefinition: #MinaBajaPotencia category: #'ISW1-2023-2C-2doParcial'!
Mina subclass: #MinaBajaPotencia
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!MinaBajaPotencia methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:37:32 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas 
	
	unCampoDeMinas retirar: self.
	self explotarEn: unCampoDeMinas 

	
	! !

!MinaBajaPotencia methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 11:49:28 pm (UTC)'!
explotarEn: unCampoDeMinas

	unCampoDeMinas recibirExplosionDeBajaPotencia! !


!classDefinition: #SoporteDeArmadura category: #'ISW1-2023-2C-2doParcial'!
ElementoDeUnaPosicion subclass: #SoporteDeArmadura
	instanceVariableNames: 'armadura'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!SoporteDeArmadura methodsFor: 'initialization' stamp: 'HAW 1/Dec/2026, 12:23:37 am (UTC)'!
initializeCon: unaArmadura en: unaPosicion 
	
	super initializeEn: unaPosicion .	
	armadura := unaArmadura.
! !


!SoporteDeArmadura methodsFor: 'efecto' stamp: 'HAW 30/Nov/2026, 10:54:41 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas 

	unCampoDeMinas equiparCon: armadura 
	! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'SoporteDeArmadura class' category: #'ISW1-2023-2C-2doParcial'!
SoporteDeArmadura class
	instanceVariableNames: ''!

!SoporteDeArmadura class methodsFor: 'instance creation' stamp: 'HAW 30/Nov/2026, 10:53:09 pm (UTC)'!
con: unaArmadura en: unaPosicion 

	^self new initializeCon: unaArmadura en: unaPosicion ! !


!classDefinition: #Tunel category: #'ISW1-2023-2C-2doParcial'!
PosicionNoVaciaEnField subclass: #Tunel
	instanceVariableNames: 'primerExtremo segundoExtremo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!Tunel methodsFor: 'initialization' stamp: 'HAW 1/Dec/2026, 11:13:07 pm (UTC)'!
initializeConPrimerExtremoEn: unaPosicion ySegundoExtremoEn: otraPosicion  
	
	primerExtremo := unaPosicion.
	segundoExtremo := otraPosicion ! !


!Tunel methodsFor: 'testing' stamp: ''!
estaDentroDe: unaExtension

	^ (primerExtremo between: 1@1 and: unaExtension)
		and: [segundoExtremo between: 1@1 and: unaExtension]! !

!Tunel methodsFor: 'testing' stamp: 'HAW 1/Dec/2026, 11:21:00 pm (UTC)'!
estaEn: unaPosicion 
	
	^ (unaPosicion  = primerExtremo ) or: [unaPosicion = segundoExtremo ]
	! !

!Tunel methodsFor: 'testing' stamp: 'HAW 1/Dec/2026, 11:09:44 pm (UTC)'!
estaEnLaMismaPosicionQue: otroElemento 
	
	^ (otroElemento estaEn: primerExtremo) or: [otroElemento estaEn: segundoExtremo]! !


!Tunel methodsFor: 'efectos' stamp: 'HAW 1/Dec/2026, 11:19:48 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas 
	
	
	| destino |
	destino := self extremoOpuestoEn: unCampoDeMinas.
	unCampoDeMinas teletransportarJugadorA: destino .
	
	! !

!Tunel methodsFor: 'efectos' stamp: 'HAW 1/Dec/2026, 11:19:25 pm (UTC)'!
extremoOpuestoEn: unCampoDeMinas

	^ (unCampoDeMinas jugadorEstaEn: primerExtremo) ifTrue: [segundoExtremo ] ifFalse: [primerExtremo ]! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Tunel class' category: #'ISW1-2023-2C-2doParcial'!
Tunel class
	instanceVariableNames: ''!

!Tunel class methodsFor: 'instance creation' stamp: 'HAW 1/Dec/2026, 11:12:45 pm (UTC)'!
conPrimerExtremoEn: unaPosicion ySegundoExtremoEn: otraPosicion  

	^self new initializeConPrimerExtremoEn: unaPosicion ySegundoExtremoEn: otraPosicion ! !


!classDefinition: #PosicionVacia category: #'ISW1-2023-2C-2doParcial'!
MineFieldElemento subclass: #PosicionVacia
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!PosicionVacia methodsFor: 'efectos' stamp: 'HAW 30/Nov/2026, 10:28:38 pm (UTC)'!
aplicarEfectoEn: unCampoDeMinas

	"No hace nada" ! !


!classDefinition: #MineFieldTest category: #'ISW1-2023-2C-2doParcial'!
TestCase subclass: #MineFieldTest
	instanceVariableNames: 'nextIntegers'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2023-2C-2doParcial'!

!MineFieldTest methodsFor: 'simulacion - random' stamp: 'HAW 30/Nov/2026, 5:30:04 pm (UTC)'!
nextInteger: aLimit

	^ nextIntegers next! !


!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test01ExtensionDelCampoXDebeSerMayorOIgualA2

	self should: [MineField conExtension: 1@2 empezandoEn: 1@1 vidas: 2 elementos: #() randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField extensionDelCampoInvalidaErrorDescription! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test02ExtensionDelCampoYDebeSerMayorOIgualA2

	self should: [MineField conExtension: 2@1 empezandoEn: 1@1 vidas: 2 elementos: #() randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField extensionDelCampoInvalidaErrorDescription! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test03ElJugadorDebeEmpezarEnLaFilaInferior

	self should: [MineField conExtension: 2@2 empezandoEn: 2@2 vidas: 2 elementos: #() randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField posicionDeInicioInvalidaErrorDescription! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test04ElJugadorDebeEmpezarDentroDelCampo

	self should: [MineField conExtension: 3@3 empezandoEn: 0@2 vidas: 2 elementos: #() randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField posicionDeInicioInvalidaErrorDescription! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test05LaCantidadDeVidasDebeSerExtrictamentePositiva

	self should: [MineField conExtension: 2@2 empezandoEn: 1@1 vidas: -1 elementos: #() randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField cantidadDeVidasInvalidadErrorDescription ! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test06LaCantidadDeVidasDebeSerEntera

	self should: [MineField conExtension: 2@2 empezandoEn: 1@1 vidas: 1.5 elementos: #() randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField cantidadDeVidasInvalidadErrorDescription ! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test07JugadorNoPuedoEmpezarEnUnaPosicionOcupada

	self should: [MineField conExtension: 2@2 empezandoEn: 1@2 vidas: 2 elementos: {MinaBajaPotencia en: 1@2} randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField posicionDeInicioInvalidaErrorDescription ! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test08NoPuedeHaberMasDeUnElementoPorPosicion

	self should: [MineField conExtension: 2@2 empezandoEn: 1@1 vidas: 2 elementos: {MinaBajaPotencia en: 1@2. MinaAltaPotencia en: 1@2} randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField elementosDelCampoInvalidosErrorDescription ! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 1/Dec/2026, 11:30:46 pm (UTC)'!
test09NoPuedeElementosFueraDelCampo

	self should: [MineField conExtension: 2@2 empezandoEn: 1@1 vidas: 2 elementos: {MinaBajaPotencia en: 10@10. MinaAltaPotencia en: 1@2} randomizandoCon: self]  
	raise:   Error - MessageNotUnderstood 
	withMessageText: MineField elementosDelCampoInvalidosErrorDescription ! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test10JugadorPuedeMoverseHaciaArriba

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba.
	
	self assert: (mineField jugadorEstaEn: 1@2).
	self deny: (mineField jugadorEstaEn: 1@1).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test11JugadorPuedeMoverseHaciaDerecha

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaDerecha.
	
	self assert: (mineField jugadorEstaEn: 2@1).
	self deny: (mineField jugadorEstaEn: 1@1).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test12JugadorPuedeMoverseHaciaIzquierda

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 2@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaIzquierda.
	
	self assert: (mineField jugadorEstaEn: 1@1).
	self deny: (mineField jugadorEstaEn: 1@2).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test13JugadorPuedeMoverseHaciaAbajo

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba; jugadorMoverseHaciaAbajo .
	
	self assert: (mineField jugadorEstaEn: 1@1).
	self deny: (mineField jugadorEstaEn: 1@2).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test14JugadorSeQuedaEnElBordeDerechoAlIntentarSalirDelTablero

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 3@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaDerecha.
	
	self assert: (mineField jugadorEstaEn: 3@1).
	self deny: (mineField jugadorEstaEn: 1@1).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test15JugadorSeQuedaEnElBordeIzquierdoAlIntentarSalirDelTablero

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaIzquierda.
	
	self assert: (mineField jugadorEstaEn: 1@1).
! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test16JugadorSeQuedaEnElBordeInferiorAlIntentarSalirDelTablero

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaAbajo .
	
	self assert: (mineField jugadorEstaEn: 1@1).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:19:44 pm (UTC)'!
test17CuandoJugadorNoPisaUnaMinaNoPierdeVida

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba .
	
	self assert: (mineField jugadorEstaEn: 1@2).
	self deny: (mineField vidasRestantes: 2).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:02:25 pm (UTC)'!
test18CuandoJugadorPisaMinaBajaPotenciaPierdeUnaVida

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {MinaBajaPotencia en: 1@2} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba .
	
	self assert: (mineField jugadorEstaEn: 1@2).
	self assert: (mineField vidasRestantes: 2).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:15:38 pm (UTC)'!
test19ElementoSoloPuedeSerAplicadoUnaVez

	| mineField |
	mineField := MineField conExtension: 3@4 empezandoEn: 1@1  vidas: 3  elementos: {MinaBajaPotencia en: 1@2} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba; jugadorMoverseHaciaArriba ; jugadorMoverseHaciaAbajo .
	
	self assert: (mineField jugadorEstaEn: 1@2).
	self assert: (mineField vidasRestantes: 2).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 11:44:55 pm (UTC)'!
test20JugadorPierdeCuandoSeQuedaSinVidas

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 1  elementos: {MinaBajaPotencia en: 1@2} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba.
	
	self assert: (mineField jugadorEstaEn: 1@2).
	self assert: (mineField vidasRestantes: 0).
	self assert: (mineField jugadorPerdio).
	self deny: (mineField jugadorGano )! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 11:44:55 pm (UTC)'!
test21CuandoJugadorPierdeNoPuedeSeguirJugando

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 1  elementos: {MinaBajaPotencia en: 1@2} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba.
	
	self should: [mineField jugadorMoverseHaciaArriba ]  
	raise:  Error - MessageNotUnderstood 
	withExceptionDo: [:anError | 
			self assert: anError messageText equals: MineField partidaFinalizadaErrorDescription.
			self assert: (mineField jugadorEstaEn: 1@2).
			self assert: (mineField vidasRestantes: 0).
			self assert: (mineField jugadorPerdio).
			self deny: (mineField jugadorGano )
		]! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 11:44:55 pm (UTC)'!
test22JugadorGanaCuandoLlegaALaFilaSuperior

	| mineField |
	mineField := MineField conExtension: 3@4 empezandoEn: 1@1  vidas: 2  elementos: {MinaBajaPotencia en: 1@2} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba; jugadorMoverseHaciaArriba; jugadorMoverseHaciaArriba .
	
	self assert: (mineField jugadorEstaEn: 1@4).
	self assert: (mineField vidasRestantes: 1).
	self deny: (mineField jugadorPerdio).
	self assert: (mineField jugadorGano).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 11:44:55 pm (UTC)'!
test23CuandoJugadorGanaNoPuedeSeguirJugando

	| mineField |
	mineField := MineField conExtension: 3@4 empezandoEn: 1@1  vidas: 2  elementos: {MinaBajaPotencia en: 1@2} randomizandoCon: self.
	
	mineField jugadorMoverseHaciaArriba; jugadorMoverseHaciaArriba; jugadorMoverseHaciaArriba .
	
	self should:  [mineField jugadorMoverseHaciaArriba ]
	raise:  Error - MessageNotUnderstood 
	withExceptionDo: [:anError |
			self assert: anError messageText equals: MineField partidaFinalizadaErrorDescription .
			self assert: (mineField jugadorEstaEn: 1@4).
			self assert: (mineField vidasRestantes: 1).
			self deny: (mineField jugadorPerdio).
			self assert: (mineField jugadorGano)
		]! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:39:01 pm (UTC)'!
test24CuandoJugadorPisaMinaAltaPotenciaPierde2VidasYVuelaPorLosAires

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {MinaAltaPotencia en: 1@2} randomizandoCon: self.
	nextIntegers := ReadStream on: #(5 5).
	mineField jugadorMoverseHaciaArriba .
	
	self assert: (mineField jugadorEstaEn: 2@3).
	self assert: (mineField vidasRestantes: 1).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:35:59 pm (UTC)'!
test25CuandoPosicionDeAterrizajeEstaFueraDelCampoJugadorMantienePosicionOriginal

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 3  elementos: {MinaAltaPotencia en: 1@2} randomizandoCon: self.
	nextIntegers := ReadStream on: #(2 2).
	mineField jugadorMoverseHaciaArriba .
	
	self assert: (mineField jugadorEstaEn: 1@2).
	self assert: (mineField vidasRestantes: 1).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 5:46:15 pm (UTC)'!
test26CuandoJugadorAterrizaSobreOtraMinaTambienSufreSuEfecto

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 4  elementos: {MinaAltaPotencia en: 1@2. MinaBajaPotencia en: 2@2} randomizandoCon: self.
	nextIntegers := ReadStream on: #(5 4).
	mineField jugadorMoverseHaciaArriba .
	
	self assert: (mineField jugadorEstaEn: 2@2).
	self assert: (mineField vidasRestantes: 1).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 30/Nov/2026, 11:54:04 pm (UTC)'!
test27CuandoTieneArmaduraLivianaMinaDeBajaPotenciaNoQuitaVidas

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 4  elementos: {SoporteDeArmadura con: ArmaduraLiviana new en: 1@2. MinaBajaPotencia en: 2@2} randomizandoCon: self.
	mineField jugadorMoverseHaciaArriba .
	mineField jugadorMoverseHaciaDerecha .
	
	self assert: (mineField jugadorEstaEn: 2@2).
	self assert: (mineField vidasRestantes: 4).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 1/Dec/2026, 12:07:50 am (UTC)'!
test28ProtegidoConArmaduraLivinaMinaAltaPotenciaNoQuitasVidasYVuelaLaMitadDeDistancia

	| mineField |
	mineField := MineField conExtension: 3@3 empezandoEn: 1@1  vidas: 4  elementos: {SoporteDeArmadura con: ArmaduraLiviana new en: 1@2. MinaAltaPotencia en: 2@2} randomizandoCon: self.
	nextIntegers := ReadStream on: #(6 4).
	mineField jugadorMoverseHaciaArriba .
	mineField jugadorMoverseHaciaDerecha .
	
	self assert: (mineField jugadorEstaEn: 3@2).
	self assert: (mineField vidasRestantes: 4).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 1/Dec/2026, 12:11:55 am (UTC)'!
test29ArmaduraPesadaProtegeSoloDeLasPrimerasDosMinasDeBajaPotencia

	| mineField |
	mineField := MineField
		conExtension: 4@3
		empezandoEn: 1@1
		vidas: 4
		elementos: {
			SoporteDeArmadura con: ArmaduraPesada new en: 1@2.
			MinaBajaPotencia en: 2@2.
			MinaBajaPotencia en: 3@2.
			MinaBajaPotencia en: 4@2}
		randomizandoCon: self.

	mineField
		jugadorMoverseHaciaArriba;
		jugadorMoverseHaciaDerecha;
		jugadorMoverseHaciaDerecha;
		jugadorMoverseHaciaDerecha.

	self assert: (mineField jugadorEstaEn: 4@2).
	self assert: (mineField vidasRestantes: 3).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 1/Dec/2026, 12:31:55 am (UTC)'!
test30ArmaduraPesadaProtegeSoloDeUnaMinaDeAltaPotenciaYNoSaleVolando

	| mineField |
	nextIntegers := ReadStream on: #(7 7).
	mineField := MineField
		conExtension: 4@3
		empezandoEn: 1@1
		vidas: 4
		elementos: {
			SoporteDeArmadura con: ArmaduraPesada new en: 1@2.
			MinaAltaPotencia en: 2@2.
			MinaAltaPotencia en: 3@2.
		}

		randomizandoCon: self.

	mineField
		jugadorMoverseHaciaArriba;
		jugadorMoverseHaciaDerecha;
		jugadorMoverseHaciaDerecha .

	self assert: (mineField jugadorEstaEn: 3@2).
	self assert: (mineField vidasRestantes: 2).! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 1/Dec/2026, 11:14:36 pm (UTC)'!
test31JugadorPuedeViajarDePrimerASegundoExtremoDelTunel

	| mineField |

	mineField := MineField
		conExtension: 4@3
		empezandoEn: 1@1
		vidas: 4
		elementos: {
			Tunel conPrimerExtremoEn: 1@2 ySegundoExtremoEn: 4@1.

		}

		randomizandoCon: self.

	mineField
		jugadorMoverseHaciaArriba.



	self assert: (mineField jugadorEstaEn: 4@1).
! !

!MineFieldTest methodsFor: 'tests' stamp: 'HAW 1/Dec/2026, 11:22:09 pm (UTC)'!
test32JugadorPuedeViajarPorTunelEnAmbasDirecciones

	| mineField |

	mineField := MineField
		conExtension: 4@3
		empezandoEn: 1@1
		vidas: 4
		elementos: {
			Tunel conPrimerExtremoEn: 1@2 ySegundoExtremoEn: 4@1.

		}

		randomizandoCon: self.

	mineField
		jugadorMoverseHaciaArriba;
		jugadorMoverseHaciaArriba ;
		jugadorMoverseHaciaAbajo .
	

	self assert: (mineField jugadorEstaEn: 1@2).
! !
