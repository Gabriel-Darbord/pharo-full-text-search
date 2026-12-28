"
I say that the words of a language are in a dictionary that is not in the image.

`TextAnalyzer language: 'thai'` signals me when the group `Thai` of the baseline is not loaded. My message names the group.

language: the `TextUnspacedLanguage`.
"
Class {
	#name : 'TextDictionaryError',
	#superclass : 'Error',
	#instVars : [
		'language'
	],
	#category : 'FullTextSearch-Analysis',
	#package : 'FullTextSearch',
	#tag : 'Analysis'
}

{ #category : 'signalling' }
TextDictionaryError class >> signalFor: aLanguage [

	^ self new
		  language: aLanguage;
		  signal
]

{ #category : 'accessing' }
TextDictionaryError >> language [

	^ language
]

{ #category : 'accessing' }
TextDictionaryError >> language: aLanguage [

	language := aLanguage
]

{ #category : 'accessing' }
TextDictionaryError >> messageText [

	^ messageText ifNil: [
			  'The dictionary for {1} is not loaded. Load the group {2} of the baseline of FullTextSearch' format: {
					  language name.
					  language group } ]
]
