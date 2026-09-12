# vyra

# 🛍️ Flutter E-Commerce App

A modern and responsive **E-Commerce mobile application built with Flutter**, featuring real API integration using the **Fake Store API**, clean architecture, state management, authentication, product browsing, cart management, and a polished user experience.

The project was built with a strong focus on **scalable architecture, clean code, reusable components, and production-oriented Flutter development practices**.

---
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/601c5f16-27e0-4a0f-9cb2-1e0cb6c0c47e" />

## ✨ Features

### 🔐 Authentication

* Username & password authentication
* Fake Store API authentication
* Persistent authentication session
* Logout
* Authentication state management
* Architecture prepared for social authentication providers
* Biometric authentication architecture

### 🏠 Home

* Modern e-commerce home screen
* Featured products
* Trending products
* Product categories
* Highly-rated products
* Product search
* Recently viewed products
* Personalized product sections
<img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/7531e03f-0632-4432-829a-2576df2b635c" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/8aa0c01c-913c-4b6d-86b6-746fc8e499eb" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/1516c3cd-d735-475d-aa80-6af8e35303fc" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/df9f74a5-ddee-4141-9d54-3726bbb1e31e" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/0299195d-5f95-43cb-84f2-c315889c9f60" />

### 🛍️ Products

* Fetch products from Fake Store API
* Product details
* Product categories
* Filter products by category
* Client-side product search
* Sort by:

  * Price
  * Rating
  * Title
* Favorites
* Responsive product grid
* Pull-to-refresh
* Loading and error states
<img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/fe67a05d-4d9a-4f15-a882-ba31762b7b94" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/32b181a8-3f3d-4c3a-89c7-d4947f1ea67e" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/7087df14-21e1-4fcc-bc30-a1da229e8ea8" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/f14dccda-8ffd-4838-ab98-d76c3f51a5e6" />

### 🛒 Shopping Cart

* Add products to cart
* Remove products
* Update product quantities
* Cart item count
* Subtotal calculation
* Total quantity calculation
* Cart synchronization with API
* Empty cart state
* Cart loading and error handling
<img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/643ea45c-9da2-4819-ba1f-24f02ded8394" />

### 💳 Checkout Experience

* Order review
* Shipping information
* Order summary
* Checkout flow
* Success state and animation

> The checkout experience is implemented as a frontend flow because Fake Store API does not provide a real payment processing system.
<img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/8f1236fa-2a53-44e2-8ca4-dd50bd2ad012" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/25ddede8-ef9c-495c-8287-bed866d1aa63" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/6540772b-d9e7-47ae-9b26-e4a4f8d742f6" /><img width="1080" height="2400" alt="image" src="https://github.com/user-attachments/assets/ed65b1e1-66cd-4f08-ab7d-16b6c3d74d7b" />

### 👤 Profile

* User information
* Account information
* Favorites
* Cart access
* Theme settings
* Language settings
* Authentication settings
* Logout
<img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/9a0a2765-784a-42a3-a98d-714d76876108" /><img width="921" height="2048" alt="image" src="https://github.com/user-attachments/assets/635f286f-e4ae-413f-be3a-da54820846e4" />


### 🎨 UI / UX

* Premium modern design
* Light mode
* Dark mode
* RTL support
* Responsive layouts
* Skeleton loading
* Smooth page transitions
* Hero animations
* Micro-interactions
* Animated favorites
* Cart animations
* Empty states
* Error states
* Pull-to-refresh

---

## 🏗️ Architecture

The application follows **Clean Architecture** with a **Feature-First** structure.

```text
lib/
├── core/
│   ├── constants/
│   ├── error/
│   ├── network/
│   ├── routing/
│   ├── storage/
│   ├── theme/
│   ├── utils/
│   └── widgets/
│
└── features/
    ├── auth/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── products/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── cart/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── users/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── home/
    │   └── presentation/
    │
    └── profile/
        └── presentation/
```

Each major feature is separated into:

```text
Data
 ↓
Domain
 ↓
Presentation
```

This separation keeps business logic independent from Flutter UI and external data sources.

---

## 🧠 Technical Approach

The project applies:

* Clean Architecture
* SOLID principles
* Repository Pattern
* Use Case Pattern
* Dependency Injection
* Feature-First Architecture
* BLoC/Cubit State Management
* Separation of concerns
* Reusable UI components
* Centralized API handling
* Centralized error handling
* Local persistence
* Responsive design

---

## 🌐 API Integration

The application uses:

**Fake Store API**

