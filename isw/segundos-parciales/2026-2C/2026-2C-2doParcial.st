!classDefinition: #AgenticCode category: '2026-2C-2doParcial'!
Object subclass: #AgenticCode
	instanceVariableNames: 'saldoDisponible mcps modelo contexto'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!AgenticCode methodsFor: 'initialization' stamp: 'HAW 23/Nov/2026, 5:55:27 pm (UTC)'!
initializeConSaldo: unSaldoDisponible configuradoCon: unoMcpServers usando: unModelo 
	

	saldoDisponible := unSaldoDisponible.
	mcps := unoMcpServers.
	modelo := LLMAdapter para: unModelo .
	contexto := ''.! !


!AgenticCode methodsFor: 'prompting' stamp: 'HAW 23/Nov/2026, 5:20:03 pm (UTC)'!
prompt: unPrompt

	| promptActual  resultado respuesta|
	promptActual := unPrompt .
	[saldoDisponible > (0*dollar)] whileTrue: [ 
			resultado := modelo prompt: promptActual context: contexto tools: self nombresCompletosTools .
			saldoDisponible := saldoDisponible - resultado first .
			respuesta := resultado second .
			self ejecutarTools: resultado third con: respuesta .
			contexto  := contexto , promptActual .
			
			(modelo shouldStopOn: respuesta ) ifTrue: [^self].
			promptActual := respuesta .
		]! !


!AgenticCode methodsFor: 'testing' stamp: 'HAW 23/Nov/2026, 4:08:33 pm (UTC)'!
saldo
	
	^ saldoDisponible ! !


!AgenticCode methodsFor: 'tools' stamp: 'HAW 23/Nov/2026, 5:07:08 pm (UTC)'!
ejecutarTools: unosNombresDeTools con: unaRespuestaDeLLM 

	| nombresCompletosTools |
	unosNombresDeTools ifEmpty: [^self].
	nombresCompletosTools := unosNombresDeTools substringsSeparatedBy: $, .
	
	nombresCompletosTools do: [:unNombreCompletoDeTool | | partes mcp |
			partes := unNombreCompletoDeTool substringsSeparatedBy: $/.
			mcp := mcps detect: [:unMCP | unMCP name = partes first ] ifNone: [nil].
			mcp ifNotNil: [mcp ejecutar: partes second con: unaRespuestaDeLLM ].
		].
	

	! !

!AgenticCode methodsFor: 'tools' stamp: 'HAW 23/Nov/2026, 4:39:15 pm (UTC)'!
nombresCompletosTools
	
	| nombres |
	nombres := OrderedCollection new.
	mcps do: [:unMCP | nombres addAll: unMCP nombresCompleosDeTools ].
	
	^ String streamContents: [:stream |
			nombres 
				do: [:aToolName | stream nextPutAll: aToolName ]
				separatedBy: [ stream nextPut: $,]
		]! !


"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'AgenticCode class' category: '2026-2C-2doParcial'!
AgenticCode class
	instanceVariableNames: ''!

!AgenticCode class methodsFor: 'error description' stamp: 'HAW 23/Nov/2026, 3:55:47 pm (UTC)'!
noPuedeTenerMCPServersRepetidosErrorDescription
	
	^ 'Lo MCP servers deben ser unicos en el contexto del agente'! !

!AgenticCode class methodsFor: 'error description' stamp: 'HAW 23/Nov/2026, 3:52:19 pm (UTC)'!
noPuedeTenerSaldoNegativoErrorDescription
	
	^'El sado debe ser estrictamente positivo'! !


!AgenticCode class methodsFor: 'instance creation' stamp: 'HAW 23/Nov/2026, 5:59:57 pm (UTC)'!
assertNoHayMCPsRepetidos: unoMcpServers

	^ (unoMcpServers collect: [:unMCP | unMCP name]) asSet size = unoMcpServers size ifFalse: [self error: self noPuedeTenerMCPServersRepetidosErrorDescription ]! !

!AgenticCode class methodsFor: 'instance creation' stamp: 'HAW 23/Nov/2026, 5:59:57 pm (UTC)'!
conSaldo: unSaldoDisponible configuradoCon: unoMcpServers usando: unModelo 
	
	self assertNoHayMCPsRepetidos: unoMcpServers.
	
	^self new initializeConSaldo: unSaldoDisponible configuradoCon: unoMcpServers usando: unModelo ! !


