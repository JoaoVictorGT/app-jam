import { randomUUID } from "node:crypto";
import { PutObjectCommand } from "@aws-sdk/client-s3";
import bcrypt from "bcrypt";
import { prisma } from "../utils/prisma";
import { AppError } from "../utils/AppError";
import { getR2Client } from "../utils/r2";

const SALT_ROUNDS = 10;

export interface ProfileInstrumentInput {
  instrument: string;
  level: string;
}

export interface UpdateProfileInput {
  nickname?: string;
  playsInBand: boolean;
  bandName?: string;
  instruments: ProfileInstrumentInput[];
}

export async function getUserProfile(userId: string) {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    include: { instruments: true },
  });

  if (!user) {
    throw new AppError("Usuário não encontrado", 404);
  }

  const { passwordHash: _passwordHash, ...publicUser } = user;
  return publicUser;
}

export async function updateProfile(userId: string, input: UpdateProfileInput) {
  await prisma.$transaction([
    prisma.userInstrument.deleteMany({ where: { userId } }),
    prisma.user.update({
      where: { id: userId },
      data: {
        ...(input.nickname !== undefined ? { nickname: input.nickname } : {}),
        playsInBand: input.playsInBand,
        bandName: input.playsInBand ? input.bandName ?? null : null,
        instruments: {
          create: input.instruments.map((i) => ({ instrument: i.instrument, level: i.level })),
        },
      },
    }),
  ]);

  return getUserProfile(userId);
}

export interface ChangePasswordInput {
  currentPassword: string;
  newPassword: string;
}

export async function changePassword(userId: string, input: ChangePasswordInput) {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) {
    throw new AppError("Usuário não encontrado", 404);
  }

  const currentPasswordMatches = await bcrypt.compare(input.currentPassword, user.passwordHash);
  if (!currentPasswordMatches) {
    throw new AppError("Senha atual incorreta", 401, "WRONG_CURRENT_PASSWORD");
  }

  const passwordHash = await bcrypt.hash(input.newPassword, SALT_ROUNDS);
  await prisma.user.update({ where: { id: userId }, data: { passwordHash } });
}

export async function deleteAccount(userId: string) {
  // onDelete: Cascade no schema cuida de instruments/interests/favorites.
  await prisma.user.delete({ where: { id: userId } });
}

const EXTENSION_BY_MIME_TYPE: Record<string, string> = {
  "image/jpeg": "jpg",
  "image/png": "png",
  "image/webp": "webp",
};

export async function uploadProfilePhoto(
  userId: string,
  file: { buffer: Buffer; mimetype: string }
) {
  const bucket = process.env.R2_BUCKET_NAME;
  const publicUrl = process.env.R2_PUBLIC_URL;

  if (!bucket || !publicUrl) {
    throw new AppError("Storage de fotos não configurado no servidor", 500);
  }

  const extension = EXTENSION_BY_MIME_TYPE[file.mimetype] ?? "jpg";
  const key = `users/${userId}/${randomUUID()}.${extension}`;

  await getR2Client().send(
    new PutObjectCommand({
      Bucket: bucket,
      Key: key,
      Body: file.buffer,
      ContentType: file.mimetype,
    })
  );

  const photoUrl = `${publicUrl.replace(/\/$/, "")}/${key}`;
  await prisma.user.update({ where: { id: userId }, data: { photoUrl } });

  return getUserProfile(userId);
}
