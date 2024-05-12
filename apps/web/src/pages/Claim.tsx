import React, { useState } from 'react';
import { encodeCipher } from '../utils/cipher';

export default function Claim() {
  const [envelopeId, setEnvelopeId] = useState('');
  const [claimer, setClaimer] = useState('0xabc...');
  const [result, setResult] = useState<string | null>(null);

  const claim = async () => {
    const cipher = encodeCipher('100', claimer);
    setResult(JSON.stringify({ envelopeId, claimer, encryptedAmount: cipher }, null, 2));
  };

  return (
    <section>
      <h2>Claim</h2>
      <div style={{ display: 'grid', gap: 8, maxWidth: 480 }}>
        <label>Envelope ID<input value={envelopeId} onChange={(e) => setEnvelopeId(e.target.value)} /></label>
        <label>Claimer<input value={claimer} onChange={(e) => setClaimer(e.target.value)} /></label>
        <button onClick={claim}>Claim</button>
        {result && (<pre style={{ background: '#f6f8fa', padding: 12 }}>{result}</pre>)}
      </div>
    </section>
  );
}
