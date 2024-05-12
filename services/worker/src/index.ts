import { TClaimRequest, ClaimRequest, TClaimResponse } from "./protocol";
import { encryptAmount } from "./fhe";

async function handleClaim(req: TClaimRequest): Promise<TClaimResponse> {
  const parsed = ClaimRequest.parse(req);
  // Placeholder: compute encrypted amount server-side
  const encryptedAmount = encryptAmount(1234567890123456789n, parsed.claimer);
  return {
    envelopeId: parsed.envelopeId,
    claimer: parsed.claimer,
    encryptedAmount,
    nonce: Date.now().toString(),
  };
}

async function main() {
  const demo: TClaimRequest = { envelopeId: 1, claimer: "0xabc..." };
  const res = await handleClaim(demo);
  // eslint-disable-next-line no-console
  console.log(JSON.stringify(res, null, 2));
}

main().catch((err) => {
  // eslint-disable-next-line no-console
  console.error(err);
  process.exit(1);
});
