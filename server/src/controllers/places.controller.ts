import type { Request, Response } from "express";
import { z } from "zod";
import * as placesService from "../services/places.service";

const searchSchema = z.object({
  lat: z.coerce.number().min(-90).max(90),
  lng: z.coerce.number().min(-180).max(180),
  radiusKm: z.coerce.number().min(0).max(50),
  query: z.string().trim().min(1).optional(),
});

const photoSchema = z.object({
  ref: z.string().min(1),
  maxwidth: z.coerce.number().min(1).max(1600).optional(),
});

export async function searchHandler(req: Request, res: Response) {
  const input = searchSchema.parse(req.query);
  const results = await placesService.searchPlaces(input);
  res.status(200).json(results);
}

export async function photoHandler(req: Request, res: Response) {
  const { ref, maxwidth } = photoSchema.parse(req.query);
  const photo = await placesService.fetchPlacePhoto(ref, maxwidth ?? 400);
  res.set("Content-Type", photo.contentType);
  res.set("Cache-Control", "public, max-age=86400");
  res.status(200).send(photo.buffer);
}
