import "dotenv/config";
import cors from "cors";
import express from "express";
import { errorHandler } from "./middlewares/errorHandler";
import authRoutes from "./routes/auth.routes";
import favoritesRoutes from "./routes/favorites.routes";
import interestsRoutes from "./routes/interests.routes";
import placesRoutes from "./routes/places.routes";
import usersRoutes from "./routes/users.routes";

const app = express();

app.use(cors());
app.use(express.json());

app.get("/health", (_req, res) => {
  res.status(200).json({ status: "ok" });
});

app.use("/api/auth", authRoutes);
app.use("/api/users", usersRoutes);
app.use("/api/places", placesRoutes);
app.use("/api/interests", interestsRoutes);
app.use("/api/favorites", favoritesRoutes);

app.use(errorHandler);

const PORT = process.env.PORT ? Number(process.env.PORT) : 3000;

app.listen(PORT, () => {
  console.log(`AppJam server rodando em http://localhost:${PORT}`);
});
