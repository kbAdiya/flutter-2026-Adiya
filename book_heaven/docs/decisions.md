# Project decisions

1. Flutter keeps the app in the same Dart codebase used in class. The alternative was a native Android app in Kotlin. **Adiya**
2. Open Library provides a public book catalogue. The alternative was a film catalogue that required an API key. **Adiya**
3. MockAPI handles saving, editing and deleting books. The alternative was writing and hosting a custom server. **Adiya**
4. Repositories handle API requests so screens can focus on displaying data. The alternative was making HTTP requests from screens. **Adiya**
5. Provider and `ChangeNotifier` share catalogue and library state across screens. The alternative was tracking shared data in each screen's `setState`. **Adiya**
6. Fake repositories supply local data for the offline defence. The alternative was putting sample books directly in widgets. **Adiya**
7. Book and saved-book models use named fields to make JSON data easier to work with. The alternative was passing raw maps through the UI. **Adiya**
8. Secure storage keeps the sign-in token. The alternative was storing it with ordinary preferences. **Adiya**
9. The catalogue cache lives in the app's documents directory so it survives a restart. The alternative was a temporary file the system could clear. **Adiya**
10. Search waits 500 ms before asking Open Library for results. The alternative was filtering a full catalogue downloaded to the phone. **Adiya**
11. The catalogue uses Next and Previous with 20 books per page. The alternative was loading more books as the user scrolls. **Adiya**
12. Separate API errors give the user messages for a lost connection, a missing book and a server failure. The alternative was one general message for every failure. **Adiya**
13. Direct commits to `main` fit the solo workflow. The alternative was opening a pull request for every change. **Adiya**
