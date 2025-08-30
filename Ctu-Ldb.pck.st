'From Cuis7.0 [latest update: #6452] on 29 September 2024 at 2:34:49 pm'!
'Description '!
!provides: 'Ctu-Ldb' 1 72!
!requires: 'Regex-Core' 1 6 nil!
SystemOrganization addCategory: #'Ctu-Ldb'!


!classDefinition: #LdbTest category: #'Ctu-Ldb'!
TestCase subclass: #LdbTest
	instanceVariableNames: 'testFileName'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'Ctu-Ldb'!
!classDefinition: 'LdbTest class' category: #'Ctu-Ldb'!
LdbTest class
	instanceVariableNames: ''!

!classDefinition: #Ldb category: #'Ctu-Ldb'!
Object subclass: #Ldb
	instanceVariableNames: 'writeFunction fileName readFunction selectFunction limit'
	classVariableNames: 'CREATE DELETE UPDATE'
	poolDictionaries: ''
	category: 'Ctu-Ldb'!
!classDefinition: 'Ldb class' category: #'Ctu-Ldb'!
Ldb class
	instanceVariableNames: ''!


!Ldb commentStamp: '<historical>' prior: 0!
I'm a non-sql lightweight database implementation. Every record needs to have an 'id' and an 'operation' field.!

!LdbTest methodsFor: 'initialization' stamp: 'Ctu 8/29/2022 17:44:48'!
setUp
	testFileName _ 'myldbtestfile.dat'.
	testFileName asFileEntry < ''.! !

!LdbTest methodsFor: 'private' stamp: 'ct 9/24/2022 19:26:56'!
createReadFunction
	^[:record | 
		| dict rex |
		dict _ Dictionary new.
		rex _ '#id\: ([0-9]+) #operation\: ([A-Z]) #name\: ([a-zA-Z0-9 ]+) #age\: ([0-9]+) #end' asRegex.		
		rex search: record.
		dict at: 'id' put: (rex subexpression: 2).
		dict at: 'operation' put: (rex subexpression: 3).
		dict at: 'name' put: (rex subexpression: 4).
		dict at: 'age' put: (rex subexpression: 5).
		dict.
	].! !

!LdbTest methodsFor: 'private' stamp: 'ct 9/28/2024 18:35:53'!
createWriteFunction
	 ^[ :record |
		'#id: ', ((record at: 'id') asString), ' #operation: ', (record at: 'operation'), 
		' #name: ', (record at: 'name'), ' #age: ', ((record at: 'age') asString), ' #end', 
		((Character codePoint: 10) asString).
	 ].! !

!LdbTest methodsFor: 'cases' stamp: 'ct 9/28/2024 19:25:28'!
testDeleteAllMultipleRecords
"
	LdbTest run: #testDeleteAllMultipleRecords.
"
	| ldb myData |
	
	"given"
	self setUp.
	
	myData := Set new.	
	myData 
		add: (Dictionary with: 'name'->'Name1' with: 'age'->25);
		add: (Dictionary with: 'name'->'Name2' with: 'age'->30);
		add: (Dictionary with: 'name'->'Name3' with: 'age'->34);
		add: (Dictionary with: 'name'->'Name4' with: 'age'->40);
		add: (Dictionary with: 'name'->'Name5' with: 'age'->53);
		add: (Dictionary with: 'name'->'Name6' with: 'age'->57);
		add: (Dictionary with: 'name'->'Name7' with: 'age'->72).
		
	ldb := Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction; 
            readFunction: self createReadFunction;     
	    createAll: myData.

	"when"
	[
		| deleteData |
		deleteData := ldb select: [ :r | ((r at: 'age') asNumber) > 30]; readAll.
		ldb deselect.
		ldb deleteAll: deleteData.
	] value.

	"then"
	[
		| readData |
		readData := ldb readAll.

		self assert: 2 equals: (readData size).
	] value.! !

!LdbTest methodsFor: 'cases' stamp: 'tc 10/15/2022 15:51:42'!
testLimit
"
	LdbTest run: #testLimit.
