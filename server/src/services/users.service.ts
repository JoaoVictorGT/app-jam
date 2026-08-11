import { prisma } from "../utils/prisma";
import { AppError } from "../utils/AppError";

export interface OnboardingInstrumentInput {
  instrument: string;
  level: string;
}

export interface OnboardingInput {
  playsInBand: boolean;
  bandName?: string;
  instruments: OnboardingInstrumentInput[];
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

export async function completeOnboarding(userId: string, input: OnboardingInput) {
  await prisma.$transaction([
    prisma.userInstrument.deleteMany({ where: { userId } }),
    prisma.user.update({
      where: { id: userId },
      data: {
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
