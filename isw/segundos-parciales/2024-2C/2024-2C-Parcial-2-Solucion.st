!classDefinition: #BoardTranslatorExample category: #'2024-2C-Parcial-2'!
Object subclass: #BoardTranslatorExample
	instanceVariableNames: 'board boardExtent'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!BoardTranslatorExample methodsFor: 'string representation' stamp: 'HAW 22/Nov/2024, 5:38:51 pm (UTC)'!
characterRepresentationOf: anElement
	
	(anElement = #smallPill) ifTrue: [ ^StringPacmanBoard smallPillCharacter ].
	(anElement = #bigPill) ifTrue: [ ^StringPacmanBoard bigPillCharacter ].
	(anElement = #blinky) ifTrue: [ ^StringPacmanBoard blinkyCharacter ].
	(anElement = #clyde) ifTrue: [ ^StringPacmanBoard clydeCharacter ].
	(anElement = #space) ifTrue: [ ^StringPacmanBoard spaceCharacter ].
	(anElement = #wall) ifTrue: [ ^StringPacmanBoard wallCharacter ].
	(anElement = #pacman) ifTrue: [ ^StringPacmanBoard pacmanCharacter ].
	
	self error: 'Unknown pacman element type'! !

!BoardTranslatorExample methodsFor: 'string representation' stamp: 'HAW 22/Nov/2024, 5:45:23 pm (UTC)'!
representationOfRowNumber: y
	
	^String streamContents: [ :rowStream |
		1 to: boardExtent x do: [ :x |
			rowStream nextPut: (self characterRepresentationOf: (board at: x@y))]]! !

!BoardTranslatorExample methodsFor: 'string representation' stamp: 'LL 22/Nov/2024, 1:44:29 pm (UTC)'!
stringRepresentationOfBoard
	
	| rows |
	
	rows := OrderedCollection new.

	1 to: boardExtent y do: [ :y | 
		rows add: (self representationOfRowNumber: y) ].
	
	^rows asArray! !


!BoardTranslatorExample methodsFor: 'string board visiting' stamp: 'LL 22/Nov/2024, 2:42:38 pm (UTC)'!
visitBigPillAt: aPosition 
	
	board at: aPosition put: #bigPill! !

!BoardTranslatorExample methodsFor: 'string board visiting' stamp: 'LL 22/Nov/2024, 2:40:34 pm (UTC)'!
visitBlinkyAt: aPosition 
	
	board at: aPosition put: #blinky! !

!BoardTranslatorExample methodsFor: 'string board visiting' stamp: 'LL 22/Nov/2024, 2:43:04 pm (UTC)'!
visitClydeAt: aPosition 
	
	board at: aPosition put: #clyde! !

!BoardTranslatorExample methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 11:59:24 am (UTC)'!
visitPacmanAt: aPosition 
	
	board at: aPosition put: #pacman! !

!BoardTranslatorExample methodsFor: 'string board visiting' stamp: 'LL 22/Nov/2024, 2:43:22 pm (UTC)'!
visitSmallPillAt: aPosition 
	
	board at: aPosition put: #smallPill! !

!BoardTranslatorExample methodsFor: 'string board visiting' stamp: 'LL 22/Nov/2024, 2:43:30 pm (UTC)'!
visitSpaceAt: aPosition

	board at: aPosition put: #space
	
	! !

!BoardTranslatorExample methodsFor: 'string board visiting' stamp: 'LL 22/Nov/2024, 2:43:35 pm (UTC)'!
visitWallAt: aPosition 
	
	board at: aPosition put: #wall! !


!BoardTranslatorExample methodsFor: 'initialization' stamp: 'HAW 22/Nov/2024, 5:43:18 pm (UTC)'!
initializeOn: aBoard

	board := Dictionary new.
	boardExtent := aBoard extent.
	aBoard visitElementsWith: self! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'BoardTranslatorExample class' category: #'2024-2C-Parcial-2'!
BoardTranslatorExample class
	instanceVariableNames: ''!

!BoardTranslatorExample class methodsFor: 'as yet unclassified' stamp: 'HAW 27/Nov/2026, 7:49:52 pm (UTC)'!
on: aBoard 

	^ self new initializeOn: aBoard randomizingWith: aRandomizer! !


!classDefinition: #PacmanElement category: #'2024-2C-Parcial-2'!
Object subclass: #PacmanElement
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!PacmanElement methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 6:24:04 pm (UTC)'!
isPacman
	
	^ false.! !

!PacmanElement methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 8:24:37 pm (UTC)'!
isPill
	^ false! !

!PacmanElement methodsFor: 'testing' stamp: 'HAW 26/Nov/2026, 1:42:48 pm (UTC)'!
isWall
	
	^ false! !


!PacmanElement methodsFor: 'adding points' stamp: 'HAW 26/Nov/2026, 1:43:07 pm (UTC)'!
affect: aPacmanScore

	^ aPacmanScore + 0.
	! !


!PacmanElement methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 3:22:54 pm (UTC)'!
characterRepresentation

	self subclassResponsibility! !


!PacmanElement methodsFor: 'movement - ghost' stamp: 'Codex 27/Nov/2026, 7:38:00 pm (UTC)'!
ghost: aGhost wantsToMoveIntoIn: aPacmanGame

	^ aPacmanGame moveGhost: aGhost onto: self! !


!PacmanElement methodsFor: 'movement - pacman' stamp: 'Codex 27/Nov/2026, 7:38:00 pm (UTC)'!
pacman: aPacman wantsToMoveIntoIn: aPacmanGame

	^ aPacmanGame movePacman: aPacman onto: self! !


!classDefinition: #BigPill category: #'2024-2C-Parcial-2'!
PacmanElement subclass: #BigPill
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!BigPill methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 3:23:18 pm (UTC)'!
characterRepresentation

	^ StringPacmanBoard bigPillCharacter .! !


!BigPill methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 8:26:59 pm (UTC)'!
isPill

	^ true. ! !


!BigPill methodsFor: 'adding points' stamp: 'HAW 26/Nov/2026, 1:40:41 pm (UTC)'!
affect: aPacmanScore

	^ aPacmanScore + 2.
	! !


!classDefinition: #PacmanActor category: #'2024-2C-Parcial-2'!
PacmanElement subclass: #PacmanActor
	instanceVariableNames: 'position displacement'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!PacmanActor methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 4:06:45 pm (UTC)'!
characterRepresentation

	self subclassResponsibility! !


!PacmanActor methodsFor: 'movement' stamp: 'HAW 26/Nov/2026, 4:38:26 pm (UTC)'!
nextPosition
	
	^ position + displacement .! !

!PacmanActor methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 7:56:42 pm (UTC)'!
startsMovingDown
	
	displacement := 0@1.! !

!PacmanActor methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 7:56:49 pm (UTC)'!
startsMovingLeft
	
	displacement := -1@0.! !

!PacmanActor methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 6:54:52 pm (UTC)'!
startsMovingRight
	
	displacement := 1@0.! !

!PacmanActor methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 7:56:53 pm (UTC)'!
startsMovingUp
	
	displacement := 0@-1.! !

!PacmanActor methodsFor: 'movement' stamp: 'Codex 27/Nov/2026, 7:38:00 pm (UTC)'!
tryToEnter: destination in: aPacmanGame

	self subclassResponsibility! !


!PacmanActor methodsFor: 'position' stamp: 'HAW 26/Nov/2026, 4:57:59 pm (UTC)'!
position
	
	^ position ! !

!PacmanActor methodsFor: 'position' stamp: 'HAW 26/Nov/2026, 4:58:47 pm (UTC)'!
updatePositionTo: aNextPositionToUpdate 
	
	position := aNextPositionToUpdate ! !


!classDefinition: #Ghost category: #'2024-2C-Parcial-2'!
PacmanActor subclass: #Ghost
	instanceVariableNames: 'previousElement characterRepresentation'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!Ghost methodsFor: 'initialization' stamp: 'HAW 27/Nov/2026, 7:12:56 pm (UTC)'!
initializeLocateOf: aPosition on: anElement representatingWith: aCharRepresentation

	position := aPosition .
	characterRepresentation := aCharRepresentation .
	previousElement := anElement .! !


!Ghost methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 4:49:26 pm (UTC)'!
characterRepresentation
	
	^characterRepresentation! !


!Ghost methodsFor: 'accesing' stamp: 'HAW 26/Nov/2026, 5:04:16 pm (UTC)'!
elementUnderneath
	
	^previousElement! !

!Ghost methodsFor: 'accesing' stamp: 'HAW 26/Nov/2026, 5:04:09 pm (UTC)'!
elementUnderneath: anElement 
	
	previousElement := anElement! !


!Ghost methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 6:02:46 pm (UTC)'!
startsMovingRight
	
	displacement := 1@0! !

!Ghost methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 7:36:05 pm (UTC)'!
tryToEnter: aDestinationElement in: aPacmanGame 

	^ aDestinationElement ghost: self wantsToMoveIntoIn: aPacmanGame	
	! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Ghost class' category: #'2024-2C-Parcial-2'!
Ghost class
	instanceVariableNames: ''!

!Ghost class methodsFor: 'instance creation' stamp: 'HAW 27/Nov/2026, 6:02:17 pm (UTC)'!
blinkyLocateAt: aPosition 
	
	^(self locateOf: aPosition on: Space new  representatingWith: StringPacmanBoard blinkyCharacter) startsMovingLeft; yourself .! !

!Ghost class methodsFor: 'instance creation' stamp: 'HAW 27/Nov/2026, 11:17:05 pm (UTC)'!
clydeLocateAt: aPosition 
	
	^ (self locateOf: aPosition on: Space new  representatingWith: StringPacmanBoard clydeCharacter) startsMovingRight ;yourself .! !

!Ghost class methodsFor: 'instance creation' stamp: 'HAW 26/Nov/2026, 4:45:56 pm (UTC)'!
locateOf: aPosition on: anElement representatingWith: aCharRepresentation

	^ self new initializeLocateOf: aPosition on: anElement representatingWith: aCharRepresentation .! !


!classDefinition: #Pacman category: #'2024-2C-Parcial-2'!
PacmanActor subclass: #Pacman
	instanceVariableNames: 'lives initialPosition'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!Pacman methodsFor: 'initialization' stamp: 'HAW 27/Nov/2026, 7:13:16 pm (UTC)'!
initializeLocateAt: aPosition 
	
	position := aPosition.
	initialPosition := aPosition .
	lives := 3.! !


!Pacman methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 7:09:17 pm (UTC)'!
die
	
	lives := lives - 1.
	self startsMovingLeft .
	position := initialPosition .! !

!Pacman methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 7:29:34 pm (UTC)'!
tryToEnter: aDestinationElement in: aPacmanGame 
	
	^ aDestinationElement pacman: self  wantsToMoveIntoIn: aPacmanGame 
	! !


!Pacman methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 1:31:54 pm (UTC)'!
characterRepresentation
	
	^ StringPacmanBoard pacmanCharacter .! !


!Pacman methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 6:23:15 pm (UTC)'!
isPacman
	
	^ true.! !

!Pacman methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 7:14:23 pm (UTC)'!
lives
	
	^lives! !


!Pacman methodsFor: 'movement - ghost' stamp: 'Codex 27/Nov/2026, 7:38:00 pm (UTC)'!
ghost: aGhost wantsToMoveIntoIn: aPacmanGame

	^ aPacmanGame ghostWantsToMoveIntoPacman: aGhost! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'Pacman class' category: #'2024-2C-Parcial-2'!
Pacman class
	instanceVariableNames: ''!

!Pacman class methodsFor: 'instance creation' stamp: 'HAW 27/Nov/2026, 7:14:09 pm (UTC)'!
locateAt: aPosition 

	^(self new initializeLocateAt: aPosition ) startsMovingLeft ; yourself .! !


!classDefinition: #SmallPill category: #'2024-2C-Parcial-2'!
PacmanElement subclass: #SmallPill
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!SmallPill methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 1:36:04 pm (UTC)'!
characterRepresentation
	
	^ StringPacmanBoard smallPillCharacter .! !


!SmallPill methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 8:26:30 pm (UTC)'!
isPill
	^ true. ! !


!SmallPill methodsFor: 'adding points' stamp: 'HAW 26/Nov/2026, 1:39:15 pm (UTC)'!
affect: aPacmanScore 

	^ aPacmanScore + 1.
	! !


!classDefinition: #Space category: #'2024-2C-Parcial-2'!
PacmanElement subclass: #Space
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!Space methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 3:20:11 pm (UTC)'!
characterRepresentation
	
	^ StringPacmanBoard spaceCharacter .! !


!classDefinition: #Wall category: #'2024-2C-Parcial-2'!
PacmanElement subclass: #Wall
	instanceVariableNames: ''
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!Wall methodsFor: 'character representation' stamp: 'HAW 26/Nov/2026, 1:34:05 pm (UTC)'!
characterRepresentation
	
	^ StringPacmanBoard wallCharacter .! !


!Wall methodsFor: 'testing' stamp: 'HAW 26/Nov/2026, 1:35:05 pm (UTC)'!
isWall
	
	^ true.! !


!Wall methodsFor: 'movement - pacman' stamp: 'HAW 27/Nov/2026, 7:31:36 pm (UTC)'!
pacman: aPacman wantsToMoveIntoIn: aPacmanGame 
	
	^ self! !


!Wall methodsFor: 'movement - ghost' stamp: 'HAW 27/Nov/2026, 7:46:49 pm (UTC)'!
ghost: aGhost wantsToMoveIntoIn: aPacmanGame 
	
	^ aPacmanGame ghostWantsToMoveIntoWall: aGhost ! !


!classDefinition: #PacmanGame category: #'2024-2C-Parcial-2'!
Object subclass: #PacmanGame
	instanceVariableNames: 'board boardExtent score pacman ticks blinky clyde random'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!PacmanGame methodsFor: 'string representation' stamp: 'HAW 26/Nov/2026, 3:23:46 pm (UTC)'!
characterRepresentationOf: anElement

	(anElement = #blinky) ifTrue: [ ^StringPacmanBoard blinkyCharacter ].
	(anElement = #clyde) ifTrue: [ ^StringPacmanBoard clydeCharacter ].
	^ anElement characterRepresentation.! !

!PacmanGame methodsFor: 'string representation' stamp: 'HAW 26/Nov/2026, 12:52:29 pm (UTC)'!
representationOfRowNumber: y
	
	^String streamContents: [ :rowStream |
		1 to: boardExtent x do: [ :x |
			rowStream nextPut: (self characterRepresentationOf: (board at: x@y))]]! !

!PacmanGame methodsFor: 'string representation' stamp: 'HAW 26/Nov/2026, 12:52:29 pm (UTC)'!
stringRepresentationOfBoard
	
	| rows |
	
	rows := OrderedCollection new.

	1 to: boardExtent y do: [ :y | 
		rows add: (self representationOfRowNumber: y) ].
	
	^rows asArray! !


!PacmanGame methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 1:39:49 pm (UTC)'!
visitBigPillAt: aPosition 
	
	board at: aPosition put: BigPill new.! !

!PacmanGame methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 4:48:10 pm (UTC)'!
visitBlinkyAt: aPosition 
	
	blinky := Ghost blinkyLocateAt: aPosition .
	board at: aPosition put: blinky .! !

!PacmanGame methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 4:48:27 pm (UTC)'!
visitClydeAt: aPosition 
	
	clyde := Ghost clydeLocateAt: aPosition .
	board at: aPosition put: clyde! !

!PacmanGame methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 1:26:45 pm (UTC)'!
visitPacmanAt: aPosition 
	
	 
	pacman := Pacman locateAt: aPosition.
	board at: aPosition put: pacman ! !

!PacmanGame methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 1:35:31 pm (UTC)'!
visitSmallPillAt: aPosition 
	
	board at: aPosition put: SmallPill new! !

!PacmanGame methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 1:41:11 pm (UTC)'!
visitSpaceAt: aPosition

	board at: aPosition put: Space new.
	
	! !

!PacmanGame methodsFor: 'string board visiting' stamp: 'HAW 26/Nov/2026, 1:33:30 pm (UTC)'!
visitWallAt: aPosition 
	
	board at: aPosition put: Wall new! !


!PacmanGame methodsFor: 'initialization' stamp: 'HAW 27/Nov/2026, 7:50:03 pm (UTC)'!
initializeOn: aBoard randomizingWith: aRandomizer 

	board := Dictionary new.
	boardExtent := aBoard extent.
	random := aRandomizer .
	aBoard visitElementsWith: self.
	score := 0.
	ticks := 0! !


!PacmanGame methodsFor: 'game' stamp: 'HAW 27/Nov/2026, 11:27:41 pm (UTC)'!
tick
	
	(board anySatisfy: [:anElement | anElement isPill]) ifFalse: [self error: self class cannotContinuePlayingWhenNoPillsRemainErrorDescription ].
	(pacman lives) strictlyPositive ifFalse: [self error: self class cannotContinuePlayingWhenPacmanHasNoLivesErrorDescription].
	
	ticks := ticks + 1.
	self tryToMove: pacman.
	ticks >= 4 ifTrue: [ self tryToMove: blinky ].
	ticks >= 5 ifTrue: [ self tryToMove: clyde ]! !


!PacmanGame methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 11:20:36 pm (UTC)'!
isOver
	
	^ self lives = 0.! !

!PacmanGame methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 7:03:17 pm (UTC)'!
lives
	
	^ pacman lives! !

!PacmanGame methodsFor: 'testing' stamp: 'HAW 27/Nov/2026, 6:25:40 pm (UTC)'!
score
	
	^ score ! !


!PacmanGame methodsFor: 'movement - ghost' stamp: 'Codex 27/Nov/2026, 7:38:00 pm (UTC)'!
ghostWantsToMoveIntoPacman: aGhost

	pacman die.
	board at: pacman position put: pacman.
	ticks := 0.
	self moveGhost: aGhost onto: Space new! !

!PacmanGame methodsFor: 'movement - ghost' stamp: 'HAW 27/Nov/2026, 11:17:31 pm (UTC)'!
ghostWantsToMoveIntoWall: aGhost 
	
	| selector |
	selector := random nextInteger: 1.
	
	selector  = 5 ifTrue: [^aGhost startsMovingRight ].
	selector = 4 ifTrue: [^aGhost startsMovingDown].
	selector = 3 ifTrue: [^aGhost startsMovingUp ].
	selector = 2 ifTrue: [^aGhost startsMovingLeft ].
	selector = 1 ifTrue: [^self].
	

	! !

!PacmanGame methodsFor: 'movement - ghost' stamp: 'Codex 27/Nov/2026, 7:38:00 pm (UTC)'!
moveGhost: aGhost onto: aDestination

	| nextPosition |
	nextPosition := aGhost nextPosition.
	board at: aGhost position put: aGhost elementUnderneath.
	aGhost elementUnderneath: aDestination.
	board at: nextPosition put: aGhost.
	aGhost updatePositionTo: nextPosition! !


!PacmanGame methodsFor: 'movement - pacman' stamp: 'HAW 27/Nov/2026, 7:31:19 pm (UTC)'!
movePacman: aPacman onto: aDestination
	
	| nextPosition |
	nextPosition := aPacman nextPosition.
	board at: aPacman position put: Space new.
	board at: nextPosition put: aPacman.
	aPacman updatePositionTo: nextPosition.
	score := aDestination affect: score! !

!PacmanGame methodsFor: 'movement - pacman' stamp: 'HAW 27/Nov/2026, 6:54:27 pm (UTC)'!
startsMovingDown
	
	pacman startsMovingDown! !

!PacmanGame methodsFor: 'movement - pacman' stamp: 'HAW 27/Nov/2026, 6:55:03 pm (UTC)'!
startsMovingLeft
	
	pacman startsMovingLeft.! !

!PacmanGame methodsFor: 'movement - pacman' stamp: 'HAW 27/Nov/2026, 11:17:20 pm (UTC)'!
startsMovingPacmanRight
	
	pacman startsMovingRight.
! !

!PacmanGame methodsFor: 'movement - pacman' stamp: 'HAW 27/Nov/2026, 11:17:13 pm (UTC)'!
startsMovingPacmanUp
	
	pacman startsMovingUp! !


!PacmanGame methodsFor: 'movement' stamp: 'HAW 27/Nov/2026, 7:28:06 pm (UTC)'!
tryToMove: aPacmanActor 

	| destination |
	destination := board at: aPacmanActor nextPosition .
	^ aPacmanActor tryToEnter: destination in: self.
	! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'PacmanGame class' category: #'2024-2C-Parcial-2'!
PacmanGame class
	instanceVariableNames: ''!

!PacmanGame class methodsFor: 'error description' stamp: 'HAW 27/Nov/2026, 11:25:55 pm (UTC)'!
cannotContinuePlayingWhenNoPillsRemainErrorDescription

	^ 'It is not possible to continue if there are no pills.'! !

!PacmanGame class methodsFor: 'error description' stamp: 'HAW 27/Nov/2026, 11:27:41 pm (UTC)'!
cannotContinuePlayingWhenPacmanHasNoLivesErrorDescription

	^ 'Cannot continue playing because Pacman has no lives left.'! !


!PacmanGame class methodsFor: 'instance creation' stamp: 'HAW 27/Nov/2026, 7:49:52 pm (UTC)'!
on: aBoard randomizingWith: aRandomizer 

	^ self new initializeOn: aBoard randomizingWith: aRandomizer! !


!classDefinition: #StringPacmanBoard category: #'2024-2C-Parcial-2'!
Object subclass: #StringPacmanBoard
	instanceVariableNames: 'stringRepresentation'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!StringPacmanBoard methodsFor: 'initialization' stamp: 'HAW 18/Nov/2024, 10:29:26 pm (UTC)'!
initializeRepresentedAs: aStringRepresentation 
	
	stringRepresentation := aStringRepresentation.! !


!StringPacmanBoard methodsFor: 'element character' stamp: 'HAW 20/Nov/2024, 8:23:48 pm (UTC)'!
bigPillCharacter

	^self class bigPillCharacter! !

!StringPacmanBoard methodsFor: 'element character' stamp: 'HAW 20/Nov/2024, 8:24:20 pm (UTC)'!
blinkyCharacter

	^ self class blinkyCharacter ! !

!StringPacmanBoard methodsFor: 'element character' stamp: 'HAW 20/Nov/2024, 8:24:30 pm (UTC)'!
clydeCharacter

	^ self class clydeCharacter ! !

!StringPacmanBoard methodsFor: 'element character' stamp: 'HAW 20/Nov/2024, 8:24:52 pm (UTC)'!
pacmanCharacter

	^ self class pacmanCharacter ! !

!StringPacmanBoard methodsFor: 'element character' stamp: 'HAW 20/Nov/2024, 8:25:15 pm (UTC)'!
smallPillCharacter

	^self class smallPillCharacter ! !

!StringPacmanBoard methodsFor: 'element character' stamp: 'HAW 20/Nov/2024, 8:25:37 pm (UTC)'!
spaceCharacter

	^self class spaceCharacter ! !

!StringPacmanBoard methodsFor: 'element character' stamp: 'HAW 20/Nov/2024, 8:26:00 pm (UTC)'!
wallCharacter

	^self class wallCharacter! !


!StringPacmanBoard methodsFor: 'testing' stamp: 'HAW 20/Nov/2024, 8:20:21 pm (UTC)'!
isBigPill: anElement

	^ anElement = self bigPillCharacter! !

!StringPacmanBoard methodsFor: 'testing' stamp: 'HAW 20/Nov/2024, 8:20:36 pm (UTC)'!
isBlinky: anElement

	^ anElement = self blinkyCharacter! !

!StringPacmanBoard methodsFor: 'testing' stamp: 'HAW 20/Nov/2024, 8:21:09 pm (UTC)'!
isClyde: anElement

	^ anElement = self clydeCharacter! !

!StringPacmanBoard methodsFor: 'testing' stamp: 'HAW 20/Nov/2024, 8:21:17 pm (UTC)'!
isPacman: anElement

	^ anElement = self pacmanCharacter! !

!StringPacmanBoard methodsFor: 'testing' stamp: 'HAW 20/Nov/2024, 8:20:12 pm (UTC)'!
isSmalltPill: anElement

	^ anElement = self smallPillCharacter! !

!StringPacmanBoard methodsFor: 'testing' stamp: 'HAW 20/Nov/2024, 8:21:29 pm (UTC)'!
isSpace: anElement

	^ anElement = self spaceCharacter! !

!StringPacmanBoard methodsFor: 'testing' stamp: 'HAW 20/Nov/2024, 8:20:03 pm (UTC)'!
isWall: anElement

	^ anElement = self wallCharacter! !


!StringPacmanBoard methodsFor: 'visiting' stamp: 'HAW 22/Nov/2024, 5:38:19 pm (UTC)'!
visit: anElement at: position with: aPacmanBoardVisitor

	(self isWall: anElement) ifTrue: [ ^aPacmanBoardVisitor visitWallAt: position ].
	(self isSmalltPill: anElement) ifTrue: [ ^aPacmanBoardVisitor visitSmallPillAt: position ].
	(self isBigPill: anElement) ifTrue: [ ^aPacmanBoardVisitor visitBigPillAt: position ].
	(self isBlinky: anElement) ifTrue: [ ^aPacmanBoardVisitor visitBlinkyAt: position ].
	(self isClyde: anElement) ifTrue: [ ^aPacmanBoardVisitor visitClydeAt: position ].
	(self isPacman: anElement) ifTrue: [ ^aPacmanBoardVisitor visitPacmanAt: position ].
	(self isSpace: anElement) ifTrue: [ ^aPacmanBoardVisitor visitSpaceAt: position ].
	
	"No hay necesidad de generar un error porque no se permite crear un board con caracteres distintos a todos estos - Hernan"! !

!StringPacmanBoard methodsFor: 'visiting' stamp: 'HAW 20/Nov/2024, 8:22:41 pm (UTC)'!
visitElementsWith: aPacmanBoardVisitor

	stringRepresentation withIndexDo: [ :aRow :y |
		aRow withIndexDo: [ :anElement :x | 
			self visit: anElement at: x@y with: aPacmanBoardVisitor.]]! !


!StringPacmanBoard methodsFor: 'extent' stamp: 'HAW 22/Nov/2024, 1:50:10 pm (UTC)'!
extent
	
	"There is always a row and their size is the same to all - Hernan"
	^stringRepresentation first size @ stringRepresentation size! !

"-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- "!

!classDefinition: 'StringPacmanBoard class' category: #'2024-2C-Parcial-2'!
StringPacmanBoard class
	instanceVariableNames: ''!

!StringPacmanBoard class methodsFor: 'instance creation' stamp: 'HAW 22/Nov/2024, 1:48:32 pm (UTC)'!
representedAs: aStringRepresentation 
	
	| elementCharactersCount |
	
	elementCharactersCount := self elementCharacterCountOf: aStringRepresentation.	
	self asserltAllActorsAreIn: elementCharactersCount.
	"If I get here the there is always a row - Hernan"
	self assertAllRowsHaveSameSizeIn: aStringRepresentation.
	
	^self new initializeRepresentedAs: aStringRepresentation 
	! !


!StringPacmanBoard class methodsFor: 'error description' stamp: 'HAW 20/Nov/2024, 7:58:30 pm (UTC)'!
characterIsMissingErrorDescriptionFor: aCharacterName
	
	^aCharacterName, ' is missing'! !

!StringPacmanBoard class methodsFor: 'error description' stamp: 'HAW 20/Nov/2024, 8:39:12 pm (UTC)'!
notAllowCharaterErrorDescriptionFor: aCharacter

	^'Character ', aCharacter asString, ' is not allowed'! !

!StringPacmanBoard class methodsFor: 'error description' stamp: 'HAW 20/Nov/2024, 8:07:31 pm (UTC)'!
rowsMustHaveSameSizeErrorDescription
	
	^'Rows must have same number of columns'! !

!StringPacmanBoard class methodsFor: 'error description' stamp: 'HAW 20/Nov/2024, 7:58:01 pm (UTC)'!
shouldBeUniqueErrorDescriptionFor: aCharacterName
	
	^'There should be only one ', aCharacterName ! !


!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 21/Nov/2024, 11:17:42 pm (UTC)'!
allowedCharacters
	
	^ {
	self pacmanCharacter.
	self blinkyCharacter.
	self clydeCharacter.
	self wallCharacter.
	self bigPillCharacter.
	self smallPillCharacter.
	self spaceCharacter.
	}! !

!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 20/Nov/2024, 8:24:06 pm (UTC)'!
bigPillCharacter
	
	^ $*! !

!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 20/Nov/2024, 7:56:25 pm (UTC)'!
blinkyCharacter
	
	^$B! !

!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 20/Nov/2024, 7:56:42 pm (UTC)'!
clydeCharacter
	
	^$C! !

!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 26/Nov/2026, 11:53:54 am (UTC)'!
pacmanCharacter
	
	^$p! !

!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 20/Nov/2024, 8:25:24 pm (UTC)'!
smallPillCharacter
	
	^ $-! !

!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 20/Nov/2024, 8:25:46 pm (UTC)'!
spaceCharacter
	
	^ $=! !

!StringPacmanBoard class methodsFor: 'elements characters' stamp: 'HAW 20/Nov/2024, 8:26:06 pm (UTC)'!
wallCharacter
	
	^ $#! !


!StringPacmanBoard class methodsFor: 'character names' stamp: 'HAW 20/Nov/2024, 8:02:12 pm (UTC)'!
blinkyName

	^ #blinky! !

!StringPacmanBoard class methodsFor: 'character names' stamp: 'HAW 20/Nov/2024, 8:02:29 pm (UTC)'!
clydeName

	^ #clyde! !

!StringPacmanBoard class methodsFor: 'character names' stamp: 'HAW 20/Nov/2024, 8:02:05 pm (UTC)'!
pacmanName

	^ #pacman! !


!StringPacmanBoard class methodsFor: 'assertions' stamp: 'HAW 21/Nov/2024, 10:59:27 pm (UTC)'!
asserltAllActorsAreIn: elementCharactersCount

	{ self pacmanName. self blinkyName. self clydeName } do: [ :aCharacterName | 
		self assertActorIsCorrect: aCharacterName in: elementCharactersCount ]! !

!StringPacmanBoard class methodsFor: 'assertions' stamp: 'HAW 20/Nov/2024, 8:49:04 pm (UTC)'!
assert: anElementCharacter isAllowed: allowedCharacters

	(allowedCharacters includes: anElementCharacter) ifFalse: [ self error: (self notAllowCharaterErrorDescriptionFor: anElementCharacter) ]! !

!StringPacmanBoard class methodsFor: 'assertions' stamp: 'HAW 20/Nov/2024, 8:48:41 pm (UTC)'!
assertActorIsCorrect: aCharacterName in: elements 
	
	| characterIdentifier |
	
	characterIdentifier := self perform: (aCharacterName, #Character) asSymbol.
	(elements includes: characterIdentifier)
		ifFalse: [ self error: (self characterIsMissingErrorDescriptionFor: aCharacterName) ].
		
	(elements occurrencesOf: characterIdentifier) > 1
		ifTrue: [ self error: (self shouldBeUniqueErrorDescriptionFor: aCharacterName) ].
! !

!StringPacmanBoard class methodsFor: 'assertions' stamp: 'HAW 20/Nov/2024, 8:49:16 pm (UTC)'!
assertAllRowsHaveSameSizeIn: aStringRepresentation

	(aStringRepresentation allSatisfy: [ :aRow | aRow size = aStringRepresentation first size ]) ifFalse: [ 
		self error: self rowsMustHaveSameSizeErrorDescription ]! !

!StringPacmanBoard class methodsFor: 'assertions' stamp: 'HAW 20/Nov/2024, 8:49:30 pm (UTC)'!
elementCharacterCountOf: aStringRepresentation

	| elementCharactersCount allowedCharacters |
	
	elementCharactersCount := Bag new.
	allowedCharacters := self allowedCharacters.
	
	aStringRepresentation do: [ :aRow |
		aRow do: [ :anElementCharacter | 
			self assert: anElementCharacter isAllowed: allowedCharacters.
			elementCharactersCount add: anElementCharacter ]].
	
	^elementCharactersCount ! !


!classDefinition: #PacmanGameTest category: #'2024-2C-Parcial-2'!
TestCase subclass: #PacmanGameTest
	instanceVariableNames: 'nextIntegers'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test01PacmanStartsMovingLeft

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#-BC-#'
	'#-p--#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game tick.
	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#-BC-#'
	'#p=--#'
	'######').! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test02PacmanDoesNotMoveWhenFacingAWall

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#-BC-#'
	'#p---#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game tick.

	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#-BC-#'
	'#p---#'
	'######').
	self assert: game score equals: 0.! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test03AddsOnePointWhenPacmanEatingASmallPill

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#-BC-#'
	'#-p--#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game tick.

	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#-BC-#'
	'#p=--#'
	'######').
	self assert: game score equals: 1.! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test04AddsTwoPointsWhenPacmanEatingABigPill

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#-BC-#'
	'#*p--#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game tick.

	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#-BC-#'
	'#p=--#'
	'######').
	self assert: game score equals: 2.! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test05PacmanCanMoveIntoSpaceAndNotAddsPoints

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#-BC-#'
	'#=p--#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game tick.

	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#-BC-#'
	'#p=--#'
	'######').
	self assert: game score equals: 0.! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:16:29 pm (UTC)'!
test06PacmanCanMoveRight

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#-BC-#'
	'#=p--#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game startsMovingPacmanRight.
	game tick.

	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#-BC-#'
	'#==p-#'
	'######').
	self assert: game score equals: 1.
! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:15:41 pm (UTC)'!
test07PacmanCanMoveUp

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#CB--#'
	'#--p-#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game startsMovingPacmanUp.
	game tick.

	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#CBp-#'
	'#--=-#'
	'######').
	self assert: game score equals: 1.
! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:54:27 pm (UTC)'!
test08PacmanCanMoveDown

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#CBp-#'
	'#----#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game startsMovingDown.
	game tick.

	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#CB=-#'
	'#--p-#'
	'######').
	self assert: game score equals: 1.
! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:15:41 pm (UTC)'!
test09PacmanCanMoveLeftAfterMovingInAnyOtherDirection

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#----#'
	'#-pCB#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game startsMovingPacmanUp.
	game tick.
	game startsMovingLeft.
	game tick.
	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#p=--#'
	'#-=CB#'
	'######').! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:15:41 pm (UTC)'!
test10PacmanCanChangeDirectionAfterMoving

	| board game |
	board := StringPacmanBoard representedAs:#(
	'######'
	'#-BC-#'
	'#-p--#'
	'######').

	game := PacmanGame on: board randomizingWith: self .
	game tick.
	game startsMovingPacmanUp.
	game tick.
	
	self
	assert: game stringRepresentationOfBoard
	equals: #(
	'######'
	'#pBC-#'
	'#==--#'
	'######').! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test11BlinkyStartsMovingLeftAtTheFourTick

	| board game |
	board := StringPacmanBoard representedAs:#(
	    '#######'
	    '#p----#'
	    '#--B--#'
	    '#----C#'
	    '#######').

	game := PacmanGame on: board randomizingWith: self .
	3 timesRepeat: [game tick].
	game tick.
	
	self assert: game stringRepresentationOfBoard equals: #(
	    '#######'
	    '#p----#'
	    '#-B=--#'
	    '#----C#'
	    '#######').! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test12ClydeStartsMovingRightOnTheFifthTick

	| board game |
	board := StringPacmanBoard representedAs:#(
	    '#######'
	    '#p----#'
	    '#--B--#'
	    '#---C-#'
	    '#######').

	game := PacmanGame on: board randomizingWith: self .
	4 timesRepeat: [game tick].
	game tick.
	
	self assert: game stringRepresentationOfBoard equals: #(
	    '#######'
	    '#p----#'
	    '#B-=--#'
	    '#---=C#'
	    '#######').! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test13GhostsLeavePreviousElementWhenMoving

	| board game |
	board := StringPacmanBoard representedAs:#(
	    '#######'
	    '#p----#'
	    '#-=*-B#'
	    '#C----#'
	    '#######').

	game := PacmanGame on: board randomizingWith: self .
	7 timesRepeat: [game tick].
	
	
	self assert: game stringRepresentationOfBoard equals: #(
	    '#######'
	    '#p----#'
	    '#B=*-=#'
	    '#=--C-#'
	    '#######').! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:55:03 pm (UTC)'!
