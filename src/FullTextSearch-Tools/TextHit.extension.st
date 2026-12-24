Extension { #name : 'TextHit' }

{ #category : '*FullTextSearch-Tools' }
TextHit >> inspectionScore: aBuilder [
	"Show how the score came to be."

	<inspectorPresentationOrder: 1 title: 'Score'>
	^ aBuilder newText
		  text: self explain asString;
		  beNotEditable;
		  yourself
]

{ #category : '*FullTextSearch-Tools' }
TextHit >> inspectionText: aBuilder [
	"Show the text around the words that were found."

	<inspectorPresentationOrder: 0 title: 'Text'>
	^ aBuilder newText
		  text: (self shownTextOfSize: 5000);
		  beNotEditable;
		  yourself
]

{ #category : '*FullTextSearch-Tools' }
TextHit >> shownTextOfSize: anInteger [
	"Answer the excerpt for a window. When it takes too long, say so in its place, as an error would open another window."

	^ [ (self excerptOfSize: anInteger) asText ]
		  on: TextSearchTimeout
		  do: [ :error | error messageText asText ]
]
