import Foundation

struct MemoGame<CardContent> where CardContent: Equatable {
    private(set) var cards: [Card]

    init(numberOfPairsOfCards: Int, cardContentFactory: (Int) -> CardContent) {
        cards = []
        for pairIndex in 0..<max(2, numberOfPairsOfCards) {
            let content = cardContentFactory(pairIndex)
            cards.append(Card(content: content, id: "\(pairIndex)-a"))
            cards.append(Card(content: content, id: "\(pairIndex)-b"))
        }
        cards.shuffle()
    }

    var indexOfTheOneAndOnlyFaceUpCard: Int? {
        get { cards.indices.filter { cards[$0].isFaceUp }.only }
        set {
            cards.indices.forEach { index in
                if !cards[index].isMatched {
                    cards[index].isFaceUp = (newValue == index)
                }
            }
        }
    }

    mutating func choose(_ card: Card) -> ChoiceResult {
        guard let chosenIndex = cards.firstIndex(where: { $0.id == card.id }),
              !cards[chosenIndex].isFaceUp,
              !cards[chosenIndex].isMatched else { return .ignored }

        var result: ChoiceResult = .firstCard
        if let faceUpIndex = indexOfTheOneAndOnlyFaceUpCard {
            if cards[chosenIndex].content == cards[faceUpIndex].content {
                cards[chosenIndex].isMatched = true
                cards[faceUpIndex].isMatched = true
                result = .match
            } else {
                result = cards[chosenIndex].hasBeenSeen ? .repeatMismatch : .mismatch
            }
            cards[chosenIndex].isFaceUp = true
            cards[chosenIndex].hasBeenSeen = true
        } else {
            indexOfTheOneAndOnlyFaceUpCard = chosenIndex
            cards[chosenIndex].hasBeenSeen = true
        }
        return result
    }

    mutating func shuffle() {
        cards.shuffle()
        cards.indices.forEach {
            cards[$0].isFaceUp = false
        }
    }

    mutating func revealAll() {
        cards.indices.forEach { cards[$0].isFaceUp = true }
    }

    mutating func hideUnmatched() {
        cards.indices.forEach {
            if !cards[$0].isMatched { cards[$0].isFaceUp = false }
        }
    }

    struct Card: Equatable, Identifiable {
        var isFaceUp = false
        var isMatched = false
        var hasBeenSeen = false
        let content: CardContent
        let id: String
    }

    enum ChoiceResult {
        case ignored, firstCard, match, mismatch, repeatMismatch
    }
}

extension Array {
    var only: Element? { count == 1 ? first : nil }
}
