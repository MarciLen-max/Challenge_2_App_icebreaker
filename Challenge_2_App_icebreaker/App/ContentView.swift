//
//  File.swift
//  Challenge_2_App_icebreaker
//
//  Created by Mithun Nandhakumar on 12/3/26.
//


import SwiftUI
import Playgrounds

struct ContentView: View {
var body: some View {
ZStack{
LinearGradient(colors: [.home, .home2], startPoint: .top, endPoint: .bottom)
.ignoresSafeArea()

VStack {
Image(.linkdlogo)
.resizable()
.scaledToFit()
.frame(width: 200, height: 75)
Spacer()

Text("Choose a game to play together on one device.")
.font(.subheadline)
.padding()


//Card 1
VStack(spacing: 30) {
Button {
print("Improv tapped")
} label: {
HStack(spacing:16) {


ZStack {
Circle()
.fill(Color(red: 0.95, green: 0.75, blue: 0.3))
.frame(width: 80, height: 80)
Image(systemName: "book.fill")
.font(.system(size: 36))
.foregroundStyle(Color(red: 0.45, green: 0.2, blue: 0.1))
}

VStack(alignment: .leading, spacing: 4)
{
Text("IMPROV STORYTELLING")
.font(.headline)
Text("Create a story toether, one line at a time.")
.font(.subheadline)
HStack {
Spacer()
Image(systemName: "person.3.fill")
Text("3-6")
}
.font(.subheadline)
}
.font(.subheadline)
}
.multilineTextAlignment(.leading)
}
.foregroundStyle(Color(red: 0.4, green: 0.15, blue: 0.1))
.padding()
.background(Color(red: 1.0, green: 0.95, blue: 0.75))
.clipShape(RoundedRectangle(cornerRadius: 20))
.overlay(RoundedRectangle(cornerRadius: 20)
.stroke(Color(red: 0.45, green: 0.2, blue: 0.1),
lineWidth: 3))
}
.padding()

//card2

VStack(spacing: 30) {
Button {
print("LINK'D UP")
} label: {
HStack(spacing:16) {


ZStack {
Circle()
.fill(Color(red: 0.45, green: 0.75, blue: 0.75))
.frame(width: 80, height: 80)
Image(systemName: "atom")
.font(.system(size: 36))
.foregroundStyle(Color(red: 0.15, green: 0.4, blue: 0.4))
}

VStack(alignment: .leading, spacing: 4)
{
Text("LINK'D UP")
.font(.headline)
Text("Break the ice with questions that gradually go deeper.")
.font(.subheadline)
HStack {
Spacer()
Image(systemName: "person.3.fill")
Text("3-6")
}
.font(.subheadline)
}
.font(.subheadline)
}
.multilineTextAlignment(.leading)
}
.foregroundStyle(Color(red: 0.75, green: 0.4, blue: 0.4))
.padding()
.background(Color(red: 0.75, green: 0.92, blue: 0.9))
.clipShape(RoundedRectangle(cornerRadius: 20))
.overlay(RoundedRectangle(cornerRadius: 20)
.stroke(Color(red: 0.15, green: 0.4, blue: 0.4),
lineWidth: 3))
}
.padding()

//card 3

VStack(spacing: 30) {
Button {
print("who said it tapped")
} label: {
HStack(spacing:16) {


ZStack {
Circle()
.fill(Color(red: 0.9, green: 0.55, blue: 0.68))
.frame(width: 80, height: 80)
Image(systemName: "bubble.left.and.bubble.right.fill")
.font(.system(size: 36))
.foregroundStyle(Color(red: 0.55, green: 0.1, blue: 0.68))
}

VStack(alignment: .leading, spacing: 4)
{
Text("WHO SAID IT")
.font(.headline)
Text("Guess who wrote each answer and spot the fake.")
.font(.subheadline)
HStack {
Spacer()
Image(systemName: "person.3.fill")
Text("3-6")
}
.font(.subheadline)
}
.font(.subheadline)
}
.multilineTextAlignment(.leading)
}
.foregroundStyle(Color(red: 0.55, green: 0.1, blue: 0.25))
.padding()
.background(Color(red: 0.97, green: 0.78, blue: 0.85))
.clipShape(RoundedRectangle(cornerRadius: 20))
.overlay(RoundedRectangle(cornerRadius: 20)
.stroke(Color(red: 0.45, green: 0.2, blue: 0.1),
lineWidth: 3))
}
.padding()

//card4
VStack(spacing: 30) {
Button {
print("Common Ground tapped")
} label: {
HStack(spacing:16) {


ZStack {
Circle()
.fill(Color(red: 0.6, green: 0.85, blue: 0.55))
.frame(width: 80, height: 80)
Image(systemName: "circle.grid.cross")
.font(.system(size: 36))
.foregroundStyle(Color(red: 0.15, green: 0.35, blue: 0.2))
}

VStack(alignment: .leading, spacing: 4)
{
Text("COMMON GROUND")
.font(.headline)
Text("Find shared answers, collect symbols, and crack the exit code")
.font(.subheadline)
HStack {
Spacer()
Image(systemName: "person.3.fill")
Text("3-6")

}
.font(.subheadline)
}
.multilineTextAlignment(.leading)
}
.foregroundStyle(Color(red: 0.15, green: 0.35, blue: 0.2))
.padding()
.background(Color(red: 0.85, green: 0.95, blue: 0.8))
.clipShape(RoundedRectangle(cornerRadius: 20))
.overlay(RoundedRectangle(cornerRadius: 20)
.stroke(Color(red: 0.15, green: 0.35, blue: 0.2),
lineWidth: 3))


}
.padding()
}
}
}


}




// Text ("IMPROV\nSTORYTELLING")
// .font(.title2)
// .bold()
// .multilineTextAlignment(.leading)
// Spacer()
// Image(systemName: "book.fill")
// .font(.system(size: 40))
// }
// .foregroundStyle(Color(red:1.0, green:0.92, blue: 0.15))
// .clipShape(RoundedRectangle(cornerRadius:20))
// }
// }

//Text("2+")
//  .foregroundStyle(.red)

// Button {
//
// } label: {
// HStack {
// Text ("Who Said It")
// .font(.title)
// Spacer()
// Text("2+")
// .foregroundStyle(.red)
// }
// .padding()
// }
// .frame(height: 120)
// .background(Color.gray.opacity(0.2))
// .clipShape(RoundedRectangle(cornerRadius: 20))
//
// Button {
//
// } label: {
// HStack {
// Text ("Who Said It")
// .font(.title)
// Spacer()
// Text("2+")
// .foregroundStyle(.red)
// }
// .padding()
// }
// .frame(height: 120)
// .background(Color.gray.opacity(0.2))
// .clipShape(RoundedRectangle(cornerRadius: 20))
//
// Button {
//
// } label: {
// HStack {
// Text ("Who Said It")
// .font(.title)
// Spacer()
// Text("2+")
// .foregroundStyle(.red)
// }
// .padding()
// }
// .frame(height: 120)
// .background(Color.gray.opacity(0.2))
// .clipShape(RoundedRectangle(cornerRadius: 20))
//
// Spacer()
// }
// .padding()
// }
// }
//}
}
#Preview {
ContentView()
}
