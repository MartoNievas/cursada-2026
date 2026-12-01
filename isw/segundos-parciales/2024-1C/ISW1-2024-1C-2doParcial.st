!classDefinition: #Responsable category: #'ISW1-2024-1C-2doParcial'!
Object subclass: #Responsable
	instanceVariableNames: 'nombre'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!Responsable methodsFor: 'initialization' stamp: 'HAW 28/Nov/2026, 9:08:05 pm (UTC)'!
initializeLlamado: unNombre 
	
	nombre := unNombre.! !


!Responsable methodsFor: 'tiempo de trabajo' stamp: 'HAW 28/Nov/2026, 9:08:42 pm (UTC)'!
tiempoEnCompletar: unaDuracion

	self subclassResponsibility! !


!Responsable methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 1:41:26 pm (UTC)'!
agregarFechasDeTrabajo: unasFechasDeTrabajo a: aWorksheet

	self subclassResponsibility! !


!classDefinition: #Desarrollador category: #'ISW1-2024-1C-2doParcial'!
Responsable subclass: #Desarrollador
	instanceVariableNames: 'dedicacion costo'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!Desarrollador methodsFor: 'initialization' stamp: 'HAW 28/Nov/2026, 9:07:46 pm (UTC)'!
initializeLlamado: unNombre conDedicacion: unaDedicacionPorDia yCosto: unCostoPorDia 
	
	super initializeLlamado: unNombre .
	dedicacion := unaDedicacionPorDia.
	costo := unCostoPorDia.! !


!Desarrollador methodsFor: 'tiempo de trabajo' stamp: 'HAW 28/Nov/2026, 8:28:01 pm (UTC)'!
tiempoEnCompletar: unaDuracion 
	
	
	^ (unaDuracion / dedicacion) ceiling .! !


!Desarrollador methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 12:53:15 am (UTC)'!
agregarFechasDeTrabajo: unasFechasDeTrabajo a: aWorksheet 
	
	aWorksheet agregarFechasDeTrabajo:  unasFechasDeTrabajo de: self! !


!Desarrollador methodsFor: 'costo' stamp: 'HAW 29/Nov/2026, 2:09:46 pm (UTC)'!
costoDeHaberTrabajado: unaCantidadDeDias 
	
	^ costo * dedicacion * unaCantidadDeDias ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Desarrollador class' category: #'ISW1-2024-1C-2doParcial'!
Desarrollador class
	instanceVariableNames: ''!

!Desarrollador class methodsFor: 'instance creation' stamp: 'HAW 28/Nov/2026, 8:10:04 pm (UTC)'!
llamado: unNombre conDedicacion: unaDedicacionPorDia yCosto: unCostoPorDia 

	^self new initializeLlamado: unNombre conDedicacion: unaDedicacionPorDia yCosto: unCostoPorDia ! !


!classDefinition: #Equipo category: #'ISW1-2024-1C-2doParcial'!
Responsable subclass: #Equipo
	instanceVariableNames: 'responsables'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!Equipo methodsFor: 'initialization' stamp: 'HAW 28/Nov/2026, 9:07:54 pm (UTC)'!
initializeLlamado: unNombre compuestoPor: unosResponsables 
	
	super initializeLlamado: unNombre .
	responsables := unosResponsables.! !


!Equipo methodsFor: 'tiempo de trabajo' stamp: 'HAW 28/Nov/2026, 9:03:58 pm (UTC)'!
tiempoEnCompletar: unaDuracion 
	
	^ responsables max: [:unResponsable | unResponsable tiempoEnCompletar: unaDuracion ].! !


!Equipo methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 1:45:07 pm (UTC)'!
agregarFechasDeTrabajo: unaFechasDeTrabajo a: aWorksheet 
	
	responsables do: [:unResponsable | unResponsable agregarFechasDeTrabajo: unaFechasDeTrabajo a: aWorksheet ]! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Equipo class' category: #'ISW1-2024-1C-2doParcial'!
Equipo class
	instanceVariableNames: ''!

!Equipo class methodsFor: 'instance creation' stamp: 'HAW 28/Nov/2026, 8:59:19 pm (UTC)'!
llamado: unNombre compuestoPor: unosResponsables 

	^self new initializeLlamado: unNombre compuestoPor: unosResponsables ! !