test14GhostsCanEatPacmanAndLoseOneLife

	| board game |
	board := StringPacmanBoard representedAs:#(
	    '#######'
	    '#p----#'
	    '#-B---#'
	    '#--C--#'
	    '#######').

	game := PacmanGame on: board randomizingWith: self .
	game startsMovingDown.
	game tick.
	game startsMovingLeft.
	3 timesRepeat: [game tick].
	
	
	self assert: game stringRepresentationOfBoard equals: #(
	    '#######'
	    '#p----#'
	    '#B=---#'
	    '#--C--#'
	    '#######').
	self assert: game lives equals: 2.! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 8:02:49 pm (UTC)'!
test15GhostTurnsRightWhenItHitsAWallAndRandomizerReturnsFive

	| board game |
	board := StringPacmanBoard representedAs: #(
		'#######'
		'#-----#'
		'#B--C-#'
		'#--p--#'
		'#######').
		
	game := PacmanGame on: board randomizingWith: self. 
	nextIntegers := ReadStream on: #(5).
	
	5 timesRepeat: [game tick].
	
	self assert: game stringRepresentationOfBoard 
	equals: #(
		'#######'
		'#-----#'
		'#=B-=C#'
		'#p==--#'
		'#######')! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 7:55:04 pm (UTC)'!
