# Smart POS & Offline Inventory App (Flutter)

An offline-first Point of Sale (POS) and stock management mobile app built for local retail stores using Flutter and Hive NoSQL local storage.

## Features
- Offline Inventory Management: Add, view, and delete products with persistent local storage.
- Live Billing & GST Calculation: Automatic subtotal, 5% GST, and grand total calculation.
- Real-Time Stock Deduction: Automatically validates stock limits and deducts sold quantities upon checkout.

## Screenshots
<p align="left">
  <img src="screenshots/inventory.png" width="250" />
  <img src="screenshots/billing.png" width="250" />
</p>

## Tech Stack
- Framework: Flutter & Dart
- Local Database: Hive (hive_flutter)
- Architecture: Feature-separated models & reactive ValueListenableBuilder UI