import { prisma } from "../utils/prisma";
import { AppError } from "../utils/AppError";

const MIN_CANCELLATION_NOTICE_HOURS = 48;

function combineDateAndTime(date: Date, time: string): Date {
  const [hours, minutes] = time.split(":").map(Number);
  const combined = new Date(date);
  combined.setUTCHours(hours, minutes, 0, 0);
  return combined;
}

export interface CreateInterestInput {
  placeId: string;
  placeName: string;
  date: Date;
  time: string;
}

export async function createInterest(userId: string, input: CreateInterestInput) {
  const existing = await prisma.interest.findFirst({
    where: {
      userId,
      placeId: input.placeId,
      date: input.date,
      time: input.time,
      status: "active",
    },
  });
  if (existing) return existing;

  return prisma.interest.create({
    data: { userId, ...input, status: "active" },
  });
}

export async function cancelInterest(userId: string, interestId: string) {
  const interest = await prisma.interest.findUnique({ where: { id: interestId } });

  if (!interest) {
    throw new AppError("Interesse não encontrado", 404);
  }
  if (interest.userId !== userId) {
    throw new AppError("Você não pode cancelar o interesse de outro usuário", 403);
  }
  if (interest.status === "cancelled") {
    return interest;
  }

  const sessionDateTime = combineDateAndTime(interest.date, interest.time);
  const hoursUntilSession = (sessionDateTime.getTime() - Date.now()) / (1000 * 60 * 60);

  if (hoursUntilSession < MIN_CANCELLATION_NOTICE_HOURS) {
    throw new AppError(
      `Só é possível cancelar o interesse até ${MIN_CANCELLATION_NOTICE_HOURS}h antes da data marcada`,
      400,
      "INTEREST_CANCELLATION_TOO_LATE"
    );
  }

  return prisma.interest.update({
    where: { id: interestId },
    data: { status: "cancelled" },
  });
}

export async function listMyInterests(userId: string) {
  return prisma.interest.findMany({
    where: { userId },
    orderBy: { date: "asc" },
  });
}

export interface ParticipantResult {
  userId: string;
  nickname: string;
  photoUrl: string | null;
  playsInBand: boolean;
  bandName: string | null;
  instruments: { instrument: string; level: string }[];
}

export async function listParticipantsByPlace(
  userId: string,
  placeId: string,
  date: Date,
  time: string
): Promise<ParticipantResult[]> {
  const myInterest = await prisma.interest.findFirst({
    where: { userId, placeId, date, time, status: "active" },
  });

  if (!myInterest) {
    throw new AppError(
      "Marque interesse neste local, data e horário para ver os participantes",
      403,
      "INTEREST_REQUIRED_TO_VIEW_PARTICIPANTS"
    );
  }

  const interests = await prisma.interest.findMany({
    where: { placeId, date, time, status: "active" },
    include: { user: { include: { instruments: true } } },
  });

  return interests.map((interest) => ({
    userId: interest.user.id,
    nickname: interest.user.nickname,
    photoUrl: interest.user.photoUrl,
    playsInBand: interest.user.playsInBand,
    bandName: interest.user.bandName,
    instruments: interest.user.instruments.map((ui) => ({
      instrument: ui.instrument,
      level: ui.level,
    })),
  }));
}
