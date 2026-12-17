import { z } from "zod";
export const statusSchema = z.object({
  paymentId: z.string().uuid().optional(),
  invoiceId: z.string().uuid().optional(),
  providerOrderId: z.string().optional(),
}).strict();
