import { useEffect, useState } from 'react';
import { auth } from '@/lib/firebase';
import { getIdToken, onAuthStateChanged } from 'firebase/auth';

const API_BASE = process.env.NEXT_PUBLIC_API_BASE || 'http://localhost:8080';

async function authedFetch(path: string, init: any = {}) {
  const token = await getIdToken(auth.currentUser!, true);
  return fetch(`${API_BASE}${path}`, { ...init, headers: { ...(init.headers || {}), Authorization: `Bearer ${token}` } });
}

export default function FreezesPage() {
  const [rows, setRows] = useState<any[]>([]);
  const [ready, setReady] = useState(false);
  useEffect(() => onAuthStateChanged(auth, () => setReady(true)), []);

  const load = async () => {
    const res = await authedFetch('/freezes');
    setRows(await res.json());
  };

  const act = async (id: string, action: 'approve'|'reject') => {
    await authedFetch(`/freezes/${id}/${action}`, { method: 'PATCH' });
    await load();
  };

  return (
    <main style={{ padding: 24 }}>
      <h2>Membership Freezes</h2>
      <button disabled={!ready} onClick={load}>Refresh</button>
      <table cellPadding={8} style={{ marginTop: 12, borderCollapse: 'collapse' }}>
        <thead>
          <tr>
            <th align="left">Member</th>
            <th align="left">Reason</th>
            <th align="left">Period</th>
            <th align="left">Status</th>
            <th align="left">Actions</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((r) => (
            <tr key={r.id}>
              <td>{r.member_id}</td>
              <td>{r.reason}</td>
              <td>{r.start_date} → {r.end_date}</td>
              <td>{r.status}</td>
              <td>
                <button onClick={() => act(r.id, 'approve')}>Approve</button>
                <button onClick={() => act(r.id, 'reject')} style={{ marginLeft: 6 }}>Reject</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </main>
  );
}

