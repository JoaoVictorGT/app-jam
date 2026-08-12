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

const instrumentsSchema = z
  .array(
    z.object({
      instrument: z.enum(INSTRUMENTS),
      level: z.enum(LEVELS),
    })
  )
  .min(1, "Selecione ao menos um instrumento");

const onboardingSchema = z.object({
  playsInBand: z.boolean(),
  bandName: z.string().max(80).optional(),
  instruments: instrumentsSchema,
});

const updateProfileSchema = z.object({
  nickname: z.string().min(2).max(40),
  playsInBand: z.boolean(),
  bandName: z.string().max(80).optional(),
  instruments: instrumentsSchema,
});

const changePasswordSchema = z
  .object({
    currentPassword: z.string().min(1),
    newPassword: z.string().min(8, "A nova senha deve ter no mínimo 8 caracteres"),
    confirmPassword: z.string().min(1),
  })
  .refine((data) => data.newPassword === data.confirmPassword, {
    message: "A confirmação de senha não confere",
    path: ["confirmPassword"],
  });

export async function meHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const profile = await usersService.getUserProfile(req.userId);
  res.status(200).json(profile);
}

export async function onboardingHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const input = onboardingSchema.parse(req.body);
  const profile = await usersService.updateProfile(req.userId, input);
  res.status(200).json(profile);
}

export async function updateProfileHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const input = updateProfileSchema.parse(req.body);
  const profile = await usersService.updateProfile(req.userId, input);
  res.status(200).json(profile);
}

export async function changePasswordHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const { currentPassword, newPassword } = changePasswordSchema.parse(req.body);
  await usersService.changePassword(req.userId, { currentPassword, newPassword });
  res.status(204).send();
}

export async function deleteAccountHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  await usersService.deleteAccount(req.userId);
  res.status(204).send();
}

export async function uploadPhotoHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  if (!req.file) throw new AppError("Nenhum arquivo enviado", 400);
  const profile = await usersService.uploadProfilePhoto(req.userId, req.file);
  res.status(200).json(profile);
}
