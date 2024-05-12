import React, { useState } from 'react';

 type EthereumProvider = {
  request: (args: { method: string; params?: unknown[] }) => Promise<any>;
};

export default function Wallet() {
  const [account, setAccount] = useState<string | null>(null);
  const connect = async () => {
    const eth = (window as any).ethereum as EthereumProvider | undefined;
    if (!eth) {
      alert('No Ethereum provider found. Please install MetaMask.');
      return;
    }
    const accounts = await eth.request({ method: 'eth_requestAccounts' });
    setAccount(accounts?.[0] ?? null);
  };
  return (
    <button onClick={connect} style={{ marginLeft: 'auto' }}>
      {account ? `${account.slice(0, 6)}…${account.slice(-4)}` : 'Connect Wallet'}
    </button>
  );
}
