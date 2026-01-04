"""
eSSL MS Access Database Service
Reads attendance data directly from eSSL eTimeTrackLite MS Access database
Includes automatic mapping of eSSL users to gym members/staff
"""
import os
from typing import List, Dict, Any, Optional, Tuple
from datetime import datetime, date
import logging

logger = logging.getLogger(__name__)

# Default database path
ESSL_DB_PATH = os.getenv("ESSL_DB_PATH", "C:\\Program Files (x86)\\essl\\eTimeTrackLite\\eTimeTrackLite1.mdb")

try:
    import pyodbc
    PYODBC_AVAILABLE = True
except ImportError:
    PYODBC_AVAILABLE = False
    logger.warning("pyodbc not available. Install it to use eSSL database integration: pip install pyodbc")


def get_connection_string(db_path: str = None) -> str:
    """
    Get MS Access connection string
    
    Args:
        db_path: Path to .mdb file
    
    Returns:
        Connection string for pyodbc
    """
    db_path = db_path or ESSL_DB_PATH
    
    # MS Access connection string
    # Driver may vary: Microsoft Access Driver (*.mdb) or Microsoft Access Driver (*.mdb, *.accdb)
    connection_string = (
        f"Driver={{Microsoft Access Driver (*.mdb, *.accdb)}};"
        f"DBQ={db_path};"
    )
    
    return connection_string


def test_connection(db_path: str = None) -> Dict[str, Any]:
    """
    Test connection to eSSL database
    
    Args:
        db_path: Path to .mdb file
    
    Returns:
        Dict with connection status
    """
    if not PYODBC_AVAILABLE:
        # Check if we're in a serverless/cloud environment
        import platform
        is_linux = platform.system() == "Linux"
        is_serverless = os.getenv("VERCEL") is not None or os.getenv("AWS_LAMBDA_FUNCTION_NAME") is not None
        
        if is_linux or is_serverless:
            return {
                "connected": False,
                "error": "pyodbc and Microsoft Access ODBC drivers are not available in serverless/cloud environments. This feature requires a Windows machine with Microsoft Access ODBC drivers installed. Please run this on a local Windows server or use a Windows-based deployment.",
                "platform": platform.system(),
                "environment": "serverless" if is_serverless else "linux",
                "solution": "Deploy to a Windows server or run locally on Windows with ODBC drivers installed"
            }
        else:
            return {
                "connected": False,
                "error": "pyodbc not installed. Please install it: pip install pyodbc. Also ensure Microsoft Access Database Engine (ODBC driver) is installed on Windows.",
                "platform": platform.system(),
                "solution": "Install pyodbc: pip install pyodbc, and install Microsoft Access Database Engine from Microsoft's website"
            }
    
    db_path = db_path or ESSL_DB_PATH
    
    if not os.path.exists(db_path):
        return {
            "connected": False,
            "error": f"Database file not found: {db_path}",
            "db_path": db_path,
            "solution": "Ensure the eSSL database file exists at the specified path"
        }
    
    try:
        conn_str = get_connection_string(db_path)
        conn = pyodbc.connect(conn_str)
        conn.close()
        
        return {
            "connected": True,
            "db_path": db_path,
            "message": "Connection successful"
        }
    except pyodbc.Error as e:
        return {
            "connected": False,
            "error": str(e),
            "db_path": db_path
        }
    except Exception as e:
        return {
            "connected": False,
            "error": f"Unexpected error: {str(e)}",
            "db_path": db_path
        }


def get_table_names(db_path: str = None) -> List[str]:
    """
    Get list of table names from database
    
    Args:
        db_path: Path to .mdb file
    
    Returns:
        List of table names
    """
    if not PYODBC_AVAILABLE:
        return []
    
    db_path = db_path or ESSL_DB_PATH
    
    try:
        conn_str = get_connection_string(db_path)
        conn = pyodbc.connect(conn_str)
        cursor = conn.cursor()
        
        # Get table names
        tables = cursor.tables(tableType='TABLE')
        table_names = [table.table_name for table in tables]
        
        cursor.close()
        conn.close()
        
        return table_names
    except Exception as e:
        logger.error(f"Error getting table names: {e}")
        return []