"
	| ldb myData limitedData |
	
	"given"
	self setUp.
	
	myData _ Set new.	
	myData 
		add: (Dictionary with: 'name'->'Name1' with: 'age'->25);
		add: (Dictionary with: 'name'->'Name2' with: 'age'->30);
		add: (Dictionary with: 'name'->'Name3' with: 'age'->34);
		add: (Dictionary with: 'name'->'Name4' with: 'age'->40);
		add: (Dictionary with: 'name'->'Name5' with: 'age'->53);
		add: (Dictionary with: 'name'->'Name6' with: 'age'->57);
		add: (Dictionary with: 'name'->'Name7' with: 'age'->72).
		
	ldb _ Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction; 
            readFunction: self createReadFunction;     
	    createAll: myData.

	"when"
	limitedData _ ldb limit: 5; readAll.
	
	"then"
	self assert: 5 equals: (limitedData size).
! !

!LdbTest methodsFor: 'cases' stamp: 'ct 9/28/2024 19:27:31'!
testReadAll
"
	LdbTest run: #testReadAll.
"
	| ldb myDict myData readData |
	
	"given"
	self setUp.
	myDict := Dictionary new.
	myDict at: 'name' put: 'Albert Wass'.
	myDict at: 'age' put: 40.
	
	myData := Set new.
	myData add: myDict.
	
	ldb := Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction;
           createAll: myData.

	"then"
	readData := ldb readFunction: self createReadFunction; 
	     readAll.

	"
	self assert: 'Albert Wass' equals: (
	           ((readData select: [:d | ((d at: 'age') = '40')]) asArray at: 1) at: 'name'
	).
	"
	self assert: 'Albert Wass' equals: (
		(Ldb data: readData where: 'age' equals: '40') at: 'name'
	).! !

!LdbTest methodsFor: 'cases' stamp: 'ct 10/2/2022 04:31:46'!
testReadAllMultipleRecords
"
	LdbTest run: #testReadAllMultipleRecords.
"
	| ldb myData |
	
	"given"
	self setUp.
	
	myData _ Set new.	
	myData 
		add: (Dictionary with: 'name'->'Name1' with: 'age'->25);
		add: (Dictionary with: 'name'->'Name2' with: 'age'->35);
		add: (Dictionary with: 'name'->'Name3' with: 'age'->46).
	
	ldb _ Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction; 
            readFunction: self createReadFunction;     
	    createAll: myData.

	"then"
	[
		| readData |
		readData _ ldb readAll.

		self assert: '3' equals: (
			(Ldb data: readData where: 'name' equals: 'Name3') at: 'id'
		).
	] value.! !

!LdbTest methodsFor: 'cases' stamp: 'tc 10/15/2022 16:01:41'!
testSelect
"
	LdbTest run: #testSelect.
"
	| ldb myData |
	
	"given"
	self setUp.
	
	myData _ Set new.	
	myData 
		add: (Dictionary with: 'name'->'Name1' with: 'age'->25);
		add: (Dictionary with: 'name'->'Name2' with: 'age'->35);
		add: (Dictionary with: 'name'->'Name3' with: 'age'->46);
		add: (Dictionary with: 'name'->'Name4' with: 'age'->65);
		add: (Dictionary with: 'name'->'Name5' with: 'age'->70);
		add: (Dictionary with: 'name'->'Name6' with: 'age'->72).
	
	ldb _ Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction; 
            readFunction: self createReadFunction;     
	    createAll: myData.

	"then"
	[
		| readData |
		readData _ ldb select: [ :r | ((r at: 'age') asNumber) >= 65]; readAll.

		self assert: 3 equals: (readData size).
	] value.! !

!LdbTest methodsFor: 'cases' stamp: 'ct 10/1/2022 17:09:04'!
testSimpleWriteAll
"
	LdbTest run: #testSimpleWriteAll.
"
	| ldb myDict myData resultStream line |
	
	"given"
	self setUp.
	myDict _ Dictionary new.
	myDict at: 'name' put: 'John'.
	myDict at: 'age' put: 29.
	
	myData _ Set new.
	myData add: myDict.
	
	"when"
	ldb _ Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction;
	    readFunction: self createReadFunction;
           createAll: myData.

	"then"
	resultStream _ testFileName asFileEntry readStream.
	line _ resultStream nextLine.
	resultStream close.
	
	self assert: '#id: 1 #operation: C #name: John #age: 29 #end' equals: line.		
! !