!classDefinition: #LLMAdapter category: '2026-2C-2doParcial'!
Object subclass: #LLMAdapter
	instanceVariableNames: 'modelo'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!LLMAdapter methodsFor: 'initialization' stamp: 'HAW 23/Nov/2026, 5:28:14 pm (UTC)'!
initializePara: unModelo 
	
	modelo := unModelo.! !


!LLMAdapter methodsFor: 'testing' stamp: 'HAW 23/Nov/2026, 5:28:20 pm (UTC)'!
shouldStopOn: respuesta

	self subclassResponsibility! !


!LLMAdapter methodsFor: 'prompting' stamp: 'HAW 23/Nov/2026, 5:28:27 pm (UTC)'!
prompt: unPrompt context: unContexto tools: unosNombresDeTools

	self subclassResponsibility! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'LLMAdapter class' category: '2026-2C-2doParcial'!
LLMAdapter class
	instanceVariableNames: ''!

!LLMAdapter class methodsFor: 'instance creation' stamp: 'HAW 23/Nov/2026, 5:55:00 pm (UTC)'!
para: unModelo 
	
	| claseAdaptadore |
	claseAdaptadore := self subclasses detect: [:unaSubclase | unaSubclase adaptaA: unModelo ] ifNone: [self error: 'modelo no soportado' ].
	
	^claseAdaptadore new initializePara: unModelo ! !


!LLMAdapter class methodsFor: 'adapter' stamp: 'HAW 23/Nov/2026, 5:56:56 pm (UTC)'!
adaptaA: unModelo

	self subclassResponsibility! !


