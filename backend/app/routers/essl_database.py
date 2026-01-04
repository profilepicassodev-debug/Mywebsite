"""
eSSL MS Access Database Router
Endpoints for reading and syncing data from eSSL MS Access database
Includes CSV upload as an alternative for serverless environments
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional
from datetime import datetime, date
from pydantic import BaseModel
import logging
from app.deps import get_current_user
from app.services.essl_database_service import (
    test_connection,
    get_table_names,
    get_attendance_records,
    get_users,
    sync_attendance_to_supabase,
    create_automatic_mappings,
    ESSL_DB_PATH
)

router = APIRouter(prefix="/essl/database", tags=["essl-database"])
logger = logging.getLogger(__name__)


class DatabasePathRequest(BaseModel):
    db_path: Optional[str] = None


@router.get("/test-connection")
async def test_db_connection(
    db_path: Optional[str] = Query(None, description="Path to eSSL database file"),
    user=Depends(get_current_user)
):
    """Test connection to eSSL MS Access database"""
    try:
        result = test_connection(db_path)
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error testing connection: {str(e)}")


@router.get("/tables")
async def list_tables(
    db_path: Optional[str] = Query(None, description="Path to eSSL database file"),
    user=Depends(get_current_user)
):
    """List all tables in eSSL database"""
    try:
        tables = get_table_names(db_path)
        return {
            "db_path": db_path or ESSL_DB_PATH,
            "tables": tables
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error listing tables: {str(e)}")


@router.get("/attendance")
async def get_attendance(
    db_path: Optional[str] = Query(None, description="Path to eSSL database file"),
    start_date: Optional[str] = Query(None, description="Start date (YYYY-MM-DD)"),
    end_date: Optional[str] = Query(None, description="End date (YYYY-MM-DD)"),
    user_id: Optional[str] = Query(None, description="Filter by user ID"),
    limit: int = Query(1000, ge=1, le=10000, description="Maximum records to return"),
    user=Depends(get_current_user)
):
    """Get attendance records from eSSL database"""
    try:
        start = None
        end = None
        
        if start_date:
            start = datetime.fromisoformat(start_date).date()
        if end_date:
            end = datetime.fromisoformat(end_date).date()
        
        records = get_attendance_records(
            db_path=db_path,
            start_date=start,
            end_date=end,
            user_id=user_id,
            limit=limit
        )
        
        return {
            "db_path": db_path or ESSL_DB_PATH,
            "total_records": len(records),
            "records": records
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error getting attendance: {str(e)}")


@router.get("/users")
async def get_db_users(
    db_path: Optional[str] = Query(None, description="Path to eSSL database file"),
    user=Depends(get_current_user)
):
    """Get user information from eSSL database"""
    try:
        users = get_users(db_path)
        return {
            "db_path": db_path or ESSL_DB_PATH,
            "total_users": len(users),
            "users": users
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error getting users: {str(e)}")


@router.post("/sync-attendance")
async def sync_attendance(
    db_path: Optional[str] = None,
    start_date: Optional[str] = None,
    end_date: Optional[str] = None,
    device_serial: str = "ESSL-DB-SYNC",
    auto_map: bool = True,
    user=Depends(get_current_user)
):
    """
    Sync attendance records from eSSL database to Supabase
    Creates essl_transactions records for imported data
    Automatically creates mappings if auto_map is True (default)
    """
    try:
        start = None
        end = None
        
        if start_date:
            start = datetime.fromisoformat(start_date).date()
        if end_date:
            end = datetime.fromisoformat(end_date).date()
        
        result = sync_attendance_to_supabase(
            db_path=db_path,
            start_date=start,
            end_date=end,
            device_serial=device_serial,
            auto_map=auto_map
        )
        
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error syncing attendance: {str(e)}")


@router.post("/auto-map")
async def auto_map_users(
    db_path: Optional[str] = None,
    device_serial: str = "ESSL-DB-SYNC",
    user=Depends(get_current_user)
):
    """
    Automatically create mappings between eSSL users and gym members/staff
    Matches based on phone number, email, or name
    """
    try:
        result = create_automatic_mappings(
            db_path=db_path,
            device_serial=device_serial
        )
        
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error creating mappings: {str(e)}")


@router.post("/upload-csv")
async def upload_csv_attendance(
    file: UploadFile = File(...),
    device_serial: str = Form("ESSL-CSV-UPLOAD"),
    auto_map: bool = Form(True),
    user=Depends(get_current_user)
):
    """
    Upload attendance records from CSV file exported from eSSL database
    CSV should have columns: UserID, DateTime/Date/Time, TransactionMode, etc.
    This is an alternative to direct database access for serverless environments
    """
    from app.services.supabase_client import get_client
    from app.services.essl_database_service import create_automatic_mappings
    
    supabase = get_client()
    
    try:
        # Read CSV file
        contents = await file.read()
        text = contents.decode('utf-8-sig')  # Handle BOM if present
        csv_reader = csv.DictReader(io.StringIO(text))
        
        records_processed = 0
        records_created = 0
        records_skipped = 0
        errors = []
        
        # Get user mappings
        mapping_query = supabase.table("essl_user_mapping").select("*").execute()
        mappings = {m["essl_user_id"]: m for m in (mapping_query.data or [])}
        
        # Process each row
        for row_num, row in enumerate(csv_reader, start=2):  # Start at 2 (row 1 is header)
            try:
                records_processed += 1
                
                # Extract data - handle various column name formats
                user_id = row.get("UserID") or row.get("UserId") or row.get("USERID") or row.get("User ID")
                date_time_str = row.get("DateTime") or row.get("Date") or row.get("Time") or row.get("CheckTime") or row.get("LogDateTime")
                transaction_mode = row.get("TransactionMode") or row.get("Mode") or row.get("Type") or "1"
                
                if not user_id or not date_time_str:
                    records_skipped += 1
                    continue
                
                # Parse datetime
                try:
                    # Try various datetime formats
                    dt = None
                    for fmt in ["%Y-%m-%d %H:%M:%S", "%Y/%m/%d %H:%M:%S", "%d/%m/%Y %H:%M:%S", 
                               "%Y-%m-%d", "%d-%m-%Y", "%m/%d/%Y"]:
                        try:
                            dt = datetime.strptime(date_time_str.strip(), fmt)
                            break
                        except:
                            continue
                    
                    if not dt:
                        records_skipped += 1
                        continue
                        
                    log_date_time = dt.isoformat()
                except Exception as e:
                    logger.warning(f"Error parsing datetime on row {row_num}: {e}")
                    records_skipped += 1
                    continue
                
                # Get mapping - try different formats of user_id
                mapping = mappings.get(str(user_id)) or mappings.get(int(user_id)) if user_id.isdigit() else None
                if not mapping:
                    # Skip this record if no mapping exists
                    # User should run auto-map first or create mappings manually
                    records_skipped += 1
                    continue
                
                # Create transaction record
                transaction_data = {
                    "essl_user_id": str(user_id),
                    "log_date_time": log_date_time,
                    "transaction_mode": str(transaction_mode),
                    "serial_number": device_serial,
                    "source": "csv_upload",
                    "uploaded_by": user.get("userId") or user.get("id"),
                    "uploaded_at": datetime.utcnow().isoformat()
                }
                
                # Check if transaction already exists
                existing = supabase.table("essl_transactions").select("id").eq("essl_user_id", str(user_id)).eq("log_date_time", log_date_time).execute()
                if existing.data:
                    records_skipped += 1
                    continue
                
                result = supabase.table("essl_transactions").insert(transaction_data).execute()
                if result.data:
                    records_created += 1
                    
                    # Create attendance record if mapped to member
                    if mapping.get("member_id"):
                        attendance_data = {
                            "member_id": mapping["member_id"],
                            "location_id": mapping.get("location_id"),
                            "check_in": log_date_time,
                            "source": "essl",
                            "device_serial": device_serial
                        }
                        supabase.table("attendance").insert(attendance_data).execute()
                        
            except Exception as e:
                logger.error(f"Error processing row {row_num}: {e}")
                errors.append(f"Row {row_num}: {str(e)}")
                records_skipped += 1
        
        return {
            "success": True,
            "message": f"Processed {records_processed} records from CSV",
            "records_processed": records_processed,
            "records_created": records_created,
            "records_skipped": records_skipped,
            "errors": errors[:10] if errors else []  # Limit errors in response
        }
        
    except Exception as e:
        logger.error(f"Error uploading CSV: {e}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Error processing CSV file: {str(e)}")


@router.get("/info")
async def get_database_info(
    db_path: Optional[str] = Query(None, description="Path to eSSL database file"),
    user=Depends(get_current_user)
):
    """Get database information including connection status and available tables"""
    try:
        connection_status = test_connection(db_path)
        tables = get_table_names(db_path) if connection_status.get("connected") else []
        
        return {
            "db_path": db_path or ESSL_DB_PATH,
            "connection": connection_status,
            "tables": tables,
            "default_path": ESSL_DB_PATH
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error getting database info: {str(e)}")
