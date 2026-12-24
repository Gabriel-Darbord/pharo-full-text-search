"
I know the directories of the checks. `checks/download.py` fills the one, and the programs in `checks` read the other.

The checks are test classes. They take minutes, need files that are downloaded, and are not in the group Tests of the baseline. The page `docs/checks.md` says how to run them.
"
Class {
	#name : 'FullTextSearchChecks',
	#superclass : 'Object',
	#category : 'FullTextSearch-Checks-Support',
	#package : 'FullTextSearch-Checks',
	#tag : 'Support'
}

{ #category : 'accessing' }
FullTextSearchChecks class >> download: aString [
	"Answer the directory with that name, which has to be there: a check without its files must not pass."

	| directory |
	directory := self downloads / aString.
	directory exists ifFalse: [
			self error:
				(String streamContents: [ :stream | stream << 'There is no directory ' << directory pathString << '. Run checks/download.py' ]) ].
	^ directory
]

{ #category : 'accessing' }
FullTextSearchChecks class >> downloads [

	^ FullTextSearchFiles repositoryDirectory / 'checks' / 'downloads'
]

{ #category : 'accessing' }
FullTextSearchChecks class >> results [

	^ (FullTextSearchFiles repositoryDirectory / 'checks' / 'results')
		  ensureCreateDirectory;
		  yourself
]