!classDefinition: #AffordableLLMAdapter category: '2026-2C-2doParcial'!
LLMAdapter subclass: #AffordableLLMAdapter
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!AffordableLLMAdapter methodsFor: 'prompting' stamp: 'HAW 23/Nov/2026, 5:38:30 pm (UTC)'!
prompt: unPrompt context: unContexto tools: unosNombresDeTools

	| query respuesta |
	query := self queryFor: unPrompt memory: unContexto  tools: unosNombresDeTools .
	
	respuesta := modelo responseOf: query .
	^ Array with:  (respuesta at: #cost)
		with:  (respuesta at: #answer)
		with: (respuesta at: #tools)! !

!AffordableLLMAdapter methodsFor: 'prompting' stamp: 'HAW 23/Nov/2026, 5:31:26 pm (UTC)'!
queryFor: aPrompt memory: aMemory tools: aTools

	^(WriteStream on: String new)
		nextPutAll: aPrompt; newLine;
		nextPutAll: aMemory; newLine;
		nextPutAll: aTools; newLine;
		contents! !


!AffordableLLMAdapter methodsFor: 'testing' stamp: 'HAW 23/Nov/2026, 5:39:04 pm (UTC)'!
shouldStopOn: unaRespuestaDeLLM 
	
	^ modelo hasFinshed: unaRespuestaDeLLM ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'AffordableLLMAdapter class' category: '2026-2C-2doParcial'!
AffordableLLMAdapter class
	instanceVariableNames: ''!

!AffordableLLMAdapter class methodsFor: 'adapter' stamp: 'HAW 23/Nov/2026, 5:56:07 pm (UTC)'!
adaptaA: unModelo 
	
	^ unModelo isMemberOf: AffordableLLM .! !


!classDefinition: #CheapLLMAdapter category: '2026-2C-2doParcial'!
LLMAdapter subclass: #CheapLLMAdapter
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!CheapLLMAdapter methodsFor: 'prompting' stamp: 'HAW 23/Nov/2026, 5:18:57 pm (UTC)'!
prompt: unPrompt context: unContexto tools: unosNombresDeTools 
	
	
	^ modelo prompt: (Array 
		with: unPrompt 
		with: unContexto 
		with: unosNombresDeTools 
		).! !


!CheapLLMAdapter methodsFor: 'testing' stamp: 'HAW 23/Nov/2026, 5:20:41 pm (UTC)'!
shouldStopOn: respuesta 
	
	^ modelo stopsOn: respuesta ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'CheapLLMAdapter class' category: '2026-2C-2doParcial'!
CheapLLMAdapter class
	instanceVariableNames: ''!

!CheapLLMAdapter class methodsFor: 'adapter' stamp: 'HAW 23/Nov/2026, 5:56:27 pm (UTC)'!
adaptaA: unModelo 
	
	^ unModelo isMemberOf: CheapLLM .! !


!classDefinition: #ExpensiveLLMAdapter category: '2026-2C-2doParcial'!
LLMAdapter subclass: #ExpensiveLLMAdapter
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!ExpensiveLLMAdapter methodsFor: 'prompting' stamp: 'HAW 23/Nov/2026, 5:46:39 pm (UTC)'!
prompt: unPrompt context: unContexto tools: unosNombresDeTools 
	
	modelo prompt: unPrompt .
	modelo context: unContexto .
	modelo toolNames: unosNombresDeTools .
	
	modelo run.
	
	^ Array with: modelo nextPromptCost
		with: modelo nextPrompt 
		with: modelo tools ! !


!ExpensiveLLMAdapter methodsFor: 'testing' stamp: 'HAW 23/Nov/2026, 5:47:28 pm (UTC)'!
shouldStopOn: unaRespuesta 
	
	
	^ modelo hasToStopWith: unaRespuesta ! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'ExpensiveLLMAdapter class' category: '2026-2C-2doParcial'!
ExpensiveLLMAdapter class
	instanceVariableNames: ''!

!ExpensiveLLMAdapter class methodsFor: 'adapter' stamp: 'HAW 23/Nov/2026, 5:56:44 pm (UTC)'!
adaptaA: unModelo 
	
	^ unModelo isMemberOf: ExpensiveLLM ! !


!classDefinition: #MCPServer category: '2026-2C-2doParcial'!
Object subclass: #MCPServer
	instanceVariableNames: 'nombre herramientas'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!MCPServer methodsFor: 'initialization' stamp: 'HAW 23/Nov/2026, 3:35:57 pm (UTC)'!
initializeLlamado: unNombre con: unConjuntoDeHerramientas 
	
	nombre := unNombre.
	herramientas := unConjuntoDeHerramientas.! !


!MCPServer methodsFor: 'testing' stamp: 'HAW 23/Nov/2026, 3:47:47 pm (UTC)'!
name

	^ nombre .! !


!MCPServer methodsFor: 'ejecutar' stamp: 'HAW 23/Nov/2026, 3:43:40 pm (UTC)'!
ejecutar: unNombreDeTool con: unaRespuestaDeLLM 
	
	| herramientaAEjecutar |
	herramientaAEjecutar := herramientas detect: [:unaTool | unaTool name = unNombreDeTool ] ifNone: [^self] .
	herramientaAEjecutar ejecutarCon: unaRespuestaDeLLM .! !


!MCPServer methodsFor: 'tools' stamp: 'HAW 23/Nov/2026, 4:36:20 pm (UTC)'!
nombresCompleosDeTools
	
	^ herramientas collect: [:unaTool | nombre ,'/', unaTool name]! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'MCPServer class' category: '2026-2C-2doParcial'!
MCPServer class
	instanceVariableNames: ''!

!MCPServer class methodsFor: 'error description' stamp: 'HAW 23/Nov/2026, 3:28:07 pm (UTC)'!
conjuntoDeHerramientasInvalidoErrorDescription
	
	^'El conjunto de herramientas no puede ser vacio'! !

!MCPServer class methodsFor: 'error description' stamp: 'HAW 23/Nov/2026, 3:26:52 pm (UTC)'!
nombreDeMCPVacioErrorDescription
	
	^ 'El nombre del mcp no puede ser vacio.'! !


!MCPServer class methodsFor: 'instance creation' stamp: 'HAW 23/Nov/2026, 3:31:51 pm (UTC)'!
llamado: unNombre con: unConjuntoDeHerramientas 

	self assertConjuntoDeHerramientasValido: unConjuntoDeHerramientas.
	unNombre ifEmpty: [self error: self nombreDeMCPVacioErrorDescription].
	
	
	
	^self new initializeLlamado: unNombre con: unConjuntoDeHerramientas ! !


!MCPServer class methodsFor: 'asserting' stamp: 'HAW 23/Nov/2026, 3:31:51 pm (UTC)'!
assertConjuntoDeHerramientasValido: unConjuntoDeHerramientas

	unConjuntoDeHerramientas ifEmpty: [self error: self conjuntoDeHerramientasInvalidoErrorDescription ].
	(unConjuntoDeHerramientas collect: [:unaTool | unaTool name]) asSet size = unConjuntoDeHerramientas size ifFalse: [self error: self conjuntoDeHerramientasInvalidoErrorDescription ]! !


!classDefinition: #Tool category: '2026-2C-2doParcial'!
Object subclass: #Tool
	instanceVariableNames: 'nombre accion'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!Tool methodsFor: 'initialization' stamp: 'HAW 23/Nov/2026, 3:18:20 pm (UTC)'!
initializeLlamada: unNombre conAccion: unBloqueDeAccion 
	
	nombre := unNombre.
	accion := unBloqueDeAccion.! !


!Tool methodsFor: 'testing' stamp: 'HAW 23/Nov/2026, 3:21:53 pm (UTC)'!
name
	^ nombre .! !


!Tool methodsFor: 'ejecutar' stamp: 'HAW 23/Nov/2026, 3:18:51 pm (UTC)'!
ejecutarCon: unaRespuestaDeLLM 

	accion value: unaRespuestaDeLLM .
	! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Tool class' category: '2026-2C-2doParcial'!
Tool class
	instanceVariableNames: ''!

!Tool class methodsFor: 'error description' stamp: 'HAW 23/Nov/2026, 3:08:43 pm (UTC)'!
noPuedeTenerNombreVacioErrorDescription
	
	^'El nombre de la herramienta no puede ser vacio'.! !


!Tool class methodsFor: 'instance creation' stamp: 'HAW 23/Nov/2026, 3:17:52 pm (UTC)'!
llamada: unNombre conAccion: unBloqueDeAccion  
	
	unNombre ifEmpty: [self error: self noPuedeTenerNombreVacioErrorDescription ].
	
	^self new initializeLlamada: unNombre conAccion: unBloqueDeAccion ! !


!classDefinition: #AgenticCodeTest category: '2026-2C-2doParcial'!
TestCase subclass: #AgenticCodeTest
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2026-2C-2doParcial'!

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:17:34 pm (UTC)'!
test01ElNombreDeToolNoPuedeSerVacio

	self should:  [Tool llamada: '' conAccion: [:unPrompt | unPrompt]]
	raise:  Error - MessageNotUnderstood 
	withMessageText: Tool noPuedeTenerNombreVacioErrorDescription.! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:19:06 pm (UTC)'!
test02UnaToolEjecutaConRespuestaDeLLM

	| tool respuesta |
	respuesta := 'hola'.
	tool := Tool llamada: 'evaluate' conAccion: [:unPrompt | respuesta := unPrompt ].
	
	tool ejecutarCon: 'chau'.
	
	self assert: respuesta equals: 'chau'.
	
	! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:22:09 pm (UTC)'!
test03LaToolTieneElNombreConLaQueFueCreada

	| tool |

	tool := Tool llamada: 'evaluate' conAccion: [:unPrompt | ​ unPrompt ].
	
	self assert: tool name equals: 'evaluate'
	
	! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:27:25 pm (UTC)'!
test04ElNombreDelMCP_NoPuedeSerVacio
	
	| tool |
	tool := Tool llamada: 'evaluate' conAccion: [:unPrompt | unPrompt ].
	
	self should:  [MCPServer llamado: '' con: {tool }]
	raise: Error - MessageNotUnderstood 
	withMessageText: MCPServer nombreDeMCPVacioErrorDescription.! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:34:22 pm (UTC)'!
test05ElConjuntoDeHerramientasNoPuedeSerVacio

	self should:  [MCPServer llamado: 'Smalltalk' con: {}]
	raise: Error - MessageNotUnderstood 
	withMessageText: MCPServer conjuntoDeHerramientasInvalidoErrorDescription.! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:31:31 pm (UTC)'!
test06ElConjuntoDeHerramientasNoPuedeTenerNombreRepetidos
	
	| tool1 tool2 |
	tool1 := Tool llamada: 'evaluate' conAccion: [:unPrompt | unPrompt ].
	tool2 := Tool llamada: 'evaluate' conAccion: [:unPrompt | unPrompt ].
	
	self should:  [MCPServer llamado: 'Smalltalk' con: {tool1. tool2 }]
	raise: Error - MessageNotUnderstood 
	withMessageText: MCPServer conjuntoDeHerramientasInvalidoErrorDescription .! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:46:30 pm (UTC)'!
test07MCP_PuedeEjecutarUnaHerramientaQueTiene
	
	| tool1 mcp promptRecibido tool2 |
	tool1 := Tool llamada: 'evaluate' conAccion: [:unPrompt | promptRecibido := unPrompt, 'hola' ].
	tool2 := Tool llamada: 'debug' conAccion: [:unPrompt | promptRecibido := unPrompt ].
	mcp := MCPServer llamado: 'Smalltalk' con: {tool1. tool2 }. 
	
	mcp ejecutar: 'debug' con: 'yes'.
	
	self assert: promptRecibido equals: 'yes'.! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:44:16 pm (UTC)'!
test08MCP_NoPuedeEjecutarUnaHerramientaQueNoTiene
	
	| tool mcp promptRecibido |
	tool := Tool llamada: 'noevaluate' conAccion: [:unPrompt | promptRecibido := unPrompt ].
	mcp := MCPServer llamado: 'Smalltalk' con: {tool }. 
	
	mcp ejecutar: 'evaluate' con: 'yes'.
	
	self assert: promptRecibido equals: nil.! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 3:48:10 pm (UTC)'!
test09MCP_TieneElNombreConElQueFueCreado
	
	| tool mcp promptRecibido |
	tool := Tool llamada: 'noevaluate' conAccion: [:unPrompt | promptRecibido := unPrompt ].
	mcp := MCPServer llamado: 'Smalltalk' con: {tool }. 

	
	self assert: mcp name equals: 'Smalltalk'.! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 6:00:59 pm (UTC)'!
test10UnAgenteNoPuedeConsultarSinSaldo
	
	| tool mcp promptRecibido modelo agente |
	tool := Tool llamada: 'noevaluate' conAccion: [:unPrompt | promptRecibido := unPrompt ].
	mcp := MCPServer llamado: 'Smalltalk' con: {tool }. 
	modelo := CheapLLM answers: (Array with: '') toolsToExecute: (Array with: '').
	agente := AgenticCode conSaldo: 0*dollar configuradoCon: {mcp} usando: modelo.
	
	
	agente prompt: 'hola'.
	
	self assert: agente saldo equals: 0*dollar.
	self assert: promptRecibido equals: nil.
! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 6:01:09 pm (UTC)'!
test11UnAgenteNoPuedeTenerMCP_Repetidos
	
	| evaluateTool smalltalkMCP promptRecibido cheapLLM |
	evaluateTool := Tool llamada: 'noevaluate' conAccion: [:unPrompt | promptRecibido := unPrompt ].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool }. 
	cheapLLM := CheapLLM answers: (Array with: '') toolsToExecute: (Array with: '').
	
	self should: [ AgenticCode conSaldo: 100*dollar configuradoCon: {smalltalkMCP. smalltalkMCP} usando: cheapLLM ]  
	raise:  Error - MessageNotUnderstood 
	withMessageText: AgenticCode noPuedeTenerMCPServersRepetidosErrorDescription.! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 4:47:09 pm (UTC)'!
test12AgenteDescuentaElCostoDeUnaConsultaACheapLLM

	| evaluateTool smalltalkMCP cheapLLM agente saldoEsperado tolerancia |
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:unPrompt | self fail].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool}.
	cheapLLM := CheapLLM
		answers: (Array with: '')
		toolsToExecute: (Array with: '').
	agente := AgenticCode
		conSaldo: 100 * dollar
		configuradoCon: {smalltalkMCP}
		usando: cheapLLM.

	agente prompt: 'hola'.

	saldoEsperado := 99.935 * dollar.
	tolerancia := 0.001 * dollar.
	self assert: agente saldo > (saldoEsperado - tolerancia).
	self assert: agente saldo < (saldoEsperado + tolerancia)! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 4:16:32 pm (UTC)'!
