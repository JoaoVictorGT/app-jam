import type { Response } from "express";
import { z } from "zod";
import type { AuthenticatedRequest } from "../middlewares/auth.middleware";
import * as favoriteService from "../services/favorite.service";
import { AppError } from "../utils/AppError";

const createFavoriteSchema = z.object({
  placeId: z.string().min(1),
  placeName: z.string().min(1),
});

export async function createHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const input = createFavoriteSchema.parse(req.body);
  const favorite = await favoriteService.createFavorite(req.userId, input);
  res.status(201).json(favorite);
}

export async function removeHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  await favoriteService.removeFavorite(req.userId, req.params.id);
  res.status(204).send();
}

export async function listMineHandler(req: AuthenticatedRequest, res: Response) {
  if (!req.userId) throw new AppError("Não autenticado", 401);
  const favorites = await favoriteService.listMyFavorites(req.userId);
  res.status(200).json(favorites);
}
