import { Router } from "express";
import { loginHandler, refreshHandler, registerHandler } from "../controllers/auth.controller";
import { catchAsync } from "../utils/catchAsync";

const router = Router();

router.post("/register", catchAsync(registerHandler));
router.post("/login", catchAsync(loginHandler));
router.post("/refresh", catchAsync(refreshHandler));

export default router;