test16GhostTurnsDownWhenItHitsAWallAndRandomizerReturnsFour

	| board game |
	board := StringPacmanBoard representedAs: #(
		'#######'
		'#-----#'
		'#B---C#'
		'#--p--#'
		'#######').
		
	game := PacmanGame on: board randomizingWith: self. 
	nextIntegers := ReadStream on: #(4).
	
	5 timesRepeat: [game tick].
	
	self assert: game stringRepresentationOfBoard 
	equals: #(
		'#######'
		'#-----#'
		'#=---C#'
		'#B=p--#'
		'#######')! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 8:05:20 pm (UTC)'!
test17GhostTurnsUpWhenItHitsAWallAndRandomizerReturnsThree

	| board game |
	board := StringPacmanBoard representedAs: #(
		'#######'
		'#-----#'
		'#B--C-#'
		'#--p--#'
		'#######').
		
	game := PacmanGame on: board randomizingWith: self. 
	nextIntegers := ReadStream on: #(3).
	
	5 timesRepeat: [game tick].
	
	self assert: game stringRepresentationOfBoard 
	equals: #(
		'#######'
		'#B----#'
		'#=--=C#'
		'#p==--#'
		'#######')! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 8:07:18 pm (UTC)'!
test18GhostTurnsLeftWhenItHitsAWallAndRandomizerReturnsTwo

	| board game |
	board := StringPacmanBoard representedAs: #(
		'#######'
		'#-----#'
		'#B--C-#'
		'#--p--#'
		'#######').
		
	game := PacmanGame on: board randomizingWith: self. 
	nextIntegers := ReadStream on: #(2 3).
	
	5 timesRepeat: [game tick].
	
	self assert: game stringRepresentationOfBoard 
	equals: #(
		'#######'
		'#-----#'
		'#B--=C#'
		'#p==--#'
		'#######')! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 8:15:37 pm (UTC)'!
