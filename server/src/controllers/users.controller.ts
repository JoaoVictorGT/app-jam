import type { Response } from "express";
import { z } from "zod";
import type { AuthenticatedRequest } from "../middlewares/auth.middleware";
import * as usersService from "../services/users.service";
import { AppError } from "../utils/AppError";

const INSTRUMENTS = [
  "vocal",
  "guitarra",
  "violao",
  "baixo",
  "bateria",
  "percussao",
  "sopro",
  "teclado_piano",
  "outro",
] as const;

const LEVELS = ["iniciante", "aprendendo", "sei_me_virar", "toco_bem", "profissional"] as const;

const onboardingSchema = z.object({
  playsInBand: z.boolean(),
  bandName: z.string().max(80).optional(),
  instruments: z
    .array(
      z.object({
        instrument: z.enum(INSTRUMENTS),
        level: z.enum(LEVELS),
      })
    )
    .min(1, "Selecione ao menos um instrumento"),
});

export async function meHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const profile = await usersService.getUserProfile(req.userId);
  res.status(200).json(profile);
}

export async function onboardingHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const input = onboardingSchema.parse(req.body);
  const profile = await usersService.completeOnboarding(req.userId, input);
  res.status(200).json(profile);
}
