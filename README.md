# Huwa

HUWA (هُوَاة)
IT8108 - Group S1-G2

GITHUB LINK
https://github.com/JamalDini/Huwa


GROUP MEMBERS
- Jamal Almahhari        202400268
- Abbas Alasfoor         202304534
- Ahmed Sarhan           202304960
- Mohammed Sadiq         202300541
- Abdulaziz Alhussaini   202401363

LIBRARIES, PACKAGES AND EXTERNAL CODE
- Firebase iOS SDK 13.2.0 
- Cloudinary 
- Apple frameworks only for everything else: SwiftUI, MapKit, CoreLocation,
  VisionKit (QR scanning), CoreImage (QR generation), PhotosUI,
  UserNotifications (local reminders).


SETUP STEPS
1. Open Huwa/Huwa.xcodeproj in Xcode 26 or later.
2. Wait for Xcode to download the Firebase package.
3. Choose an iOS 26 simulator (e.g. iPhone 17 Pro) and press Run (Cmd+R).

No backend setup is needed: the app is already connected to our Firebase
project (GoogleService-Info.plist is included).

SIMULATORS USED FOR TESTING
- iPhone 17 Pro (iOS 26)
- iPhone 17 Pro Max (iOS 26)
- iPhone 18 Pro (iOS 27)
- iPhone 18 Pro Max (iOS 27)

TEST ACCOUNTS
All accounts use the same password: huwa1234

Role                      Email
- Admin (Super Admin)       mohammed@admin.huwa.bh
- Community Host            ahmed@host.huwa.bh
- Activity Provider         abdulaziz@provider.huwa.bh
- Explorer                  abbas@gmail.com
- Explorer                  jamal@gmail.com

Host, Provider and Admin accounts can switch to the normal Explorer view
from Profile > View mode.

Test card (payments are simulated): 4242 4242 4242 4242, expiry 12/28, CVV 123
