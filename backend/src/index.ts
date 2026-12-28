import { Elysia } from "elysia";
import { authRoutes } from "./routes/auth";

const app = new Elysia()
  .use(authRoutes)
  .listen(3000);

console.log("Running on http://localhost:3000");