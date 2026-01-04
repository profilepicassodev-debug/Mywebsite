'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { toast } from 'sonner';
import { esslApi } from '@/lib/services/api.service';
import { Search, Filter, Clock, CheckCircle, XCircle, Activity, Database, RefreshCw, Calendar, Code, FileJson } from 'lucide-react';
import { format } from 'date-fns';

interface ESSLTransaction {
  id: string;
  essl_user_id: string;
  log_date_time: string;
  serial_number: string;
  transaction_mode?: string;
  direction?: string;
  processed: boolean;
  attendance_id?: string;
  staff_attendance_id?: string;
  error_message?: string;
  essl_user_mapping?: {
    member_id?: string;
    staff_id?: string;
    user_type: string;
    members?: {
      first_name: string;
      last_name?: string;
      phone?: string;
    };
    users?: {
      name: string;
      email?: string;
    };
  };
}

interface ESSLStats {
  recent_transactions_count?: number;
  unprocessed_transactions_count?: number;
  active_devices_count?: number;
  total_user_mappings?: number;
}

export default function ESSLPage() {
  const router = useRouter();
  const { data: session, status } = useSession();
  const [transactions, setTransactions] = useState<ESSLTransaction[]>([]);
  const [rawTransactions, setRawTransactions] = useState<any[]>([]);
  const [stats, setStats] = useState<ESSLStats>({});
  const [isLoading, setIsLoading] = useState(true);
  const [isLoadingRaw, setIsLoadingRaw] = useState(false);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterProcessed, setFilterProcessed] = useState<string>('all');
  const [limit, setLimit] = useState(100);
  const [activeTab, setActiveTab] = useState<'transactions' | 'raw-data'>('transactions');

  useEffect(() => {
    if (status === "loading") return;
    if (status === "unauthenticated") {
      router.push('/login');
      return;
    }
    // Allow any authenticated user to view raw data
    if (activeTab === 'transactions') {
      const allowedRoles = ['admin', 'super_admin', 'superadmin'];
      if (!allowedRoles.includes(session?.user?.role || '')) {
        router.push('/login');
        return;
      }
      fetchData();
    } else if (activeTab === 'raw-data') {
      fetchRawData();
    }
  }, [session, status, router, filterProcessed, limit, activeTab]);

  const fetchData = async () => {
    setIsLoading(true);
    try {
      // Fetch transactions
      const params: any = { limit };
      if (filterProcessed !== 'all') {
        params.processed = filterProcessed === 'processed';
      }
      const transactionsResponse = await esslApi.getTransactions(params);
      setTransactions(Array.isArray(transactionsResponse.data) ? transactionsResponse.data : []);

      // Fetch diagnostics/stats
      try {
        const diagnosticsResponse = await esslApi.getDiagnostics();
        setStats(diagnosticsResponse || {});
      } catch (error) {
        console.warn('Could not fetch diagnostics:', error);
      }
    } catch (error: any) {
      console.error('Error fetching ESSL data:', error);
      toast.error('Failed to fetch ESSL data');
      setTransactions([]);
    } finally {
      setIsLoading(false);
    }
  };

  const fetchRawData = async () => {
    setIsLoadingRaw(true);
    try {
      const response = await esslApi.getRawTransactions({ limit: 500 });
      const data = response?.data || response;
      setRawTransactions(data.transactions || []);
    } catch (error: any) {
      console.error('Error fetching raw ESSL data:', error);
      toast.error('Failed to fetch raw data');
      setRawTransactions([]);
    } finally {
      setIsLoadingRaw(false);
    }
  };

  const filteredTransactions = transactions.filter((tx) => {
    const matchesSearch = !searchTerm ||
      tx.essl_user_id?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      tx.serial_number?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      tx.essl_user_mapping?.members?.first_name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      tx.essl_user_mapping?.users?.name?.toLowerCase().includes(searchTerm.toLowerCase());
    return matchesSearch;
  });

  const formatDateTime = (dateStr: string) => {
    if (!dateStr) return '--';
    try {
      return format(new Date(dateStr), 'dd-MM-yyyy HH:mm:ss');
    } catch {
      return dateStr;
    }
  };

  const getUserName = (tx: ESSLTransaction) => {
    if (tx.essl_user_mapping?.user_type === 'member' && tx.essl_user_mapping?.members) {
      const m = tx.essl_user_mapping.members;
      return `${m.first_name || ''} ${m.last_name || ''}`.trim() || 'Unknown Member';
    }
    if (tx.essl_user_mapping?.user_type === 'staff' && tx.essl_user_mapping?.users) {
      return tx.essl_user_mapping.users.name || 'Unknown Staff';
    }
    return `User ID: ${tx.essl_user_id}`;
  };

  return (
    <div className="space-y-6 p-6 gradient-mesh min-h-screen">
      {/* Header */}
      <div className="flex items-center justify-between glass-card-strong p-6 rounded-2xl">
        <div className="flex items-center gap-4">
          <div className="h-12 w-12 rounded-xl bg-gradient-to-br from-blue-500 to-cyan-600 flex items-center justify-center shadow-lg">
            <Activity className="text-white h-6 w-6" />
          </div>
          <div>
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">eSSL Biometric Integration</h1>
            <p className="text-sm text-gray-600 font-medium mt-1">View transactions and verify device connectivity</p>
          </div>
        </div>
        <button
          onClick={fetchData}
          className="btn-glass-primary flex items-center gap-2"
          disabled={isLoading}
        >
          <RefreshCw className={`h-5 w-5 ${isLoading ? 'animate-spin' : ''}`} />
          Refresh
        </button>
      </div>

      {/* Stats Cards */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div className="glass-card-premium p-6 rounded-2xl">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-semibold text-gray-600">Recent Transactions</p>
              <p className="text-2xl font-black text-gray-900 mt-2">{stats.recent_transactions_count ?? 0}</p>
            </div>
            <div className="p-3 rounded-xl bg-blue-100/50">
              <Database className="h-6 w-6 text-blue-600" />
            </div>
          </div>
        </div>
        <div className="glass-card-premium p-6 rounded-2xl">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-semibold text-gray-600">Unprocessed</p>
              <p className="text-2xl font-black text-gray-900 mt-2">{stats.unprocessed_transactions_count ?? 0}</p>
            </div>
            <div className="p-3 rounded-xl bg-yellow-100/50">
              <Clock className="h-6 w-6 text-yellow-600" />
            </div>
          </div>
        </div>
        <div className="glass-card-premium p-6 rounded-2xl">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-semibold text-gray-600">Active Devices</p>
              <p className="text-2xl font-black text-gray-900 mt-2">{stats.active_devices_count ?? 0}</p>
            </div>
            <div className="p-3 rounded-xl bg-green-100/50">
              <Activity className="h-6 w-6 text-green-600" />
            </div>
          </div>
        </div>
        <div className="glass-card-premium p-6 rounded-2xl">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-semibold text-gray-600">User Mappings</p>
              <p className="text-2xl font-black text-gray-900 mt-2">{stats.total_user_mappings ?? 0}</p>
            </div>
            <div className="p-3 rounded-xl bg-purple-100/50">
              <CheckCircle className="h-6 w-6 text-purple-600" />
            </div>
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div className="glass-card-premium p-2 rounded-2xl flex gap-2">
        <button
          onClick={() => setActiveTab('transactions')}
          className={`px-6 py-3 rounded-xl font-bold text-sm transition-all flex items-center gap-2 ${
            activeTab === 'transactions'
              ? 'bg-gradient-to-r from-blue-500 to-cyan-600 text-white shadow-lg'
              : 'text-gray-700 hover:bg-gray-100/50'
          }`}
        >
          <Activity className="h-4 w-4" />
          Transactions
        </button>
        <button
          onClick={() => setActiveTab('raw-data')}
          className={`px-6 py-3 rounded-xl font-bold text-sm transition-all flex items-center gap-2 ${
            activeTab === 'raw-data'
              ? 'bg-gradient-to-r from-blue-500 to-cyan-600 text-white shadow-lg'
              : 'text-gray-700 hover:bg-gray-100/50'
          }`}
        >
          <FileJson className="h-4 w-4" />
          Raw Data Dump
        </button>
      </div>

      {/* Filters - Only show for transactions tab */}
      {activeTab === 'transactions' && (
      <div className="glass-card-premium flex flex-wrap items-center gap-4 p-6 rounded-2xl">
        <div className="flex-1 min-w-[200px]">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400 h-4 w-4" />
            <input
              id="essl-search"
              name="essl-search"
              type="text"
              placeholder="Search by user ID, serial number, or name"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl"
            />
          </div>
        </div>
        <select
          id="essl-filter-processed"
          name="essl-filter-processed"
          value={filterProcessed}
          onChange={(e) => setFilterProcessed(e.target.value)}
          className="glass-input px-4 py-2.5 rounded-xl font-medium"
        >
          <option value="all">All Transactions</option>
          <option value="processed">Processed Only</option>
          <option value="unprocessed">Unprocessed Only</option>
        </select>
        <select
          id="essl-limit"
          name="essl-limit"
          value={limit}
          onChange={(e) => setLimit(Number(e.target.value))}
          className="glass-input px-4 py-2.5 rounded-xl font-medium"
        >
          <option value={50}>50 Records</option>
          <option value={100}>100 Records</option>
          <option value={200}>200 Records</option>
          <option value={500}>500 Records</option>
        </select>
      </div>
      )}

      {/* Transactions Table */}
      {activeTab === 'transactions' && (
      <div className="glass-card-strong rounded-2xl overflow-hidden shadow-xl">
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead className="bg-gradient-to-r from-blue-50 to-purple-50">
              <tr>
                <th className="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Date/Time</th>
                <th className="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">User</th>
                <th className="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">eSSL User ID</th>
                <th className="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Device Serial</th>
                <th className="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Mode</th>
                <th className="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Status</th>
                <th className="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Error</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-200/50">
              {isLoading ? (
                <tr>
                  <td colSpan={7} className="px-6 py-8 text-center">
                    <div className="flex items-center justify-center">
                      <RefreshCw className="h-6 w-6 animate-spin text-blue-600" />
                      <span className="ml-2 text-gray-600">Loading transactions...</span>
                    </div>
                  </td>
                </tr>
              ) : filteredTransactions.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-6 py-8 text-center text-gray-500">
                    No transactions found
                  </td>
                </tr>
              ) : (
                filteredTransactions.map((tx) => (
                  <tr key={tx.id} className="hover:bg-gray-50/50 transition-colors">
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                      {formatDateTime(tx.log_date_time)}
                    </td>
                    <td className="px-6 py-4 text-sm text-gray-900">
                      {getUserName(tx)}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                      {tx.essl_user_id}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                      {tx.serial_number}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                      {tx.transaction_mode || '--'}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      {tx.processed ? (
                        <span className="badge-success flex items-center gap-1 w-fit">
                          <CheckCircle className="h-3 w-3" />
                          Processed
                        </span>
                      ) : (
                        <span className="badge-warning flex items-center gap-1 w-fit">
                          <Clock className="h-3 w-3" />
                          Pending
                        </span>
                      )}
                    </td>
                    <td className="px-6 py-4 text-sm text-red-600 max-w-xs truncate">
                      {tx.error_message || '--'}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
      )}

      {/* Raw Data Dump */}
      {activeTab === 'raw-data' && (
        <div className="glass-card-strong rounded-2xl overflow-hidden shadow-xl">
          <div className="p-6 border-b border-gray-200/50 flex items-center justify-between">
            <div>
              <h2 className="text-xl font-black text-gray-900 flex items-center gap-2">
                <Code className="h-5 w-5" />
                eSSL Raw Data Dump
              </h2>
              <p className="text-sm text-gray-600 mt-1">All raw transaction data from eSSL devices (no mapping required)</p>
            </div>
            <button
              onClick={fetchRawData}
              className="btn-glass-primary flex items-center gap-2"
              disabled={isLoadingRaw}
            >
              <RefreshCw className={`h-4 w-4 ${isLoadingRaw ? 'animate-spin' : ''}`} />
              Refresh
            </button>
          </div>
          
          <div className="p-6">
            {isLoadingRaw ? (
              <div className="text-center py-12">
                <RefreshCw className="h-8 w-8 animate-spin text-blue-600 mx-auto mb-4" />
                <p className="text-gray-600">Loading raw data...</p>
              </div>
            ) : rawTransactions.length === 0 ? (
              <div className="text-center py-12">
                <Database className="h-12 w-12 text-gray-400 mx-auto mb-4" />
                <p className="text-gray-600 font-semibold">No raw transaction data found</p>
                <p className="text-sm text-gray-500 mt-2">Data will appear here when eSSL devices send transactions</p>
              </div>
            ) : (
              <div className="space-y-4">
                <div className="mb-4 p-4 bg-blue-50/50 rounded-xl border border-blue-200/50">
                  <p className="text-sm font-semibold text-blue-900">
                    Total Raw Transactions: <span className="font-black">{rawTransactions.length}</span>
                  </p>
                  <p className="text-xs text-blue-700 mt-1">Showing all raw data from eSSL webhook - verify data is flowing correctly</p>
                </div>
                
                {rawTransactions.map((tx: any, index: number) => (
                  <div key={tx.id || index} className="glass-card-subtle p-4 rounded-xl border border-gray-200/50">
                    <div className="flex items-start justify-between mb-3">
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-lg bg-gradient-to-br from-blue-500 to-cyan-600 flex items-center justify-center text-white font-black text-sm">
                          #{index + 1}
                        </div>
                        <div>
                          <p className="font-black text-gray-900">
                            {formatDateTime(tx.log_date_time)}
                          </p>
                          <p className="text-xs text-gray-600 mt-1">
                            User ID: {tx.essl_user_id} | Device: {tx.serial_number} | Mode: {tx.transaction_mode || 'N/A'}
                          </p>
                        </div>
                      </div>
                      {tx.processed ? (
                        <span className="badge-success text-xs">Processed</span>
                      ) : (
                        <span className="badge-warning text-xs">Unprocessed</span>
                      )}
                    </div>
                    
                    <div className="mt-3">
                      <details className="group">
                        <summary className="cursor-pointer text-sm font-bold text-gray-700 hover:text-gray-900 flex items-center gap-2">
                          <Code className="h-4 w-4" />
                          View Raw JSON Data
                        </summary>
                        <div className="mt-3 p-4 bg-gray-900 rounded-lg overflow-x-auto">
                          <pre className="text-xs text-green-400 font-mono">
                            {JSON.stringify(tx.raw_data || tx, null, 2)}
                          </pre>
                        </div>
                      </details>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}

