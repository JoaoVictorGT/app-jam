import { Router } from "express";
import {
  cancelHandler,
  createHandler,
  listByPlaceHandler,
  listMineHandler,
} from "../controllers/interests.controller";
import { authMiddleware } from "../middlewares/auth.middleware";
import { catchAsync } from "../utils/catchAsync";

const router = Router();

router.use(authMiddleware);

router.post("/", catchAsync(createHandler));
router.get("/me", catchAsync(listMineHandler));
router.get("/by-place", catchAsync(listByPlaceHandler));
router.delete("/:id", catchAsync(cancelHandler));

export default router;
