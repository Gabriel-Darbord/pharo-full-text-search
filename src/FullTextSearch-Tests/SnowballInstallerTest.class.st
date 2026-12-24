Class {
	#name : 'SnowballInstallerTest',
	#superclass : 'TestCase',
	#category : 'FullTextSearch-Tests-Tests',
	#package : 'FullTextSearch-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
SnowballInstallerTest >> assertMethodsOf: aClass are: sources [
	"The blanks do not count: a version of Pharo can format the code in its own way."

	self assertCollection: aClass selectors hasSameElements: sources keys.
	sources keysAndValuesDo: [ :selector :source |
		self assert: aClass name -> (aClass >> selector) ast equals: aClass name -> (aClass compiler parse: source) ]
]

{ #category : 'running' }
SnowballInstallerTest >> installer [

	^ SnowballInstaller on: FullTextSearchFiles dataDirectory
]

{ #category : 'tests' }
SnowballInstallerTest >> testMethodsAreThoseOfThePrograms [
	"Nobody changed a program without the translation, or a method by hand."

	| names |
	names := self installer algorithmNames.
	self assert: names equals: SnowballStemmer languageNames.
	names do: [ :each |
			| translator class |
			translator := self installer translatorFor: each.
			class := SnowballStemmer classForLanguage: each.
			self assert: class slotNames asArray equals: translator variableNames asArray.
			self assertMethodsOf: class are: translator methodSources.
			self assertMethodsOf: class class are: (self installer classMethodSourcesFor: translator) ]
]

{ #category : 'tests' }
SnowballInstallerTest >> testVersion [

	self assert:
		((FullTextSearchFiles dataDirectory / 'README.md') contents includesSubstring: 'v' , SnowballStemmer snowballVersion)
]
