import bcrypt from "bcrypt";
import { prisma } from "../utils/prisma";
import { AppError } from "../utils/AppError";
import { signAccessToken, signRefreshToken, verifyRefreshToken } from "../utils/jwt";

const SALT_ROUNDS = 10;

interface RegisterInput {
  email: string;
  password: string;
  nickname: string;
}

interface LoginInput {
  email: string;
  password: string;
}

function buildTokens(userId: string) {
  return {
    accessToken: signAccessToken({ userId }),
    refreshToken: signRefreshToken({ userId }),
  };
}

function toPublicUser(user: { id: string; email: string; nickname: string; photoUrl: string | null; playsInBand: boolean; bandName: string | null }) {
  return {
    id: user.id,
    email: user.email,
    nickname: user.nickname,
    photoUrl: user.photoUrl,
    playsInBand: user.playsInBand,
    bandName: user.bandName,
  };
}

export async function register(input: RegisterInput) {
  const existing = await prisma.user.findUnique({ where: { email: input.email } });
  if (existing) {
    throw new AppError("Este e-mail já está cadastrado", 409);
  }

  const passwordHash = await bcrypt.hash(input.password, SALT_ROUNDS);

  const user = await prisma.user.create({
    data: {
      email: input.email,
      passwordHash,
      nickname: input.nickname,
    },
  });

  return { user: toPublicUser(user), ...buildTokens(user.id) };
}

export async function login(input: LoginInput) {
  const user = await prisma.user.findUnique({ where: { email: input.email } });
  if (!user) {
    throw new AppError("E-mail ou senha inválidos", 401);
  }

  const passwordMatches = await bcrypt.compare(input.password, user.passwordHash);
  if (!passwordMatches) {
    throw new AppError("E-mail ou senha inválidos", 401);
  }

  return { user: toPublicUser(user), ...buildTokens(user.id) };
}

export async function refresh(refreshToken: string) {
  let payload;
  try {
    payload = verifyRefreshToken(refreshToken);
  } catch {
    throw new AppError("Refresh token inválido ou expirado", 401);
  }

  const user = await prisma.user.findUnique({ where: { id: payload.userId } });
  if (!user) {
    throw new AppError("Usuário não encontrado", 401);
  }

  return buildTokens(user.id);
}