test19GhostKeepsItsDirectionWhenItHitsAWallAndRandomizerReturnsOne

	| board game |
	board := StringPacmanBoard representedAs: #(
		'#######'
		'#-----#'
		'#B--C-#'
		'#--p--#'
		'#######').
		
	game := PacmanGame on: board randomizingWith: self. 
	nextIntegers := ReadStream on: #(5 1 3).
	
	7 timesRepeat: [game tick].
	
	self assert: game stringRepresentationOfBoard 
	equals: #(
	    '#######'
	    '#-----#'
	    '#=--BC#'
	    '#p==--#'
	    '#######').
	self assert: nextIntegers atEnd .! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:19:33 pm (UTC)'!
test20GameFinishWhenPacmanHasNoLifesLeft

	| board game |

	board := StringPacmanBoard representedAs:#(
		'######'
		'#-B*C#'
		'#-p--#'
		'######').
	
	nextIntegers := ReadStream on: #(4 5 1 1 1).
	game := PacmanGame on: board randomizingWith: self.
	game tick.
	game startsMovingPacmanUp .
	8 timesRepeat: [game tick].
	game startsMovingPacmanRight .
	7 timesRepeat: [game tick].
	
	
	self assert: game isOver.
	self assert: game lives equals: 0.
	self assert: game stringRepresentationOfBoard equals: #(
		'######'
		'#==*C#'
		'#=p=B#'
		'######').
			
	! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:23:41 pm (UTC)'!