def get_attendance_records(
    db_path: str = None,
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    user_id: Optional[str] = None,
    limit: int = 1000
) -> List[Dict[str, Any]]:
    """
    Get attendance records from eSSL database
    
    Common table names in eSSL databases:
    - TRANSLOG (transaction log)
    - TRANSACTION_LOG
    - ATTENDANCE
    - USERINFO (user information)
    - USER (user information)
    
    Args:
        db_path: Path to .mdb file
        start_date: Start date filter
        end_date: End date filter
        user_id: User ID filter
        limit: Maximum records to return
    
    Returns:
        List of attendance records
    """
    if not PYODBC_AVAILABLE:
        logger.error("pyodbc not available")
        return []
    
    db_path = db_path or ESSL_DB_PATH
    
    try:
        conn_str = get_connection_string(db_path)
        conn = pyodbc.connect(conn_str)
        cursor = conn.cursor()
        
        # Try to find the attendance/transaction table
        table_names = [t.table_name for t in cursor.tables(tableType='TABLE')]
        logger.info(f"Available tables: {table_names}")
        
        # Common table names for attendance/transactions
        attendance_table = None
        for possible_name in ['TRANSLOG', 'TRANSACTION_LOG', 'ATTENDANCE', 'Log']:
            if possible_name in table_names:
                attendance_table = possible_name
                break
        
        if not attendance_table:
            # Use first table as fallback
            if table_names:
                attendance_table = table_names[0]
            else:
                logger.error("No tables found in database")
                cursor.close()
                conn.close()
                return []
        
        logger.info(f"Using table: {attendance_table}")
        
        # Get column names
        columns_info = cursor.columns(table=attendance_table)
        column_names = [col.column_name for col in columns_info]
        logger.info(f"Table columns: {column_names}")
        
        # Build query - try to identify date/time and user ID columns
        # Common column names:
        # Date/Time: LogDateTime, DateTime, Date, Time, TIMESTAMP, CHECKTIME
        # User ID: UserId, UserID, PIN, ID, EMPID, USERID
        
        date_column = None
        user_id_column = None
        
        for col in column_names:
            col_upper = col.upper()
            if any(keyword in col_upper for keyword in ['DATE', 'TIME', 'TIMESTAMP', 'CHECKTIME', 'LOG']):
                date_column = col
            if any(keyword in col_upper for keyword in ['USERID', 'PIN', 'ID', 'EMPID']):
                if 'USERID' in col_upper or 'USER' in col_upper:
                    user_id_column = col
        
        if not date_column:
            # Use first column as fallback
            date_column = column_names[0] if column_names else None
        if not user_id_column:
            # Try to find any ID-like column
            for col in column_names:
                if 'ID' in col.upper() or 'PIN' in col.upper():
                    user_id_column = col
                    break
        
        # Build SELECT query
        select_columns = ", ".join(column_names)
        query = f"SELECT TOP {limit} {select_columns} FROM [{attendance_table}]"
        
        conditions = []
        params = []
        
        if start_date and date_column:
            conditions.append(f"[{date_column}] >= ?")
            params.append(start_date)
        
        if end_date and date_column:
            conditions.append(f"[{date_column}] <= ?")
            params.append(end_date)
        
        if user_id and user_id_column:
            conditions.append(f"[{user_id_column}] = ?")
            params.append(user_id)
        
        if conditions:
            query += " WHERE " + " AND ".join(conditions)
        
        # Add ORDER BY if date column exists
        if date_column:
            query += f" ORDER BY [{date_column}] DESC"
        
        logger.info(f"Executing query: {query}")
        logger.info(f"Parameters: {params}")
        
        cursor.execute(query, params)
        
        # Fetch all records
        records = []
        for row in cursor.fetchall():
            record = {}
            for i, col_name in enumerate(column_names):
                value = row[i]
                # Convert datetime objects to ISO format strings
                if isinstance(value, datetime):
                    record[col_name] = value.isoformat()
                elif isinstance(value, date):
                    record[col_name] = value.isoformat()
                elif value is None:
                    record[col_name] = None
                else:
                    record[col_name] = str(value)
            records.append(record)
        
        cursor.close()
        conn.close()
        
        logger.info(f"Retrieved {len(records)} records")
        return records
        
    except pyodbc.Error as e:
        logger.error(f"Database error: {e}")
        return []
    except Exception as e:
        logger.error(f"Error getting attendance records: {e}", exc_info=True)
        return []


