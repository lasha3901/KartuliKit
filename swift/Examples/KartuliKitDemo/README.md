# KartuliKit Demo

A minimal SwiftUI app (iOS 17+, iPadOS, macOS 14+) to try every KartuliKit module by hand.
It uses the package from this repository through a local path (`../../..`), so changes in `swift/Sources/` show up on
the next run.

მინიმალისტური SwiftUI აპი (iOS 17+, iPadOS, macOS 14+) KartuliKit-ის ყველა მოდულის ხელით შესამოწმებლად.
პაკეტს ამ რეპოზიტორიიდან ლოკალური გზით (`../../..`) იყენებს, ამიტომ `swift/Sources/`-ში ცვლილება შემდეგ გაშვებაზე ჩანს.

## Run / გაშვება

1. Open `KartuliKitDemo.xcodeproj` in Xcode 16 or later.
   გახსენი `KartuliKitDemo.xcodeproj` Xcode 16-ში ან უფრო ახალში.
2. Pick **My Mac** or an iPhone simulator and press ⌘R.
   აირჩიე **My Mac** ან iPhone-ის სიმულატორი და დააჭირე ⌘R.

On a real iPhone, choose your team once under *Signing & Capabilities*.
რეალურ iPhone-ზე ერთხელ აირჩიე შენი Team *Signing & Capabilities*-ში.

From the command line / ბრძანების ხაზიდან:

```sh
xcodebuild -project swift/Examples/KartuliKitDemo/KartuliKitDemo.xcodeproj -scheme KartuliKitDemo \
  -destination 'platform=macOS' build
```

## Screens / ეკრანები

| Screen / ეკრანი | Module |
|---|---|
| დამწერლობა | KartuliCore |
| მთავრული | KartuliCasing |
| ტრანსლიტერაცია | KartuliTranslit |
| რიცხვები | KartuliNumbers |
| ძებნა | KartuliSearch |
| ტიპოგრაფია | KartuliTypography |
| თარიღი და დრო | KartuliDates |
| ფასი და ტელეფონი | KartuliFormat |
| თარგმანების შემოწმება | KartuliLint |

Every result row shows the API call above its value, so the screen doubles as a cheat sheet.
შედეგის ყოველ სტრიქონში მნიშვნელობის ზემოთ API-ს გამოძახება წერია, ამიტომ ეკრანი შპარგალკადაც გამოდგება.

The app icon and accent color come from the website: the key with ქ and the red of the Georgian flag
(`#D7141E`, `#FF4048` in dark mode).
აიქონი და accent ფერი საიტიდანაა: კლავიში ქ-თი და ქართული დროშის წითელი (`#D7141E`, მუქ რეჟიმში `#FF4048`).
