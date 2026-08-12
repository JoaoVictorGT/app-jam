import type { Response } from "express";
import { z } from "zod";
import type { AuthenticatedRequest } from "../middlewares/auth.middleware";
import * as interestService from "../services/interest.service";
import { AppError } from "../utils/AppError";

const TIME_REGEX = /^([01]\d|2[0-3]):[0-5]\d$/;

const createInterestSchema = z.object({
  placeId: z.string().min(1),
  placeName: z.string().min(1),
  date: z.coerce.date(),
  time: z.string().regex(TIME_REGEX, "Horário inválido (esperado HH:mm)"),
});

const byPlaceQuerySchema = z.object({
  placeId: z.string().min(1),
  date: z.coerce.date(),
  time: z.string().regex(TIME_REGEX, "Horário inválido (esperado HH:mm)"),
});

export async function createHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const input = createInterestSchema.parse(req.body);
  const interest = await interestService.createInterest(req.userId, input);
  res.status(201).json(interest);
}

export async function cancelHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const interest = await interestService.cancelInterest(req.userId, req.params.id);
  res.status(200).json(interest);
}

export async function listMineHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const interests = await interestService.listMyInterests(req.userId);
  res.status(200).json(interests);
}

export async function listByPlaceHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const { placeId, date, time } = byPlaceQuerySchema.parse(req.query);
  const participants = await interestService.listParticipantsByPlace(req.userId, placeId, date, time);
  res.status(200).json(participants);
}