!LdbTest methodsFor: 'cases' stamp: 'ct 10/1/2022 17:05:20'!
testUpdate
"
	LdbTest run: #testUpdate.
"
	| ldb myDict myData |
	
	"given"
	self setUp.
	myDict _ Dictionary new.
	myDict at: 'name' put: 'John'.
	myDict at: 'age' put: 29.
	
	myData _ Set new.
	myData add: myDict.
	
	ldb _ Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction;
	    readFunction: self createReadFunction;
           createAll: myData.

	"when"
	myDict at: 'age' put: 30.
	ldb update: myDict.

	"then"
	[
		| readData |
		
		readData _ ldb readAll.
		self assert: '30' equals: ((Ldb data: readData where: 'name' equals: 'John') at: 'age').
	] value.
! !

!LdbTest methodsFor: 'cases' stamp: 'ct 10/2/2022 04:34:42'!
testUpdateAllMultipleRecords
"
	LdbTest run: #testUpdateAllMultipleRecords.
"
	| ldb myData |
	
	"given"
	self setUp.
	
	myData _ Set new.	
	myData 
		add: (Dictionary with: 'name'->'Name1' with: 'age'->25);
		add: (Dictionary with: 'name'->'Name2' with: 'age'->70);
		add: (Dictionary with: 'name'->'Name3' with: 'age'->72).
		
	ldb _ Ldb new. 
	ldb file: testFileName;
	    writeFunction: self createWriteFunction; 
            readFunction: self createReadFunction;     
	    createAll: myData.

	"when"
	[
		| readData |
		readData _ ldb readAll.
		readData do: [ :d |
			d at: 'age' put: 65.
		].

		ldb updateAll: readData.
	] value.

	"then"
	[
		| readData |
		readData _ ldb readAll.

		1 to: 3 do: [ :i |
			self assert: '65' equals: (
				(Ldb data: readData where: 'name' equals: ('Name', (i asString))) at: 'age'
			).
		].
	] value.! !

!Ldb methodsFor: 'initialization' stamp: 'Ctu 9/17/2022 10:12:47'!
file: aFileName
	fileName _ aFileName.! !

!Ldb methodsFor: 'initialization' stamp: 'tc 10/15/2022 15:45:01'!
initialize
	selectFunction _ nil.
	limit _ nil.
! !

!Ldb methodsFor: 'private' stamp: 'tc 10/15/2022 16:04:04'!
addToResultIfNotLimited: aSetOfDict readDict: readDict

	(limit isNil) ifTrue: [
		aSetOfDict add: (readDict).
	] ifFalse: [
		(aSetOfDict size < limit) ifTrue: [
			aSetOfDict add: (readDict).
		].
	].! !

!Ldb methodsFor: 'private' stamp: 'tc 10/9/2022 08:55:36'!
createOne: aDict nextId: nextId
	self writeOne: aDict nextId: nextId operation: CREATE.! !

!Ldb methodsFor: 'private' stamp: 'tc 10/9/2022 08:51:36'!
readUpdateOrDelete: aSetOfDict line: aDict			
	(((aDict at: 'operation') = UPDATE) or: (aDict at: 'operation') = DELETE) ifTrue: [
		| existingRecords |
	
		existingRecords _ (aSetOfDict select: [:d | 
			(d at: 'id') = (aDict at: 'id')
		]).

		(existingRecords isEmpty) ifFalse: [
			aSetOfDict removeAll: existingRecords.
		].
	].
	! !

!Ldb methodsFor: 'private' stamp: 'tc 10/9/2022 08:57:01'!
selectFromRead: aSetOfDict line: aDict
	| result |

	(selectFunction isNil) ifFalse: [
		result _ (selectFunction value: aDict).
	] ifTrue: [
		result _ true.
	].

	^result.! !

!Ldb methodsFor: 'private' stamp: 'tc 10/9/2022 08:55:36'!
writeOne: aDict nextId: nextId operation: operation
	| appender |

	aDict at: 'id' put: nextId.
	aDict at: 'operation' put: operation.
	
	"write out"
	appender _ fileName asFileEntry appendStream.
	appender nextPutAll: (writeFunction value: aDict).
	appender close.! !

