#!/usr/bin/env python3
"""
Test script to verify all routers can be imported
"""
import sys
import os

# Add the parent directory to the path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

def test_router_imports():
    print("Testing router imports...")
    
    try:
        from app.routers.bookings_enhanced import router as bookings_router
        print(f"✅ bookings_enhanced: prefix={bookings_router.prefix}, routes={len(bookings_router.routes)}")
    except Exception as e:
        print(f"❌ bookings_enhanced: {e}")
    
    try:
        from app.routers.configuration import router as config_router
        print(f"✅ configuration: prefix={config_router.prefix}, routes={len(config_router.routes)}")
    except Exception as e:
        print(f"❌ configuration: {e}")
    
    try:
        from app.routers.front_desk_enhanced import router as fd_router
        print(f"✅ front_desk_enhanced: prefix={fd_router.prefix}, routes={len(fd_router.routes)}")
    except Exception as e:
        print(f"❌ front_desk_enhanced: {e}")
    
    try:
        from app.main import app
        all_routes = [route.path for route in app.routes if hasattr(route, 'path')]
        bookings_routes = [r for r in all_routes if 'bookings_enhanced' in r]
        print(f"\n✅ Main app has {len(all_routes)} total routes")
        print(f"✅ Bookings enhanced routes: {len(bookings_routes)}")
        if bookings_routes:
            print(f"   Sample: {bookings_routes[:3]}")
    except Exception as e:
        print(f"❌ Main app: {e}")

if __name__ == "__main__":
    test_router_imports()