test13AgenteDescuentaElCostoDeMultiplesConsultaACheapLLM

	| evaluateTool smalltalkMCP cheapLLM agente saldoEsperado tolerancia |
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:unPrompt | self fail].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool}.
	cheapLLM := CheapLLM
		answers: (Array with: 'hola' with: 'chau' with: '')
		toolsToExecute: (Array with: '' with: '' with: '').
	agente := AgenticCode
		conSaldo: 100 * dollar
		configuradoCon: {smalltalkMCP}
		usando: cheapLLM.

	agente prompt: 'hola'.

	saldoEsperado := 99.775 * dollar.
	tolerancia := 0.001 * dollar.
	self assert: agente saldo > (saldoEsperado - tolerancia).
	self assert: agente saldo < (saldoEsperado + tolerancia)! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 5:10:30 pm (UTC)'!
test14AgenteEjecutaLaToolPedidaConLaRespuestaDelCheapLLM

	| evaluateTool smalltalkMCP cheapLLM agente saldoEsperado tolerancia promptRecibido|
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:unPrompt | promptRecibido := unPrompt ].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool}.
	cheapLLM := CheapLLM
		answers: (Array with: 'chau' with: '')
		toolsToExecute: (Array with: 'Smalltalk/evaluate' with: '' ).
	agente := AgenticCode
		conSaldo: 100 * dollar
		configuradoCon: {smalltalkMCP}
		usando: cheapLLM.

	agente prompt: 'hola'.

	saldoEsperado := 99.86 * dollar.
	tolerancia := 0.001 * dollar.
	self assert: promptRecibido equals: 'chau'.
	self assert: agente saldo > (saldoEsperado - tolerancia).
	self assert: agente saldo < (saldoEsperado + tolerancia)! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 5:10:51 pm (UTC)'!
