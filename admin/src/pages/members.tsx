import { useEffect, useState } from 'react';
import { auth } from '@/lib/firebase';
import { getIdToken, onAuthStateChanged } from 'firebase/auth';

const API_BASE = process.env.NEXT_PUBLIC_API_BASE || 'http://localhost:8080';

export default function MembersPage() {
  const [ready, setReady] = useState(false);
  const [rows, setRows] = useState<any[]>([]);

  useEffect(() => onAuthStateChanged(auth, () => setReady(true)), []);

  const load = async () => {
    if (!auth.currentUser) return;
    const token = await getIdToken(auth.currentUser, true);
    const res = await fetch(`${API_BASE}/members`, { headers: { Authorization: `Bearer ${token}` } });
    setRows(await res.json());
  };

  return (
    <main style={{ padding: 24 }}>
      <h2>Members</h2>
      <button disabled={!ready} onClick={load}>Refresh</button>
      <table cellPadding={8} style={{ marginTop: 12, borderCollapse: 'collapse' }}>
        <thead>
          <tr>
            <th align="left">Name</th>
            <th align="left">Phone</th>
            <th align="left">Plan</th>
            <th align="left">Status</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((r) => (
            <tr key={r.id}>
              <td>{r.name}</td>
              <td>{r.phone}</td>
              <td>{r.membership_type}</td>
              <td>{r.status}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </main>
  );
}

