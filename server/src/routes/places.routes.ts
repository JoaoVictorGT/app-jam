import { Router } from "express";
import { photoHandler, searchHandler } from "../controllers/places.controller";
import { authMiddleware } from "../middlewares/auth.middleware";
import { catchAsync } from "../utils/catchAsync";

const router = Router();

// Autenticado para não deixar a cota da Google Places API exposta a scraping anônimo.
router.use(authMiddleware);

router.get("/search", catchAsync(searchHandler));
router.get("/photo", catchAsync(photoHandler));

export default router;
