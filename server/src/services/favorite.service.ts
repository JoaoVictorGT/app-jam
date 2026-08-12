import { prisma } from "../utils/prisma";
import { AppError } from "../utils/AppError";

export interface CreateFavoriteInput {
  placeId: string;
  placeName: string;
}

export async function createFavorite(userId: string, input: CreateFavoriteInput) {
  return prisma.favorite.upsert({
    where: { userId_placeId: { userId, placeId: input.placeId } },
    update: {},
    create: { userId, ...input },
  });
}

export async function removeFavorite(userId: string, favoriteId: string) {
  const favorite = await prisma.favorite.findUnique({ where: { id: favoriteId } });

  if (!favorite) {
    throw new AppError("Favorito não encontrado", 404);
  }
  if (favorite.userId !== userId) {
    throw new AppError("Você não pode remover o favorito de outro usuário", 403);
  }

  await prisma.favorite.delete({ where: { id: favoriteId } });
}

export async function listMyFavorites(userId: string) {
  return prisma.favorite.findMany({ where: { userId }, orderBy: { placeName: "asc" } });
}