test15AgenteEjecutaTodasLasToolsPedidasConLaRespuestaDelCheapLLM

	| evaluateTool smalltalkMCP cheapLLM agente saldoEsperado tolerancia promptRecibido contador debugTool |
	contador := 0.
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:unPrompt | promptRecibido := unPrompt ].
	debugTool := Tool llamada: 'debug' conAccion: [:unPrompt | contador :=  contador  + 1].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool. debugTool }.
	cheapLLM := CheapLLM
		answers: (Array with: 'chau' with: '')
		toolsToExecute: (Array with: 'Smalltalk/evaluate,Smalltalk/debug' with: '' ).
	agente := AgenticCode
		conSaldo: 100 * dollar
		configuradoCon: {smalltalkMCP}
		usando: cheapLLM.

	agente prompt: 'hola'.

	saldoEsperado := 99.78 * dollar.
	tolerancia := 0.001 * dollar.
	self assert: promptRecibido equals: 'chau'.
	self assert: contador equals: 1.
	self assert: agente saldo > (saldoEsperado - tolerancia).
	self assert: agente saldo < (saldoEsperado + tolerancia)! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 5:12:16 pm (UTC)'!
test16AgenteEjecutaLaToolDelMCPSolicitadoPorElCheapLLM

	| evaluateTool smalltalkMCP cheapLLM agente saldoEsperado tolerancia promptRecibido debugTool createFile fileSystemMCP |
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:unPrompt | self fail ].
	debugTool := Tool llamada: 'debug' conAccion: [:unPrompt | self fail ].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool. debugTool }.
	createFile := Tool llamada: 'createFile' conAccion: [:unPrompt | promptRecibido := unPrompt ] .
	
	fileSystemMCP := MCPServer llamado: 'FileSystem' con: { createFile }. 
	cheapLLM := CheapLLM
		answers: (Array with: 'chau' with: '')
		toolsToExecute: (Array with: 'FileSystem/createFile' with: '' ).
	agente := AgenticCode
		conSaldo: 0.33 * dollar
		configuradoCon: {smalltalkMCP. fileSystemMCP }
		usando: cheapLLM.

	agente prompt: 'hola'.

	saldoEsperado := 0 * dollar.
	tolerancia := 0.001 * dollar.
	self assert: promptRecibido equals: 'chau'.
	self assert: agente saldo > (saldoEsperado - tolerancia).
	self assert: agente saldo < (saldoEsperado + tolerancia)! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 5:12:52 pm (UTC)'!
