import { z } from "zod";

export const ClaimRequest = z.object({
  envelopeId: z.number().int().positive(),
  claimer: z.string().min(1),
});

export const ClaimResponse = z.object({
  envelopeId: z.number().int().positive(),
  claimer: z.string().min(1),
  encryptedAmount: z.string().min(1),
  nonce: z.string().min(1),
});

export type TClaimRequest = z.infer<typeof ClaimRequest>;
export type TClaimResponse = z.infer<typeof ClaimResponse>;
