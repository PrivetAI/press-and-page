import SwiftUI

struct LibraryView: View {
    @ObservedObject var game: PressGame

    var body: some View {
        ZStack {
            PressTheme.bgDeep.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    PressScreenHeader(title: "Banned Library",
                                      subtitle: "Titles the censors tried to erase")
                        .padding(.top, 8)

                    HStack {
                        Text("\(unlockedCount) of \(bannedBooks.count) recovered")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .foregroundColor(PressTheme.candle)
                        Spacer()
                        Text("milestones unlock books")
                            .font(.system(size: 11, design: .serif)).italic()
                            .foregroundColor(PressTheme.textFaint)
                    }
                    .padding(14)
                    .pressCard()

                    ForEach(bannedBooks, id: \.id) { book in
                        bookRow(book)
                    }
                    Color.clear.frame(height: 12)
                }
                .padding(.horizontal, 16)
            }
        }
        .navigationBarHidden(true)
    }

    private var unlockedCount: Int { game.booksUnlocked.filter { $0 }.count }

    private func bookRow(_ book: BannedBook) -> some View {
        let unlocked = game.booksUnlocked[book.id]
        return HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(unlocked ? PressTheme.bgCardHi : PressTheme.bgDeep)
                    .frame(width: 50, height: 66)
                PressBookIcon(size: 40, color: unlocked ? PressTheme.brass : PressTheme.textFaint)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(unlocked ? book.title : "Lost Title")
                    .font(.system(size: 16, weight: .heavy, design: .serif))
                    .foregroundColor(unlocked ? PressTheme.paper : PressTheme.textFaint)
                if unlocked {
                    Text("by \(book.author)")
                        .font(.system(size: 11.5, design: .serif)).italic()
                        .foregroundColor(PressTheme.candle)
                    Text(book.blurb)
                        .font(.system(size: 12.5, design: .serif))
                        .foregroundColor(PressTheme.textDim)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("Locked")
                        .font(.system(size: 11.5, weight: .bold, design: .serif))
                        .foregroundColor(PressTheme.textFaint)
                    Text(book.requirement)
                        .font(.system(size: 12, design: .serif)).italic()
                        .foregroundColor(PressTheme.textFaint)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(13)
        .pressCard(highlight: false)
        .opacity(unlocked ? 1 : 0.72)
    }
}