def get_users(db_path: str = None) -> List[Dict[str, Any]]:
    """
    Get user information from eSSL database
    
    Common table names: USERINFO, USER, EMPLOYEE, MEMBER
    
    Args:
        db_path: Path to .mdb file
    
    Returns:
        List of user records
    """
    if not PYODBC_AVAILABLE:
        return []
    
    db_path = db_path or ESSL_DB_PATH
    
    try:
        conn_str = get_connection_string(db_path)
        conn = pyodbc.connect(conn_str)
        cursor = conn.cursor()
        
        # Get table names
        table_names = [t.table_name for t in cursor.tables(tableType='TABLE')]
        
        # Try to find user table
        user_table = None
        for possible_name in ['USERINFO', 'USER', 'EMPLOYEE', 'MEMBER']:
            if possible_name in table_names:
                user_table = possible_name
                break
        
        if not user_table:
            cursor.close()
            conn.close()
            return []
        
        # Get column names
        columns_info = cursor.columns(table=user_table)
        column_names = [col.column_name for col in columns_info]
        
        # Build query
        select_columns = ", ".join(column_names)
        query = f"SELECT {select_columns} FROM [{user_table}]"
        
        cursor.execute(query)
        
        # Fetch all records
        users = []
        for row in cursor.fetchall():
            user = {}
            for i, col_name in enumerate(column_names):
                value = row[i]
                if isinstance(value, datetime):
                    user[col_name] = value.isoformat()
                elif isinstance(value, date):
                    user[col_name] = value.isoformat()
                elif value is None:
                    user[col_name] = None
                else:
                    user[col_name] = str(value)
            users.append(user)
        
        cursor.close()
        conn.close()
        
        return users
        
    except Exception as e:
        logger.error(f"Error getting users: {e}", exc_info=True)
        return []


def normalize_phone(phone: str) -> str:
    """Normalize phone number for matching"""
    if not phone:
        return ""
    # Remove all non-digit characters
    normalized = ''.join(filter(str.isdigit, str(phone)))
    # Remove leading country code if present (assuming 10-digit numbers)
    if len(normalized) > 10:
        normalized = normalized[-10:]
    return normalized


def normalize_name(name: str) -> str:
    """Normalize name for matching"""
    if not name:
        return ""
    # Convert to lowercase and remove extra spaces
    return " ".join(str(name).lower().split())


