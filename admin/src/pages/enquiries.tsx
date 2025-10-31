import { useEffect, useState } from 'react';
import { auth } from '@/lib/firebase';
import { getIdToken, onAuthStateChanged } from 'firebase/auth';

const API_BASE = process.env.NEXT_PUBLIC_API_BASE || 'http://localhost:8080';

export default function EnquiriesPage() {
  const [rows, setRows] = useState<any[]>([]);
  const [ready, setReady] = useState(false);
  const [status, setStatus] = useState<string>('');
  useEffect(() => onAuthStateChanged(auth, () => setReady(true)), []);

  const load = async () => {
    const token = await getIdToken(auth.currentUser!, true);
    const q = status ? `?status=${encodeURIComponent(status)}` : '';
    const res = await fetch(`${API_BASE}/enquiries${q}`, { headers: { Authorization: `Bearer ${token}` } });
    setRows(await res.json());
  };

  const exportCsv = () => {
    const q = status ? `?status=${encodeURIComponent(status)}` : '';
    window.open(`${API_BASE}/enquiries/export.csv${q}`);
  };

  return (
    <main style={{ padding: 24 }}>
      <h2>Enquiries</h2>
      <label>
        Status:&nbsp;
        <select value={status} onChange={(e) => setStatus(e.target.value)}>
          <option value="">All</option>
          <option value="new">New</option>
          <option value="followup">Follow-up</option>
          <option value="converted">Converted</option>
          <option value="lost">Lost</option>
        </select>
      </label>
      <button disabled={!ready} onClick={load} style={{ marginLeft: 8 }}>Refresh</button>
      <button onClick={exportCsv} style={{ marginLeft: 8 }}>Export CSV</button>
      <table cellPadding={8} style={{ marginTop: 12, borderCollapse: 'collapse' }}>
        <thead>
          <tr>
            <th align="left">Name</th>
            <th align="left">Phone</th>
            <th align="left">Interest</th>
            <th align="left">Source</th>
            <th align="left">Status</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((r) => (
            <tr key={r.id}>
              <td>{r.name}</td>
              <td>{r.phone}</td>
              <td>{r.interest}</td>
              <td>{r.source}</td>
              <td>{r.status}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </main>
  );
}

