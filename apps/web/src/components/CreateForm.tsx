import React, { useState } from 'react';

export default function CreateForm() {
  const [token, setToken] = useState('');
  const [total, setTotal] = useState('');
  const [deadline, setDeadline] = useState('');
  const [type, setType] = useState('1');

  const submit = (e: React.FormEvent) => {
    e.preventDefault();
    // TODO: call contract via viem/wagmi hooks
    alert(`Create envelope: token=${token} total=${total} deadline=${deadline} type=${type}`);
  };

  return (
    <form onSubmit={submit} style={{ display: 'grid', gap: 8, maxWidth: 480 }}>
      <label>Token Address<input value={token} onChange={(e) => setToken(e.target.value)} placeholder="0x..." /></label>
      <label>Total Amount<input value={total} onChange={(e) => setTotal(e.target.value)} placeholder="100" /></label>
      <label>Deadline (epoch)<input value={deadline} onChange={(e) => setDeadline(e.target.value)} placeholder="1700000000" /></label>
      <label>Type<select value={type} onChange={(e) => setType(e.target.value)}><option value="1">Fixed</option><option value="2">Random</option></select></label>
      <button type="submit">Create</button>
    </form>
  );
}
