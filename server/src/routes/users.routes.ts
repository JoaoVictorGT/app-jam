import { Router } from "express";
import { meHandler, onboardingHandler } from "../controllers/users.controller";
import { authMiddleware } from "../middlewares/auth.middleware";
import { catchAsync } from "../utils/catchAsync";

const router = Router();

router.use(authMiddleware);
router.get("/me", catchAsync(meHandler));
router.patch("/me/onboarding", catchAsync(onboardingHandler));

export default router;