test17AgenteDejaDeConsultarCuandoSeAgotaElSaldo

	| evaluateTool smalltalkMCP cheapLLM agente |
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:unPrompt | self fail].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool}.
	cheapLLM := CheapLLM
		answers: (Array with: 'chau' with: '')
		toolsToExecute: (Array with: '' with: '').
	agente := AgenticCode
		conSaldo: 0.05 * dollar
		configuradoCon: {smalltalkMCP}
		usando: cheapLLM.

	agente prompt: 'hola'.

	self assert: agente saldo < (0 * dollar).
	self deny: cheapLLM wereAllAnswersConsumed! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 5:41:43 pm (UTC)'!
test18AgenteCompletaElCicloConAffordableLLM

	| evaluateTool createFileTool smalltalkMCP fileSystemMCP affordableLLM agente
	  respuestasEvaluate respuestasCreateFile saldoEsperado tolerancia |
	respuestasEvaluate := OrderedCollection new.
	respuestasCreateFile := OrderedCollection new.
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:respuesta | respuestasEvaluate add: respuesta].
	createFileTool := Tool llamada: 'createFile'
		conAccion: [:respuesta | respuestasCreateFile add: respuesta].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool}.
	fileSystemMCP := MCPServer llamado: 'FileSystem' con: {createFileTool}.
	affordableLLM := AffordableLLM
		answers: (Array with: 'ir' with: 'stop' with: 'sobrante')
		toolsToExecute: (Array
			with: 'Smalltalk/evaluate,FileSystem/createFile'
			with: ''
			with: '').
	agente := AgenticCode
		conSaldo: 100 * dollar
		configuradoCon: {smalltalkMCP. fileSystemMCP}
		usando: affordableLLM.

	agente prompt: 'hola'.

	self assert: respuestasEvaluate asArray equals: (Array with: 'ir').
	self assert: respuestasCreateFile asArray equals: (Array with: 'ir').
	self deny: affordableLLM wereAllAnswersConsumed.

	saldoEsperado := 99.951 * dollar.
	tolerancia := 0.001 * dollar.
	self assert: agente saldo > (saldoEsperado - tolerancia).
	self assert: agente saldo < (saldoEsperado + tolerancia)! !

