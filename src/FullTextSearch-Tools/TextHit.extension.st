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
		  text: (self excerptOfSize: 5000) asText;
		  beNotEditable;
		  yourself
]