!classDefinition: #Tarea category: #'ISW1-2024-1C-2doParcial'!
Object subclass: #Tarea
	instanceVariableNames: 'nombre'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!Tarea methodsFor: 'initialization' stamp: 'HAW 29/Nov/2026, 12:15:36 am (UTC)'!
initializeLlamado: unNombre

	nombre := unNombre .! !


!Tarea methodsFor: 'testing' stamp: 'HAW 29/Nov/2026, 12:23:09 am (UTC)'!
empiezaEn: unaFechaDeComienzo

	self subclassResponsibility! !

!Tarea methodsFor: 'testing' stamp: 'HAW 29/Nov/2026, 12:23:04 am (UTC)'!
terminaEn: unaFechaDeTerminacion

	self subclassResponsibility! !


!Tarea methodsFor: 'duracion tarea' stamp: 'HAW 29/Nov/2026, 12:35:37 am (UTC)'!
fechaDeComienzo

	self subclassResponsibility! !

!Tarea methodsFor: 'duracion tarea' stamp: 'HAW 29/Nov/2026, 12:35:43 am (UTC)'!
fechaDeFinalizacion

	self subclassResponsibility! !


!classDefinition: #Proyecto category: #'ISW1-2024-1C-2doParcial'!
Tarea subclass: #Proyecto
	instanceVariableNames: 'tareas'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!Proyecto methodsFor: 'initialization' stamp: 'HAW 29/Nov/2026, 12:15:11 am (UTC)'!
initializeLlamando: unNombre compuestoPor: unaTareas 
	
	super initializeLlamado: unNombre. 
	tareas := unaTareas.! !


!Proyecto methodsFor: 'testing' stamp: 'HAW 29/Nov/2026, 12:35:28 am (UTC)'!
empiezaEn: unaFechaDeInicio 
	
	
	^ self fechaDeComienzo = unaFechaDeInicio .! !

!Proyecto methodsFor: 'testing' stamp: 'HAW 29/Nov/2026, 12:35:15 am (UTC)'!
terminaEn: unaFechaDeFinalizacion 
	
	^ self fechaDeFinalizacion = unaFechaDeFinalizacion ! !


!Proyecto methodsFor: 'duracion tarea' stamp: 'HAW 29/Nov/2026, 12:35:28 am (UTC)'!
fechaDeComienzo

	^ tareas min: [:unaTarea | unaTarea fechaDeComienzo ]! !

!Proyecto methodsFor: 'duracion tarea' stamp: 'HAW 29/Nov/2026, 12:35:15 am (UTC)'!
fechaDeFinalizacion

	^ tareas max: [:unaTarea | unaTarea fechaDeFinalizacion ]! !


!Proyecto methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 12:48:44 am (UTC)'!
agregarFechasDeTrabajoA: aWorksheet 
	
	tareas do: [:unaSubtarea | unaSubtarea agregarFechasDeTrabajoA: aWorksheet ].! !

!Proyecto methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 12:43:11 am (UTC)'!
worksheet
	
	^ Worksheet of: self! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Proyecto class' category: #'ISW1-2024-1C-2doParcial'!
Proyecto class
	instanceVariableNames: ''!

!Proyecto class methodsFor: 'instance creation' stamp: 'HAW 29/Nov/2026, 12:15:19 am (UTC)'!
llamando: unNombre compuestoPor: unaTareas 
	
	^self new initializeLlamando: unNombre compuestoPor: unaTareas ! !


!classDefinition: #TareaConcreta category: #'ISW1-2024-1C-2doParcial'!
Tarea subclass: #TareaConcreta
	instanceVariableNames: 'responsable fechaDeInicioDeseada duracion dependencias'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!TareaConcreta methodsFor: 'initialization' stamp: 'HAW 29/Nov/2026, 12:37:00 am (UTC)'!
initializeLlamada: unNombre realizadaPor: unosDesarrolladores iniciandoEn: unaFechaDeseada tomando: unaDuracion yDependiendoDe: unasTareas 
	

	super initializeLlamado: unNombre. 
	responsable := unosDesarrolladores.
	fechaDeInicioDeseada := unaFechaDeseada.
	duracion := unaDuracion.
	dependencias := unasTareas.! !


