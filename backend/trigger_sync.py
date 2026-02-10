"""
Script to trigger InBody sync manually
"""
import httpx
import asyncio
import os
import sys
from dotenv import load_dotenv

# Fix Unicode encoding for Windows
if sys.platform == 'win32':
    sys.stdout.reconfigure(encoding='utf-8')

load_dotenv()

async def trigger_sync():
    """Trigger InBody historical sync"""
    backend_url = os.getenv("BACKEND_URL", "https://backend-ten-phi-91.vercel.app")
    
    # Use auto-sync endpoint with secret (no auth required)
    sync_secret = os.getenv("INBODY_AUTO_SYNC_SECRET")
    
    if not sync_secret:
        print("ERROR: INBODY_AUTO_SYNC_SECRET not found in environment variables")
        print("Please set INBODY_AUTO_SYNC_SECRET in your .env file or Vercel environment variables")
        return
    
    # Use auto-sync endpoint (no auth required, uses secret)
    url = f"{backend_url}/inbody/auto-sync?secret={sync_secret}&days_back=30&sync_historical=true"
    headers = {}
    
    print(f"Triggering sync: {url}")
    print("This may take several minutes...")
    
    async with httpx.AsyncClient(timeout=600.0) as client:
        try:
            response = await client.post(url, headers=headers)
            print(f"\nStatus Code: {response.status_code}")
            print(f"Response: {response.text[:1000]}")
            
            if response.status_code == 200:
                data = response.json()
                print(f"\n[SUCCESS] Sync completed!")
                print(f"Total synced: {data.get('total_synced', 0)}")
                print(f"Devices: {len(data.get('devices', []))}")
                if data.get('devices'):
                    for device in data.get('devices', [])[:5]:  # Show first 5
                        print(f"  - {device.get('device_name')}: {device.get('synced', 0)} synced")
            else:
                print(f"\n[ERROR] Sync failed with status {response.status_code}")
                print(f"Response: {response.text}")
                
        except Exception as e:
            print(f"\n[ERROR] Error: {str(e)}")

if __name__ == "__main__":
    asyncio.run(trigger_sync())
