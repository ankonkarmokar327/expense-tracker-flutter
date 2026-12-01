💰 Expense Tracker

A simple and clean expense tracker app built with Flutter. Track your income and expenses, see where your money goes, and keep a full transaction history, all stored locally on your device.

Currency: Bangladeshi Taka (৳)

✨ Features

🔐 Authentication (demo)
Splash screen with app logo
Login screen with email and password validation
Remember me: stay logged in after closing the app
Logout clears the saved login

🏠 Home
Balance card with total Income and Expense
Recent transactions list
Swipe a transaction to hide it from Home (it stays in History)
Notification icon that opens the Notifications screen

📜 History
Full list of all transactions
Filters: All, Today, This Month
Tap a transaction to edit it
Swipe to delete it permanently

➕ Add / Edit Transaction
Title, amount, type (Income / Expense) and category
Categories: Food, Transport, Shopping, Health, Salary, Others
Input validation (no invalid amounts)

📊 Analytics
Category bubbles showing the percentage of your total expense
Category cards with amount and progress bar
Updates automatically when you switch tabs

🔔 Notifications
Recent transaction activity
Swipe to dismiss a notification, or tap Clear to remove all
Dismissing a notification does not delete the transaction

⚙️ More
Reset Balance (Income, Expense and Balance become 0)
About App
Logout with confirmation

🛠️ Tech Stack
Purpose	Package
Framework	Flutter
Local database	sqflite
Simple key-value storage	shared_preferences
Date formatting	intl
Paths	path

📁 Project Structure
lib/
├── database/
│   └── db_helper.dart          # SQLite setup and queries
├── models/
│   └── transction_model.dart   # Transaction model
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── main_screen.dart        # Bottom navigation
│   ├── home_screen.dart
│   ├── history_screen.dart
│   ├── add_transaction_screen.dart
│   ├── analytics_screen.dart
│   ├── notification_screen.dart
│   └── more_screen.dart
├── services/
│   └── transaction_service.dart
├── utils/
│   └── app_colors.dart         # App colors
├── widgets/
│   └── custom_bottom_nav.dart
└── main.dart

🔮 Future Plans
Real authentication (Firebase)
Cloud backup and sync
Budget limits and alerts
Monthly reports and charts
Dark mode

👨‍💻 Author
Developed by Ankon

📄 License

This project is for learning purposes. Add a license of your choice (for example MIT) if you want others to use it.