!TareaConcreta methodsFor: 'testing' stamp: 'HAW 28/Nov/2026, 9:10:01 pm (UTC)'!
empiezaEn: unaFechaDeComienzo 
	
	^ self fechaDeComienzo = unaFechaDeComienzo ! !

!TareaConcreta methodsFor: 'testing' stamp: 'HAW 29/Nov/2026, 12:37:00 am (UTC)'!
fechaDeseada
	
	^fechaDeInicioDeseada! !

!TareaConcreta methodsFor: 'testing' stamp: 'HAW 28/Nov/2026, 8:17:31 pm (UTC)'!
terminaEn: unaFechaDeTerminacion

	^ unaFechaDeTerminacion = self fechaDeFinalizacion
	! !


!TareaConcreta methodsFor: 'duracion tarea' stamp: 'HAW 29/Nov/2026, 12:37:00 am (UTC)'!
fechaDeComienzo
	
	dependencias ifEmpty: [^fechaDeInicioDeseada ].
	
	 ^ (dependencias max: [:unaTareaPrevia | unaTareaPrevia fechaDeFinalizacion ]  ) next.
	! !

!TareaConcreta methodsFor: 'duracion tarea' stamp: 'HAW 28/Nov/2026, 9:22:04 pm (UTC)'!
fechaDeFinalizacion
	
	^ self fechaDeComienzo next: self tiempoEnCompletar.! !

!TareaConcreta methodsFor: 'duracion tarea' stamp: 'HAW 28/Nov/2026, 9:22:04 pm (UTC)'!
tiempoEnCompletar

	^ (responsable tiempoEnCompletar: duracion ) - (1*day)! !


!TareaConcreta methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 12:50:39 am (UTC)'!
agregarFechasDeTrabajoA: aWorksheet 
	
	responsable agregarFechasDeTrabajo: self fechasDeTrabajo a: aWorksheet ! !

!TareaConcreta methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 12:51:39 am (UTC)'!
fechasDeTrabajo
	
	^ self fechaDeComienzo to: self fechaDeFinalizacion ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'TareaConcreta class' category: #'ISW1-2024-1C-2doParcial'!
TareaConcreta class
	instanceVariableNames: ''!

!TareaConcreta class methodsFor: 'instance creation' stamp: 'HAW 28/Nov/2026, 8:12:09 pm (UTC)'!
llamada: unNombre realizadaPor: unosDesarrolladores iniciandoEn: unaFechaDeseada tomando: unaCantidadDeHoras yDependiendoDe: unasTareas 

	^self new initializeLlamada: unNombre realizadaPor: unosDesarrolladores iniciandoEn: unaFechaDeseada tomando: unaCantidadDeHoras yDependiendoDe: unasTareas ! !


!classDefinition: #Worksheet category: #'ISW1-2024-1C-2doParcial'!
Object subclass: #Worksheet
	instanceVariableNames: 'proyecto fechasDeTrabajoDesarrolladores'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!Worksheet methodsFor: 'initialization' stamp: 'HAW 29/Nov/2026, 12:44:46 am (UTC)'!
initializeOf: unaProyecto 
	
	fechasDeTrabajoDesarrolladores := Dictionary new.
	unaProyecto agregarFechasDeTrabajoA: self! !


!Worksheet methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 2:04:44 pm (UTC)'!
costo
	^ fechasDeTrabajoDesarrolladores keys
		sum: [:unDesarrollador |
			unDesarrollador costoDeHaberTrabajado:
				(self cantidadDeDiasTrabajadosDe: unDesarrollador)]
		ifEmpty: [0*dollar]! !

!Worksheet methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 1:02:52 am (UTC)'!
fechasDeSobretrabajoDe: unDesarrollador 
	
	| fechasDeSobretrabajoDeDesarrollador |
	fechasDeSobretrabajoDeDesarrollador := Set new.
	(self fechasDeTrabajoDe: unDesarrollador ) withOccurrencesDo: [:fecha :ocurrencias |
			ocurrencias > 1 ifTrue: [fechasDeSobretrabajoDeDesarrollador add: fecha ]
		].
	^ fechasDeSobretrabajoDeDesarrollador ! !