def find_matching_member_or_staff(
    essl_user: Dict[str, Any],
    members: List[Dict[str, Any]],
    staff: List[Dict[str, Any]]
) -> Tuple[Optional[str], Optional[str], str]:
    """
    Automatically find matching member or staff for eSSL user
    
    Returns:
        Tuple of (member_id, staff_id, user_type)
    """
    from app.services.supabase_client import get_client
    
    supabase = get_client()
    
    # Try to find staff users
    try:
        staff_result = supabase.table("users").select("id, name, email, phone").execute()
        staff_list = staff_result.data if staff_result.data else []
    except:
        staff_list = []
    
    # Extract identifiers from eSSL user
    essl_user_id = None
    essl_phone = None
    essl_name = None
    essl_email = None
    
    for key, value in essl_user.items():
        key_upper = key.upper()
        value_str = str(value).strip() if value else ""
        
        # Find User ID
        if 'USERID' in key_upper or ('USER' in key_upper and 'ID' in key_upper) or 'PIN' in key_upper:
            if not essl_user_id and value_str:
                essl_user_id = value_str
        
        # Find Phone
        if 'PHONE' in key_upper or 'MOBILE' in key_upper or 'TEL' in key_upper:
            if not essl_phone and value_str:
                essl_phone = value_str
        
        # Find Name
        if 'NAME' in key_upper or 'FULLNAME' in key_upper or 'FULL_NAME' in key_upper:
            if not essl_name and value_str:
                essl_name = value_str
        
        # Find Email
        if 'EMAIL' in key_upper or 'MAIL' in key_upper:
            if not essl_email and value_str:
                essl_email = value_str
    
    if not essl_user_id:
        return None, None, "unknown"
    
    # Normalize phone for matching
    normalized_essl_phone = normalize_phone(essl_phone) if essl_phone else ""
    normalized_essl_name = normalize_name(essl_name) if essl_name else ""
    normalized_essl_email = normalize_name(essl_email) if essl_email else ""
    
    # Try to match by phone number (most reliable)
    if normalized_essl_phone:
        # Check members
        for member in members:
            member_phone = normalize_phone(member.get("phone") or member.get("mobile") or "")
            if member_phone and member_phone == normalized_essl_phone:
                logger.info(f"Matched eSSL user {essl_user_id} to member {member.get('id')} by phone")
                return member.get("id") or member.get("_id"), None, "member"
        
        # Check staff
        for staff_member in staff_list:
            staff_phone = normalize_phone(staff_member.get("phone") or "")
            if staff_phone and staff_phone == normalized_essl_phone:
                logger.info(f"Matched eSSL user {essl_user_id} to staff {staff_member.get('id')} by phone")
                return None, staff_member.get("id"), "staff"
    
    # Try to match by email
    if normalized_essl_email:
        # Check members
        for member in members:
            member_email = normalize_name(member.get("email") or "")
            if member_email and member_email == normalized_essl_email:
                logger.info(f"Matched eSSL user {essl_user_id} to member {member.get('id')} by email")
                return member.get("id") or member.get("_id"), None, "member"
        
        # Check staff
        for staff_member in staff_list:
            staff_email = normalize_name(staff_member.get("email") or "")
            if staff_email and staff_email == normalized_essl_email:
                logger.info(f"Matched eSSL user {essl_user_id} to staff {staff_member.get('id')} by email")
                return None, staff_member.get("id"), "staff"
    
    # Try to match by name (less reliable, but useful)
    if normalized_essl_name:
        name_parts = normalized_essl_name.split()
        if len(name_parts) >= 2:
            first_name = name_parts[0]
            last_name = " ".join(name_parts[1:])
            
            # Check members
            for member in members:
                member_first = normalize_name(member.get("first_name") or member.get("firstName") or "")
                member_last = normalize_name(member.get("last_name") or member.get("lastName") or "")
                if member_first == first_name and member_last == last_name:
                    logger.info(f"Matched eSSL user {essl_user_id} to member {member.get('id')} by name")
                    return member.get("id") or member.get("_id"), None, "member"
            
            # Check staff
            for staff_member in staff_list:
                staff_name = normalize_name(staff_member.get("name") or "")
                staff_name_parts = staff_name.split()
                if len(staff_name_parts) >= 2:
                    staff_first = staff_name_parts[0]
                    staff_last = " ".join(staff_name_parts[1:])
                    if staff_first == first_name and staff_last == last_name:
                        logger.info(f"Matched eSSL user {essl_user_id} to staff {staff_member.get('id')} by name")
                        return None, staff_member.get("id"), "staff"
    
    return None, None, "unmapped"


def create_automatic_mappings(
    db_path: str = None,
    device_serial: str = "ESSL-DB-SYNC",
    members: List[Dict[str, Any]] = None,
    staff: List[Dict[str, Any]] = None
) -> Dict[str, Any]:
    """
    Automatically create mappings between eSSL users and gym members/staff
    
    Args:
        db_path: Path to .mdb file
        device_serial: Device serial number
        members: List of members from Supabase (optional, will fetch if not provided)
        staff: List of staff from Supabase (optional, will fetch if not provided)
    
    Returns:
        Dict with mapping results
    """
    from app.services.supabase_client import get_client
    
    supabase = get_client()
    
    # Fetch members if not provided
    if members is None:
        try:
            members_result = supabase.table("members").select("id, first_name, last_name, email, phone, mobile").execute()
            members = members_result.data if members_result.data else []
        except Exception as e:
            logger.error(f"Error fetching members: {e}")
            members = []
    
    # Fetch staff if not provided
    if staff is None:
        try:
            staff_result = supabase.table("users").select("id, name, email, phone").execute()
            staff = staff_result.data if staff_result.data else []
        except Exception as e:
            logger.error(f"Error fetching staff: {e}")
            staff = []
    
    # Get eSSL users
    essl_users = get_users(db_path)
    
    if not essl_users:
        return {
            "success": False,
            "message": "No users found in eSSL database",
            "mappings_created": 0,
            "mappings_failed": 0
        }
    
    mappings_created = 0
    mappings_failed = 0
    mappings_skipped = 0
    
    for essl_user in essl_users:
        try:
            # Find matching member or staff
            member_id, staff_id, user_type = find_matching_member_or_staff(essl_user, members, staff)
            
            if user_type == "unmapped" or user_type == "unknown":
                mappings_failed += 1
                continue
            
            # Extract eSSL User ID
            essl_user_id = None
            for key, value in essl_user.items():
                key_upper = key.upper()
                if 'USERID' in key_upper or ('USER' in key_upper and 'ID' in key_upper) or 'PIN' in key_upper:
                    if value:
                        essl_user_id = str(value).strip()
                        break
            
            if not essl_user_id:
                mappings_failed += 1
                continue
            
            # Check if mapping already exists
            existing = supabase.table("essl_user_mapping").select("id").eq(
                "essl_user_id", essl_user_id
            ).eq("device_serial_number", device_serial).execute()
            
            if existing.data:
                mappings_skipped += 1
                continue
            
            # Create mapping
            mapping_data = {
                "essl_user_id": essl_user_id,
                "member_id": member_id,
                "staff_id": staff_id,
                "user_type": user_type,
                "device_serial_number": device_serial,
                "is_active": True
            }
            
            result = supabase.table("essl_user_mapping").insert(mapping_data).execute()
            
            if result.data:
                mappings_created += 1
                logger.info(f"Created mapping: eSSL User {essl_user_id} -> {user_type} {member_id or staff_id}")
            else:
                mappings_failed += 1
                
        except Exception as e:
            logger.error(f"Error creating mapping for eSSL user: {e}", exc_info=True)
            mappings_failed += 1
    
    return {
        "success": True,
        "mappings_created": mappings_created,
        "mappings_failed": mappings_failed,
        "mappings_skipped": mappings_skipped,
        "total_essl_users": len(essl_users)
    }


