import { useEffect, useState } from 'react';
import { auth } from '@/lib/firebase';
import { GoogleAuthProvider, signInWithPopup, signOut, onAuthStateChanged, getIdToken } from 'firebase/auth';

const API_BASE = process.env.NEXT_PUBLIC_API_BASE || 'http://localhost:8080';

export default function Home() {
  const [user, setUser] = useState<any>(null);
  const [members, setMembers] = useState<any[]>([]);

  useEffect(() => {
    return onAuthStateChanged(auth, (u) => setUser(u));
  }, []);

  const login = async () => {
    await signInWithPopup(auth, new GoogleAuthProvider());
  };

  const logout = async () => {
    await signOut(auth);
  };

  const loadMembers = async () => {
    if (!auth.currentUser) return;
    const token = await getIdToken(auth.currentUser, true);
    const res = await fetch(`${API_BASE}/members`, { headers: { Authorization: `Bearer ${token}` } });
    const data = await res.json();
    setMembers(data);
  };

  return (
    <main style={{ padding: 24 }}>
      <h1>Warp Vision Admin</h1>
      {!user ? (
        <button onClick={login}>Sign In</button>
      ) : (
        <>
          <p>Signed in as {user.email}</p>
          <button onClick={logout}>Sign Out</button>
          <hr />
          <button onClick={loadMembers}>Load Members</button>
          <ul>
            {members.map((m) => (
              <li key={m.id}>{m.name} — {m.membership_type} — {m.status}</li>
            ))}
          </ul>
        </>
      )}
    </main>
  );
}