test21GameDoesNotEndIfPacmanHasLifesRemaning

	| board game |

	board := StringPacmanBoard representedAs:#(
		'######'
		'#-B*C#'
		'#-p--#'
		'######').
	
	nextIntegers := ReadStream on: #(4 5 1 1 1).
	game := PacmanGame on: board randomizingWith: self.
	game tick.
	game startsMovingPacmanUp .
	8 timesRepeat: [game tick].
	game startsMovingPacmanRight .
	6 timesRepeat: [game tick].
	
	
	self deny: game isOver.
	self assert: game lives equals: 1.
	self assert: game stringRepresentationOfBoard equals: #(
		'######'
		'#==*C#'
		'#==Bp#'
		'######').
			
	! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:25:55 pm (UTC)'!
test22CannotContinuePlayingWhenNoPillsRemain

	| board game |
	board := StringPacmanBoard representedAs: #(
		'####'
		'#*p#'
		'#BC#'
		'####').
		
	game := PacmanGame on: board randomizingWith: self. 
	game tick.
	
	self 
	should: [game tick] 
	raise:  Error - MessageNotUnderstood 
	withExceptionDo: [:anError |
			self assert: anError  messageText equals: PacmanGame cannotContinuePlayingWhenNoPillsRemainErrorDescription.
			self assert: game score equals: 2.
			self assert: game stringRepresentationOfBoard 
			equals: #(
				'####'
				'#p=#'
				'#BC#'
				'####').
		]! !

!PacmanGameTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 11:26:44 pm (UTC)'!
test23CannotContinuePlayingWhenPacmanHasNoLifesLeft


	| board game |

	board := StringPacmanBoard representedAs:#(
		'######'
		'#-B*C#'
		'#-p--#'
		'######').
	
	nextIntegers := ReadStream on: #(4 5 1 1 1).
	game := PacmanGame on: board randomizingWith: self.
	game tick.
	game startsMovingPacmanUp .
	8 timesRepeat: [game tick].
	game startsMovingPacmanRight .
	7 timesRepeat: [game tick].
	
	self assert: game stringRepresentationOfBoard equals: #(
				'######'
				'#==*C#'
				'#=p=B#'
				'######').
	self assert: game isOver.
	self assert: game lives equals: 0.
	
	self should: [game tick]  
	raise:  Error - MessageNotUnderstood 
	withExceptionDo: [:anError |
			self assert: anError messageText equals: PacmanGame cannotContinuePlayingWhenPacmanHasNoLivesErrorDescription.
			self assert: game isOver.
			self assert: game lives equals: 0.
			self assert: game stringRepresentationOfBoard equals: #(
				'######'
				'#==*C#'
				'#=p=B#'
				'######').
		].! !


!PacmanGameTest methodsFor: 'random simulation' stamp: 'HAW 27/Nov/2026, 7:51:08 pm (UTC)'!
nextInteger: aLimit

	^ nextIntegers next.! !


