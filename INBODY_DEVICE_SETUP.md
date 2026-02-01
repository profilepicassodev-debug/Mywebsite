# InBody Device Setup - Your Device 270

## ✅ Your Device Information

From your InBody Dashboard:
- **Model**: InBody270
- **Serial Number**: `F922004236` ⚠️ **CRITICAL - Must match exactly**
- **First Connection**: 2026.01.29 14:37:51
- **Connection Status**: Checking connection

## 🔧 Setup Steps

### Step 1: Register Device in Your System

**Option A: Via Admin Panel (Recommended)**
1. Go to `/admin/inbody` in your app
2. Click "Add Device"
3. Fill in:
   - **Device Name**: `InBody 270 - Main Location`
   - **Device Model**: `InBody270`
   - **Device Serial**: `F922004236` ⚠️ **Must be exact**
   - **Location**: Select your location
   - **API Endpoint**: `https://apiind.lookinbody.com`
   - **Account Name**: `thexlgym2`
   - **API Key**: `BJEXWrT7s6D7Uy/HFRUp29/LSnROGC3u5td49DSaJqk=`
   - **Webhook Secret**: `xlgym-inbody-secret-2025`
   - **Active**: ✅ Checked
4. Click "Create Device"

**Option B: Via SQL (Already updated in schema)**
The device is already added to `supabase_schema.sql` with serial `F922004236`.
Just run the schema update if you prefer SQL.

### Step 2: Configure Webhook in InBody Dashboard

**In Lookin'Body Web → API Configuration → Step 3: Setup Webhook**

1. **Webhook URL**: 
   ```
   https://xlgym-backend.vercel.app/inbody/webhook
   ```
   (Replace `xlgym-backend.vercel.app` with your actual backend URL if different)

2. **Custom Header**:
   - **Key**: `X-Webhook-Secret`
   - **Value**: `xlgym-inbody-secret-2025`

3. **Save** the webhook configuration

4. **Test Webhook** button - Click to verify it works

### Step 3: Verify Backend Environment Variable

Make sure your backend has this environment variable set:
```env
INBODY_WEBHOOK_SECRET=xlgym-inbody-secret-2025
```

### Step 4: Test the Integration

**Test 1: Webhook Test (InBody Dashboard)**
- Click "Test Webhook" in InBody dashboard
- Check backend logs for: "InBody webhook received"
- Should return success response

**Test 2: Real Device Test**
1. Complete a test on the InBody 270 device
2. Check backend logs immediately
3. Check `/nutritionist/bc-reports` page
4. Measurement should appear within 10 seconds

## 🔍 How Data Flow Works

```
1. Member completes test on InBody 270
   ↓
2. Device sends data to InBody Cloud API
   ↓
3. InBody API sends webhook POST to:
   https://xlgym-backend.vercel.app/inbody/webhook
   Headers: X-Webhook-Secret: xlgym-inbody-secret-2025
   Body: {
     "EquipSerial": "F922004236",  ← Matches your device
     "Equip": "InBody270",
     "TelHP": "member-phone",
     "UserID": "1234",
     "TestDatetimes": "20260129143751",
     ...
   }
   ↓
4. Your backend receives webhook
   - Finds device by serial: F922004236 ✅
   - Finds member by phone/UserID
   - Fetches detailed measurement data
   - Stores in database
   ↓
5. Measurement appears in BC Reports page
```

## ✅ Verification Checklist

- [ ] Device registered in `/admin/inbody` with serial `F922004236`
- [ ] Webhook configured in InBody dashboard
- [ ] Webhook URL: `https://xlgym-backend.vercel.app/inbody/webhook`
- [ ] Webhook secret header matches backend env variable
- [ ] Backend environment variable `INBODY_WEBHOOK_SECRET` is set
- [ ] Test webhook from InBody dashboard → Check backend logs
- [ ] Complete real test → Check BC Reports page

## 🐛 Troubleshooting

### "Device not found" Error
- **Check**: Serial number in database matches `F922004236` exactly
- **Fix**: Register device in `/admin/inbody` with exact serial

### Webhook Not Receiving Data
- **Check**: Webhook URL is correct and accessible
- **Check**: Webhook secret matches exactly
- **Check**: Backend logs for incoming requests
- **Test**: Use "Test Webhook" button in InBody dashboard

### Connection Status Shows "Checking connection"
- This is normal - InBody checks connection periodically
- As long as webhook is configured, data will flow
- Status may take 30 seconds to update

## 📝 Important Notes

1. **Serial Number is Critical**: `F922004236` must match exactly
2. **Device Model**: System auto-updates from webhook (InBody270)
3. **Multiple Devices**: You can register multiple devices - each needs its own serial
4. **Dynamic**: System handles any device model (270, 770, etc.) as long as serial matches

## ✅ YES, You WILL Get Data!

**The system is ready and will receive data when:**
1. ✅ Device is registered (serial: F922004236)
2. ✅ Webhook is configured in InBody dashboard
3. ✅ Webhook secret matches

**Once configured, every test completed on InBody 270 will:**
- Automatically send webhook to your backend
- Be processed and stored in database
- Appear in BC Reports page within seconds
- Be linked to member automatically (if phone matches)
