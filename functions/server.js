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
app.use(cors({ origin: true, methods: ['GET', 'POST', 'OPTIONS'] })); // Handle CORS
app.use(bodyParser.json());

// Handle preflight OPTIONS requests for Flutter web
//app.options('*', cors({ origin: true, methods: ['GET', 'POST', 'OPTIONS'] }));

// ---------------------
// Payment Endpoint
// ---------------------
app.post('/api/payments/stkpush', async (req, res) => {
  const { phone, amount, orderId, products } = req.body;

  if (!phone || !amount || !orderId) {
    return res.status(400).json({ success: false, error: 'Missing required fields' });
  }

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
      products: products || [],
      totalPrice: amount,
      phone,
      status: 'pending',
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
