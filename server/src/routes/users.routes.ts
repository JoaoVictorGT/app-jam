import { Router } from "express";
import {
  changePasswordHandler,
  deleteAccountHandler,
  meHandler,
  onboardingHandler,
  updateProfileHandler,
  uploadPhotoHandler,
} from "../controllers/users.controller";
import { authMiddleware } from "../middlewares/auth.middleware";
import { uploadPhotoMiddleware } from "../middlewares/upload.middleware";
import { catchAsync } from "../utils/catchAsync";

const router = Router();

router.use(authMiddleware);

router.get("/me", catchAsync(meHandler));
router.patch("/me", catchAsync(updateProfileHandler));
router.patch("/me/onboarding", catchAsync(onboardingHandler));
router.patch("/me/password", catchAsync(changePasswordHandler));
router.delete("/me", catchAsync(deleteAccountHandler));
router.post("/me/photo", uploadPhotoMiddleware.single("photo"), catchAsync(uploadPhotoHandler));

export default router;
