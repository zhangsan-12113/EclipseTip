export function encodeCipher(plaintext: string, key: string): string {
  return btoa(`${plaintext}::${key}`);
}

export function decodeCipher(cipher: string): { plaintext: string; key: string } {
  const raw = atob(cipher);
  const idx = raw.lastIndexOf("::");
  if (idx === -1) {
    throw new Error("Invalid cipher format");
  }
  return { plaintext: raw.slice(0, idx), key: raw.slice(idx + 2) };
}