!Worksheet methodsFor: 'worksheet' stamp: 'HAW 29/Nov/2026, 1:05:04 am (UTC)'!
haySobreasignacion
	
	^ fechasDeTrabajoDesarrolladores keys anySatisfy: [:unDesarrollador | (self fechasDeSobretrabajoDe: unDesarrollador ) notEmpty ].! !


!Worksheet methodsFor: 'agregar' stamp: 'HAW 29/Nov/2026, 12:56:11 am (UTC)'!
agregarFechasDeTrabajo: unasFechasDeTrabajo de: unDesarrollador 
	
	| fechasDeTrabajoDeDesarrollador |
	fechasDeTrabajoDeDesarrollador := self fechasDeTrabajoDe: unDesarrollador. 
	fechasDeTrabajoDeDesarrollador addAll: unasFechasDeTrabajo .! !


!Worksheet methodsFor: 'fechas de trabajo' stamp: 'HAW 29/Nov/2026, 2:01:46 pm (UTC)'!
cantidadDeDiasTrabajadosDe: unDesarrollador 
	
	^ (self fechasDeTrabajoDe: unDesarrollador ) asSet size * day! !

!Worksheet methodsFor: 'fechas de trabajo' stamp: 'HAW 29/Nov/2026, 12:57:00 am (UTC)'!
fechasDeTrabajoDe: unDesarrollador 
	
	^ fechasDeTrabajoDesarrolladores at: unDesarrollador ifAbsentPut: [Bag new]! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Worksheet class' category: #'ISW1-2024-1C-2doParcial'!
Worksheet class
	instanceVariableNames: ''!

!Worksheet class methodsFor: 'instance creation' stamp: 'HAW 29/Nov/2026, 12:43:26 am (UTC)'!
of: unaProyecto 

	^self new initializeOf: unaProyecto ! !


!classDefinition: #ProyectoTest category: #'ISW1-2024-1C-2doParcial'!
TestCase subclass: #ProyectoTest
	instanceVariableNames: 'danIngalls alanKay'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'ISW1-2024-1C-2doParcial'!

!ProyectoTest methodsFor: 'creacion - responsables' stamp: 'HAW 29/Nov/2026, 1:26:52 pm (UTC)'!
alanKay
	
	^ Desarrollador llamado: 'Alan Kay' conDedicacion: 6*hour/day  yCosto: 80*dollar/hour. ! !

!ProyectoTest methodsFor: 'creacion - responsables' stamp: 'HAW 29/Nov/2026, 1:26:59 pm (UTC)'!
danIngalls

	^ Desarrollador llamado: 'Dan Ingalls' conDedicacion: 8*hour/day yCosto: 60*dollar/hour. ! !

!ProyectoTest methodsFor: 'creacion - responsables' stamp: 'HAW 29/Nov/2026, 2:00:01 pm (UTC)'!
parcMobTeam
	
	^ Equipo llamado: 'Parc MobTeam' compuestoPor: { alanKay. danIngalls }.! !


!ProyectoTest methodsFor: 'setup' stamp: 'HAW 29/Nov/2026, 1:59:56 pm (UTC)'!
setUp

	danIngalls := self danIngalls .
	alanKay := self alanKay .! !