!AgenticCodeTest methodsFor: 'tests' stamp: 'HAW 23/Nov/2026, 5:52:19 pm (UTC)'!
test19AgenteCompletaCicloConExpensiveLLM

	| evaluateTool createFileTool smalltalkMCP fileSystemMCP affordableLLM agente
	  respuestasEvaluate respuestasCreateFile saldoEsperado tolerancia |
	respuestasEvaluate := OrderedCollection new.
	respuestasCreateFile := OrderedCollection new.
	evaluateTool := Tool llamada: 'evaluate'
		conAccion: [:respuesta | respuestasEvaluate add: respuesta].
	createFileTool := Tool llamada: 'createFile'
		conAccion: [:respuesta | respuestasCreateFile add: respuesta].
	smalltalkMCP := MCPServer llamado: 'Smalltalk' con: {evaluateTool}.
	fileSystemMCP := MCPServer llamado: 'FileSystem' con: {createFileTool}.
	affordableLLM := ExpensiveLLM 
		answers: (Array with: 'ir' with: nil with: 'sobrante')
		toolsToExecute: (Array
			with: 'Smalltalk/evaluate,FileSystem/createFile'
			with: ''
			with: '').
	agente := AgenticCode
		conSaldo: 100 * dollar
		configuradoCon: {smalltalkMCP. fileSystemMCP}
		usando: affordableLLM.

	agente prompt: 'hola'.

	self assert: respuestasEvaluate asArray equals: (Array with: 'ir').
	self assert: respuestasCreateFile asArray equals: (Array with: 'ir').
	self deny: affordableLLM wereAllAnswersConsumed.

	saldoEsperado := 99.711 * dollar.
	tolerancia := 0.001 * dollar.
	self assert: agente saldo > (saldoEsperado - tolerancia).
	self assert: agente saldo < (saldoEsperado + tolerancia)! !
