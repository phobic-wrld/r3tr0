# Retro Motors App - Project Documentation

## 📱 Project Overview

**Retro Motors** is an e-commerce mobile application built with Flutter and Firebase, designed for selling automotive parts and accessories online.

---

## 🏗️ Architecture & Technology Stack

### Frontend (Flutter)
- **Framework**: Flutter 3.x / Dart
- **State Management**: Riverpod (themeProvider, etc.)
- **Authentication**: Firebase Auth (Email/Password + Google Sign-In)
- **Database**: Cloud Firestore (NoSQL)
- **Storage**: Cloudinary (image uploads)

### Backend (Node.js Functions)
- **Runtime**: Node.js with Express.js
- **Payment Integration**: M-Pesa Daraja API (STK Push)
- **Firebase Admin SDK**: For server-side Firestore operations

---

## ✨ Key Features Implemented

### 1. User Authentication 🔐
- Email/Password registration and login
- Google Sign-In integration ✅ *(Recently fixed)*
- Password reset functionality
- Role-based access control (Admin vs User)

### 2. Product Management 📦
Admin can:
   - Add new products with images, prices, descriptions, stock levels
   
User can:
   - Browse products by category  
   - View product details
   
### 3. Shopping Cart & Orders 🛒🛍️ 
Users can add items to cart and place orders.

Order statuses tracked: `pending` → `paid` → `shipped` → `delivered`

*(Fixed: Admin now sees all orders properly)* ✅

### 4.Mpesa Payment Integration 💳💰✅ *(Recently Fixed)*
M-Pesa STK Push allows users to pay via mobile money:

**Flow:**
1.User enters phone number on payment page  
2.App sends request to backend (`/api/payments/stkpush`)  
3.Backend calls M-Pesa API → sends STK push to user's phone  
4.User confirms payment on their phone  
5.M-Pesa sends callback to backend → updates order status in Firestore  

*Key Fixes Made:*
   - Server URL made configurable 
   - Added proper error handling 
   - Fixed null value issues in order data structure 

---

## 📂 Folder Structure Explained  

```
lib/
├── admin/               # Admin-specific screens   
│   ├── admin_home.dart      # Dashboard stats grid 
│   ├── admin_layout.dart    # Bottom nav layout    
│   ├── admin_orders.dart    # Order management     
│   └── admin_profile.dart   
├── auth/                # Authentication screens   
│   ├── login_page.dart      
│   └── signup_page.dart     ← Fixed Google button! ✅       
├── models/              # Data models             
│       ├── order.dart        ← Fixed null safety! ✅        
└── services/            # Business logic          
        ├── auth_service.dart     # Auth methods including signInWithGoogle()    
        └── paymentservice.kt    

functions/
├── server.js            ⭐ FIXED!
└── mpesa.js             ⭐ FIXED!

```

---

#### 👇 DETAILED ERROR DOCUMENTATION 👇

## Errors Faced and How We Fixed Them

### Error 1: Admin Orders Not Loading | "PIT LANE" Screen Error

Widget Tests: Verify that individual UI components (widgets) look and interact as expected in an isolated environment, ensuring correct UI behavior. You can simulate user interactions like taps and text input and verify the UI updates correctly.

Manual Testing: Testers interact with the app as a typical user would to find issues, assess intuition, and provide feedback on the overall experience. This is crucial for uncovering subjective pain points, navigation issues, and visual inconsistencies that automated tests might miss.
  
**Symptom:** When clicking "PIT LANE" in admin dashboard, screen shows "Error loading orders"

**Error Message:** 
```
TypeError: null: type 'Null' is not a subtype of type 'String'
```

**Root Cause Analysis:**
The Order model expected non-null String values but old orders in Firestore had null values for fields like userId, status, totalPrice causing crashes when reading from database.

Files Modified:
• lib/models/order dart • lib/models/order_item dart 

Solution Code Before vs After:

BEFORE CAUSING ERROR:
userId data['userId'], // Crashes if null!
status data['status'], // Crashes if null!

AFTER FIXED:
// Using null-aware operator ??
userId data['userId'] ?? '',
status data['status'] ?? 'pending',
totalPrice data['totalPrice'] ?? data['totalAmount'] ?? 0.toDouble,

---

### Error Mpesa Payment Not Working 
  
Symptom Users could not complete payments STK Push requests failing 

Root Cause The server js saved orders without userId field Items saved as id instead of productId No type checking before mapping array
 
Files Modified functions/server js functions/mpesa js lib/services/paymentservice dart lib/screens/payment_page dart 

Solution Code BEFORE CAUSING ERROR items products || .map p => id p.id Wrong Should be productId AFTER FIXED items products || .map p => productName p.name price p.price quantity p.quantity imageUrl p.imageUrl , userAddedField userAddedField '',


--- 


Google Button Not Working Symptom Clicking Continue With Google did nothing called wrong method Root Cause In login page googleButton used _login which handles email password authentication Same issue in signup page Files Modified lib/auth/login_page dart lib/auth/signup_page dart Solution Added _handleGoogleLogin method that calls _auth.signInWithGoogle then navigates based on role


--- Hardcoded Ngrok URL Issue Payments worked initially but failed after restarting ngrok because callback URL hardcoded changed each restart Solution Made URL configurable via environment variables added fallback handling both server flutter app Debugging Methods Used Reading error messages code review tracing flow from firestore model UI testing edge cases creating test scenarios reproducing bugs backend logging console.log nodejs trace payment flow cross-file comparison model expectations actual firestore structure Summary All Fixes Bug File s Fixed Method Orders not loading models added default values mpesapay fixes service structure google sign-in pages proper methods url configures
