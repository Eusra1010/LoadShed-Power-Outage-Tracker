# LoadShed – Power Outage Tracker

This project extends **the supplied Loadshed-3 Xcode project**. It retains the original `.xcodeproj/project.pbxproj` configuration, bundle identifier `com.shah.Loadshed-3`, Firebase `GoogleService-Info.plist`, and installed Firebase Swift Package dependency. It adds the screens, JSON area list, and Firebase-backed outage logic.

## Open and run
1. Extract this ZIP and open `Loadshed-3.xcodeproj` in the compatible Xcode version used for the source project.
2. Let **File > Packages > Resolve Package Versions** finish if requested. The original project pins Firebase 9.6.0 in `Package.resolved` and declares Firebase SDK version 9.x compatibility. The 9.x SDK is old and may conflict with newer SDKs; change it only if Xcode reports a dependency/build issue.
3. Pick an installed iPhone simulator. If Xcode shows a signing error, ensure the run destination is an actual simulator, not Any iOS Device.
4. Build with **Cmd+B**, then run with **Cmd+R**. This ZIP has not been built on macOS/Xcode here.

## Existing Firebase connection
- This project retains the supplied plist for Firebase project `loadshed-3` and Bundle ID `com.shah.Loadshed-3`. No new Firebase project has been created.
- Enable **Authentication > Sign-in method > Email/Password** if not already enabled.
- Ensure the existing Firestore `(default)` database is present. If not already in place, publish the included `firestore.rules` in Firebase Console > Firestore Database > Rules. Those rules allow authenticated users to access only their `users/{uid}/outages/{outageId}` documents. Check existing rules before replacing them.
- Open **Firestore Database > Data** after tapping POWER GONE or POWER BACK. Writes are sent directly from the app to the existing Firebase backend. An internet connection and suitable rules are required.
- The supplied `GoogleService-Info.plist` has `IS_ANALYTICS_ENABLED = false`. Analytics calls are implemented, but Analytics reporting may require enabling Analytics in Firebase Console and downloading an updated plist.

## App details
- `Models/`: Area and Outage.
- `ViewModels/`: email/password authentication and Firestore writes/reads.
- `Views/`: Login, Home power-on/off, History, Details, Edit, Area Selection.
- `areas.json`: eight locations bundled as a resource.
- Firebase stores each user’s documents under `users/{uid}/outages`.
- The timer is computed from the original Firestore start timestamp, so app restarts do not reset it.
- Tested compile/runtime status: **not verified here**, because Xcode and iOS SDK are unavailable in this environment.