!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 8:35:30 pm (UTC)'!
test01TareaConcretaTerminaElMismoDiaSiDedicacionYDuracionSonIguales

	| tareaSSA |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	
	
	self assert: (tareaSSA terminaEn: July/1/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 8:35:25 pm (UTC)'!
test02TareaConcretaNoTerminaElMismoDiaSiDedicacionEsMenorQueDuracion

	| tareaSSA |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 16*hour yDependiendoDe: {}.
	
	
	self deny: (tareaSSA terminaEn: July/1/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 8:35:17 pm (UTC)'!
test03TareaConcretaSiempreTardaUnaCantidadEnteraDeDiasEnSerCompletada

	| tareaSSA  |
	
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 9*hour yDependiendoDe: {}.
	
	
	self assert: (tareaSSA terminaEn: July/2/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 9:06:19 pm (UTC)'!
test04ElEquipoCompletaLaTareaCuandoTerminaSuIntegranteMasLento

	| tareaSSB |
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam  iniciandoEn: July/1/2024  tomando: 16*hour  yDependiendoDe: {}.
	
	self assert: (tareaSSB terminaEn: July/3/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 8:56:09 pm (UTC)'!
test05TareaConcretaSinDependenciasComienzaEnFechaDeseada

	| tareaSSA |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	
	
	self assert: (tareaSSA empiezaEn: July/1/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 9:19:42 pm (UTC)'!
test06TareaConcretaSinDependenciasNoComienzaDespuesDeFechaDeseada

	| tareaSSA |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	
	
	self deny: (tareaSSA empiezaEn: July/2/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 9:20:05 pm (UTC)'!
test07TareaConcretaSinDependenciasNoComienzaAntesDeFechaDeseada

	| tareaSSA |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	
	
	self deny: (tareaSSA empiezaEn: June/30/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 9:27:10 pm (UTC)'!
test08TareaConcretaComienzaAlDiaSiguienteDeQueTermineLaUltimaDependencia

	| tareaSSA tareaSSB tareaSSC |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam  iniciandoEn: July/1/2024  tomando: 16*hour  yDependiendoDe: {}.
	tareaSSC := TareaConcreta llamada: 'SS C' realizadaPor: self alanKay  iniciandoEn: July/2/2024  tomando: 16*hour  yDependiendoDe: {tareaSSA. tareaSSB }. 
	
	self assert: (tareaSSC empiezaEn: tareaSSB fechaDeFinalizacion next)! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 28/Nov/2026, 9:32:07 pm (UTC)'!
test09TareaConcretaComienzaEnLaFechaDeseadaSiTodasSusDependenciasTerminanAntes

	| tareaSSA tareaSSC |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSC := TareaConcreta llamada: 'SS C' realizadaPor: self alanKay  iniciandoEn: July/2/2024  tomando: 16*hour  yDependiendoDe: {tareaSSA}. 
	
	self assert: (tareaSSC empiezaEn: tareaSSC fechaDeseada).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 12:20:13 am (UTC)'!
test10ProyectoComienzaCuandoComienzaLaPrimeraSubtarea

	| tareaSSA tareaSSB proyectoModelo |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/5/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam  iniciandoEn: July/1/2024  tomando: 16*hour  yDependiendoDe: {}.

	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA . tareaSSB }.

	self assert: (proyectoModelo empiezaEn: July/1/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 12:21:04 am (UTC)'!
test11ProyectoNoComienzaEnUnaFechaDiferenteALaPrimeraSubtarea

	| tareaSSA tareaSSB proyectoModelo |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/5/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam  iniciandoEn: July/1/2024  tomando: 16*hour  yDependiendoDe: {}.

	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA . tareaSSB }.

	self deny: (proyectoModelo empiezaEn: July/10/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 12:25:58 am (UTC)'!
test12ProyectoTerminaEnLaFechaQueFinalizaLaUltimaSubtarea

	| tareaSSA tareaSSB proyectoModelo |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam  iniciandoEn: July/1/2024  tomando: 16*hour  yDependiendoDe: {}.

	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA . tareaSSB }.

	self assert: (proyectoModelo terminaEn: July/3/2024).
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 12:26:18 am (UTC)'!
test13ProyectoNoFinalizaEnUnaFechaDistintaALaUltimaSubtarea

	| tareaSSA tareaSSB proyectoModelo |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam  iniciandoEn: July/1/2024  tomando: 16*hour  yDependiendoDe: {}.

	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA . tareaSSB }.

	self deny: (proyectoModelo terminaEn: July/24/2024).
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 12:40:30 am (UTC)'!
test14CuandoDesarrolladorNoHaceSobretrabajoNoHaySobreasginacion

	| tareaSSA proyectoModelo modeloWorksheet |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA  }.
	
	modeloWorksheet := proyectoModelo worksheet.
	
	
	self deny: modeloWorksheet haySobreasignacion.
	

	
	
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 1:55:47 pm (UTC)'!
test15CuandoDesarrolladorHaceSobretrabajoHaySobreasignacion

	| tareaSSA proyectoModelo modeloWorksheet tareaSSB |

	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor:  danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor:  danIngalls  iniciandoEn: July/1/2024  tomando: 8*hour  yDependiendoDe: {}. 
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA. tareaSSB }.
	
	modeloWorksheet := proyectoModelo worksheet.
	
	
	self assert: modeloWorksheet haySobreasignacion.
	

	
	
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 1:55:57 pm (UTC)'!
test16CuandoDesarrolladorNoHaceSobretrabajoLaColeccionDeDiasEsVacia

	| tareaSSA proyectoModelo modeloWorksheet |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor:  danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA  }.
	
	modeloWorksheet := proyectoModelo worksheet.
	
	
	self assert: (modeloWorksheet fechasDeSobretrabajoDe: danIngalls ) isEmpty .
	

	
	
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 1:56:24 pm (UTC)'!
test17CuandoDesarrolladorHaceSobretrabajoLaColeccionTieneFechas

	| tareaSSA proyectoModelo modeloWorksheet tareaSSB |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor:  danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor:  danIngalls  iniciandoEn: July/1/2024  tomando: 8*hour  yDependiendoDe: {}. 
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA. tareaSSB }.
	
	modeloWorksheet := proyectoModelo worksheet.
	
	
	self assert: (modeloWorksheet fechasDeSobretrabajoDe: danIngalls ) size equals: 1.
	self assert: (modeloWorksheet fechasDeSobretrabajoDe: danIngalls ) anyOne equals: July/1/2024.
	

	
	
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 1:56:38 pm (UTC)'!
test18UnEquipoPuedeTenerDesarrolladoresConSobretrabajo

	| tareaSSA tareaSSB proyectoModelo modeloWorksheet fechasDeSobretrabajo |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA. tareaSSB}.
	modeloWorksheet := proyectoModelo worksheet.

	fechasDeSobretrabajo := modeloWorksheet fechasDeSobretrabajoDe: danIngalls.

	self assert: fechasDeSobretrabajo size equals: 1.
	self assert: (fechasDeSobretrabajo includes: July/1/2024).! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 1:56:44 pm (UTC)'!
