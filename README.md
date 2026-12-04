# Selera: campus food pickup for UNIMAS

[![Deploy web demo](https://github.com/MajorFrieza/selera/actions/workflows/deploy-web.yml/badge.svg)](https://github.com/MajorFrieza/selera/actions/workflows/deploy-web.yml)

**Live demo:** <https://majorfrieza.github.io/selera/>. On the sign-in screen, tap **Demo customer** or **Demo seller** to explore a sample stall. No sign-up is needed.

![A tour of the app: the welcome page, signing in, the home screen, a stall menu, a dish, checkout, live order tracking with a pickup code, and the seller's kitchen board and dashboard](docs/demo.gif)

My final year project at Universiti Malaysia Sarawak (UNIMAS). Students and staff order from campus food stalls ahead of time and pick up when the food is ready. Sellers get a live order board and manage their own menus. Selera was formerly named UNIMAS FoodHub.

The app is built with Flutter and runs on Android and in the browser from one codebase. Accounts and data use Firebase Authentication and Realtime Database.

## Features

### For customers

- Sign up and sign in with email and password, as a customer or a seller.
- Browse stalls on the home screen, see which are open, filter by cuisine, and see popular dishes.
- Search across stalls and dishes.
- Open a stall to see its menu by category, its rating, its location, and customer reviews.
- Open a dish for its photo, description, preparation time, and calories, and add it to the cart.
- Check out with one stall's items. The estimated pickup time comes from the dish that takes longest to prepare.
- Pay by scanning the stall's own payment QR code with any banking or e-wallet app. The app shows the code; it does not take or verify payments.
- Track an order live: Order sent → Confirmed → Preparing → Ready. Every order gets a short pickup code (such as `SLE4E9`) to show at the counter.
- Cancel an order while the stall has not yet accepted it.
- Get a notification on Android when the order's status changes.
- Rate a completed order with an optional comment. The review appears on the stall's page.
- Save favourite stalls and look back at past orders.

### For sellers

- See today's orders, revenue, active orders, and rating on a dashboard, and open or close the stall with one tap.
- Work the day's orders on a kitchen board with three columns: New, In the kitchen, and Ready for pickup. Each card moves on with one button: Accept, Start preparing, Mark ready, Complete. On a phone the board becomes a single list.
- Add, edit, hide, and delete menu items, each with a photo, price, category, preparation time, and calories.
- Cancel an order that cannot be made.
- Edit the stall's name, description, cuisine, location and map pin, contact number, photo, and payment QR code.
- Review completed and cancelled orders in the order history.

### Across the app

- One layout for phones, tablets, and desktop browsers: a bottom tab bar on phones, and a sidebar with two-column pages on wider screens.
- Shared demo accounts with a separate demo stall, so visitors never see or order from real stalls.

## Screenshots

Taken from the live demo, using the demo accounts.

**Welcome.** The first page visitors see.

![Welcome page with the Selera logo, a headline, food photos, and Get Started and Create an account buttons](docs/screenshots/welcome.png)

**Sign in.** A brand panel beside the form, with one-tap demo accounts at the bottom.

![Sign in page with a maroon brand panel beside the form and a Try the demo box](docs/screenshots/login.png)

**Home.** A greeting, search, cuisine filters, and popular dishes from open stalls.

![Customer home screen with a banner, search bar, cuisine filters, and popular dishes](docs/screenshots/home.png)

**Stall menu.** The stall's photo, rating, and location, with its menu grouped by category.

![Demo Kopitiam stall page with its menu in two columns](docs/screenshots/stall.png)

**Dish.** Photo, details, quantity, and Add to Cart.

![Laksa Sarawak detail page with photo, preparation time, calories, quantity, and an Add to Cart button](docs/screenshots/dish.png)

**Checkout.** Pickup time, payment method, and the order summary.

![Checkout page with pickup and payment options beside the order summary](docs/screenshots/checkout.png)

**Order tracking.** The pickup code and live status, updated the moment the seller acts.

![Order tracking page with a green Ready pickup code card and the live status steps](docs/screenshots/tracking.png)

**Kitchen board.** New, in the kitchen, and ready orders side by side for the seller.

![Seller orders page with orders in New, In the kitchen, and Ready for pickup columns](docs/screenshots/seller-orders.png)

**Seller dashboard.** The day at a glance, with recent orders and quick actions.

![Seller dashboard with today's orders, revenue, active orders, rating, and recent orders](docs/screenshots/seller-dashboard.png)

**On a phone.** The same app on a phone: home, stall, tracking, seller dashboard, and seller orders.

![Five phone screenshots: home, stall menu, order tracking, seller dashboard, and seller orders](docs/screenshots/phones.png)

## Try the demo

| Role     | Email                       | Password          |
| -------- | --------------------------- | ----------------- |
| Customer | `demo.customer@example.com` | `FoodHubDemo2026` |
| Seller   | `demo.seller@example.com`   | `FoodHubDemo2026` |

To see the whole order flow, open the demo in two browser windows (one normal, one private or incognito):

1. Sign in as the demo customer and order something from **Demo Kopitiam**.
2. Sign in as the demo seller in the other window and accept, prepare, and complete the order.
3. Watch the customer's tracking screen update with each step.

The demo accounts are shared, so other visitors may see your test orders. The demo customer only sees the demo stall, and real customers never see it. The demo stall's photos are AI-generated.

## Technology stack

- **App:** Flutter 3.35 and Dart, for Android and the web
- **State management:** Provider
- **Accounts:** Firebase Authentication (email and password)
- **Data:** Firebase Realtime Database, with live listeners for orders, menus, and stalls
- **Security:** Realtime Database security rules, tested with the Firebase emulator and Jest
- **Notifications:** flutter_local_notifications (Android)
- **Font:** Plus Jakarta Sans, bundled with the app
- **Hosting and CI:** GitHub Actions builds, tests, and deploys the web version to GitHub Pages

## Local setup

### Requirements

- The Flutter SDK (3.35 or later)
- An Android device or emulator, or Chrome for the web version
- Node.js, the Firebase CLI, and Java, only to run the database rules tests

### Run the app

Open PowerShell in the project folder:

```powershell
flutter pub get
flutter run              # on a connected Android device or emulator
flutter run -d chrome    # in the browser
```

The app connects to the Firebase project `unimas-foodhub`, so it uses the same accounts and data on every platform and needs an internet connection. Never commit service-account keys or other private credentials.

### Test

```powershell
flutter analyze
flutter test
```

To test the database rules against a local emulator:

```powershell
npm install --prefix firebase-tests
firebase emulators:exec --only database --project demo-unimas-foodhub "npm test --prefix firebase-tests"
```

GitHub Actions runs `flutter analyze` and `flutter test` on every push to `master` and only deploys when both pass (`.github/workflows/deploy-web.yml`).

### Demo data

`node firebase-tests/seed_demo.js` creates or resets the demo accounts, the Demo Kopitiam stall, and its menu and photos. It is safe to run again; it keeps existing orders and reviews.

### Deploy the database rules

The rules live in `database.rules.json`. After changing them, deploy only the rules:

```powershell
firebase deploy --only database --project unimas-foodhub
```

## Technical decisions

- **No server code:** The project runs on Firebase's free Spark plan, which does not allow Cloud Functions. Instead, all data access goes through Realtime Database security rules. Customers can only create orders for themselves, at the menu's real prices, and only change them in allowed ways (such as cancelling a pending order). Sellers can only move their own orders forward one step at a time, or cancel them. A review is only accepted for the customer's own completed, rated order. Text lengths, image sizes, and estimated times are limited too. The trade-off: a modified client could still lie about an order's total, which only trusted server code could fully prevent.
- **Rules are tested, not assumed:** `firebase-tests/` runs the rules against the Firebase emulator, checking both what each role can do and what it must be refused.
- **Shared live streams:** Several screens watch the same stalls, menus, and orders. `DatabaseService` shares one database listener per path and replays its latest value to new screens (`lib/utils/stream_utils.dart`), so opening a stall or returning to the home screen is instant instead of reloading.
- **Images stored in the database:** Menu and stall photos are stored as compressed base64 text, because Firebase Storage needs the paid plan. The rules cap each image's size, and the app decodes each image once and caches it, so scrolling stays smooth.
- **One codebase, two layouts:** Screens switch between a phone layout and a wide layout at 860 pixels, and content stops at 1,180 pixels wide, so pages are not stretched on large monitors.
- **Safe web routing:** On the web, anyone can type a deep URL or press the browser's forward button. Every route checks that the user is signed in and has the data the page needs, and falls back to the splash screen instead of crashing.
- **Demo kept apart from real stalls:** The demo customer's queries only load the demo stall, and real customers' queries skip it, so visitors testing the app never place orders at real stalls.

## Current scope and limits

- Payment is by the stall's displayed QR code; the app does not verify or reconcile payments.
- Notifications are shown on Android while the app is running. The web version shows status changes in the app only.
- Orders are for pickup only, from one stall at a time.
