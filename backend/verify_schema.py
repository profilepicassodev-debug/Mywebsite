"""
Schema Verification Script
Checks all tables, indexes, and seed data in supabase_schema.sql
"""
import re
from collections import defaultdict

def parse_schema():
    """Parse the schema file to extract tables, indexes, and seed data"""
    with open('supabase_schema.sql', 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Extract all table names
    table_pattern = r'CREATE TABLE IF NOT EXISTS (\w+)'
    tables = re.findall(table_pattern, content)
    
    # Extract all indexes
    index_pattern = r'CREATE INDEX IF NOT EXISTS (\w+) ON (\w+)\(([^)]+)\)'
    indexes = re.findall(index_pattern, content)
    
    # Extract all INSERT statements
    insert_pattern = r'INSERT INTO (\w+)'
    inserts = re.findall(insert_pattern, content)
    
    # Group indexes by table
    table_indexes = defaultdict(list)
    for idx_name, table, columns in indexes:
        table_indexes[table].append((idx_name, columns))
    
    # Count inserts per table
    insert_counts = defaultdict(int)
    for table in inserts:
        insert_counts[table] += 1
    
    return {
        'tables': set(tables),
        'indexes': table_indexes,
        'inserts': insert_counts
    }

def check_critical_indexes():
    """Check if critical tables have proper indexes"""
    critical_checks = {
        'users': ['email', 'role', 'location_id'],
        'members': ['email', 'phone', 'location_id', 'status', 'created_by'],
        'enquiries': ['status', 'location_id', 'created_by'],
        'attendance': ['member_id', 'check_in', 'location_id'],
        'bookings': ['member_id', 'date', 'location_id'],
        'payments': ['member_id', 'location_id', 'payment_date'],
        'followups': ['member_id', 'status', 'next_followup_date'],
        'front_desk_targets': ['user_id', 'target_year', 'target_month'],
        'front_desk_performance': ['user_id', 'period_type'],
    }
    
    schema_data = parse_schema()
    issues = []
    
    for table, required_fields in critical_checks.items():
        if table not in schema_data['tables']:
            issues.append(f"❌ Table '{table}' not found")
            continue
        
        table_idx_columns = set()
        for idx_name, columns in schema_data['indexes'].get(table, []):
            # Extract column names from index definition
            cols = [col.strip().split()[0] for col in columns.split(',')]
            table_idx_columns.update(cols)
        
        missing = [field for field in required_fields if field not in table_idx_columns]
        if missing:
            issues.append(f"⚠️  Table '{table}' missing indexes for: {', '.join(missing)}")
        else:
            print(f"✅ Table '{table}' has all critical indexes")
    
    return issues

def main():
    print("=" * 60)
    print("SCHEMA VERIFICATION REPORT")
    print("=" * 60)
    
    schema_data = parse_schema()
    
    print(f"\n📊 STATISTICS:")
    print(f"   Total Tables: {len(schema_data['tables'])}")
    print(f"   Total Indexes: {sum(len(idxs) for idxs in schema_data['indexes'].values())}")
    print(f"   Tables with Seed Data: {len(schema_data['inserts'])}")
    
    print(f"\n📋 TABLES WITH SEED DATA:")
    for table, count in sorted(schema_data['inserts'].items()):
        print(f"   ✅ {table}: {count} INSERT statement(s)")
    
    print(f"\n🔍 CRITICAL INDEXES CHECK:")
    issues = check_critical_indexes()
    
    if issues:
        print(f"\n⚠️  ISSUES FOUND:")
        for issue in issues:
            print(f"   {issue}")
    else:
        print(f"\n✅ All critical indexes are present!")
    
    print(f"\n📝 TABLES WITHOUT SEED DATA:")
    tables_without_seed = schema_data['tables'] - set(schema_data['inserts'].keys())
    if tables_without_seed:
        for table in sorted(tables_without_seed):
            print(f"   ⚠️  {table}")
    else:
        print("   ✅ All tables have seed data!")
    
    print("\n" + "=" * 60)

if __name__ == '__main__':
    main()

