// mpesa.js - Daraja STK Push implementation (CommonJS version for Node.js)

const axios = require('axios');

// ────────────────────────────────────────────────
// MPESA CONFIG (your real credentials)
// ────────────────────────────────────────────────
const MPESA_ENV = "sandbox"; // change to "production" when ready
const MPESA_CONSUMER_KEY = "9D0ItoywgAVmZ6bJ7YQoCoO8Ix9WGuwYilFJUN753zGIBRmu";
const MPESA_CONSUMER_SECRET = "vSCYBmaPG8JLHpIUAt0QmG2qoLSxj2nuq3Rp1vdZRhbBOdjAT3zb31pVV8yZhlyU";
const MPESA_SHORTCODE = "174379"; // sandbox default / your shortcode
const MPESA_PASSKEY = "bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919";

// IMPORTANT: Update this every time ngrok restarts (or use static domain)
// Use environment variable if available, otherwise use default
const MPESA_CALLBACK_URL = process.env.MPESA_CALLBACK_URL || "https://9ec0-41-139-172-215.ngrok-free.app/api/payments/callback";

const BASE_URL = MPESA_ENV === "production"
  ? "https://api.safaricom.co.ke"
  : "https://sandbox.safaricom.co.ke";

const basicAuth = Buffer.from(`${MPESA_CONSUMER_KEY}:${MPESA_CONSUMER_SECRET}`).toString("base64");

// ────────────────────────────────────────────────
// Get OAuth access token
// ────────────────────────────────────────────────
async function getAccessToken() {
  try {
    const { data } = await axios.get(
      `${BASE_URL}/oauth/v1/generate?grant_type=client_credentials`,
      {
        headers: { Authorization: `Basic ${basicAuth}` },
        timeout: 10000,
      }
    );
    return data.access_token;
  } catch (error) {
    console.error('Failed to get M-Pesa access token:', error.response?.data || error.message);
    throw error;
  }
}

// ────────────────────────────────────────────────
// Generate timestamp (YYYYMMDDHHmmss)
// ────────────────────────────────────────────────
function generateTimestamp() {
  const d = new Date();
  const pad = (n) => (n < 10 ? "0" + n : n);
  return (
    d.getFullYear().toString() +
    pad(d.getMonth() + 1) +
    pad(d.getDate()) +
    pad(d.getHours()) +
    pad(d.getMinutes()) +
    pad(d.getSeconds())
  );
}

// ────────────────────────────────────────────────
// Generate password (Shortcode + Passkey + Timestamp → base64)
// ────────────────────────────────────────────────
function buildPassword(timestamp) {
  return Buffer.from(`${MPESA_SHORTCODE}${MPESA_PASSKEY}${timestamp}`).toString("base64");
}

// ────────────────────────────────────────────────
// Main STK Push function (exported)
// ────────────────────────────────────────────────
async function stkPush({ amount, phone, accountReference, transactionDesc }) {
  try {
    const token = await getAccessToken();
    const timestamp = generateTimestamp();

    // Format phone: must start with 254 (no + or 0 prefix)
    let formattedPhone = phone.toString().trim();
    if (formattedPhone.startsWith('0')) {
      formattedPhone = `254${formattedPhone.slice(1)}`;
    } else if (!formattedPhone.startsWith('254')) {
      formattedPhone = `254${formattedPhone}`;
    }

    if (formattedPhone.length !== 12 || !/^\d+$/.test(formattedPhone)) {
      throw new Error('Invalid phone number. Must be 2547XXXXXXXX');
    }

    const payload = {
      BusinessShortCode: MPESA_SHORTCODE,
      Password: buildPassword(timestamp),
      Timestamp: timestamp,
      TransactionType: "CustomerPayBillOnline",
      Amount: Math.round(amount),           // must be integer
      PartyA: formattedPhone,
      PartyB: MPESA_SHORTCODE,
      PhoneNumber: formattedPhone,
      CallBackURL: MPESA_CALLBACK_URL,
      AccountReference: accountReference || "RetroMotorsOrder",
      TransactionDesc: transactionDesc || "Payment for order",
    };

    console.log('Sending STK Push with payload:', payload);

    const { data } = await axios.post(
      `${BASE_URL}/mpesa/stkpush/v1/processrequest`,
      payload,
      {
        headers: {
          Authorization: `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        timeout: 15000,
      }
    );

    console.log('STK Push response:', data);
    return data;
  } catch (error) {
    console.error('STK Push failed:', error.response?.data || error.message);
    // Log more details for debugging
    if (error.response) {
      console.error('Response status:', error.response.status);
      console.error('Response data:', error.response.data);
    }
    throw error;
  }
}

// ────────────────────────────────────────────────
// Export the function so server.js can use it
// ────────────────────────────────────────────────
module.exports = { stkPush };