const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const admin = require('firebase-admin');
const { stkPush } = require('./mpesa'); // Your existing M-Pesa functions
const fs = require('fs');
const path = require('path');

const app = express();

// ---------------------
// Initialize Firebase
// ---------------------
const serviceAccountPath = path.join(__dirname, 'serviceAccountKey.json');

if (!fs.existsSync(serviceAccountPath)) {
  console.error('Error: Firebase serviceAccountKey.json not found!');
  process.exit(1); // Stop the server if the key is missing
}

const serviceAccount = require(serviceAccountPath);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

// ---------------------
// Middleware
// ---------------------
// Comprehensive CORS configuration
app.use(cors({
  origin: true, // Allow all origins (including ngrok and localhost)
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: true,
}));

// Handle preflight OPTIONS requests - using middleware approach
app.use((req, res, next) => {
  if (req.method === 'OPTIONS') {
    res.header('Access-Control-Allow-Origin', '*');
    res.header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.header('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    return res.status(204).send();
  }
  next();
});

app.use(bodyParser.json());

// ---------------------
// Payment Endpoint
// ---------------------
app.post('/api/payments/stkpush', async (req, res) => {
  const { phone, amount, orderId, products, userId } = req.body;

  console.log('Payment request received:', { phone, amount, orderId, products, userId });

  if (!phone || !amount || !orderId) {
    return res.status(400).json({ success: false, error: 'Missing required fields' });
  }

  // Ensure products is an array - handle edge cases
  let productsArray = [];
  if (Array.isArray(products)) {
    productsArray = products;
  } else if (products && typeof products === 'object') {
    // If products is an object (not array), convert to array or use empty
    console.warn('Products is not an array, using empty array:', products);
    productsArray = [];
  }
  // If products is null/undefined, use empty array (already handled by default)

  try {
    // Initiate M-Pesa STK Push
    const mpesaResponse = await stkPush({
      amount,
      phone,
      accountReference: orderId,
      transactionDesc: 'Payment from Flutter',
    });

    // Get the CheckoutRequestID from M-Pesa response
    const checkoutRequestId = mpesaResponse?.CheckoutRequestID;

    if (!checkoutRequestId) {
      return res.status(500).json({
        success: false,
        error: 'Failed to get CheckoutRequestID from M-Pesa'
      });
    }

    // Save initial order in Firestore using checkoutRequestId as the document ID
    // This ensures the callback can find the order using the same ID
    await db.collection('orders').doc(checkoutRequestId).set({
      orderId: orderId,  // Store the original orderId as a field
      checkoutRequestId: checkoutRequestId,  // Store the CheckoutRequestID
      userId: userId || '',  // Add userId for Order model compatibility
      // Save products in 'items' format for compatibility with OrderItem model
      // Must use 'productId' instead of 'id' for OrderItem.fromMap()
      items: productsArray.map((p) => ({
        productId: p['id'] ?? p['productId'] ?? '',
        name: p['name'] ?? '',
        price: p['price'] ?? 0,
        quantity: p['quantity'] ?? 1,
        imageUrl: p['imageUrl'] ?? '',
      })),
      // Also keep products for reference
      products: productsArray,
      totalPrice: amount,
      totalAmount: amount, // Add for backward compatibility
      phone,
      status: 'pending',
      // Use createdAt for compatibility with Flutter Order model
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    });

    res.json({
      success: true,
      message: 'STK Push initiated',
      data: mpesaResponse,
    });
  } catch (error) {
    console.error('STK Push error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
});

// ---------------------
// M-Pesa Callback
// ---------------------
app.post('/api/payments/callback', async (req, res) => {
  try {
    const callbackData = req.body;
    console.log('M-Pesa callback:', JSON.stringify(callbackData, null, 2));

    const resultCode = callbackData?.Body?.stkCallback?.ResultCode ?? callbackData?.ResultCode;
    const checkoutRequestId = callbackData?.Body?.stkCallback?.CheckoutRequestID;

    if (!checkoutRequestId) {
      console.warn('Callback missing CheckoutRequestID');
      return res.status(400).json({ ResultCode: 1, ResultDesc: 'Invalid request' });
    }

    const orderRef = db.collection('orders').doc(checkoutRequestId);

    if (resultCode === 0) {
      const metadata = callbackData?.Body?.stkCallback?.CallbackMetadata?.Item || [];
      const amountItem = metadata.find((i) => i.Name === 'Amount');
      const phoneItem = metadata.find((i) => i.Name === 'PhoneNumber');

      const paidAmount = amountItem ? amountItem.Value : null;
      const paidPhone = phoneItem ? phoneItem.Value : null;

      await orderRef.update({
        status: 'paid',
        paidAmount,
        paidPhone,
        paymentTimestamp: admin.firestore.FieldValue.serverTimestamp(),
      });
    } else {
      // Payment failed
      await orderRef.update({ status: 'failed' });
    }

    res.status(200).json({ ResultCode: 0, ResultDesc: 'Success' });
  } catch (error) {
    console.error('Callback processing error:', error);
    res.status(500).json({ ResultCode: 1, ResultDesc: 'Failed' });
  }
});

// ---------------------
// Start server
// ---------------------
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