test19WorksheetCalculaElCostoParaUnDiaDeTrabajoDeUnDesarrollador

	| tareaSSA proyectoModelo modeloWorksheet |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor:  danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA  }.
	
	modeloWorksheet := proyectoModelo worksheet.
	
	
	self assert: modeloWorksheet costo equals: 480*dollar  .
	

	
	
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 1:56:53 pm (UTC)'!
test20WorksheetCalculaElCostoParaMultiplesDiasDeTrabajoDeUnDesarrollador

	| tareaSSA proyectoModelo modeloWorksheet |

	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor:  danIngalls iniciandoEn: July/1/2024 tomando: 10*hour yDependiendoDe: {}.
	
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA  }.
	
	modeloWorksheet := proyectoModelo worksheet.
	
	
	self assert: modeloWorksheet costo equals: 960*dollar  .
	

	
	
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 1:40:56 pm (UTC)'!
test21WorksheetCalculaElCostoParaMultiplesDiasDeTrabajoDeMultiplesDesarrolladores

	| tareaSSA proyectoModelo modeloWorksheet tareaSSB |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: self  danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self alanKay iniciandoEn: July/2/2024  tomando: 16*hour  yDependiendoDe: {} .
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA .  tareaSSB }.
	
	modeloWorksheet := proyectoModelo worksheet.
	
	
	self assert: modeloWorksheet costo equals: 1920*dollar  .
	

	
	
! !

!ProyectoTest methodsFor: 'tests' stamp: 'HAW 29/Nov/2026, 2:09:22 pm (UTC)'!
test22WorksheetCalculaElCostoParaMultiplesDiasDeTrabajoDeUnEquipo
	
	| tareaSSA tareaSSB proyectoModelo modeloWorksheet |
	tareaSSA := TareaConcreta llamada: 'SS A' realizadaPor: danIngalls iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	tareaSSB := TareaConcreta llamada: 'SS B' realizadaPor: self parcMobTeam iniciandoEn: July/1/2024 tomando: 8*hour yDependiendoDe: {}.
	proyectoModelo := Proyecto llamando: 'Modelo' compuestoPor: {tareaSSA. tareaSSB}.
	modeloWorksheet := proyectoModelo worksheet.
	
	self assert: modeloWorksheet costo equals: 1920*dollar! !