!Ldb methodsFor: 'writeFunction: | readFunction: | select: | limit:' stamp: 'ct 10/1/2022 17:04:13'!
createAll: aSetOfDict
	| nextId |
	
	nextId _ (self findMaxId) + 1.
	
	aSetOfDict do: [ :dict | 
		self createOne: dict nextId: nextId.
		nextId _ nextId + 1.
	].! !

!Ldb methodsFor: 'writeFunction: | readFunction: | select: | limit:' stamp: 'tc 10/9/2022 08:55:36'!
delete: aDict
	self writeOne: aDict nextId: (aDict at: 'id') operation: DELETE.! !

!Ldb methodsFor: 'writeFunction: | readFunction: | select: | limit:' stamp: 'tc 10/4/2022 19:45:25'!
deleteAll: aSetOfDict	
	aSetOfDict do: [ :dict | 
		self delete: dict.
	].! !

!Ldb methodsFor: 'writeFunction: | readFunction: | select: | limit:' stamp: 'tc 2/4/2023 21:46:05'!
findMaxId
	| readStream readValue max |

	readValue _ Dictionary new.
	readValue add: 'id' -> 0.
	max _ 0.
	
	readStream _ fileName asFileEntry readStream.
	
	[readStream atEnd] whileFalse: [
		| line |
		line _ readStream nextLine.
		readValue _ readFunction value: line.
		((readValue at: 'operation') = CREATE) ifTrue: [
			max _ (readValue at: 'id') asNumber.
		].
	].
	
	readStream close.

	^max.! !

!Ldb methodsFor: 'writeFunction: | readFunction: | select: | limit:' stamp: 'tc 10/15/2022 16:06:33'!
readAll
	| aSetOfDict readStream |
	
	aSetOfDict _ Set new.
	readStream _ fileName asFileEntry readStream.
	
	[readStream atEnd] whileFalse: [
		| line readDict |
		line _ readStream nextLine.
		readDict _ readFunction value: line.
		
		self readUpdateOrDelete: aSetOfDict line: readDict.		
		(self selectFromRead: aSetOfDict line: readDict) ifTrue: [
			((readDict at: 'operation') = DELETE) ifFalse: [
				self addToResultIfNotLimited: aSetOfDict readDict: readDict.
			].
		].
	].
	
	readStream close.
	
	^aSetOfDict.! !

!Ldb methodsFor: 'writeFunction: | readFunction: | select: | limit:' stamp: 'tc 10/9/2022 08:55:36'!
update: aDict
	self writeOne: aDict nextId: (aDict at: 'id') operation: UPDATE.! !

!Ldb methodsFor: 'writeFunction: | readFunction: | select: | limit:' stamp: 'ct 10/2/2022 03:29:27'!
updateAll: aSetOfDict	
	aSetOfDict do: [ :dict | 
		self update: dict.
	].! !

!Ldb methodsFor: 'file:' stamp: 'tc 10/15/2022 15:58:41'!
limit: aNumber
	"I'll limit the count of the returning data. I'm valid only in case of readAll."
	limit _ aNumber.! !

!Ldb methodsFor: 'file:' stamp: 'Ctu 8/29/2022 18:51:08'!
readFunction: aFunction
	readFunction _ aFunction.! !

!Ldb methodsFor: 'file:' stamp: 'tc 10/15/2022 16:00:23'!
select: aFunction
	"I'll put only those records into the result which my parameter (function) is true on"
	selectFunction _ aFunction.! !

!Ldb methodsFor: 'file:' stamp: 'Ctu 8/25/2022 17:10:32'!
writeFunction: aFunction
	writeFunction _ aFunction.! !

!Ldb methodsFor: 'readAll: | updateAll: | DeleteAll' stamp: 'tc 10/8/2022 15:33:35'!
deselect
	selectFunction _ nil.! !

!Ldb class methodsFor: 'initialization' stamp: 'tc 10/4/2022 19:44:01'!
initialize
	CREATE _ 'C'.
	UPDATE _ 'U'.
	DELETE _ 'D'.! !

!Ldb class methodsFor: 'utility' stamp: 'Ctu 9/13/2022 17:14:24'!
data: readSetOfDict where: aKey equals: aValue
	"I send back a dict where the key is equal to the value"
	^(readSetOfDict select: [:d | ((d at: aKey) = aValue)]) asArray at: 1.! !
Ldb initialize!