[Fake Store API](https://fakestoreapi.com/?utm_source=chatgpt.com)

### Products

```text
GET /products
GET /products/{id}
GET /products/categories
GET /products/category/{category}
```

### Carts

```text
GET /carts
GET /carts/{id}
GET /carts/user/{userId}
POST /carts
PUT /carts/{id}
DELETE /carts/{id}
```

### Users

```text
GET /users
GET /users/{id}
POST /users
```

### Authentication

```text
POST /auth/login
```

---

## ⚠️ API Limitations

Fake Store API is used as the application's backend data source, but it does not provide a complete production e-commerce backend.

Therefore, the project handles some functionality on the client side.

For example:

* Product search → client-side
* Product sorting → client-side
* Favorites → local persistence
* Recently viewed products → local persistence
* Checkout UI → frontend flow
* Payment processing → not implemented
* Real OAuth providers → abstracted independently from Fake Store API
* Biometric authentication → handled locally by the device

No unsupported API endpoints are invented.

---

## 📱 Application Flow

```text
Splash
   ↓
Authentication
   ↓
Home
   ↓
Products
   ↓
Product Details
   ↓
Add to Cart
   ↓
Cart
   ↓
Review Order
   ↓
Shipping Information
   ↓
Order Summary
   ↓
Success
```

---

## 🧩 State Management

The application uses **BLoC/Cubit** for predictable and scalable state management.

Examples include:

```text
AuthCubit
ProductsCubit
CartCubit
UserCubit
```

States handle:

* Initial
* Loading
* Success
* Error
* Empty
* Refreshing
* Authentication changes

Business logic remains outside the UI layer.

---

## 🎨 Design System

The project uses a centralized design system for consistency across the application.

It includes:

```text
Colors
Typography
Spacing
Radius
Shadows
Animations
Buttons
Text Fields
Cards
Chips
Dialogs
Bottom Sheets
Loading States
Empty States
Error States
```

This makes it easier to maintain and scale the application as new features are added.

---

## 🌍 Localization & RTL

The application is designed with internationalization in mind.

Supported considerations include:

* Arabic
* English
* RTL layouts
* LTR layouts
* Dynamic text direction
* Responsive typography

---

## 🌓 Themes

The application supports:

* ☀️ Light Theme
* 🌙 Dark Theme

Theme values are centralized through the application's design system instead of being hardcoded throughout the UI.

---

## 📦 Main Technologies

| Technology           | Usage                        |
| -------------------- | ---------------------------- |
| Flutter              | Mobile application framework |
| Dart                 | Programming language         |
| BLoC / Cubit         | State management             |
| Clean Architecture   | Application architecture     |
| REST API             | Backend communication        |
| Fake Store API       | E-commerce API               |
| Dependency Injection | Loose coupling               |
| Local Storage        | Local persistence            |
| GoRouter / Routing   | Navigation                   |
| Material Design      | UI foundation                |

---

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone <YOUR_REPOSITORY_URL>
```

### 2. Navigate to the project

```bash
cd <PROJECT_NAME>
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the application

```bash
flutter run
```

---

## 🔧 Requirements

Before running the project, make sure you have:

* Flutter SDK
* Dart SDK
* Android Studio or VS Code
* Android Emulator / Physical Android Device
* iOS Simulator or Physical iOS Device for iOS development

Check your Flutter environment:

```bash
flutter doctor
```

---

## 📸 Screenshots

Add application screenshots here:

```text
screenshots/
├── splash.png
├── login.png
├── home.png
├── products.png
├── product_details.png
├── categories.png
├── cart.png
├── checkout.png
└── profile.png
```

Example:

```md
## 📸 Screenshots

| Home | Products | Product Details |
|------|----------|-----------------|
| ![](screenshots/home.png) | ![](screenshots/products.png) | ![](screenshots/product_details.png) |

| Cart | Checkout | Profile |
|------|----------|---------|
| ![](screenshots/cart.png) | ![](screenshots/checkout.png) | ![](screenshots/profile.png) |
```

---

## 🔒 Security Notes

This project is designed as a frontend portfolio application using a public demo API.

Therefore:

* No production payment credentials are stored.
* No private API secrets are committed.
* Authentication tokens are handled through local session management.
* OAuth providers are isolated behind authentication abstractions.
* Sensitive configuration should be provided through environment-specific configuration in a real production application.

---

## 📈 Future Improvements

Possible future improvements include:

* Real backend integration
* Real payment gateway
* Firebase Authentication
* Google Authentication
* Facebook Authentication
* GitHub Authentication
* Push notifications
* Real-time order tracking
* Server-side search
* Server-side pagination
* Wishlist synchronization
* Order history
* Address management
* Product reviews
* Recommendations powered by AI
* Advanced analytics
* Automated testing
* CI/CD pipeline

---

## 🧪 Testing

The architecture is designed to support:

* Unit testing
* Widget testing
* BLoC testing
* Repository testing
* API integration testing

Future development can expand the automated test coverage across each feature.

---

## 📌 Project Goals

This project was built to demonstrate practical experience with:

* Flutter application development
* REST API integration
* Clean Architecture
* BLoC/Cubit
* SOLID principles
* Scalable project structure
* Authentication architecture
* Local persistence
* Responsive UI
* Modern mobile UX
* Production-oriented development practices

---

## 👨‍💻 Author

**Alaa Rashed**

Flutter Developer | Software Engineer

Focused on building scalable, maintainable and high-quality mobile applications using Flutter.

---

## ⭐ Support

If you find this project useful or interesting, consider giving the repository a ⭐ on GitHub.