!classDefinition: #StringPacmanBoardTest category: #'2024-2C-Parcial-2'!
TestCase subclass: #StringPacmanBoardTest
	instanceVariableNames: 'visitedElements'
	classVariableNames: ''
	poolDictionaries: ''
	category: '2024-2C-Parcial-2'!

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:48:10 pm (UTC)'!
test01CannotCreateABoardWithoutThePacman

	self 
		should: [ StringPacmanBoard representedAs: #('BC') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: (StringPacmanBoard characterIsMissingErrorDescriptionFor: StringPacmanBoard pacmanName)
		! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:48:10 pm (UTC)'!
test02CannotCreateABoardWithMoreThanOnePacman

	self 
		should: [ StringPacmanBoard representedAs: #('BCpp') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: (StringPacmanBoard shouldBeUniqueErrorDescriptionFor: StringPacmanBoard pacmanName)
		! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:48:10 pm (UTC)'!
test03CannotCreateABoardWithoutBlinky

	self 
		should: [ StringPacmanBoard representedAs: #('pC') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: (StringPacmanBoard characterIsMissingErrorDescriptionFor: StringPacmanBoard blinkyName)! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 5:32:55 pm (UTC)'!
test04CannotCreateABoardWithMoreThanOneBlinky

	self 
		should: [ StringPacmanBoard representedAs: #('pBBC') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: (StringPacmanBoard shouldBeUniqueErrorDescriptionFor: StringPacmanBoard blinkyName)! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:50:33 pm (UTC)'!
test05CannotCreateABoardWithoutClyde

	self 
		should: [ StringPacmanBoard representedAs: #('pB') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: (StringPacmanBoard characterIsMissingErrorDescriptionFor: StringPacmanBoard clydeName)! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:50:40 pm (UTC)'!
test06CannotCreateABoardWithMoreThanOneClyde

	self 
		should: [ StringPacmanBoard representedAs: #('pBCC') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: (StringPacmanBoard shouldBeUniqueErrorDescriptionFor: StringPacmanBoard clydeName)! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:50:49 pm (UTC)'!
test07AllRowsHaveSameSize

	self 
		should: [ StringPacmanBoard representedAs: #('pBC' '') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: StringPacmanBoard rowsMustHaveSameSizeErrorDescription! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:51:00 pm (UTC)'!
test08VisitElementsWithRightPosition

	| board |
	
	visitedElements := Dictionary new.
	
	board := StringPacmanBoard representedAs: #('pBC#-*=').
	board visitElementsWith: self.
	
	self assert: (visitedElements at: #pacman) equals: 1@1.
	self assert: (visitedElements at: #blinky) equals: 2@1.
	self assert: (visitedElements at: #clyde) equals: 3@1.
	self assert: (visitedElements at: #wall) equals: 4@1.
	self assert: (visitedElements at: #smallPill) equals: 5@1.
	self assert: (visitedElements at: #bigPill) equals: 6@1.
	self assert: (visitedElements at: #space) equals: 7@1.
	self assert: visitedElements size equals: 7
	
	
	! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 22/Nov/2024, 1:51:11 pm (UTC)'!
test09InvalidCharactersAreNotAllowed

	self 
		should: [ StringPacmanBoard representedAs: #('pBCx') ]
		raise: Error - MessageNotUnderstood 
		withMessageText: (StringPacmanBoard notAllowCharaterErrorDescriptionFor: $x)! !

!StringPacmanBoardTest methodsFor: 'tests' stamp: 'HAW 27/Nov/2026, 6:41:21 pm (UTC)'!
test10BoardTranslationExample
"
	HACER PASAR ESTE TEST ANTES DE COMENZAR: falla porque en la posicion del pacman (p) pone un string en vez de #pacman
"
	| board translator |
	
	board := StringPacmanBoard representedAs:#(
'######'
'#-BC-#'
'#-p=-#'
'######').

	translator := BoardTranslatorExample on: board.
	
	self assert: translator stringRepresentationOfBoard equals: #(
'######'
'#-BC-#'
'#-p=-#'
'######').
! !


!StringPacmanBoardTest methodsFor: 'visiting board elements' stamp: 'HAW 20/Nov/2024, 8:16:25 pm (UTC)'!
visitBigPillAt: position 
	
	visitedElements at: #bigPill put: position ! !

!StringPacmanBoardTest methodsFor: 'visiting board elements' stamp: 'HAW 20/Nov/2024, 8:15:27 pm (UTC)'!
visitBlinkyAt: position 
	
	visitedElements at: #blinky put: position ! !

!StringPacmanBoardTest methodsFor: 'visiting board elements' stamp: 'HAW 20/Nov/2024, 8:15:56 pm (UTC)'!
visitClydeAt: position 
	
	visitedElements at: #clyde put: position ! !

!StringPacmanBoardTest methodsFor: 'visiting board elements' stamp: 'HAW 20/Nov/2024, 8:15:10 pm (UTC)'!
visitPacmanAt: position 
	
	visitedElements at: #pacman put: position ! !

!StringPacmanBoardTest methodsFor: 'visiting board elements' stamp: 'HAW 20/Nov/2024, 8:16:14 pm (UTC)'!
visitSmallPillAt: position 
	
	visitedElements at: #smallPill put: position ! !

!StringPacmanBoardTest methodsFor: 'visiting board elements' stamp: 'HAW 20/Nov/2024, 8:17:12 pm (UTC)'!
visitSpaceAt: position 
	
	visitedElements at: #space put: position ! !

!StringPacmanBoardTest methodsFor: 'visiting board elements' stamp: 'HAW 20/Nov/2024, 8:16:05 pm (UTC)'!
visitWallAt: position 
	
	visitedElements at: #wall put: position ! !
