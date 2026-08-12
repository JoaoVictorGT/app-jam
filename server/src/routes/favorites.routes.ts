import { Router } from "express";
import { createHandler, listMineHandler, removeHandler } from "../controllers/favorites.controller";
import { authMiddleware } from "../middlewares/auth.middleware";
import { catchAsync } from "../utils/catchAsync";

const router = Router();

router.use(authMiddleware);

router.post("/", catchAsync(createHandler));
router.get("/me", catchAsync(listMineHandler));
router.delete("/:id", catchAsync(removeHandler));

export default router;