def sync_attendance_to_supabase(
    db_path: str = None,
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    device_serial: str = "ESSL-DB-SYNC",
    auto_map: bool = True
) -> Dict[str, Any]:
    """
    Sync attendance records from eSSL database to Supabase
    Creates essl_transactions records for imported data
    Optionally creates automatic mappings if auto_map is True
    
    Args:
        db_path: Path to .mdb file
        start_date: Start date for sync
        end_date: End date for sync
        device_serial: Device serial number to use for synced records
        auto_map: Whether to automatically create mappings
    
    Returns:
        Dict with sync results
    """
    from app.services.supabase_client import get_client
    from datetime import datetime as dt
    
    supabase = get_client()
    
    # Auto-map if requested
    mapping_result = None
    if auto_map:
        try:
            mapping_result = create_automatic_mappings(db_path, device_serial)
            logger.info(f"Auto-mapping result: {mapping_result}")
        except Exception as e:
            logger.error(f"Error during auto-mapping: {e}", exc_info=True)
    
    records = get_attendance_records(db_path, start_date, end_date)
    
    if not records:
        return {
            "success": False,
            "message": "No records found",
            "records_processed": 0,
            "mapping_result": mapping_result
        }
    
    # Process records and insert into essl_transactions
    processed = 0
    errors = 0
    
    for record in records:
        try:
            # Try to identify key fields
            user_id = None
            log_datetime = None
            
            for key, value in record.items():
                key_upper = key.upper()
                if 'USERID' in key_upper or ('USER' in key_upper and 'ID' in key_upper):
                    user_id = str(value) if value else None
                if 'DATE' in key_upper and 'TIME' in key_upper:
                    if value:
                        try:
                            log_datetime = dt.fromisoformat(value.replace('Z', '+00:00')) if isinstance(value, str) else value
                        except:
                            pass
                elif 'DATE' in key_upper and log_datetime is None:
                    if value:
                        try:
                            if isinstance(value, str):
                                log_datetime = dt.fromisoformat(value.replace('Z', '+00:00'))
                            else:
                                log_datetime = value
                        except:
                            pass
            
            if not user_id or not log_datetime:
                # Skip records without required fields
                continue
            
            # Check if transaction already exists
            existing = supabase.table("essl_transactions").select("id").eq(
                "essl_user_id", user_id
            ).eq("serial_number", device_serial).eq(
                "log_date_time", log_datetime.isoformat()
            ).execute()
            
            if existing.data:
                # Already exists, skip
                continue
            
            # Insert transaction
            transaction_data = {
                "essl_user_id": user_id,
                "log_date_time": log_datetime.isoformat(),
                "serial_number": device_serial,
                "transaction_mode": "manual_sync",
                "direction": "in",
                "raw_data": record,
                "processed": False
            }
            
            supabase.table("essl_transactions").insert(transaction_data).execute()
            processed += 1
            
        except Exception as e:
            logger.error(f"Error processing record: {e}", exc_info=True)
            errors += 1
    
    return {
        "success": True,
        "records_processed": processed,
        "errors": errors,
        "total_records": len(records),
        "mapping_result": mapping_result
    }
